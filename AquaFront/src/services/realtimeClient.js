import { Client } from '@stomp/stompjs';
import SockJS from 'sockjs-client';

const DEFAULT_WS_URL = 'ws://localhost:8090/ws';
const DEFAULT_SOCKJS_URL = 'http://localhost:8090/ws-sockjs';
const MAX_SEEN_EVENT_IDS = 500;

const parseMessageBody = (message) => {
  if (!message?.body) return null;

  try {
    return JSON.parse(message.body);
  } catch (error) {
    return {
      eventType: 'RAW_MESSAGE',
      payload: message.body,
    };
  }
};

class RealtimeClient {
  constructor(dependencies = {}) {
    this.ClientClass = dependencies.ClientClass || Client;
    this.sockJsFactory = dependencies.sockJsFactory || SockJS;
    this.storage = dependencies.storage || localStorage;
    this.env = dependencies.env || process.env;
    this.client = null;
    this.subscriptions = new Map();
    this.subscriptionCounter = 0;
  }

  connect() {
    if (this.client?.active) {
      return this.client;
    }

    const useSockJs = this.shouldUseSockJs();
    const client = new this.ClientClass({
      brokerURL: useSockJs ? undefined : this.getEnv('REACT_APP_REALTIME_WS_URL', DEFAULT_WS_URL),
      webSocketFactory: useSockJs
        ? () => new this.sockJsFactory(this.getEnv('REACT_APP_REALTIME_SOCKJS_URL', DEFAULT_SOCKJS_URL))
        : undefined,
      connectHeaders: this.buildConnectHeaders(),
      reconnectDelay: Number(this.getEnv('REACT_APP_REALTIME_RECONNECT_DELAY_MS', '5000')),
      heartbeatIncoming: Number(this.getEnv('REACT_APP_REALTIME_HEARTBEAT_IN_MS', '10000')),
      heartbeatOutgoing: Number(this.getEnv('REACT_APP_REALTIME_HEARTBEAT_OUT_MS', '10000')),
      debug: this.getEnv('REACT_APP_REALTIME_DEBUG', 'false') === 'true'
        ? (message) => console.debug('[realtime]', message)
        : () => {},
      beforeConnect: () => {
        client.connectHeaders = this.buildConnectHeaders();
      },
      onConnect: () => {
        this.resubscribeAll();
      },
      onWebSocketClose: () => {
        this.markSubscriptionsDisconnected();
      },
      onStompError: (frame) => {
        console.warn('[realtime] broker error', frame.headers?.message || frame.body);
      },
      onWebSocketError: (event) => {
        console.warn('[realtime] websocket error', event);
      },
    });

    this.client = client;
    client.activate();
    return client;
  }

  getEnv(key, fallback) {
    return this.env[key] || fallback;
  }

  shouldUseSockJs() {
    return this.getEnv('REACT_APP_REALTIME_USE_SOCKJS', 'false') === 'true';
  }

  buildConnectHeaders() {
    const token = this.storage.getItem('accessToken');
    return token ? { Authorization: `Bearer ${token}` } : {};
  }

  disconnect() {
    this.subscriptions.forEach((entry) => {
      entry.stompSubscription?.unsubscribe();
      entry.stompSubscription = null;
    });

    if (this.client?.active) {
      this.client.deactivate();
    }
  }

  subscribe(destination, callback, options = {}) {
    if (!destination || typeof callback !== 'function') {
      throw new Error('Realtime subscribe requires destination and callback.');
    }

    const id = `sub-${++this.subscriptionCounter}`;
    this.subscriptions.set(id, {
      destination,
      callback,
      options,
      stompSubscription: null,
      seenEventIds: new Set(),
      seenEventOrder: [],
    });

    this.connect();
    this.subscribeOne(id);

    return () => this.unsubscribe(id);
  }

  subscribeOrder(orderId, callback, options = {}) {
    return this.subscribe(`/topic/orders/${orderId}`, callback, options);
  }

  subscribeUserNotifications(userId, callback, options = {}) {
    return this.subscribe(`/topic/users/${userId}/notifications`, callback, options);
  }

  subscribeAdminDisputes(callback, options = {}) {
    return this.subscribe('/topic/admin/disputes', callback, options);
  }

  unsubscribe(id) {
    const entry = this.subscriptions.get(id);
    if (!entry) return;

    entry.stompSubscription?.unsubscribe();
    this.subscriptions.delete(id);
  }

  isConnected() {
    return Boolean(this.client?.connected);
  }

  resubscribeAll() {
    this.subscriptions.forEach((_, id) => this.subscribeOne(id));
  }

  subscribeOne(id) {
    const entry = this.subscriptions.get(id);
    if (!entry || entry.stompSubscription || !this.client?.connected) {
      return;
    }

    entry.stompSubscription = this.client.subscribe(entry.destination, (message) => {
      const event = parseMessageBody(message);
      if (!event) return;

      if (entry.options.dedupe !== false && event.eventId && this.hasSeenEvent(entry, event.eventId)) {
        return;
      }

      if (event.eventId) {
        this.rememberEventId(entry, event.eventId);
      }

      entry.callback(event, message);
    });
  }

  markSubscriptionsDisconnected() {
    this.subscriptions.forEach((entry) => {
      entry.stompSubscription = null;
    });
  }

  hasSeenEvent(entry, eventId) {
    return entry.seenEventIds.has(eventId);
  }

  rememberEventId(entry, eventId) {
    entry.seenEventIds.add(eventId);
    entry.seenEventOrder.push(eventId);

    while (entry.seenEventOrder.length > MAX_SEEN_EVENT_IDS) {
      const oldest = entry.seenEventOrder.shift();
      entry.seenEventIds.delete(oldest);
    }
  }
}

export const createRealtimeClient = (dependencies) => new RealtimeClient(dependencies);
export const realtimeClient = createRealtimeClient();

export default realtimeClient;

import { createRealtimeClient } from './realtimeClient';

let mockClientConfig;
let mockClientInstance;
let mockStompSubscription;

class FakeStompClient {
  constructor(config) {
    mockClientConfig = config;
    mockStompSubscription = { unsubscribe: jest.fn() };
    this.active = false;
    this.connected = false;
    this.activate = jest.fn(() => {
      this.active = true;
    });
    this.deactivate = jest.fn();
    this.subscribe = jest.fn(() => mockStompSubscription);
    mockClientInstance = this;
  }
}

const makeRealtimeClient = () => createRealtimeClient({
  ClientClass: FakeStompClient,
  sockJsFactory: jest.fn(),
  storage: localStorage,
  env: {},
});

describe('realtimeClient', () => {
  beforeEach(() => {
    jest.clearAllMocks();
    localStorage.clear();
    mockClientConfig = null;
    mockClientInstance = null;
    mockStompSubscription = null;
  });

  it('connects with the current access token', () => {
    localStorage.setItem('accessToken', 'token-001');

    const realtimeClient = makeRealtimeClient();
    realtimeClient.connect();

    expect(mockClientConfig.connectHeaders).toEqual({
      Authorization: 'Bearer token-001',
    });

    localStorage.setItem('accessToken', 'token-002');
    mockClientConfig.beforeConnect();

    expect(mockClientInstance.connectHeaders).toEqual({
      Authorization: 'Bearer token-002',
    });
  });

  it('subscribes to an order topic and dedupes repeated events', () => {
    const realtimeClient = makeRealtimeClient();
    const receivedEvents = [];

    const unsubscribe = realtimeClient.subscribeOrder('order-001', (event) => {
      receivedEvents.push(event);
    });

    expect(mockClientInstance.activate).toHaveBeenCalledTimes(1);
    expect(mockClientInstance.subscribe).not.toHaveBeenCalled();

    mockClientInstance.connected = true;
    mockClientConfig.onConnect();

    expect(mockClientInstance.subscribe).toHaveBeenCalledWith(
      '/topic/orders/order-001',
      expect.any(Function)
    );

    const messageHandler = mockClientInstance.subscribe.mock.calls[0][1];
    messageHandler({
      body: JSON.stringify({
        eventId: 'evt-001',
        eventType: 'CHAT_MESSAGE_CREATED',
        orderId: 'order-001',
        payload: { content: 'Hello' },
      }),
    });
    messageHandler({
      body: JSON.stringify({
        eventId: 'evt-001',
        eventType: 'CHAT_MESSAGE_CREATED',
        orderId: 'order-001',
        payload: { content: 'Hello again' },
      }),
    });

    expect(receivedEvents).toHaveLength(1);
    expect(receivedEvents[0].payload.content).toBe('Hello');

    unsubscribe();
    expect(mockStompSubscription.unsubscribe).toHaveBeenCalledTimes(1);
  });
});

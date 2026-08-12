import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:stomp_dart_client/stomp_dart_client.dart';

import '../models/chat_model.dart';
import '../services/remote/api_service.dart';

class ChatRepository {
  final ApiService _apiService;
  StompClient? _stompClient;

  ChatRepository(this._apiService);

  /// Tải lịch sử chat từ REST API (/api/v1/chat/{orderId}/history)
  Future<List<ChatMessageItem>> getChatHistory(String orderId) async {
    try {
      final response = await _apiService.get('/chat/$orderId/history');
      final data = response.data;
      if (data is Map<String, dynamic> && data['status'] == 'success') {
        final list = data['data'] as List?;
        if (list != null) {
          return list.map((item) {
            final map = item as Map<String, dynamic>;
            final timestampStr = map['timestamp'] as String?;
            DateTime time = DateTime.now();
            if (timestampStr != null) {
              time = DateTime.tryParse(timestampStr) ?? DateTime.now();
            }
            return ChatMessageItem(
              id: 'msg_${time.millisecondsSinceEpoch}_${map['senderId']}',
              senderId: map['senderId']?.toString() ?? '',
              senderName: map['senderName']?.toString() ?? 'Người dùng',
              content: map['content']?.toString() ?? '',
              isMe: false, // Sẽ được quy đổi trong ChatProvider/UI theo currentUserId
              timestamp: time,
              productTitle: map['productTitle']?.toString(),
              productPrice: map['productPrice']?.toString(),
            );
          }).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Lỗi khi tải lịch sử chat từ Server: $e');
      return [];
    }
  }

  /// Gửi tin nhắn qua REST API (/api/v1/chat/{orderId}/send-api)
  Future<bool> sendMessageApi({
    required String orderId,
    required String content,
    String messageType = 'CHAT',
  }) async {
    try {
      await _apiService.post('/chat/$orderId/send-api', data: {
        'content': content,
        'messageType': messageType,
      });
      return true;
    } catch (e) {
      debugPrint('Lỗi khi gửi tin nhắn API: $e');
      return false;
    }
  }

  /// Kết nối WebSocket STOMP thời gian thực qua Realtime Service (ws://192.168.1.24:8090/ws)
  void subscribeRealtimeChat({
    required String conversationId,
    required Function(Map<String, dynamic> payload) onEventReceived,
  }) {
    disconnectWebSocket();

    const wsUrl = 'ws://192.168.1.24:8090/ws';

    _stompClient = StompClient(
      config: StompConfig(
        url: wsUrl,
        onConnect: (StompFrame frame) {
          debugPrint('✅ Flutter STOMP WebSocket đã kết nối phòng: $conversationId!');
          _stompClient?.subscribe(
            destination: '/topic/orders/$conversationId',
            callback: (StompFrame subFrame) {
              if (subFrame.body != null) {
                try {
                  final jsonMap = jsonDecode(subFrame.body!) as Map<String, dynamic>;
                  onEventReceived(jsonMap);
                } catch (err) {
                  debugPrint('Lỗi decode tin nhắn WebSocket: $err');
                }
              }
            },
          );
        },
        onWebSocketError: (dynamic error) => debugPrint('STOMP WebSocket Error: $error'),
        onDisconnect: (StompFrame frame) => debugPrint('STOMP WebSocket Disconnected'),
      ),
    );

    _stompClient?.activate();
  }

  /// Gửi tin nhắn trực tiếp qua STOMP WebSocket kênh /topic/orders/$conversationId
  void sendStompMessage({
    required String conversationId,
    required String content,
    required String senderId,
    required String senderName,
  }) {
    if (_stompClient != null && _stompClient!.connected) {
      _stompClient!.send(
        destination: '/topic/orders/$conversationId',
        body: jsonEncode({
          'eventType': 'CHAT_MESSAGE_CREATED',
          'payload': {
            'senderId': senderId,
            'senderName': senderName,
            'content': content,
            'messageType': 'CHAT',
            'timestamp': DateTime.now().toIso8601String(),
          }
        }),
      );
    }
  }

  void disconnectWebSocket() {
    _stompClient?.deactivate();
    _stompClient = null;
  }
}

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
    debugPrint('🌐 [ChatRepo] GET Lịch sử Chat orderId: $orderId');
    try {
      final response = await _apiService.get('/chat/$orderId/history');
      final data = response.data;
      debugPrint('📥 [ChatRepo] Lịch sử Chat trả về: ${response.statusCode} | data: $data');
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
              isMe: false,
              timestamp: time,
              productTitle: map['productTitle']?.toString(),
              productPrice: map['productPrice']?.toString(),
            );
          }).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('❌ [ChatRepo] Lỗi khi tải lịch sử chat từ Server: $e');
      return [];
    }
  }

  /// Gửi tin nhắn qua REST API (/api/v1/chat/{orderId}/send-api)
  Future<bool> sendMessageApi({
    required String orderId,
    required String content,
    String messageType = 'CHAT',
  }) async {
    debugPrint('📤 [ChatRepo] Gửi REST API orderId: $orderId | content: "$content"');
    try {
      final res = await _apiService.post('/chat/$orderId/send-api', data: {
        'content': content,
        'messageType': messageType,
      });
      debugPrint('✅ [ChatRepo] REST API gửi thành công status: ${res.statusCode}');
      return true;
    } catch (e) {
      debugPrint('❌ [ChatRepo] Lỗi khi gửi tin nhắn API: $e');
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
    final topicDestination = '/topic/orders/$conversationId';

    debugPrint('🚀 [ChatRepo STOMP] Đang kích hoạt kết nối WebSocket: $wsUrl | Destination: $topicDestination');

    _stompClient = StompClient(
      config: StompConfig(
        url: wsUrl,
        onConnect: (StompFrame frame) {
          debugPrint('✅ [ChatRepo STOMP] ĐÃ KẾT NỐI THÀNH CÔNG! Frame: ${frame.command}');
          _stompClient?.subscribe(
            destination: topicDestination,
            callback: (StompFrame subFrame) {
              debugPrint('📩 [ChatRepo STOMP] NHẬN FRAME MỚI từ $topicDestination: ${subFrame.body}');
              if (subFrame.body != null) {
                try {
                  final jsonMap = jsonDecode(subFrame.body!) as Map<String, dynamic>;
                  onEventReceived(jsonMap);
                } catch (err) {
                  debugPrint('❌ [ChatRepo STOMP] Lỗi decode JSON WebSocket: $err');
                }
              }
            },
          );
        },
        onWebSocketError: (dynamic error) => debugPrint('❌ [ChatRepo STOMP] LỖI WEBSOCKET ERROR: $error'),
        onDisconnect: (StompFrame frame) => debugPrint('⚠️ [ChatRepo STOMP] BỊ NGẮT KẾT NỐI DISCONNECTED'),
        onStompError: (StompFrame frame) => debugPrint('❌ [ChatRepo STOMP] LỖI STOMP ERROR: ${frame.body}'),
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
    final topicDestination = '/topic/orders/$conversationId';
    final isConnected = _stompClient != null && _stompClient!.connected;

    debugPrint('📡 [ChatRepo STOMP] Yêu cầu gửi STOMP message | Connected: $isConnected | Destination: $topicDestination');

    if (isConnected) {
      final payloadMap = {
        'eventType': 'CHAT_MESSAGE_CREATED',
        'payload': {
          'senderId': senderId,
          'senderName': senderName,
          'content': content,
          'messageType': 'CHAT',
          'timestamp': DateTime.now().toIso8601String(),
        }
      };
      final jsonBody = jsonEncode(payloadMap);
      debugPrint('📤 [ChatRepo STOMP] Đang BẮN STOMP payload: $jsonBody');
      _stompClient!.send(
        destination: topicDestination,
        body: jsonBody,
      );
      _stompClient!.send(
        destination: '/topic/orders/global_chat',
        body: jsonEncode({
          'eventType': 'CHAT_MESSAGE_CREATED',
          'payload': {
            'conversationId': conversationId,
            'senderId': senderId,
            'senderName': senderName,
            'content': content,
            'messageType': 'CHAT',
            'timestamp': DateTime.now().toIso8601String(),
          }
        }),
      );
      debugPrint('✅ [ChatRepo STOMP] Bắn STOMP thành công tới $topicDestination và /topic/orders/global_chat!');
    } else {
      debugPrint('⚠️ [ChatRepo STOMP] BỎ QUA GỬI STOMP vì Socket chưa kết nối (connected=false)!');
    }
  }

  void disconnectWebSocket() {
    if (_stompClient != null) {
      debugPrint('⏹️ [ChatRepo STOMP] Tắt kết nối WebSocket hiện tại.');
      _stompClient?.deactivate();
      _stompClient = null;
    }
  }
}

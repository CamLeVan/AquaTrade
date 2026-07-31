import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/auth_gate_view.dart';
import '../auth/auth_navigation.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {'sender': 'Trại cá Mekong', 'text': 'Xin chào bạn! Bạn cần tư vấn về lô tôm giống nào?', 'isMe': false, 'time': '10:30'},
    {'sender': 'Tôi', 'text': 'Tôi muốn xem báo cáo phân tích sức khỏe cá AI cho mã tin #1024', 'isMe': true, 'time': '10:32'},
    {'sender': 'Trại cá Mekong', 'text': 'Báo cáo AI Bioscan hiển thị điểm sức khỏe 98/100, chỉ số bơi đều 99%.', 'isMe': false, 'time': '10:33'},
  ];

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add({
        'sender': 'Tôi',
        'text': text,
        'isMe': true,
        'time': 'Vừa xong',
      });
      _msgController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: const AppTopBar.subPage(
          title: 'Tin nhắn',
          centerTitle: true,
        ),
        body: const AuthGateView(
          reason: LoginReasons.chat,
          from: AppRoutes.chat,
          title: 'Đăng nhập để xem tin nhắn',
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar.subPage(
        title: 'Trò chuyện & Hỗ trợ AI',
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isMe = msg['isMe'] as bool;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.primary : AppColors.card,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      boxShadow: const [
                        BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['text'],
                          style: AppTypography.body.copyWith(
                            color: isMe ? AppColors.onPrimary : AppColors.textStrong,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          msg['time'],
                          style: AppTypography.caption.copyWith(
                            fontSize: 10,
                            color: isMe ? AppColors.onPrimary.withValues(alpha: 0.7) : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(top: BorderSide(color: AppColors.borderFaint)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: AppColors.primary),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/chat_provider.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  void initState() {
    super.initState();
    // Nếu màn hình này là chi tiết Chat, truyền orderId vào
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   context.read<ChatProvider>().fetchHistory("ORDER_123");
    // });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Tin nhắn', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: Colors.black87), onPressed: () {}),
        ],
      ),
      body: Consumer<ChatProvider>(
        builder: (context, provider, child) {
          // TODO: Nếu đây là màn hình Inbox (Danh sách người chat), bạn cần tạo InboxProvider riêng
          // Tạm thời hiển thị Dummy data kết hợp Provider
          
          return ListView.separated(
            itemCount: 10,
            separatorBuilder: (context, index) => const Divider(height: 1, indent: 80),
            itemBuilder: (context, index) {
              final isUnread = index < 2; // First 2 are unread
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Stack(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundImage: NetworkImage('https://images.unsplash.com/photo-${1500000000000 + index}?w=150&auto=format&fit=crop&q=60'),
                    ),
                    if (index % 3 == 0) // Online status
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(color: Colors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                        ),
                      ),
                  ],
                ),
                title: Text(
                  'Trang trại AquaFarm $index',
                  style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.w600, fontSize: 16),
                ),
                subtitle: Text(
                  isUnread ? 'Hàng đã được gửi đi chưa shop?' : 'Cảm ơn bạn đã tin tưởng ủng hộ.',
                  style: TextStyle(
                    color: isUnread ? Colors.black87 : Colors.grey[600],
                    fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('10:4$index AM', style: TextStyle(color: isUnread ? primaryColor : Colors.grey, fontSize: 12, fontWeight: isUnread ? FontWeight.bold : FontWeight.normal)),
                    const SizedBox(height: 8),
                    if (isUnread)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        child: const Text('2', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
                onTap: () {
                  // Mở màn hình chi tiết Chat và dùng ChatProvider
                },
              );
            },
          );
        }
      ),
    );
  }
}

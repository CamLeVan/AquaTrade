import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Thông báo', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.done_all, color: Colors.black87), onPressed: () {}),
        ],
      ),
      body: ListView.separated(
        itemCount: 8,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final isUnread = index < 3; // First 3 are unread
          return Container(
            color: isUnread ? primaryColor.withOpacity(0.05) : Colors.white,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: index % 2 == 0 ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  index % 2 == 0 ? Icons.local_shipping : Icons.campaign,
                  color: index % 2 == 0 ? Colors.blue : Colors.orange,
                ),
              ),
              title: Text(
                index % 2 == 0 ? 'Đơn hàng đang được giao' : 'Khuyến mãi đặc biệt!',
                style: TextStyle(fontWeight: isUnread ? FontWeight.bold : FontWeight.w600, fontSize: 15),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    index % 2 == 0
                        ? 'Đơn hàng #AQ12345 của bạn đang trên đường vận chuyển. Nhấn để xem lộ trình chi tiết.'
                        : 'Mã giảm giá 30% cho các sản phẩm Giống Tôm Thẻ chỉ trong hôm nay. Nhập mã TOMTHE30.',
                    style: TextStyle(color: Colors.grey[700], height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  Text('2 giờ trước', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
              onTap: () {},
            ),
          );
        },
      ),
    );
  }
}

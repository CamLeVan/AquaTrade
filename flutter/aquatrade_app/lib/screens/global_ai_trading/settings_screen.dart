import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/auth_provider.dart';
import '../../data/models/auth_model.dart';
import '../../data/models/user_model.dart';
import 'admin_console_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().restoreSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Tài khoản',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final user = auth.currentUser;
          final isSeller = user?.role == Role.SELLER;
          final isAdmin = user?.role == Role.ADMIN;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Profile Header
                _buildProfileHeader(user, primaryColor),
                const SizedBox(height: 24),

                // Bento Stats Grid (Dynamic based on Role)
                _buildStatsGrid(isSeller, primaryColor),
                const SizedBox(height: 24),

                // Menu Options
                _buildMenuSection(
                  title: 'Quản lý giao dịch',
                  items: [
                    _MenuOption(icon: Icons.account_balance_wallet_outlined, title: 'Ví điện tử', color: Colors.blue),
                    _MenuOption(icon: Icons.receipt_long_outlined, title: 'Lịch sử đơn hàng', color: Colors.orange),
                    if (isSeller) _MenuOption(icon: Icons.storefront_outlined, title: 'Gian hàng của tôi', color: primaryColor),
                  ],
                ),
                const SizedBox(height: 16),
                
                _buildMenuSection(
                  title: 'Cài đặt chung',
                  items: [
                    _MenuOption(icon: Icons.security_outlined, title: 'Bảo mật tài khoản', color: Colors.green),
                    _MenuOption(icon: Icons.notifications_none, title: 'Cài đặt thông báo', color: Colors.purple),
                    _MenuOption(icon: Icons.language, title: 'Ngôn ngữ', color: Colors.teal),
                  ],
                ),
                const SizedBox(height: 16),

                if (isAdmin) ...[
                  _buildMenuSection(
                    title: 'Quản trị viên',
                    items: [
                      _MenuOption(
                        icon: Icons.admin_panel_settings,
                        title: 'Admin Console',
                        color: Colors.red,
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminConsoleScreen())),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                _buildMenuSection(
                  title: 'Hỗ trợ',
                  items: [
                    _MenuOption(icon: Icons.help_outline, title: 'Trung tâm trợ giúp', color: Colors.grey),
                    _MenuOption(
                      icon: Icons.logout,
                      title: 'Đăng xuất',
                      color: Colors.redAccent,
                      onTap: () async {
                        await context.read<AuthProvider>().logout();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đăng xuất')));
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 100), // Spacing for bottom nav
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(UserModel? user, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: const NetworkImage('https://i.pravatar.cc/150?img=11'),
            backgroundColor: primaryColor.withOpacity(0.1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName.isNotEmpty == true ? user!.fullName : 'Guest User',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? 'Please login',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              user?.role.toString().split('.').last ?? 'GUEST',
              style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(bool isSeller, Color primaryColor) {
    final currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: '₫');

    if (isSeller) {
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: [
          _buildStatCard('Tổng doanh số', currencyFormat.format(12500000), Icons.trending_up, primaryColor),
          _buildStatCard('Yêu cầu rút', currencyFormat.format(2000000), Icons.account_balance_wallet, Colors.orange),
          _buildStatCard('Đơn hàng mới', '12', Icons.shopping_bag, Colors.blue),
          _buildStatCard('Sản phẩm', '45', Icons.inventory, Colors.purple),
        ],
      );
    } else {
      // Buyer view
      return GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.5,
        children: [
          _buildStatCard('Đơn đang giao', '3', Icons.local_shipping, Colors.blue),
          _buildStatCard('Chi tiêu tháng này', currencyFormat.format(4500000), Icons.receipt, Colors.orange),
          _buildStatCard('Sản phẩm đã lưu', '18', Icons.favorite, Colors.redAccent),
          _buildStatCard('Số dư Ví', currencyFormat.format(500000), Icons.account_balance_wallet, primaryColor),
        ],
      );
    }
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(color: Colors.grey[600], fontSize: 11, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection({required String title, required List<_MenuOption> items}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey)),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Column(
                children: [
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: item.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(item.icon, color: item.color, size: 20),
                    ),
                    title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: item.onTap,
                  ),
                  if (index != items.length - 1)
                    Divider(height: 1, indent: 56, color: Colors.grey[100]),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _MenuOption {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback? onTap;

  _MenuOption({required this.icon, required this.title, required this.color, this.onTap});
}


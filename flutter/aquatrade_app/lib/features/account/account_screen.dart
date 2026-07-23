import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared_providers/role_provider.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_bottom_nav.dart';
import '../orders/order_history_screen.dart';
import '../wallet/topup_screen.dart';
import '../wallet/wallet_screen.dart';
import '../wallet/withdraw_screen.dart';
import 'widgets/account_menu_item.dart';
import 'widgets/wallet_summary_card.dart';

/// Hub Tài khoản (Figma 2067:3300 + Stitch "Tài Khoản").
/// Preview mock — khi nối BE: `GET /users/me` + `GET /users/me/wallet`.
/// Menu con (Hồ sơ / Cài đặt / Đơn / Hỗ trợ): onTap trống, triển khai sau.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  String _roleLabel(RoleProvider role) {
    if (role.canSell) return 'Người bán';
    if (role.isPending) return 'Chờ duyệt';
    return 'Người mua';
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<RoleProvider>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      bottomNavigationBar: AppBottomNav(currentIndex: 4, onTap: (_) {}),
      body: Column(
        children: [
          _topBar(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              children: [
                _profileHeader(role),
                const SizedBox(height: AppSpacing.xl),
                WalletSummaryCard(
                  balanceLabel: '12.450.000',
                  // Buyer-only: ẩn Rút tiền (đã chốt).
                  showWithdraw: role.canSell,
                  onDeposit: () {
                    // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const TopupScreen()),
                    );
                  },
                  onWithdraw: () {
                    // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WithdrawScreen()),
                    );
                  },
                  onTap: () {
                    // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const WalletScreen()),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'QUẢN LÝ ỨNG DỤNG',
                  style: AppTypography.overline.copyWith(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _menuGroup(context),
                const SizedBox(height: AppSpacing.lg),
                _logoutButton(),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'AQUATRADE AI V2.4.1 PREMIUM',
                  textAlign: TextAlign.center,
                  style: AppTypography.chip.copyWith(
                    letterSpacing: 2,
                    color: AppColors.textSecondary.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Header riêng màn Tài khoản: waves + title + chuông (khác home / subPage).
  Widget _topBar(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            MediaQuery.of(context).padding.top + AppSpacing.md,
            AppSpacing.xl,
            17,
          ),
          decoration: const BoxDecoration(
            color: Color(0xB3F6F8F8),
            border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
          ),
          child: Row(
            children: [
              const Icon(Icons.waves, color: AppColors.primary, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'TÀI KHOẢN',
                style: AppTypography.chip.copyWith(
                  fontSize: 20,
                  height: 30 / 20,
                  letterSpacing: -0.5,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              PressableScale(
                onTap: () {},
                child: const Icon(Icons.notifications_none,
                    size: 22, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileHeader(RoleProvider role) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          height: 80,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: Image.asset(
                    'assets/images/account/avatar.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
              ),
              // Badge verified — luôn hiện (đã chốt).
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 2),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x0D000000),
                          blurRadius: 2,
                          offset: Offset(0, 1)),
                    ],
                  ),
                  child: const Icon(Icons.verified,
                      size: 14, color: AppColors.onPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Minh Nguyễn',
                style: AppTypography.cardValue.copyWith(
                  fontSize: 20,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'minh.nguyen@aquatrade.ai',
                style: AppTypography.body.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primary10,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.primary20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PulseDot(size: 6, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      _roleLabel(role).toUpperCase(),
                      style: AppTypography.chip.copyWith(
                        letterSpacing: 1,
                        color: AppColors.onPrimaryDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menuGroup(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      child: Column(
        children: [
          const AccountMenuItem(
            icon: Icons.person_outline,
            title: 'Hồ sơ cá nhân',
            subtitle: 'Thông tin và bảo mật',
          ),
          const AccountMenuItem(
            icon: Icons.settings_outlined,
            title: 'Cài đặt',
            subtitle: 'Tùy chọn hiển thị và thông báo',
          ),
          AccountMenuItem(
            icon: Icons.shopping_bag_outlined,
            title: 'Lịch sử đơn hàng',
            subtitle: 'Theo dõi 12 đơn hàng gần nhất',
            badgeCount: 3, // hardcode preview theo Figma
            onTap: () {
              // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
          const AccountMenuItem(
            icon: Icons.help_outline,
            title: 'Hỗ trợ',
            subtitle: 'Trung tâm trợ giúp và CSKH',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _logoutButton() {
    return PressableScale(
      onTap: () {},
      pressedScale: 0.98,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.errorBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.error.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout, size: 18, color: AppColors.error),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Đăng xuất',
              style: AppTypography.itemTitle.copyWith(
                fontSize: 14,
                height: 20 / 14,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared_providers/role_provider.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_top_bar.dart';
import 'topup_screen.dart';
import 'withdraw_screen.dart';
import 'widgets/transaction_tile.dart';

/// Màn Ví AquaTrade (Stitch: Ví AquaTrade).
/// Preview mock — BE: `GET /users/me/wallet`.
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final canSell = context.watch<RoleProvider>().canSell;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar.subPage(
        title: 'Ví AquaTrade',
        centerTitle: true,
        trailing: PressableScale(
          onTap: () {},
          child: const SizedBox(
            width: 48,
            child: Icon(Icons.share_outlined,
                size: 20, color: AppColors.primary),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xl),
        children: [
          _balanceCard(canSell),
          const SizedBox(height: AppSpacing.lg),
          _statRow(),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Text('Giao dịch gần đây',
                  style: AppTypography.cardValue.copyWith(fontSize: 20)),
              const Spacer(),
              PressableScale(
                onTap: () {},
                child: Text(
                  'TẤT CẢ',
                  style: AppTypography.chip.copyWith(
                      letterSpacing: 1.2, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const TransactionTile(
            title: 'Nạp tiền từ ngân hàng',
            timeLabel: '14:20 • 24 Th05, 2024',
            amountLabel: '+2.000.000đ',
            isCredit: true,
            statusLabel: 'Hoàn thành',
            icon: Icons.south_west,
          ),
          const TransactionTile(
            title: 'Thanh toán đơn hàng #AQ123',
            timeLabel: '09:15 • 24 Th05, 2024',
            amountLabel: '-1.250.000đ',
            isCredit: false,
            statusLabel: 'Đang xử lý',
            statusProcessing: true,
            icon: Icons.north_east,
          ),
          const TransactionTile(
            title: 'Mua nguyên liệu AquaCore',
            timeLabel: '18:45 • 23 Th05, 2024',
            amountLabel: '-890.000đ',
            isCredit: false,
            statusLabel: 'Hoàn thành',
            icon: Icons.shopping_bag_outlined,
          ),
          const SizedBox(height: AppSpacing.lg),
          _referralBanner(),
        ],
      ),
    );
  }

  Widget _balanceCard(bool canSell) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bannerDark,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 16, offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -48,
            top: -48,
            child: Container(
              width: 160,
              height: 160,
              decoration: const BoxDecoration(
                color: AppColors.primary20,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TỔNG SỐ DƯ KHẢ DỤNG',
                style: AppTypography.chip.copyWith(
                  letterSpacing: 1.5,
                  color: AppColors.primary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              PressableScale(
                onTap: () => setState(() => _hidden = !_hidden),
                child: Row(
                  children: [
                    Text(
                      _hidden ? '••••••••' : '12.450.000',
                      style: AppTypography.heading.copyWith(
                        fontSize: 30,
                        color: AppColors.onDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'VND',
                      style: AppTypography.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.onDark.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      _hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 20,
                      color: AppColors.onDark.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _darkBtn(
                      label: 'Nạp tiền',
                      icon: Icons.add_circle,
                      primary: true,
                      onTap: () {
                        // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const TopupScreen()),
                        );
                      },
                    ),
                  ),
                  if (canSell) ...[
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _darkBtn(
                        label: 'Rút tiền',
                        icon: Icons.account_balance_wallet_outlined,
                        primary: false,
                        onTap: () {
                          // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const WithdrawScreen()),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _darkBtn({
    required String label,
    required IconData icon,
    required bool primary,
    VoidCallback? onTap,
  }) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? AppColors.primary : AppColors.onDark.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: primary
              ? null
              : Border.all(color: AppColors.onDark.withValues(alpha: 0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 20,
                color: primary ? AppColors.onPrimary : AppColors.onDark),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.itemTitle.copyWith(
                fontSize: 14,
                color: primary ? AppColors.onPrimary : AppColors.onDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow() {
    return Row(
      children: [
        Expanded(
          child: _miniStat(
            icon: Icons.trending_up,
            iconColor: AppColors.primary,
            badge: '+4.2%',
            label: 'Lợi nhuận',
            value: '520.000đ',
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _miniStat(
            icon: Icons.verified_user_outlined,
            iconColor: AppColors.tertiary,
            pulse: true,
            label: 'Bảo mật AI',
            value: 'Đã bật',
          ),
        ),
      ],
    );
  }

  Widget _miniStat({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    String? badge,
    bool pulse = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const Spacer(),
              if (badge != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primary10,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(badge,
                      style: AppTypography.chip
                          .copyWith(color: AppColors.primary)),
                ),
              if (pulse) const PulseDot(size: 8, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(label.toUpperCase(),
              style: AppTypography.overline.copyWith(fontSize: 11)),
          Text(value,
              style: AppTypography.itemTitle
                  .copyWith(fontSize: 18, height: 28 / 18)),
        ],
      ),
    );
  }

  Widget _referralBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary05,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary10,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.card_giftcard,
                size: 28, color: AppColors.primary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Giới thiệu bạn bè',
                    style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                Text(
                  'Nhận ngay 50.000đ khi mời thành công thành viên mới.',
                  style: AppTypography.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1)),
              ],
            ),
            child: const Icon(Icons.chevron_right, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

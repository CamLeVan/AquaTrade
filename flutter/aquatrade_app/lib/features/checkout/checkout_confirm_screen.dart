import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import 'checkout_success_screen.dart';
import 'widgets/checkout_seller_group.dart';

/// Màn Xác nhận thanh toán (Stitch: Xác nhận thanh toán Chuẩn hóa).
class CheckoutConfirmScreen extends StatelessWidget {
  const CheckoutConfirmScreen({super.key});

  static String _money(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final fromEnd = s.length - i;
      buf.write(s[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buf.write(',');
    }
    return '$bufđ';
  }

  @override
  Widget build(BuildContext context) {
    const merchandise = 1790000;
    const shipping = 60000;
    const total = merchandise + shipping;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar.subPage(
        title: 'Xác nhận thanh toán',
        centerTitle: true,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline,
                      size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Đơn hàng sẽ được tách thành 2 đơn riêng theo từng người bán',
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Đặt hàng (${_money(total)})',
                icon: Icons.chevron_right,
                onPressed: () {
                  // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CheckoutSuccessScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          _addressCard(),
          const SizedBox(height: AppSpacing.md),
          const CheckoutSellerGroup(
            sellerName: 'Hải Sản Thanh Long',
            sellerAvatar: 'assets/images/market/seller_thanh_long.jpg',
            badge: 'Nhà cung cấp đối tác AI',
            productName: 'Tôm Sú Xuất Khẩu (Size 15-20)',
            productImage: 'assets/images/market/tom_su.jpg',
            quantity: 1,
            priceLabel: '490,000đ',
            shippingLabel: '25,000đ',
            chipLabel: 'Giá đã thỏa thuận',
          ),
          const SizedBox(height: AppSpacing.md),
          const CheckoutSellerGroup(
            sellerName: 'Ngư Trường Cần Giờ',
            sellerAvatar: 'assets/images/market/seller_can_gio.jpg',
            badge: 'Verified Source',
            productName: 'Cua Cà Mau Loại 1',
            productImage: 'assets/images/market/cua_ca_mau.jpg',
            quantity: 2,
            priceLabel: '650,000đ / đơn vị',
            shippingLabel: '35,000đ',
            subtitle: 'Nguồn gốc: Cần Giờ - Đánh bắt tự nhiên',
          ),
          const SizedBox(height: AppSpacing.md),
          _paymentCard(),
          const SizedBox(height: AppSpacing.md),
          _summaryCard(merchandise, shipping, total),
        ],
      ),
    );
  }

  Widget _addressCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'ĐỊA CHỈ NHẬN HÀNG',
                style: AppTypography.chip.copyWith(
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              PressableScale(
                onTap: () {},
                child: Text(
                  'Thay đổi',
                  style: AppTypography.chip.copyWith(
                    color: AppColors.onPrimaryDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Nguyễn Văn A | 0901234567',
            style: AppTypography.itemTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 2),
          Text(
            '123 Đường Bến Vân Đồn, Phường 1, Quận 4, TP. Hồ Chí Minh',
            style: AppTypography.body.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text('Phương thức thanh toán',
                  style: AppTypography.itemTitle.copyWith(fontSize: 14)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primary10,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.primary20),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.water_drop,
                      size: 20, color: AppColors.onPrimary),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ví AquaTrade',
                          style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                      Text('Số dư: 5,420,000đ',
                          style: AppTypography.caption.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle,
                    color: AppColors.primary, size: 22),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PressableScale(
            onTap: () {},
            child: Text(
              'Đổi phương thức khác',
              style: AppTypography.chip.copyWith(
                color: AppColors.onPrimaryDeep,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(int merchandise, int shipping, int total) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      child: Column(
        children: [
          _row('Tổng tiền hàng', _money(merchandise)),
          const SizedBox(height: AppSpacing.sm),
          _row('Phí vận chuyển', _money(shipping)),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderFaint),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text('Tổng thanh toán',
                  style: AppTypography.itemTitle.copyWith(fontSize: 15)),
              const Spacer(),
              Text(
                _money(total),
                style: AppTypography.heading.copyWith(
                  fontSize: 22,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        Text(label,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: AppTypography.itemTitle.copyWith(fontSize: 14)),
      ],
    );
  }
}

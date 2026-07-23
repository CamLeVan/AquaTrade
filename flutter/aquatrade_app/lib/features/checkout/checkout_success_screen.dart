import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import '../orders/order_history_screen.dart';

/// Màn Đặt hàng thành công (Stitch: Đặt hàng thành công Hoàn thiện).
class CheckoutSuccessScreen extends StatelessWidget {
  const CheckoutSuccessScreen({super.key});

  static const _codes = ['#AQ-8892-004X', '#AQ-8892-005Y'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar.subPage(
        title: 'Trạng thái đơn hàng',
        centerTitle: true,
        trailing: PressableScale(
          onTap: () {},
          child: const SizedBox(
            width: 48,
            child: Icon(Icons.more_vert, color: AppColors.textSecondary),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.xl),
        children: [
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                for (final size in [140.0, 110.0])
                  Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary20,
                        width: 1.5,
                      ),
                    ),
                  ),
                Container(
                  width: 88,
                  height: 88,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check,
                      size: 48, color: AppColors.onPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Đặt hàng thành công!',
            textAlign: TextAlign.center,
            style: AppTypography.heading.copyWith(fontSize: 24, height: 32 / 24),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '2 đơn hàng đã được gửi đến người bán và đang chờ xác nhận.',
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              border: Border.all(color: AppColors.borderFaint),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MÃ TRA CỨU ĐƠN HÀNG',
                  style: AppTypography.chip.copyWith(
                    letterSpacing: 1.0,
                    color: AppColors.onPrimaryDeep,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final code in _codes) ...[
                  _codeRow(context, code),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: PulseDot(size: 6, color: AppColors.primary),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Người bán sẽ xác nhận đơn trong thời gian sớm nhất.',
                        style: AppTypography.caption.copyWith(
                          fontStyle: FontStyle.italic,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Xem đơn hàng',
            icon: Icons.receipt_long,
            onPressed: () {
              // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Về trang chủ',
            variant: AppButtonVariant.softTeal,
            onPressed: () {
              // TODO(router): tạm dùng Navigator, sẽ chuyển sang go_router ở Bước 3.
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Widget _codeRow(BuildContext context, String code) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.neutralBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(code,
                style: AppTypography.itemTitle.copyWith(fontSize: 14)),
          ),
          PressableScale(
            onTap: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Đã sao chép $code')),
              );
            },
            child: const Icon(Icons.content_copy,
                size: 18, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

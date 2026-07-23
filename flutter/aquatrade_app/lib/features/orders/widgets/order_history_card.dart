import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/animations.dart';
import '../../../widgets/status_chip.dart';

enum OrderStatusFilter { all, awaitingPayment, shipping, completed, cancelled }

/// Card 1 đơn trong danh sách lịch sử mua.
class OrderHistoryCard extends StatelessWidget {
  const OrderHistoryCard({
    super.key,
    required this.sellerName,
    required this.sellerAvatar,
    required this.statusLabel,
    required this.statusType,
    required this.productName,
    required this.productImage,
    required this.variant,
    required this.quantityLabel,
    required this.unitPriceLabel,
    required this.totalLabel,
    required this.primaryActionLabel,
    this.onPrimary,
    this.onProof,
    this.onTap,
    this.statusShowDot = false,
  });

  final String sellerName;
  final String sellerAvatar;
  final String statusLabel;
  final StatusChipType statusType;
  final bool statusShowDot;
  final String productName;
  final String productImage;
  final String variant;
  final String quantityLabel;
  final String unitPriceLabel;
  final String totalLabel;
  final String primaryActionLabel;
  final VoidCallback? onPrimary;
  final VoidCallback? onProof;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      pressedScale: 0.99,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.borderFaint),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    sellerAvatar,
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 28,
                      height: 28,
                      color: AppColors.imagePlaceholder,
                      child: const Icon(Icons.storefront, size: 14),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(sellerName,
                      style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                ),
                StatusChip(
                  label: statusLabel,
                  type: statusType,
                  showDot: statusShowDot,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Image.asset(
                    productImage,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 64,
                      height: 64,
                      color: AppColors.imagePlaceholder,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(productName,
                          style:
                              AppTypography.itemTitle.copyWith(fontSize: 14)),
                      const SizedBox(height: 2),
                      Text(
                        'Phân loại: $variant',
                        style: AppTypography.caption.copyWith(fontSize: 11),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Text(quantityLabel,
                              style: AppTypography.caption
                                  .copyWith(fontSize: 12)),
                          const Spacer(),
                          Text(unitPriceLabel,
                              style: AppTypography.itemTitle
                                  .copyWith(fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Text('Tổng thanh toán:',
                    style: AppTypography.body
                        .copyWith(fontWeight: FontWeight.w500, fontSize: 13)),
                const Spacer(),
                Text(
                  totalLabel,
                  style: AppTypography.heading.copyWith(fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _outlineBtn(
                    label: 'BẰNG CHỨNG',
                    icon: Icons.verified_outlined,
                    onTap: onProof,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _filledBtn(
                    label: primaryActionLabel,
                    primary: primaryActionLabel == 'MUA LẠI',
                    onTap: onPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _outlineBtn({
    required String label,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.primary30),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.chip.copyWith(
                letterSpacing: 0.6,
                color: AppColors.onPrimaryDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filledBtn({
    required String label,
    required bool primary,
    VoidCallback? onTap,
  }) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? AppColors.primary : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Text(
          label,
          style: AppTypography.chip.copyWith(
            letterSpacing: 0.6,
            color: primary ? AppColors.onPrimary : AppColors.textStrong,
          ),
        ),
      ),
    );
  }
}

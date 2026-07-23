import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/status_chip.dart';

/// Nhóm SP theo 1 người bán trên màn xác nhận thanh toán.
class CheckoutSellerGroup extends StatelessWidget {
  const CheckoutSellerGroup({
    super.key,
    required this.sellerName,
    required this.sellerAvatar,
    required this.badge,
    required this.productName,
    required this.productImage,
    required this.quantity,
    required this.priceLabel,
    required this.shippingLabel,
    this.subtitle,
    this.chipLabel,
  });

  final String sellerName;
  final String sellerAvatar;
  final String badge;
  final String productName;
  final String productImage;
  final int quantity;
  final String priceLabel;
  final String shippingLabel;
  final String? subtitle;
  final String? chipLabel;

  @override
  Widget build(BuildContext context) {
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
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  sellerAvatar,
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 36,
                    height: 36,
                    color: AppColors.imagePlaceholder,
                    child: const Icon(Icons.storefront, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sellerName,
                        style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                    Text(
                      badge,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.onPrimaryDeep,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.verified, size: 16, color: AppColors.primary),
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
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    width: 72,
                    height: 72,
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
                        style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitle!,
                          style: AppTypography.caption.copyWith(fontSize: 11)),
                    ],
                    if (chipLabel != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      StatusChip(
                        label: chipLabel!,
                        type: StatusChipType.successDeep,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text('Số lượng: $quantity',
                        style: AppTypography.caption.copyWith(fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(
                      priceLabel,
                      style: AppTypography.itemTitle.copyWith(
                        fontSize: 14,
                        color: AppColors.onPrimaryDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.borderFaint),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.local_shipping_outlined,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'CHI PHÍ VẬN CHUYỂN',
                style: AppTypography.chip.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.6,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(shippingLabel,
                  style: AppTypography.itemTitle.copyWith(fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}

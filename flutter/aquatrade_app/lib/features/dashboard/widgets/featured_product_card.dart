import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_card.dart';

/// Card sản phẩm nổi bật (scroll ngang) trên dashboard.
class FeaturedProductCard extends StatelessWidget {
  const FeaturedProductCard({
    super.key,
    required this.name,
    required this.price,
    this.imageUrl,
    this.assetPath,
    this.badgeIcon,
    this.badgeColor = AppColors.primary,
    this.onAdd,
    this.onTap,
  });

  final String name;
  final String price;
  final String? imageUrl;
  final String? assetPath;
  final IconData? badgeIcon;
  final Color badgeColor;
  final VoidCallback? onAdd;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 192,
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(),
            const SizedBox(height: AppSpacing.sm),
            Text(name, style: AppTypography.itemTitle),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    price,
                    style: AppTypography.caption.copyWith(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                GestureDetector(
                  onTap: onAdd,
                  child: const Icon(Icons.add_circle,
                      size: 20, color: AppColors.primary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final ImageProvider? img = assetPath != null
        ? AssetImage(assetPath!)
        : (imageUrl != null ? NetworkImage(imageUrl!) : null);
    return Container(
      height: 112,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.imagePlaceholder,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        image: img != null
            ? DecorationImage(image: img, fit: BoxFit.cover)
            : null,
      ),
      child: Stack(
        children: [
          if (img == null)
            Center(
              child: Icon(badgeIcon ?? Icons.set_meal,
                  color: AppColors.primary30, size: 36),
            ),
          if (badgeIcon != null)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.card.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(badgeIcon, size: 14, color: badgeColor),
              ),
            ),
        ],
      ),
    );
  }
}

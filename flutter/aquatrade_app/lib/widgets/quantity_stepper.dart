import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import 'animations.dart';

/// Bộ tăng/giảm số lượng (-, giá trị, +) dùng chung.
/// - Mặc định: bản lớn của màn Chi tiết sản phẩm (nút 32, có viền).
/// - [dense]: bản gọn trong thẻ Giỏ hàng (nút 24, nền teal nhạt).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    this.onChanged,
    this.dense = false,
    this.min = 1,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final bool dense;
  final int min;

  @override
  Widget build(BuildContext context) {
    final btnSize = dense ? 24.0 : 32.0;
    final iconSize = dense ? 16.0 : 16.0;

    return Container(
      height: dense ? 32 : null,
      padding: EdgeInsets.all(dense ? AppSpacing.xxs : 5),
      decoration: BoxDecoration(
        color: dense ? AppColors.imagePlaceholder : AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: dense ? null : Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(
            icon: Icons.remove,
            size: btnSize,
            iconSize: iconSize,
            color: AppColors.textSecondary,
            onTap: value > min ? () => onChanged?.call(value - 1) : null,
          ),
          SizedBox(
            width: dense ? 32 : 48,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: dense
                  ? AppTypography.body.copyWith(color: AppColors.textPrimary)
                  : AppTypography.itemTitle.copyWith(fontSize: 14),
            ),
          ),
          _btn(
            icon: Icons.add,
            size: btnSize,
            iconSize: iconSize,
            color: dense ? AppColors.textSecondary : AppColors.primary,
            onTap: () => onChanged?.call(value + 1),
          ),
        ],
      ),
    );
  }

  Widget _btn({
    required IconData icon,
    required double size,
    required double iconSize,
    required Color color,
    VoidCallback? onTap,
  }) {
    return PressableScale(
      onTap: onTap,
      pressedScale: 0.9,
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: iconSize, color: color),
      ),
    );
  }
}

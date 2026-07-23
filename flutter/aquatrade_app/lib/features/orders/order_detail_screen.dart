import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/status_chip.dart';

class _TimelineStep {
  const _TimelineStep({
    required this.title,
    required this.subtitle,
    required this.done,
    this.current = false,
  });

  final String title;
  final String subtitle;
  final bool done;
  final bool current;
}

/// Màn Chi tiết trạng thái đơn hàng (Stitch Standardized).
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key});

  static const _steps = [
    _TimelineStep(
      title: 'Đã xác nhận',
      subtitle: '10:00, 24 THÁNG 5',
      done: true,
    ),
    _TimelineStep(
      title: 'Đang chuẩn bị hàng',
      subtitle: '11:15, 24 THÁNG 5',
      done: true,
    ),
    _TimelineStep(
      title: 'Đang vận chuyển',
      subtitle: '13:45, 24 THÁNG 5',
      done: true,
      current: true,
    ),
    _TimelineStep(
      title: 'Đã đến trạm trung chuyển',
      subtitle: 'CHƯA CẬP NHẬT',
      done: false,
    ),
    _TimelineStep(
      title: 'Giao hàng thành công',
      subtitle: 'DỰ KIẾN: 15:00',
      done: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar.subPage(
        title: 'Chi tiết đơn hàng',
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
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          _statusCard(),
          const SizedBox(height: AppSpacing.md),
          _timelineCard(),
          const SizedBox(height: AppSpacing.md),
          _shippingCard(context),
          const SizedBox(height: AppSpacing.md),
          _productCard(),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Liên hệ tài xế',
            leadingIcon: Icons.phone_in_talk,
            onPressed: () {},
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Yêu cầu hỗ trợ',
            leadingIcon: Icons.support_agent,
            variant: AppButtonVariant.softTeal,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TRẠNG THÁI HIỆN TẠI',
                      style: AppTypography.chip.copyWith(
                        letterSpacing: 1.0,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Đang giao hàng',
                      style: AppTypography.heading.copyWith(fontSize: 22),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(Icons.schedule,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'Dự kiến: Hôm nay, 14:30',
                          style: AppTypography.caption.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.local_shipping,
                    color: AppColors.onPrimary, size: 26),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0.55,
              minHeight: 4,
              backgroundColor: AppColors.primary10,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _timelineCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
              const Icon(Icons.route, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text('Hành trình đơn hàng',
                  style: AppTypography.itemTitle.copyWith(fontSize: 14)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < _steps.length; i++)
            _timelineRow(_steps[i], isLast: i == _steps.length - 1),
        ],
      ),
    );
  }

  Widget _timelineRow(_TimelineStep step, {required bool isLast}) {
    final active = step.done || step.current;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: step.done || step.current
                        ? AppColors.primary
                        : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.stepInactive,
                      width: step.current ? 3 : 2,
                    ),
                  ),
                  child: step.done && !step.current
                      ? const Icon(Icons.check,
                          size: 12, color: AppColors.onPrimary)
                      : step.current
                          ? Container(
                              margin: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.onPrimary,
                                shape: BoxShape.circle,
                              ),
                            )
                          : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: step.done
                          ? AppColors.primary40
                          : AppColors.stepInactive,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: AppTypography.itemTitle.copyWith(
                      fontSize: 14,
                      color: active
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.subtitle,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: step.current
                          ? AppColors.onPrimaryDeep
                          : AppColors.textMuted,
                      fontWeight:
                          step.current ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shippingCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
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
              const Icon(Icons.inventory_2_outlined,
                  size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text('Thông tin vận chuyển',
                  style: AppTypography.itemTitle.copyWith(fontSize: 14)),
              const Spacer(),
              PressableScale(
                onTap: () {
                  Clipboard.setData(
                      const ClipboardData(text: 'AQ-8892-004X'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã sao chép mã vận đơn')),
                  );
                },
                child: Text(
                  'Sao chép',
                  style: AppTypography.chip.copyWith(
                    color: AppColors.onPrimaryDeep,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _kv('ĐƠN VỊ VẬN CHUYỂN', 'Ocean Express Logistics'),
              ),
              Expanded(
                child: _kv('MÃ VẬN ĐƠN', 'AQ-8892-004X'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.borderFaint),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: AppColors.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'ĐỊA CHỈ NHẬN HÀNG',
                style: AppTypography.chip.copyWith(
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Nguyễn Văn A - 0901234567',
              style: AppTypography.itemTitle.copyWith(fontSize: 14)),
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

  Widget _kv(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.chip.copyWith(
            fontSize: 10,
            letterSpacing: 0.6,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.itemTitle.copyWith(fontSize: 13)),
      ],
    );
  }

  Widget _productCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Image.asset(
              'assets/images/market/ca_chem.jpg',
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
                Text('Cá Chẽm Phi Lê (M)',
                    style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  '540.000đ',
                  style: AppTypography.itemTitle.copyWith(
                    fontSize: 14,
                    color: AppColors.onPrimaryDeep,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Trọng lượng: 2.5kg | Cắt lát: Mỏng',
                  style: AppTypography.caption.copyWith(fontSize: 11),
                ),
                const SizedBox(height: AppSpacing.xs),
                const StatusChip(
                  label: 'Sản phẩm chất lượng cao',
                  type: StatusChipType.info,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

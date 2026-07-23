import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import 'topup_success_screen.dart';

/// Màn Nạp tiền vào ví (Stitch: Nạp Tiền Vào Ví chuẩn hóa màu).
class TopupScreen extends StatefulWidget {
  const TopupScreen({super.key});

  @override
  State<TopupScreen> createState() => _TopupScreenState();
}

class _TopupScreenState extends State<TopupScreen> {
  static const _presets = [
    (500000, '500k'),
    (1000000, '1M'),
    (2000000, '2M'),
    (5000000, '5M'),
    (10000000, '10M'),
  ];

  int _amount = 1000000;
  int _method = 0; // 0 bank, 1 QR, 2 e-wallet
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _format(_amount));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String _format(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      final fromEnd = s.length - i;
      buf.write(s[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buf.write('.');
    }
    return buf.toString();
  }

  int _parse(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 0;
  }

  void _setAmount(int v) {
    setState(() {
      _amount = v;
      _ctrl.text = _format(v);
      _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar.subPage(
        title: 'Nạp tiền vào ví',
        centerTitle: true,
        trailing: PressableScale(
          onTap: () {},
          child: const SizedBox(
            width: 48,
            child: Icon(Icons.history, size: 22, color: AppColors.primary),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.md),
          child: AppButton(
            label: 'Xác nhận nạp tiền',
            uppercase: true,
            onPressed: _amount > 0
                ? () {
                    // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            TopupSuccessScreen(amountLabel: _format(_amount)),
                      ),
                    );
                  }
                : null,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
        children: [
          _balanceBanner(),
          const SizedBox(height: AppSpacing.lg),
          Text('Số tiền cần nạp', style: AppTypography.itemTitle.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpacing.xxs),
          Text('Hạn mức: 500.000.000đ',
              style: AppTypography.caption.copyWith(fontSize: 11)),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: TextField(
              controller: _ctrl,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: AppTypography.heading.copyWith(fontSize: 30),
              decoration: InputDecoration(
                border: InputBorder.none,
                suffixText: 'VND',
                suffixStyle: AppTypography.body
                    .copyWith(color: AppColors.textSecondary),
              ),
              onChanged: (v) => setState(() => _amount = _parse(v)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final p in _presets) ...[
                  _presetChip(p.$1, p.$2),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Phương thức thanh toán',
              style: AppTypography.itemTitle.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpacing.sm),
          _bankMethod(),
          const SizedBox(height: AppSpacing.sm),
          _simpleMethod(
            index: 1,
            icon: Icons.qr_code_2,
            title: 'Quét mã QR (VietQR)',
            subtitle: 'Thanh toán qua ứng dụng ngân hàng',
          ),
          const SizedBox(height: AppSpacing.sm),
          _simpleMethod(
            index: 2,
            icon: Icons.account_balance_wallet_outlined,
            title: 'Ví điện tử',
            subtitle: 'Momo, ZaloPay',
          ),
          const SizedBox(height: AppSpacing.md),
          _infoNote(),
          const SizedBox(height: AppSpacing.lg),
          Text('Lịch sử nạp tiền gần đây',
              style: AppTypography.itemTitle.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpacing.sm),
          _recent('10:30 • 25 Th05, 2024', '+5.000.000đ'),
          const SizedBox(height: AppSpacing.xs),
          _recent('14:20 • 24 Th05, 2024', '+2.000.000đ'),
        ],
      ),
    );
  }

  Widget _balanceBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.bannerDark,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('SỐ DƯ HIỆN TẠI',
              style: AppTypography.chip.copyWith(
                letterSpacing: 1.2,
                color: AppColors.primary.withValues(alpha: 0.8),
              )),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('12.450.000',
                  style: AppTypography.heading
                      .copyWith(fontSize: 28, color: AppColors.onDark)),
              const SizedBox(width: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('VND',
                    style: AppTypography.body.copyWith(
                        color: AppColors.onDark.withValues(alpha: 0.6))),
              ),
              const Spacer(),
              Row(
                children: [
                  const PulseDot(size: 8, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text('AI Verified Wallet',
                      style: AppTypography.caption
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _presetChip(int value, String label) {
    final selected = _amount == value;
    return PressableScale(
      onTap: () => _setAmount(value),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary10 : AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: selected ? Border.all(color: AppColors.primary20) : null,
        ),
        child: Text(
          label,
          style: AppTypography.chip.copyWith(
            fontSize: 12,
            color: selected ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _bankMethod() {
    final selected = _method == 0;
    return PressableScale(
      onTap: () => setState(() => _method = 0),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderFaint,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary10,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: const Icon(Icons.account_balance,
                      color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Chuyển khoản ngân hàng',
                          style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                      Text('Xác nhận tự động 1-3 phút',
                          style: AppTypography.caption.copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                _radio(selected),
              ],
            ),
            if (selected) ...[
              const SizedBox(height: AppSpacing.md),
              const Divider(height: 1, color: AppColors.borderFaint),
              const SizedBox(height: AppSpacing.sm),
              _copyRow('Số tài khoản:', '0987654321'),
              _copyRow('Ngân hàng:', 'Techcombank', copyable: false),
              _copyRow('Nội dung:', 'AQ 123456'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _simpleMethod({
    required int index,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _method == index;
    return PressableScale(
      onTap: () => setState(() => _method = index),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.borderFaint,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Icon(icon, color: AppColors.textSecondary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppTypography.itemTitle.copyWith(fontSize: 14)),
                  Text(subtitle,
                      style: AppTypography.caption.copyWith(fontSize: 11)),
                ],
              ),
            ),
            _radio(selected),
          ],
        ),
      ),
    );
  }

  Widget _radio(bool selected) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.primary20,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }

  Widget _copyRow(String label, String value, {bool copyable = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          Text(label, style: AppTypography.caption.copyWith(fontSize: 12)),
          const Spacer(),
          Text(value,
              style: AppTypography.itemTitle.copyWith(fontSize: 13)),
          if (copyable) ...[
            const SizedBox(width: AppSpacing.xxs),
            PressableScale(
              onTap: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đã sao chép')),
                );
              },
              child: const Icon(Icons.content_copy,
                  size: 14, color: AppColors.primary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _infoNote() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primary05,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Tiền được cộng ngay lập tức với QR/Ví điện tử, riêng chuyển khoản ngân hàng cần 1-3 phút xác nhận.',
              style: AppTypography.caption.copyWith(fontSize: 12, height: 18 / 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recent(String time, String amount) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          const Icon(Icons.add_circle, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nạp tiền từ ngân hàng',
                    style: AppTypography.itemTitle.copyWith(fontSize: 13)),
                Text(time, style: AppTypography.caption.copyWith(fontSize: 11)),
              ],
            ),
          ),
          Text(amount,
              style: AppTypography.itemTitle
                  .copyWith(fontSize: 13, color: AppColors.primary)),
        ],
      ),
    );
  }
}

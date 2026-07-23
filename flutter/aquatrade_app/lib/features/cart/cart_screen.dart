import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import '../checkout/checkout_confirm_screen.dart';
import 'widgets/cart_checkbox.dart';
import 'widgets/cart_item_card.dart';

/// Mục trong giỏ (preview). Khi nối backend → thay bằng CartItemModel.
class _CartItem {
  _CartItem({
    required this.id,
    required this.sellerId,
    required this.name,
    required this.unitPrice,
    required this.assetPath,
    this.chipLabel,
    this.oldPrice,
    this.quantity = 1,
    this.priceChanged = false,
    this.checked = true,
  });

  final String id;
  final String sellerId;
  final String name;
  final int unitPrice; // VND, để tính tổng
  final String assetPath;
  final String? chipLabel;
  final int? oldPrice;
  int quantity;
  final bool priceChanged;
  bool checked;
}

class _SellerGroup {
  const _SellerGroup({
    required this.id,
    required this.name,
    required this.avatar,
    this.verified = false,
  });

  final String id;
  final String name;
  final String avatar;
  final bool verified;
}

/// Màn Giỏ hàng (Figma node 2109:3238 + Stitch "Giỏ hàng").
/// Checkbox chọn từng SP / theo seller / tất cả đều tương tác.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const _sellers = [
    _SellerGroup(
      id: 'thanh_long',
      name: 'Hải Sản Thanh Long',
      avatar: 'assets/images/market/seller_thanh_long.jpg',
      verified: true,
    ),
    _SellerGroup(
      id: 'can_gio',
      name: 'Ngư Trường Cần Giờ',
      avatar: 'assets/images/market/seller_can_gio.jpg',
    ),
  ];

  late final List<_CartItem> _items = [
    _CartItem(
      id: 'tom_su',
      sellerId: 'thanh_long',
      name: 'Tôm Sú Xuất Khẩu (Size 15-20)',
      chipLabel: 'Giá đã thỏa thuận',
      unitPrice: 490000,
      quantity: 1,
      assetPath: 'assets/images/market/tom_su.jpg',
    ),
    _CartItem(
      id: 'ca_chem',
      sellerId: 'thanh_long',
      name: 'Cá Chẽm Tươi Sống',
      chipLabel: 'Giá đã thay đổi',
      unitPrice: 350000,
      oldPrice: 320000,
      priceChanged: true,
      checked: false,
      assetPath: 'assets/images/market/ca_chem.jpg',
    ),
    _CartItem(
      id: 'cua',
      sellerId: 'can_gio',
      name: 'Cua Cà Mau Loại 1',
      unitPrice: 650000,
      quantity: 2,
      assetPath: 'assets/images/market/cua_ca_mau.jpg',
    ),
  ];

  /// Chỉ những item còn chọn được (không bị "giá đã thay đổi").
  List<_CartItem> get _selectable =>
      _items.where((i) => !i.priceChanged).toList();

  List<_CartItem> get _selected =>
      _selectable.where((i) => i.checked).toList();

  bool get _allSelected =>
      _selectable.isNotEmpty && _selectable.every((i) => i.checked);

  int get _selectedCount =>
      _selected.fold(0, (sum, i) => sum + i.quantity);

  int get _total =>
      _selected.fold(0, (sum, i) => sum + i.unitPrice * i.quantity);

  int get _sellerCountWithSelection =>
      _selected.map((i) => i.sellerId).toSet().length;

  List<_CartItem> _itemsOf(String sellerId) =>
      _items.where((i) => i.sellerId == sellerId).toList();

  List<_CartItem> _selectableOf(String sellerId) =>
      _selectable.where((i) => i.sellerId == sellerId).toList();

  bool _sellerAllSelected(String sellerId) {
    final list = _selectableOf(sellerId);
    return list.isNotEmpty && list.every((i) => i.checked);
  }

  void _toggleItem(_CartItem item, bool value) {
    if (item.priceChanged) return;
    setState(() => item.checked = value);
  }

  void _toggleSeller(String sellerId, bool value) {
    setState(() {
      for (final i in _selectableOf(sellerId)) {
        i.checked = value;
      }
    });
  }

  void _toggleAll(bool value) {
    setState(() {
      for (final i in _selectable) {
        i.checked = value;
      }
    });
  }

  String _formatMoney(int vnd) {
    final s = vnd.toString();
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
    final itemCount = _items.length;
    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.subPage(
        title: 'Giỏ hàng ($itemCount)',
        trailing: PressableScale(
          onTap: () {},
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text('Sửa',
                style: AppTypography.body.copyWith(color: AppColors.primary)),
          ),
        ),
      ),
      bottomNavigationBar: _summaryBar(),
      body: ListView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 61 + AppSpacing.md,
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.xl,
        ),
        children: [
          for (final seller in _sellers) ...[
            _sellerHeader(seller),
            const SizedBox(height: AppSpacing.sm),
            for (final item in _itemsOf(seller.id)) ...[
              CartItemCard(
                name: item.name,
                chipLabel: item.chipLabel,
                price: _formatMoney(item.unitPrice),
                oldPrice: item.oldPrice != null
                    ? _formatMoney(item.oldPrice!)
                    : null,
                quantity: item.quantity,
                assetPath: item.assetPath,
                checked: item.checked,
                priceChanged: item.priceChanged,
                onCheckChanged: (v) => _toggleItem(item, v),
                onQuantityChanged: item.priceChanged
                    ? null
                    : (v) => setState(() => item.quantity = v),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            const SizedBox(height: AppSpacing.xs),
          ],
          _aiSuggestion(),
        ],
      ),
    );
  }

  Widget _sellerHeader(_SellerGroup seller) {
    final allSelected = _sellerAllSelected(seller.id);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
      child: Row(
        children: [
          CartCheckbox(
            checked: allSelected,
            onChanged: (v) => _toggleSeller(seller.id, v),
          ),
          const SizedBox(width: AppSpacing.sm),
          Container(
            width: 32,
            height: 32,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Image.asset(seller.avatar, fit: BoxFit.cover),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(seller.name,
              style: AppTypography.itemTitle
                  .copyWith(fontSize: 14, letterSpacing: -0.35)),
          if (seller.verified) ...[
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.verified, size: 18, color: AppColors.primary),
          ],
          const Spacer(),
          PressableScale(
            onTap: () => _toggleSeller(seller.id, !allSelected),
            child: Text('CHỌN TẤT CẢ',
                style: AppTypography.caption.copyWith(letterSpacing: 1)),
          ),
        ],
      ),
    );
  }

  Widget _aiSuggestion() {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.primary05,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.primary20),
      ),
      child: Stack(
        children: [
          const Positioned(
            right: -16,
            top: -16,
            child: Icon(Icons.auto_awesome, size: 96, color: AppColors.primary10),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('GỢI Ý',
                    style: AppTypography.caption
                        .copyWith(letterSpacing: 2, color: AppColors.tealInk)),
                const SizedBox(height: AppSpacing.xxs),
                Text.rich(
                  TextSpan(
                    style: AppTypography.body.copyWith(
                        color: AppColors.textPrimary, height: 22.75 / 14),
                    children: [
                      const TextSpan(text: 'Bạn có muốn thêm '),
                      TextSpan(
                        text: 'Cá Tầm Sapa',
                        style: AppTypography.itemTitle.copyWith(fontSize: 14),
                      ),
                      const TextSpan(
                          text:
                              '? Loại này đang có giá tốt nhất trong phiên giao dịch hiện tại.'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                PressableScale(
                  onTap: () {},
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Xem chi tiết',
                          style: AppTypography.chip.copyWith(
                              fontSize: 12,
                              height: 16 / 12,
                              color: AppColors.primary)),
                      const SizedBox(width: AppSpacing.xxs),
                      const Icon(Icons.arrow_forward,
                          size: 12, color: AppColors.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryBar() {
    final count = _selectedCount;
    final sellers = _sellerCountWithSelection;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        MediaQuery.of(context).padding.bottom + AppSpacing.xs,
      ),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.borderFaint)),
        boxShadow: [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 30, offset: Offset(0, -8)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CartCheckbox(
                checked: _allSelected,
                onChanged: _toggleAll,
              ),
              const SizedBox(width: AppSpacing.xs),
              PressableScale(
                onTap: () => _toggleAll(!_allSelected),
                child: Text('Tất cả',
                    style: AppTypography.body
                        .copyWith(color: AppColors.textPrimary)),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('TỔNG CỘNG',
                      style: AppTypography.caption.copyWith(letterSpacing: 1)),
                  const SizedBox(height: 2),
                  Text(_formatMoney(_total),
                      style: AppTypography.cardValue
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Tiến hành thanh toán ($count sản phẩm)',
            icon: Icons.chevron_right,
            onPressed: count > 0
                ? () {
                    // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CheckoutConfirmScreen(),
                      ),
                    );
                  }
                : null,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            sellers <= 1
                ? 'Đơn hàng sẽ được gửi tới 1 người bán'
                : 'Đơn hàng sẽ được tách thành $sellers đơn riêng theo từng người bán',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

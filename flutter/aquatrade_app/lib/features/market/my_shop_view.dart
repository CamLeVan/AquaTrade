import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/status_chip.dart';
import 'widgets/managed_product_card.dart';
import 'widgets/order_card.dart';
import 'widgets/shop_stat_card.dart';

/// Nội dung tab "Gian hàng của tôi" khi người dùng ĐÃ có gian hàng (role Seller).
/// Gồm 2 sub-tab: Đơn hàng (bán) và Sản phẩm (quản lý kho + giá).
class MyShopView extends StatefulWidget {
  const MyShopView({super.key});

  @override
  State<MyShopView> createState() => _MyShopViewState();
}

class _MyShopViewState extends State<MyShopView> {
  int _tab = 0; // 0 Đơn hàng, 1 Sản phẩm

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 40),
          children: [
            _innerTabs(),
            const SizedBox(height: AppSpacing.lg),
            if (_tab == 0) ..._ordersTab() else ..._productsTab(),
          ],
        ),
        if (_tab == 1)
          Positioned(right: 4, bottom: 24, child: _createFab()),
      ],
    );
  }

  // ---- Inner tab bar ----
  Widget _innerTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderFaint)),
      ),
      child: Row(
        children: [
          _tabButton('Đơn hàng', 0, badge: '24'),
          const SizedBox(width: AppSpacing.lg),
          _tabButton('Sản phẩm', 1),
        ],
      ),
    );
  }

  Widget _tabButton(String label, int index, {String? badge}) {
    final active = _tab == index;
    final color = active ? AppColors.primary : AppColors.textSecondary;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Text(label,
                    style: AppTypography.itemTitle
                        .copyWith(fontSize: 14, height: 20 / 14, color: color)),
                if (badge != null)
                  Positioned(
                    right: -18,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(badge,
                          style: AppTypography.chip.copyWith(
                              fontSize: 9, height: 13 / 9, color: AppColors.onDark)),
                    ),
                  ),
              ],
            ),
          ),
          Container(
            height: 2,
            width: 56,
            color: active ? AppColors.primary : Colors.transparent,
          ),
        ],
      ),
    );
  }

  // ---- Tab Đơn hàng ----
  List<Widget> _ordersTab() {
    return [
      ShopStatCard(
        label: 'Tổng đơn hàng',
        value: '1,284',
        trailing: _pill('+12%', AppColors.primary10, AppColors.primary),
      ),
      const SizedBox(height: AppSpacing.md),
      ShopStatCard(
        label: 'Chờ xác nhận',
        value: '24',
        valueColor: AppColors.error,
        trailing: _pill('Ưu tiên cao', AppColors.error, AppColors.onDark,
            square: true, upper: true),
      ),
      const SizedBox(height: AppSpacing.md),
      const ShopStatCard(
        label: 'Doanh thu tháng',
        value: '420.5M',
        unit: 'VND',
        trailing: Icon(Icons.insights, color: AppColors.primary),
      ),
      const SizedBox(height: AppSpacing.lg),
      _sectionHeader('Quản lý đơn hàng', actions: true),
      const SizedBox(height: AppSpacing.md),
      const OrderCard(
        orderCode: '#AC-99218',
        customer: 'Lê Văn Hải',
        status: 'Chờ xác nhận',
        statusType: StatusChipType.error,
        statusPulse: true,
        timeAgo: '10 phút trước',
        productName: 'Tôm Sú (Size 15-20)',
        quantity: '5 con',
        price: '2,450,000 đ',
        actionLabel: 'Xác nhận đơn',
        actionPrimary: true,
        assetPath: 'assets/images/market/tom_su.jpg',
      ),
      const SizedBox(height: AppSpacing.md),
      const OrderCard(
        orderCode: '#AC-99215',
        customer: 'Nguyễn Minh Anh',
        status: 'Đang chuẩn bị',
        statusType: StatusChipType.tertiary,
        timeAgo: '45 phút trước',
        productName: 'Cá Chẽm Tươi',
        quantity: '2 con',
        price: '700,000 đ',
        actionLabel: 'Cập nhật vận chuyển',
        assetPath: 'assets/images/market/ca_hoi.jpg',
      ),
      const SizedBox(height: AppSpacing.md),
      const OrderCard(
        orderCode: '#AC-99210',
        customer: 'Trần Hoàng Nam',
        status: 'Đang giao',
        statusType: StatusChipType.success,
        statusPulse: true,
        timeAgo: '2 giờ trước',
        productName: 'Tôm Sú (Size 15-20)',
        quantity: '10 con',
        price: '4,900,000 đ',
        actionLabel: 'Kiểm tra lộ trình',
        assetPath: 'assets/images/market/tom_su.jpg',
      ),
    ];
  }

  // ---- Tab Sản phẩm ----
  List<Widget> _productsTab() {
    return [
      ShopStatCard(
        label: 'Tổng sản phẩm',
        value: '42',
        trailing: _pill('Hoạt động', AppColors.primary10, AppColors.primary),
      ),
      const SizedBox(height: AppSpacing.md),
      ShopStatCard(
        label: 'Chờ duyệt',
        value: '05',
        trailing: _pill('Đang xử lý', AppColors.infoBg, AppColors.tertiary),
      ),
      const SizedBox(height: AppSpacing.md),
      ShopStatCard(
        label: 'Sắp hết hàng',
        value: '03',
        valueColor: AppColors.error,
        trailing: _pill('Cần nhập', AppColors.errorBg, AppColors.error),
      ),
      const SizedBox(height: AppSpacing.lg),
      _quickPriceCard(),
      const SizedBox(height: AppSpacing.lg),
      _sectionIconHeader(Icons.inventory_2, 'Danh sách sản phẩm đã đăng'),
      const SizedBox(height: AppSpacing.md),
      const ManagedProductCard(
        name: 'Tôm Sú Xuất Khẩu (Size 15-20)',
        stock: '120 con',
        price: '490,000 đ',
        statusLabel: 'Đang hiển thị',
        assetPath: 'assets/images/market/tom_su.jpg',
      ),
      const SizedBox(height: AppSpacing.md),
      const ManagedProductCard(
        name: 'Cá Chẽm Tươi Sống',
        stock: '0 con',
        price: '350,000 đ',
        statusLabel: 'Hết hàng',
        outOfStock: true,
        assetPath: 'assets/images/market/ca_hoi.jpg',
      ),
    ];
  }

  Widget _quickPriceCard() {
    return Container(
      padding: const EdgeInsets.all(20),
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
          _sectionIconHeader(Icons.bolt, 'Cập nhật giá nhanh'),
          const SizedBox(height: AppSpacing.md),
          _priceRow('Tôm Sú (Size 15-20)', '490,000'),
          const Divider(height: AppSpacing.lg, color: AppColors.borderFaint),
          _priceRow('Cá Chẽm Tươi', '350,000'),
        ],
      ),
    );
  }

  Widget _priceRow(String name, String price) {
    return Row(
      children: [
        Expanded(
          child: Text(name,
              style: AppTypography.body.copyWith(
                  color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
        ),
        Container(
          width: 110,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.segmentTrack,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(price,
                    style: AppTypography.itemTitle
                        .copyWith(fontSize: 12, color: AppColors.primary)),
              ),
              Text('VND', style: AppTypography.caption.copyWith(fontSize: 9)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        PressableScale(
          pressedScale: 0.95,
          child: Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm + 2),
            ),
            child: Text('Lưu',
                style: AppTypography.chip.copyWith(
                    fontSize: 10, height: 15 / 10, color: AppColors.onPrimary)),
          ),
        ),
      ],
    );
  }

  // ---- Helpers ----
  Widget _sectionHeader(String title, {bool actions = false}) {
    return Container(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderSoft)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: AppTypography.cardValue
                  .copyWith(fontSize: 20, letterSpacing: -0.5)),
          if (actions)
            Row(
              children: [
                _iconBtn(Icons.filter_list),
                const SizedBox(width: AppSpacing.xs),
                _iconBtn(Icons.search),
              ],
            ),
        ],
      ),
    );
  }

  Widget _sectionIconHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: AppSpacing.xs),
        Text(title.toUpperCase(),
            style: AppTypography.sectionTitle.copyWith(fontSize: 14)),
      ],
    );
  }

  Widget _iconBtn(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(icon, size: 18, color: AppColors.textSecondary),
    );
  }

  Widget _pill(String text, Color bg, Color fg,
      {bool square = false, bool upper = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.xs, vertical: square ? 2 : 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(square ? AppSpacing.radiusSm : 999),
      ),
      child: Text(upper ? text.toUpperCase() : text,
          style: AppTypography.chip.copyWith(
              fontSize: upper ? 9 : 12, height: 1.4, color: fg)),
    );
  }

  Widget _createFab() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PressableScale(
          pressedScale: 0.95,
          onTap: () => context.push(AppRoutes.createListing),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              boxShadow: const [
                BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6)),
              ],
            ),
            child: const Icon(Icons.add, size: 30, color: AppColors.onPrimary),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('Tạo mới',
              style: AppTypography.chip.copyWith(
                  fontSize: 10, height: 15 / 10, color: AppColors.primary)),
        ),
      ],
    );
  }
}

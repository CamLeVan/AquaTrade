import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/status_chip.dart';
import 'order_detail_screen.dart';
import 'widgets/order_history_card.dart';

class _OrderMock {
  const _OrderMock({
    required this.filter,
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
    required this.primaryAction,
    this.statusShowDot = false,
  });

  final OrderStatusFilter filter;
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
  final String primaryAction;
}

/// Màn Lịch sử đơn mua (Stitch) — mở từ Tài khoản.
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  static const _filters = [
    (OrderStatusFilter.all, 'TẤT CẢ'),
    (OrderStatusFilter.awaitingPayment, 'CHỜ THANH TOÁN'),
    (OrderStatusFilter.shipping, 'ĐANG GIAO'),
    (OrderStatusFilter.completed, 'HOÀN THÀNH'),
    (OrderStatusFilter.cancelled, 'ĐÃ HỦY'),
  ];

  static const _orders = [
    _OrderMock(
      filter: OrderStatusFilter.completed,
      sellerName: 'Vinh Sang Aqua Farm',
      sellerAvatar: 'assets/images/market/seller_thanh_long.jpg',
      statusLabel: 'Hoàn thành',
      statusType: StatusChipType.successDeep,
      productName: 'Tôm Sú Hữu Cơ - Loại 1 (30 con/kg)',
      productImage: 'assets/images/market/tom_su.jpg',
      variant: 'Cấp đông nhanh (IQF)',
      quantityLabel: 'x2kg',
      unitPriceLabel: '780.000₫',
      totalLabel: '1.560.000₫',
      primaryAction: 'MUA LẠI',
    ),
    _OrderMock(
      filter: OrderStatusFilter.shipping,
      sellerName: 'GreenFish',
      sellerAvatar: 'assets/images/market/seller_can_gio.jpg',
      statusLabel: 'Đang giao',
      statusType: StatusChipType.info,
      statusShowDot: true,
      productName: 'Cá Chẽm Phi Lê Tươi (Khay 500g)',
      productImage: 'assets/images/market/ca_chem.jpg',
      variant: 'Tươi sống - Giao nhanh',
      quantityLabel: 'x1',
      unitPriceLabel: '185.000₫',
      totalLabel: '215.000₫',
      primaryAction: 'CHI TIẾT',
    ),
    _OrderMock(
      filter: OrderStatusFilter.cancelled,
      sellerName: 'GreenWave Hatcheries',
      sellerAvatar: 'assets/images/market/vendor_mekong.jpg',
      statusLabel: 'Đã hủy',
      statusType: StatusChipType.errorSoft,
      productName: 'Trứng Cá Hồi Cao Cấp (100g)',
      productImage: 'assets/images/market/ca_hoi.jpg',
      variant: 'Nhập khẩu Na Uy',
      quantityLabel: 'x1',
      unitPriceLabel: '450.000₫',
      totalLabel: '450.000₫',
      primaryAction: 'CHI TIẾT',
    ),
  ];

  OrderStatusFilter _filter = OrderStatusFilter.all;

  List<_OrderMock> get _visible => _filter == OrderStatusFilter.all
      ? _orders
      : _orders.where((o) => o.filter == _filter).toList();

  void _openDetail() {
    // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const OrderDetailScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppTopBar.subPage(
        title: 'Lịch sử đơn mua',
        centerTitle: true,
        trailing: PressableScale(
          onTap: () {},
          child: const SizedBox(
            width: 48,
            child: Icon(Icons.more_vert, color: AppColors.primary),
          ),
        ),
      ),
      body: Column(
        children: [
          _filterBar(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSpacing.md),
              itemBuilder: (context, i) {
                if (i == items.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg),
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long,
                            size: 28,
                            color:
                                AppColors.textSecondary.withValues(alpha: 0.4)),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'KHÔNG CÒN ĐƠN HÀNG NÀO KHÁC',
                          style: AppTypography.chip.copyWith(
                            letterSpacing: 0.8,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final o = items[i];
                return OrderHistoryCard(
                  sellerName: o.sellerName,
                  sellerAvatar: o.sellerAvatar,
                  statusLabel: o.statusLabel,
                  statusType: o.statusType,
                  statusShowDot: o.statusShowDot,
                  productName: o.productName,
                  productImage: o.productImage,
                  variant: o.variant,
                  quantityLabel: o.quantityLabel,
                  unitPriceLabel: o.unitPriceLabel,
                  totalLabel: o.totalLabel,
                  primaryActionLabel: o.primaryAction,
                  onTap: _openDetail,
                  onPrimary: o.primaryAction == 'CHI TIẾT'
                      ? _openDetail
                      : () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Mua lại — sẽ nối sau')),
                          );
                        },
                  onProof: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Bằng chứng số — sẽ nối sau')),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterBar() {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, i) {
          final (value, label) = _filters[i];
          final active = _filter == value;
          return PressableScale(
            onTap: () => setState(() => _filter = value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Text(
                label,
                style: AppTypography.chip.copyWith(
                  letterSpacing: 0.6,
                  color: active ? AppColors.onPrimary : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

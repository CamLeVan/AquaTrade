import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/status_chip.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchMyOrders();
    });
  }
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
      productName: 'Tôm Sú Hữu Cơ - Loại 1 (Size 15-20)',
      productImage: 'assets/images/market/tom_su.jpg',
      variant: 'Cấp đông nhanh (IQF)',
      quantityLabel: 'x200 con',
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

  OrderStatusFilter _selectedFilter = OrderStatusFilter.all;

  void _openDetail() => context.push(AppRoutes.orderDetail);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final items = _orders.where((o) {
      if (_selectedFilter == OrderStatusFilter.all) return true;
      return o.filter == _selectedFilter;
    }).toList();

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
          if (!auth.isAuthenticated)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.lock_outline, size: 64, color: AppColors.primary),
                      const SizedBox(height: AppSpacing.md),
                      Text('Bạn chưa đăng nhập', style: AppTypography.itemTitle.copyWith(fontSize: 18)),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Vui lòng đăng nhập để xem lịch sử đơn hàng của bạn.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(fontSize: 13, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      ElevatedButton(
                        onPressed: () => context.push(AppRoutes.login),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('ĐĂNG NHẬP NGAY'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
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
          final active = _selectedFilter == value;
          return PressableScale(
            onTap: () => setState(() => _selectedFilter = value),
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

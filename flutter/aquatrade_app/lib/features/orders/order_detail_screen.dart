import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/auth_gate_view.dart';
import '../../widgets/status_chip.dart';
import '../../core/router/app_routes.dart';
import '../auth/auth_navigation.dart';

/// Chi tiết đơn theo `orderId` — `GET /orders/{id}`.
class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.orderId.isEmpty) return;
      if (!context.read<AuthProvider>().isAuthenticated) return;
      context.read<OrderProvider>().fetchOrderById(widget.orderId);
    });
  }

  String _statusTitle(OrderStatus status) {
    switch (status) {
      case OrderStatus.PENDING:
        return 'Chờ xử lý (PENDING)';
      case OrderStatus.ESCROW_LOCKED:
        return 'Đã khoá escrow';
      case OrderStatus.SHIPPING:
        return 'Đang giao hàng';
      case OrderStatus.DELIVERED:
        return 'Đã giao hàng';
      case OrderStatus.COMPLETED:
        return 'Hoàn thành';
      case OrderStatus.CANCELLED:
        return 'Đã huỷ';
      case OrderStatus.DISPUTED:
        return 'Đang tranh chấp';
      default:
        return status.name;
    }
  }

  StatusChipType _chipType(OrderStatus status) {
    switch (status) {
      case OrderStatus.COMPLETED:
        return StatusChipType.successDeep;
      case OrderStatus.CANCELLED:
        return StatusChipType.errorSoft;
      case OrderStatus.SHIPPING:
      case OrderStatus.DELIVERED:
        return StatusChipType.info;
      default:
        return StatusChipType.tertiary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: const AppTopBar.subPage(
          title: 'Chi tiết đơn hàng',
          centerTitle: true,
        ),
        body: AuthGateView(
          reason: LoginReasons.orders,
          from: AppRoutes.orderDetailPath(widget.orderId),
          title: 'Đăng nhập để xem đơn hàng',
        ),
      );
    }

    final orders = context.watch<OrderProvider>();
    final order = orders.currentOrder;
    final loading = orders.isLoading && order == null;
    final missingId = widget.orderId.isEmpty;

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
      body: missingId
          ? Center(
              child: Text(
                'Thiếu mã đơn hàng',
                style: AppTypography.body.copyWith(color: AppColors.textSecondary),
              ),
            )
          : loading
              ? const Center(child: CircularProgressIndicator())
              : order == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          orders.error.isNotEmpty
                              ? 'Không tải được đơn: ${orders.error}'
                              : 'Không tìm thấy đơn hàng',
                          textAlign: TextAlign.center,
                          style: AppTypography.body
                              .copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: () =>
                          context.read<OrderProvider>().fetchOrderById(widget.orderId),
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
                        children: [
                          _statusCard(order),
                          const SizedBox(height: AppSpacing.md),
                          _actionsCard(order),
                          const SizedBox(height: AppSpacing.md),
                          _infoCard(order),
                          const SizedBox(height: AppSpacing.md),
                          _productCard(order),
                          const SizedBox(height: AppSpacing.xl),
                          AppButton(
                            label: 'Làm mới',
                            leadingIcon: Icons.refresh,
                            onPressed: () => context
                                .read<OrderProvider>()
                                .fetchOrderById(widget.orderId),
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _actionsCard(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.primary20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'THAO TÁC ĐƠN HÀNG',
            style: AppTypography.chip.copyWith(
              letterSpacing: 1.0,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Bạn có thể xác nhận nhận đủ cá, sử dụng AI nghiệm thu hoặc báo cáo tranh chấp nếu có sự cố.',
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Xác nhận đã nhận đủ hàng',
            icon: Icons.check_circle_outline,
            onPressed: () => _confirmReceiptDialog(order),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Nghiệm thu AI (Tùy chọn)',
            variant: AppButtonVariant.secondary,
            icon: Icons.videocam_outlined,
            onPressed: () => context.push(AppRoutes.aiScanOrderPath(order.id)),
          ),
          const SizedBox(height: AppSpacing.sm),
          PressableScale(
            onTap: () => _showDisputeDialog(order),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              alignment: Alignment.center,
              child: Text(
                'Gửi khiếu nại / Tranh chấp',
                style: AppTypography.chip.copyWith(
                  color: AppColors.error,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmReceiptDialog(OrderModel order) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận nhận đủ hàng'),
        content: const Text(
          'Bạn xác nhận cá giống đã giao đủ số lượng và khỏe mạnh? '
          'Đơn hàng sẽ chuyển sang trạng thái Sẵn sàng Giải ngân.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.of(ctx).pop();
              context
                  .read<OrderProvider>()
                  .updateLocalOrderStatus(order.id, OrderStatus.READY_TO_PAYOUT);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xác nhận nhận đủ hàng! Đơn sẵn sàng giải ngân.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('Xác nhận', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDisputeDialog(OrderModel order) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Khiếu nại / Báo cáo sự cố'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Nhập lý do khiếu nại (VD: Hao hụt cá vượt mức, cá chết khi giao...):',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Mô tả chi tiết sự cố...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              final reason = controller.text.trim();
              Navigator.of(ctx).pop();
              context
                  .read<OrderProvider>()
                  .updateLocalOrderStatus(order.id, OrderStatus.DISPUTED);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    reason.isNotEmpty
                        ? 'Đã gửi khiếu nại: "$reason". Admin sẽ tiến hành phán xử.'
                        : 'Đã gửi khiếu nại thành công! Admin sẽ tiến hành phán xử.',
                  ),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            child: const Text('Gửi khiếu nại', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }


  Widget _statusCard(OrderModel order) {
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
          Text(
            'TRẠNG THÁI HIỆN TẠI',
            style: AppTypography.chip.copyWith(
              letterSpacing: 1.0,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _statusTitle(order.status),
            style: AppTypography.heading.copyWith(fontSize: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          StatusChip(
            label: order.status.name,
            type: _chipType(order.status),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Mã đơn: ${order.id}',
            style: AppTypography.caption.copyWith(fontSize: 12),
          ),
          Text(
            'Tạo lúc: ${AppFormatters.formatDate(order.createdAt)}',
            style: AppTypography.caption.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(OrderModel order) {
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
          Text('Thông tin đơn',
              style: AppTypography.itemTitle.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpacing.sm),
          _kv('Người bán', order.sellerName.isNotEmpty ? order.sellerName : '—'),
          _kv('Người mua', order.buyerName.isNotEmpty ? order.buyerName : '—'),
          _kv(
            'Địa chỉ giao',
            order.shippingAddress.isNotEmpty ? order.shippingAddress : '—',
          ),
          _kv('Số lượng', '${order.finalQuantity} con'),
          _kv('Đơn giá', AppFormatters.formatCurrency(order.unitPriceAtPurchase)),
          _kv('Tổng tiền', AppFormatters.formatCurrency(order.totalPrice)),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(k,
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondary)),
          ),
          Expanded(
            child: Text(v, style: AppTypography.itemTitle.copyWith(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _productCard(OrderModel order) {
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
          Text('Sản phẩm',
              style: AppTypography.itemTitle.copyWith(fontSize: 14)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            order.listingTitle.isNotEmpty
                ? order.listingTitle
                : 'Đơn hàng AquaTrade',
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          ),
          if (order.status == OrderStatus.PENDING) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Đơn đang PENDING — chưa hoàn tất thanh toán / khoá escrow.',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

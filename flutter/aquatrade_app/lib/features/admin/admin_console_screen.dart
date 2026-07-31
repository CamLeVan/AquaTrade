import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/listing_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/listing_provider.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/auth_gate_view.dart';
import '../../widgets/status_chip.dart';
import '../auth/auth_navigation.dart';

class AdminConsoleScreen extends StatefulWidget {
  const AdminConsoleScreen({super.key});

  @override
  State<AdminConsoleScreen> createState() => _AdminConsoleScreenState();
}

class _AdminConsoleScreenState extends State<AdminConsoleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!context.read<AuthProvider>().isAuthenticated) return;
      try {
        context.read<ListingProvider>().fetchPendingListings();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAuthenticated) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        appBar: const AppTopBar.subPage(title: 'Quản trị'),
        body: const AuthGateView(
          reason: LoginReasons.generic,
          from: AppRoutes.adminConsole,
          title: 'Đăng nhập để quản trị',
        ),
      );
    }

    ListingProvider? listingProvider;
    try {
      listingProvider = context.watch<ListingProvider>();
    } catch (_) {
      listingProvider = null;
    }
    final pendingListings = listingProvider?.pendingListings ?? [];

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: const AppTopBar.subPage(
        title: 'Bảng Quản trị (Admin Console)',
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<ListingProvider>().fetchPendingListings(),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _statGrid(),
            const SizedBox(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Tin đăng chờ duyệt (PENDING)', style: AppTypography.cardValue.copyWith(fontSize: 18)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.amber[100], borderRadius: BorderRadius.circular(12)),
                  child: Text('${pendingListings.length} tin', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber[900])),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (pendingListings.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Icon(Icons.check_circle_outline, size: 48, color: Colors.green[600]),
                      const SizedBox(height: 12),
                      const Text('Không có tin đăng nào đang chờ duyệt!', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text('Tất cả bài đăng từ các chủ đầm đều đã được xử lý.', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    ],
                  ),
                ),
              )
            else
              for (final listing in pendingListings) _realPendingCard(context, listingProvider, listing),

            const SizedBox(height: AppSpacing.lg),
            Text('Tranh chấp Ký quỹ (Escrow Disputes)', style: AppTypography.cardValue.copyWith(fontSize: 18)),
            const SizedBox(height: AppSpacing.sm),
            _disputeItem('Đơn hàng #AQ981', 'Trích xuất số lượng cá AI thiếu 12%'),
          ],
        ),
      ),
    );
  }

  Widget _statGrid() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('TỔNG DOANH SỐ SÀN', style: AppTypography.caption),
                const SizedBox(height: 4),
                Text('1.25 Tỷ đ', style: AppTypography.heading.copyWith(fontSize: 20, color: AppColors.primary)),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ĐƠN KÝ QUỸ', style: AppTypography.caption),
                const SizedBox(height: 4),
                Text('148 Đơn', style: AppTypography.heading.copyWith(fontSize: 20, color: AppColors.primary30)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _realPendingCard(BuildContext context, ListingProvider? provider, ListingModel listing) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    listing.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                const StatusChip(label: 'CHỜ DUYỆT', type: StatusChipType.info),
              ],
            ),
            const SizedBox(height: 4),
            Text('Chủ đầm: ${listing.sellerName} | Nguồn: ${listing.province}'),
            Text(
              'Đơn giá: ₫${NumberFormat("#,###").format(listing.pricePerFish)} /con • Sản lượng: ${listing.estimatedQuantity} con',
              style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.primary),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final success = await provider?.approveOrRejectListing(listing.id, false, note: 'Từ chối bởi Admin') ?? false;
                    if (context.mounted && success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã từ chối tin đăng!'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  icon: const Icon(Icons.close, size: 16, color: Colors.red),
                  label: const Text('Từ chối', style: TextStyle(color: Colors.red)),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () async {
                    final success = await provider?.approveOrRejectListing(listing.id, true, note: 'Duyệt bởi Admin') ?? false;
                    if (context.mounted && success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đã duyệt tin đăng thành công! Tin đăng hiện đã lên Chợ.'), backgroundColor: Colors.green),
                      );
                    }
                  },
                  icon: const Icon(Icons.check, size: 16),
                  label: const Text('Duyệt ngay'),
                  style: FilledButton.styleFrom(backgroundColor: Colors.green[700]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _disputeItem(String orderId, String reason) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        title: Text(orderId, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        subtitle: Text(reason),
        trailing: const StatusChip(label: 'TRANH CHẤP', type: StatusChipType.errorSoft),
      ),
    );
  }
}

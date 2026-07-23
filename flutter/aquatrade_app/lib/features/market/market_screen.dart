import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared_providers/role_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/segmented_control.dart';
import '../cart/cart_screen.dart';
import '../seller_onboarding/seller_intro_view.dart';
import '../seller_onboarding/seller_pending_view.dart';
import 'my_shop_view.dart';
import 'product_detail_screen.dart';
import 'widgets/ai_forecast_banner.dart';
import 'widgets/market_product_card.dart';
import 'widgets/market_search_filter.dart';

/// Màn Chợ Thủy Sản (Marketplace).
/// - Tab "Khám phá": tìm kiếm + lọc + banner dự báo + danh sách sản phẩm.
/// - Tab "Gian hàng của tôi": role-aware (chưa có gian hàng / chờ duyệt / đã có).
class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, this.initialSegment = 0});

  final int initialSegment;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  late int _segment = widget.initialSegment;

  // Dữ liệu mẫu (preview). Khi nối backend → thay bằng ProductModel từ repository.
  static const _products = [
    (
      'Tôm Sú',
      '462.500đ',
      'AI 98%',
      false,
      'assets/images/market/tom_su.jpg',
    ),
    (
      'Cá Hồi Đại Tây Dương',
      '622.500đ',
      'AI 94%',
      false,
      'assets/images/market/ca_hoi.jpg',
    ),
    (
      'Cá Ngừ Vây Xanh Thái Bình Dương',
      '1.400.000đ',
      'Cảnh báo AI',
      true,
      'assets/images/market/ca_ngu.jpg',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar(
        cartBadgeCount: 3,
        hasNotification: true,
        onCart: () {
          // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(currentIndex: 1, onTap: (_) {}),
      body: Padding(
        padding: EdgeInsets.only(
          // Chừa đúng chiều cao top bar (status bar + 61) + khoảng hở như Figma.
          top: MediaQuery.of(context).padding.top + 61 + AppSpacing.lg,
          left: AppSpacing.md,
          right: AppSpacing.md,
        ),
        child: Column(
          children: [
            SegmentedControl(
              labels: const ['Khám phá', 'Gian hàng của tôi'],
              selectedIndex: _segment,
              onChanged: (i) => setState(() => _segment = i),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(
              child: _segment == 0
                  ? ListView(
                      padding: const EdgeInsets.only(bottom: 40),
                      children: _discoverTab(),
                    )
                  : _myShopTab(),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _discoverTab() {
    return [
      const MarketSearchFilter(),
      const SizedBox(height: AppSpacing.lg),
      const AiForecastBanner(
        overline: 'Dự báo thị trường AI',
        title: 'Giá Cá Hồi Đại Tây Dương dự kiến tăng 12% trong Quý 4.',
        subtitle: 'Theo dõi chính xác thời gian thực',
      ),
      const SizedBox(height: AppSpacing.lg),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('SẢN PHẨM HIỆN CÓ', style: AppTypography.overline),
          Text('124 Kết quả tìm thấy',
              style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary.withValues(alpha: 0.6))),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      for (final p in _products) ...[
        MarketProductCard(
          name: p.$1,
          price: p.$2,
          aiBadge: p.$3,
          isWarning: p.$4,
          assetPath: p.$5,
          onTap: () {
            // TODO(router): tạm dùng Navigator.push, sẽ chuyển sang go_router ở Bước 3.
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProductDetailScreen()),
            );
          },
          onAdd: () {},
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    ];
  }

  Widget _myShopTab() {
    final role = context.watch<RoleProvider>();
    final Widget content;
    if (role.isPending) {
      // Nội dung dài → cho cuộn.
      content = const SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 40),
        child: SellerPendingView(),
      );
    } else if (role.canSell) {
      // Đã có gian hàng → màn Quản lý gian hàng (đơn hàng + sản phẩm).
      content = const MyShopView();
    } else {
      // Intro tự lấp đầy chiều cao & ghim CTA ở đáy.
      content = const SellerIntroView();
    }
    // Figma "Gian hàng của tôi" dùng lề 24px; Padding Chợ đang 16px → bù thêm 8px.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: content,
    );
  }
}

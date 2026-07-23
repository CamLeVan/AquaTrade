import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared_providers/role_provider.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/app_top_bar.dart';
import '../../widgets/status_chip.dart';
import 'widgets/activity_item.dart';
import 'widgets/ai_insight_card.dart';
import 'widgets/featured_product_card.dart';
import 'widgets/market_trend_chart.dart';
import 'widgets/stat_card.dart';

/// Trang chủ / Tổng quan (role-aware Buyer/Seller).
/// Render theo Figma node 2018:1153 — Dashboard AquaTrade AI Mobile (VN).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.userName = 'Gia Huy'});

  final String userName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _productsController =
      PageController(viewportFraction: 0.52);
  int _productPage = 0;

  @override
  void dispose() {
    _productsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Nguồn DUY NHẤT quyết định UI theo vai trò.
    final canSell = context.watch<RoleProvider>().canSell;

    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: const AppTopBar(cartBadgeCount: 3, hasNotification: true),
      bottomNavigationBar: AppBottomNav(
        currentIndex: 0,
        onTap: (_) {},
      ),
      body: ListView(
        padding: EdgeInsets.only(
          // Chừa đúng chiều cao top bar (status bar + nội dung header) để không bị che.
          top: MediaQuery.of(context).padding.top + 61 + AppSpacing.md,
          bottom: 40,
        ),
        children: [
          _buildHero(canSell),
          const SizedBox(height: AppSpacing.xl),
          _buildFeatured(),
          const SizedBox(height: AppSpacing.xl),
          _buildRecentActivity(canSell),
          const SizedBox(height: AppSpacing.xl),
          _buildMarketTrend(),
        ],
      ),
    );
  }

  // ---- Hero + Stats ----
  Widget _buildHero(bool canSell) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TỔNG QUAN', style: AppTypography.overline),
          const SizedBox(height: AppSpacing.xxs),
          RichText(
            text: TextSpan(
              style: AppTypography.heading,
              children: [
                const TextSpan(text: 'Xin chào , '),
                TextSpan(
                  text: widget.userName,
                  style: AppTypography.heading.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            canSell
                ? 'Theo dõi thị trường thủy sản và tối ưu hoạt động kinh doanh.'
                : 'Theo dõi thị trường và quản lý các đơn mua của bạn.',
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.lg),
          AiInsightCard(
            message: canSell
                ? 'Nguồn cung tôm thẻ chân trắng dự kiến giảm 15% tuần tới. Cân nhắc nhập hàng sớm.'
                : 'Giá tôm thẻ chân trắng dự kiến giảm 15% tuần tới. Đây là thời điểm tốt để đặt mua.',
          ),
          const SizedBox(height: AppSpacing.md),
          _buildStatsGrid(canSell),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(bool canSell) {
    // Seller (hoặc Both): doanh số / giao dịch / độ tin cậy AI.
    // Buyer thuần: đơn đang giao / chi tiêu tháng / sản phẩm đã lưu.
    final List<StatCard> cards = canSell
        ? const [
            StatCard(
              icon: Icons.payments,
              label: 'Tổng doanh số',
              value: '3.562.500.000đ',
            ),
            StatCard(
              icon: Icons.dynamic_feed,
              iconColor: AppColors.tertiary,
              label: 'Giao dịch đang hoạt động',
              value: '248',
              delta: '+12%',
            ),
            StatCard(
              icon: Icons.psychology,
              label: 'Độ tin cậy AI',
              value: '94.2%',
            ),
          ]
        : const [
            StatCard(
              icon: Icons.local_shipping,
              iconColor: AppColors.tertiary,
              label: 'Đơn đang giao',
              value: '3',
            ),
            StatCard(
              icon: Icons.account_balance_wallet,
              label: 'Chi tiêu tháng này',
              value: '12.500.000đ',
            ),
            StatCard(
              icon: Icons.bookmark,
              label: 'Sản phẩm đã lưu',
              value: '18',
            ),
          ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: cards[0]),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: cards[1]),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: cards[2]),
            const SizedBox(width: AppSpacing.md),
            const Expanded(child: SizedBox()),
          ],
        ),
      ],
    );
  }

  // ---- Sản phẩm nổi bật ----
  Widget _buildFeatured() {
    const dir = 'assets/images/dashboard';
    const products = <(String, String, IconData, Color, String)>[
      ('Tôm Cọp Xanh', '312.500đ / con', Icons.water_drop, AppColors.primary,
          '$dir/tom_cop_xanh.jpg'),
      ('Cá Xiêm Vàng', '2.125.000đ / con', Icons.set_meal, AppColors.tertiary,
          '$dir/ca_xiem_vang.jpg'),
      ('Cá Hồi Cao Cấp', '550.000đ / kg', Icons.inventory_2,
          AppColors.textTertiary, '$dir/ca_hoi.jpg'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('SẢN PHẨM NỔI BẬT', style: AppTypography.sectionTitle),
              Text(
                'XEM TẤT CẢ',
                style: AppTypography.chip.copyWith(
                  letterSpacing: 0.5,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 200,
          child: PageView.builder(
            controller: _productsController,
            padEnds: false,
            onPageChanged: (i) => setState(() => _productPage = i),
            itemCount: products.length,
            itemBuilder: (context, i) {
              return Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? AppSpacing.screenPadding : AppSpacing.xs,
                  right: AppSpacing.xs,
                ),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: FeaturedProductCard(
                    name: products[i].$1,
                    price: products[i].$2,
                    badgeIcon: products[i].$3,
                    badgeColor: products[i].$4,
                    assetPath: products[i].$5,
                    onAdd: () {},
                    onTap: () {},
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(products.length, (i) {
            final active = i == _productPage;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.primary20,
                shape: BoxShape.circle,
              ),
            );
          }),
        ),
      ],
    );
  }

  // ---- Hoạt động gần đây ----
  Widget _buildRecentActivity(bool canSell) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HOẠT ĐỘNG GẦN ĐÂY', style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          const ActivityItem(
            icon: Icons.shopping_cart,
            iconBg: AppColors.primary10,
            iconColor: AppColors.primary,
            title: 'Mua Sỉ Tôm Thẻ',
            subtitle: '2 phút trước • Đơn hàng #7821',
            statusLabel: 'Hoàn thành',
            statusType: StatusChipType.success,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Seller: yêu cầu rút tiền. Buyer: đơn đang giao.
          if (canSell)
            const ActivityItem(
              icon: Icons.account_balance_wallet,
              iconBg: AppColors.infoBg,
              iconColor: AppColors.infoText,
              title: 'Yêu cầu Rút tiền',
              subtitle: '1 giờ trước • TXN_99012',
              statusLabel: 'Chờ duyệt',
              statusType: StatusChipType.info,
            )
          else
            const ActivityItem(
              icon: Icons.local_shipping,
              iconBg: AppColors.infoBg,
              iconColor: AppColors.infoText,
              title: 'Đơn hàng đang giao',
              subtitle: '1 giờ trước • Đơn hàng #7830',
              statusLabel: 'Đang giao',
              statusType: StatusChipType.info,
            ),
          const SizedBox(height: AppSpacing.sm),
          const ActivityItem(
            icon: Icons.query_stats,
            iconBg: AppColors.neutralBg,
            iconColor: AppColors.textTertiary,
            title: 'Báo cáo Thị trường AI',
            subtitle: '3 giờ trước • Dự báo đã sẵn sàng',
            showChevron: true,
          ),
        ],
      ),
    );
  }

  // ---- Xu hướng thị trường ----
  Widget _buildMarketTrend() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('XU HƯỚNG THỊ TRƯỜNG', style: AppTypography.sectionTitle),
              Row(
                children: const [
                  StatusChip(label: 'Trực tiếp', type: StatusChipType.success),
                  SizedBox(width: AppSpacing.xs),
                  StatusChip(label: '24G', type: StatusChipType.neutral),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const MarketTrendChart(
            value: '1.284',
            delta: '↑ 3.2% so với tuần trước',
            bars: [0.36, 0.49, 0.40, 0.62, 0.53, 0.76, 0.67, 1.0],
            labels: ['T2', 'T4', 'T6', 'CN'],
          ),
        ],
      ),
    );
  }
}

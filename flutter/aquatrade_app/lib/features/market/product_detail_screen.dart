import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../widgets/animations.dart';
import '../../widgets/app_top_bar.dart';
import '../../core/router/app_routes.dart';
import '../../providers/listing_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../data/models/listing_model.dart';
import 'widgets/ai_analysis_panel.dart';
import 'widgets/product_bottom_bar.dart';

/// Màn Chi tiết sản phẩm (Figma node 2012:880 + Stitch "Chi Tiết Sản Phẩm").
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, this.listingId});

  final String? listingId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _tab = 0; // 0 Thông số, 1 Phân tích AI, 2 Mô tả
  ListingModel? _listing;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.listingId != null && widget.listingId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchDetail());
    }
  }

  Future<void> _fetchDetail() async {
    setState(() => _loading = true);
    final detail = await context.read<ListingProvider>().fetchListingDetail(widget.listingId!);
    if (mounted) {
      setState(() {
        _listing = detail;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      extendBodyBehindAppBar: true,
      appBar: AppTopBar.subPage(
        title: 'Chi tiết sản phẩm',
        centerTitle: true,
        trailing: PressableScale(
          onTap: () {},
          child: const SizedBox(
            width: 48,
            child: Icon(Icons.share_outlined,
                size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
      bottomNavigationBar: ProductBottomBar(
        unitPrice: _listing?.pricePerFish ?? 462500,
        onNegotiate: () {},
        onAddToCart: (selectedQuantity) async {
          final auth = context.read<AuthProvider>();
          if (!auth.isAuthenticated) {
            context.push(AppRoutes.login);
            return;
          }
          if (_listing != null) {
            await context.read<CartProvider>().addToCart(_listing!, selectedQuantity);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Đã thêm $selectedQuantity sản phẩm vào giỏ hàng!')),
              );
            }
          }
          if (mounted) {
            context.push(AppRoutes.cart);
          }
        },
        onBookmark: () {},
      ),
      body: ListView(
        // Hero nằm ngay dưới top bar như Figma (top bar blur, không đè ảnh).
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 61,
        ),
        children: [
          _hero(context),
          // Card thông tin đè lên hero 24px như Figma.
          Transform.translate(
            offset: const Offset(0, -AppSpacing.lg),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _headerCard(),
                  const SizedBox(height: AppSpacing.xl),
                  _tabBar(),
                  const SizedBox(height: AppSpacing.lg),
                  switch (_tab) {
                    0 => _specsGrid(),
                    1 => const AiAnalysisPanel(),
                    _ => _description(),
                  },
                  const SizedBox(height: AppSpacing.lg),
                  _noteCard(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return SizedBox(
      height: 406,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/market/tom_the_detail.jpg',
              fit: BoxFit.cover),
          // Mờ dần xuống nền surface để card bên dưới nổi lên.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x00F6F8F8), Color(0x00F6F8F8), AppColors.surface],
                stops: [0, 0.55, 1],
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: PulseFade(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  boxShadow: const [
                    BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 15,
                        offset: Offset(0, 10)),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.verified,
                        size: 14, color: AppColors.onPrimary),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      'CHẤT LƯỢNG XÁC THỰC AI',
                      style: AppTypography.chip.copyWith(
                          letterSpacing: 1, color: AppColors.onPrimary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        border: Border.all(color: AppColors.borderFaint),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 1, offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(_listing?.title ?? 'Tôm Sú',
                    style: AppTypography.heading.copyWith(
                        fontSize: 24,
                        height: 30 / 24,
                        letterSpacing: -0.6,
                        color: AppColors.textStrong)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
                decoration: BoxDecoration(
                  color: AppColors.primary10,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                ),
                child: Text('TƯƠI SỐNG',
                    style: AppTypography.chip.copyWith(
                        letterSpacing: 1, color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                clipBehavior: Clip.antiAlias,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceHigh,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.store, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(_listing?.sellerName ?? 'Mekong Aqua Farms',
                  style: AppTypography.itemTitle.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary)),
              const SizedBox(width: AppSpacing.xs),
              Text('•',
                  style: AppTypography.caption
                      .copyWith(color: AppColors.primary)),
              const SizedBox(width: AppSpacing.xs),
              Text('NHÀ CUNG CẤP CAO CẤP',
                  style: AppTypography.caption
                      .copyWith(letterSpacing: -0.5)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_listing != null ? NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(_listing!.pricePerFish) : '462,500',
                  style: AppTypography.heading.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0,
                      color: AppColors.textStrong)),
              const SizedBox(width: AppSpacing.xxs),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Text('VND / CON',
                    style: AppTypography.sectionTitle
                        .copyWith(color: AppColors.textSecondary)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tabBar() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.borderFaint)),
      ),
      child: Row(
        children: [
          _tabBtn('THÔNG SỐ', 0),
          const SizedBox(width: AppSpacing.xl),
          _tabBtn('PHÂN TÍCH AI', 1),
          const SizedBox(width: AppSpacing.xl),
          _tabBtn('MÔ TẢ', 2),
        ],
      ),
    );
  }

  Widget _tabBtn(String label, int index) {
    final active = _tab == index;
    return GestureDetector(
      onTap: () => setState(() => _tab = index),
      behavior: HitTestBehavior.opaque,
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.overline.copyWith(
                  color: active
                      ? AppColors.onPrimaryDeep
                      : AppColors.textSecondary,
                ),
              ),
            ),
            Container(
              height: 2,
              color: active ? AppColors.primary : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _specsGrid() {
    const specs = [
      ('KÍCH CỠ', '0.5 - 1.5 cm'),
      ('XUẤT XỨ', 'Cà Mau, VN'),
      ('SỐ LƯỢNG', '5.000 con'),
      ('NHIỆT ĐỘ', '0°C - 4°C'),
    ];
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: _specCard(specs[row * 2])),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: _specCard(specs[row * 2 + 1])),
            ],
          ),
        ],
      ],
    );
  }

  Widget _specCard((String, String) spec) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderFaint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(spec.$1,
              style: AppTypography.caption.copyWith(letterSpacing: 1)),
          const SizedBox(height: 6),
          Text(spec.$2, style: AppTypography.itemTitle.copyWith(fontSize: 14)),
        ],
      ),
    );
  }

  Widget _description() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Được nuôi trồng bằng công nghệ bio-floc tiên tiến, Tôm Sú của chúng tôi '
          'có kết cấu chắc thịt và vị ngọt tự nhiên. Có thể truy xuất nguồn gốc từ '
          'trang trại đến bàn ăn thông qua sổ cái mã hóa của AquaTrade.',
          style: AppTypography.body.copyWith(height: 22 / 14),
        ),
        const SizedBox(height: AppSpacing.md),
        _checkItem('Không sử dụng kháng sinh trong chăn nuôi'),
        const SizedBox(height: AppSpacing.sm),
        _checkItem('Nguồn cung bền vững từ Đồng bằng sông Cửu Long'),
      ],
    );
  }

  Widget _checkItem(String text) {
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 18, color: AppColors.primary),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(text,
              style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textStrong)),
        ),
      ],
    );
  }

  Widget _noteCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Text(
        '* GIÁ TRÊN CHƯA BAO GỒM PHÍ VẬN CHUYỂN VÀ THUẾ VAT. LIÊN HỆ BỘ PHẬN '
        'KINH DOANH ĐỂ NHẬN BÁO GIÁ SỈ CHO SỐ LƯỢNG TRÊN 100 CON.',
        style: AppTypography.caption.copyWith(
          fontStyle: FontStyle.italic,
          letterSpacing: 0.5,
          height: 16 / 10,
          color: AppColors.textSecondary.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

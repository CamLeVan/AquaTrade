// ĐÂY LÀ ENTRY DÙNG RIÊNG CHO REVIEW UI — KHÔNG PHẢI ENTRY CHÍNH CỦA APP.
// Chạy: flutter run -t lib/main_preview.dart
// Mục đích: mở thẳng ScreenCatalog để duyệt qua tất cả màn, đối chiếu với Figma.
// Không đụng tới main.dart / luồng thật của team.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'data/services/remote/api_service.dart';
import 'data/services/local/local_service.dart';
import 'data/repositories/listing_repository.dart';
import 'data/repositories/wallet_repository.dart';
import 'data/repositories/post_repository.dart';

import 'providers/listing_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/order_provider.dart';
import 'providers/wallet_provider.dart';
import 'providers/post_provider.dart';
import 'providers/ai_provider.dart';
import 'providers/kyc_provider.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_spacing.dart';
import 'core/theme/app_typography.dart';
import 'shared_providers/role_provider.dart';
import 'features/account/account_screen.dart';
import 'features/cart/cart_screen.dart';
import 'features/checkout/checkout_confirm_screen.dart';
import 'features/checkout/checkout_error_balance_screen.dart';
import 'features/checkout/checkout_error_system_screen.dart';
import 'features/checkout/checkout_success_screen.dart';
import 'features/dashboard/home_screen.dart';
import 'features/market/market_screen.dart';
import 'features/market/product_detail_screen.dart';
import 'features/orders/order_detail_screen.dart';
import 'features/orders/order_history_screen.dart';
import 'features/seller_onboarding/seller_register_info_screen.dart';
import 'features/seller_onboarding/seller_register_verify_screen.dart';
import 'features/seller_onboarding/seller_register_terms_screen.dart';
import 'features/wallet/topup_screen.dart';
import 'features/wallet/topup_success_screen.dart';
import 'features/wallet/wallet_screen.dart';
import 'features/wallet/withdraw_screen.dart';
import 'features/wallet/withdraw_success_screen.dart';

void main() {
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final apiService = ApiService();
  final localService = LocalService();

  final listingRepository = ListingRepository(apiService, localService);
  final walletRepository = WalletRepository(apiService);
  final postRepository = PostRepository(apiService, localService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..restoreSession()),
        ChangeNotifierProvider(create: (_) => ListingProvider(listingRepository)),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider(walletRepository)),
        ChangeNotifierProvider(create: (_) => PostProvider(postRepository)),
        ChangeNotifierProvider(create: (_) => AiProvider()),
        ChangeNotifierProvider(create: (_) => KycProvider()),
        ChangeNotifierProvider(create: (_) => RoleProvider()),
      ],
      child: const AquaTradePreviewApp(),
    ),
  );
}

class AquaTradePreviewApp extends StatelessWidget {
  const AquaTradePreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AquaTrade UI Preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const _PreviewCatalog(),
    );
  }
}

/// Danh mục màn hình để review UI (đối chiếu Figma). Không có trong app thật.
class _PreviewCatalog extends StatelessWidget {
  const _PreviewCatalog();

  @override
  Widget build(BuildContext context) {
    final role = context.watch<RoleProvider>();

    void open(Widget screen) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text('AquaTrade · UI Preview', style: AppTypography.cardValue),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Bộ chọn trạng thái — ảnh hưởng Dashboard & tab "Gian hàng của tôi".
          // Mỗi chip = 1 combo (UserRole + SellerStatus), phản ánh 2 enum tách biệt.
          Text('TRẠNG THÁI (role-aware)', style: AppTypography.overline),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final r in const [
                (UserRole.buyer, SellerStatus.none, 'Buyer'),
                (UserRole.seller, SellerStatus.active, 'Seller'),
                (UserRole.buyer, SellerStatus.pending, 'Pending'),
              ])
                ChoiceChip(
                  label: Text(r.$3),
                  selected: role.currentRole == r.$1 &&
                      role.sellerStatus == r.$2,
                  onSelected: (_) => role.applyPreview(r.$1, r.$2),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('MÀN HÌNH', style: AppTypography.overline),
          const SizedBox(height: AppSpacing.xs),
          _tile('Dashboard / Tổng quan', Icons.dashboard_outlined,
              () => open(const HomeScreen())),
          _tile('Chợ — Khám phá', Icons.storefront_outlined,
              () => open(const MarketScreen())),
          _tile('Chợ — Gian hàng của tôi', Icons.store_mall_directory_outlined,
              () => open(const MarketScreen(initialSegment: 1))),
          _tile('Chi tiết sản phẩm', Icons.set_meal_outlined,
              () => open(const ProductDetailScreen())),
          _tile('Giỏ hàng', Icons.shopping_cart_outlined,
              () => open(const CartScreen())),
          _tile('Xác nhận thanh toán', Icons.payments_outlined,
              () => open(const CheckoutConfirmScreen())),
          _tile('Lỗi thanh toán (thiếu số dư)', Icons.warning_amber_outlined,
              () => open(const CheckoutErrorBalanceScreen())),
          _tile('Lỗi hệ thống / hết hàng', Icons.error_outline,
              () => open(const CheckoutErrorSystemScreen())),
          _tile('Đặt hàng thành công', Icons.celebration_outlined,
              () => open(const CheckoutSuccessScreen())),
          _tile('Lịch sử đơn mua', Icons.receipt_long_outlined,
              () => open(const OrderHistoryScreen())),
          _tile('Chi tiết đơn hàng', Icons.local_shipping_outlined,
              () => open(const OrderDetailScreen())),
          _tile('Tài khoản', Icons.person_outline,
              () => open(const AccountScreen())),
          _tile('Ví AquaTrade', Icons.account_balance_wallet_outlined,
              () => open(const WalletScreen())),
          _tile('Nạp tiền vào ví', Icons.add_circle_outline,
              () => open(const TopupScreen())),
          _tile('Nạp tiền thành công', Icons.check_circle_outline,
              () => open(const TopupSuccessScreen())),
          _tile('Rút tiền (Seller)', Icons.outbox_outlined,
              () => open(const WithdrawScreen())),
          _tile('Rút tiền thành công', Icons.task_alt_outlined,
              () => open(const WithdrawSuccessScreen())),
          _tile('Đăng ký người bán — B1: Thông tin', Icons.badge_outlined,
              () => open(const SellerRegisterInfoScreen())),
          _tile('Đăng ký người bán — B2: Xác thực', Icons.verified_user_outlined,
              () => open(const SellerRegisterVerifyScreen())),
          _tile('Đăng ký người bán — B3: Cam kết', Icons.assignment_turned_in_outlined,
              () => open(const SellerRegisterTermsScreen())),
        ],
      ),
    );
  }

  Widget _tile(String title, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(title, style: AppTypography.body.copyWith(
            color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        onTap: onTap,
      ),
    );
  }
}

import 'package:go_router/go_router.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/account/account_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/checkout/checkout_confirm_screen.dart';
import '../../features/checkout/checkout_error_balance_screen.dart';
import '../../features/checkout/checkout_error_system_screen.dart';
import '../../features/checkout/checkout_success_screen.dart';
import '../../features/dashboard/home_screen.dart';
import '../../features/market/create_listing_screen.dart';
import '../../features/market/market_screen.dart';
import '../../features/market/product_detail_screen.dart';
import '../../features/orders/order_detail_screen.dart';
import '../../features/orders/order_history_screen.dart';
import '../../features/seller_onboarding/seller_register_info_screen.dart';
import '../../features/seller_onboarding/seller_register_terms_screen.dart';
import '../../features/seller_onboarding/seller_register_verify_screen.dart';
import '../../features/shell/app_shell.dart';
import '../../features/wallet/topup_screen.dart';
import '../../features/wallet/topup_success_screen.dart';
import '../../features/wallet/wallet_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/wallet/withdraw_screen.dart';
import '../../features/wallet/withdraw_success_screen.dart';
import '../../features/admin/admin_console_screen.dart';
import 'app_routes.dart';
import 'preview_catalog_screen.dart';

/// GoRouter tập trung. Preview: [initialLocation] = [AppRoutes.preview].
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: AppRoutes.preview,
        builder: (context, state) => const PreviewCatalogScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.market,
                builder: (context, state) {
                  final tab = state.uri.queryParameters['tab'];
                  final segment = tab == 'shop' ? 1 : 0;
                  return MarketScreen(initialSegment: segment);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.chat,
                builder: (context, state) => const ChatScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) => const AccountScreen(),
              ),
            ],
          ),
        ],
      ),

      // Full-screen routes (không có bottom nav)
      GoRoute(
        path: AppRoutes.aiScan,
        builder: (context, state) => const AiScanPlaceholderScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.product}/:listingId',
        builder: (context, state) => ProductDetailScreen(
          listingId: state.pathParameters['listingId'],
        ),
      ),
      GoRoute(
        path: AppRoutes.product,
        builder: (context, state) => const ProductDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.createListing,
        builder: (context, state) => const CreateListingScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: AppRoutes.adminConsole,
        builder: (context, state) => const AdminConsoleScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutConfirmScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkoutSuccess,
        builder: (context, state) => const CheckoutSuccessScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkoutErrorBalance,
        builder: (context, state) => const CheckoutErrorBalanceScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkoutErrorSystem,
        builder: (context, state) => const CheckoutErrorSystemScreen(),
      ),
      GoRoute(
        path: AppRoutes.wallet,
        builder: (context, state) => const WalletScreen(),
      ),
      GoRoute(
        path: AppRoutes.walletTopup,
        builder: (context, state) => const TopupScreen(),
      ),
      GoRoute(
        path: AppRoutes.walletTopupSuccess,
        builder: (context, state) {
          final amount = state.uri.queryParameters['amount'] ?? '1.000.000';
          return TopupSuccessScreen(amountLabel: amount);
        },
      ),
      GoRoute(
        path: AppRoutes.walletWithdraw,
        builder: (context, state) => const WithdrawScreen(),
      ),
      GoRoute(
        path: AppRoutes.walletWithdrawSuccess,
        builder: (context, state) {
          final amount = state.uri.queryParameters['amount'] ?? '5.000.000';
          return WithdrawSuccessScreen(amountLabel: amount);
        },
      ),
      GoRoute(
        path: AppRoutes.orders,
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (context, state) => const OrderDetailScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerRegisterInfo,
        builder: (context, state) => const SellerRegisterInfoScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerRegisterVerify,
        builder: (context, state) => const SellerRegisterVerifyScreen(),
      ),
      GoRoute(
        path: AppRoutes.sellerRegisterTerms,
        builder: (context, state) => const SellerRegisterTermsScreen(),
      ),
    ],
  );
}

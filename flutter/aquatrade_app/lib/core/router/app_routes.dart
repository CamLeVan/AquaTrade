/// Path constants — nguồn duy nhất cho go_router.
abstract final class AppRoutes {
  static const preview = '/preview';

  // Shell tabs
  static const home = '/home';
  static const market = '/market';
  static const chat = '/chat';
  static const account = '/account';

  // Full-screen (ngoài shell — không hiện bottom nav)
  static const aiScan = '/ai-scan';
  static const product = '/product';
  static String productOf(String listingId) => '$product/$listingId';
  static const createListing = '/listings/create';
  static const cart = '/cart';

  static const login = '/login';
  static const register = '/register';

  static const checkout = '/checkout';
  static const checkoutSuccess = '/checkout/success';
  static const checkoutErrorBalance = '/checkout/error-balance';
  static const checkoutErrorSystem = '/checkout/error-system';

  static const wallet = '/wallet';
  static const walletTopup = '/wallet/topup';
  static const walletTopupSuccess = '/wallet/topup/success';
  static const walletWithdraw = '/wallet/withdraw';
  static const walletWithdrawSuccess = '/wallet/withdraw/success';

  static const orders = '/orders';
  static const orderDetail = '/orders/detail';

  static const sellerRegisterInfo = '/seller/register/info';
  static const sellerRegisterVerify = '/seller/register/verify';
  static const sellerRegisterTerms = '/seller/register/terms';

  static const adminConsole = '/admin/console';
}

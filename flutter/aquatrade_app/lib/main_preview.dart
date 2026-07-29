// ENTRY REVIEW UI — không phải entry chính của app.
// Chạy: flutter run -t lib/main_preview.dart
// Dùng go_router + AppShell; catalog tại /preview.

import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/listing_repository.dart';
import 'data/repositories/post_repository.dart';
import 'data/repositories/seller_repository.dart';
import 'data/repositories/wallet_repository.dart';
import 'data/services/local/local_service.dart';
import 'data/services/remote/api_service.dart';
import 'providers/ai_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/kyc_provider.dart';
import 'providers/listing_provider.dart';
import 'providers/order_provider.dart';
import 'providers/post_provider.dart';
import 'providers/wallet_provider.dart';
import 'shared_providers/role_provider.dart';

void main() {
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final apiService = ApiService();
  final localService = LocalService();

  final authRepository = AuthRepository(apiService);
  final listingRepository = ListingRepository(apiService, localService);
  final walletRepository = WalletRepository(apiService);
  final postRepository = PostRepository(apiService, localService);
  final sellerRepository = SellerRepository(apiService);

  final router = createAppRouter(initialLocation: AppRoutes.preview);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository)..restoreSession(),
        ),
        ChangeNotifierProvider(
            create: (_) => ListingProvider(listingRepository)),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => WalletProvider(walletRepository)),
        ChangeNotifierProvider(create: (_) => PostProvider(postRepository)),
        ChangeNotifierProvider(
            create: (_) => DashboardProvider(sellerRepository)),
        ChangeNotifierProvider(create: (_) => AiProvider()),
        ChangeNotifierProvider(create: (_) => KycProvider()),
        ChangeNotifierProvider(create: (_) => RoleProvider()),
      ],
      child: AquaTradePreviewApp(router: router),
    ),
  );
}

class AquaTradePreviewApp extends StatelessWidget {
  const AquaTradePreviewApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'AquaTrade UI Preview',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}

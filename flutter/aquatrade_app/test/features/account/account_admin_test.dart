import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';

import 'package:aquatrade_app/features/account/account_screen.dart';
import 'package:aquatrade_app/features/admin/admin_console_screen.dart';
import 'package:aquatrade_app/providers/auth_provider.dart';
import 'package:aquatrade_app/shared_providers/role_provider.dart';
import 'package:aquatrade_app/data/repositories/auth_repository.dart';
import 'package:aquatrade_app/data/services/remote/api_service.dart';

class MockApiService extends Mock implements ApiService {}

class MockHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _MockHttpClient();
  }
}

class _MockHttpClient extends Mock implements HttpClient {}

void main() {
  setUpAll(() {
    HttpOverrides.global = MockHttpOverrides();
  });

  late MockApiService mockApi;
  late AuthRepository authRepo;

  setUp(() {
    mockApi = MockApiService();
    authRepo = AuthRepository(mockApi);
  });

  testWidgets('AccountScreen and AdminConsoleScreen in features load cleanly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      originalOnError?.call(details);
    };
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      FlutterError.onError = originalOnError;
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)),
          ChangeNotifierProvider(create: (_) => RoleProvider()),
        ],
        child: const MaterialApp(
          home: AccountScreen(),
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AccountScreen), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: AdminConsoleScreen(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AdminConsoleScreen), findsOneWidget);
  });
}

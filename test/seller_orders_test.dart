import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tamarin_partner/providers/auth_provider.dart';
import 'package:tamarin_partner/providers/seller_provider.dart';
import 'package:tamarin_partner/router/app_router.dart';
import 'package:tamarin_partner/services/api_client.dart';
import 'package:tamarin_partner/services/socket_service.dart';

class _OfflineSocket extends SocketService {
  @override
  void connect() {}
}

void main() {
  Future<void> signIn(WidgetTester tester, String path) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 960);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    var orderRequests = 0;
    const user = {'id': 'owner', 'role': 'SELLER'};
    const order = {'id': 'abc123', 'status': 'PLACED', 'paymentMethod': 'COD'};
    final api = ApiClient(
      client: MockClient((request) async {
        switch (request.url.path) {
          case '/api/auth/login':
            return http.Response(
              jsonEncode({'user': user, 'token': 'test'}),
              200,
            );
          case '/api/auth/me':
            return http.Response(
              jsonEncode({'user': user, 'vendorId': 'shop'}),
              200,
            );
          case '/api/seller/dashboard':
            return http.Response(
              '{"vendor":{"id":"shop","name":"Test shop"}}',
              200,
            );
          case '/api/seller/orders':
            if (orderRequests++ == 0) {
              return http.Response('{"message":"Service unavailable"}', 503);
            }
            return http.Response(
              jsonEncode({
                'orders': [order],
              }),
              200,
            );
          case '/api/seller/orders/abc123/status':
            final status = jsonDecode(request.body)['status'];
            return http.Response(
              jsonEncode({
                'order': {...order, 'status': status},
              }),
              200,
            );
          default:
            return http.Response('{}', 200);
        }
      }),
    );
    addTearDown(api.close);
    final socket = _OfflineSocket();
    final router = createSellerAppRouter()..go(path);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => AuthProvider(api, socket)..init(),
          ),
          ChangeNotifierProvider(create: (_) => SellerProvider(api, socket)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(orderRequests, 0);
    await tester.enterText(find.byType(TextField).first, 'owner@example.test');
    await tester.enterText(find.byType(TextField).last, 'password');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
  }

  testWidgets('an existing seller bypasses new business setup', (tester) async {
    await signIn(tester, '/login?next=/sell/setup');
    expect(find.text('Seller home'), findsOneWidget);
    expect(find.text('Test shop'), findsOneWidget);
  });

  testWidgets(
    'a signed-out order link loads after login, retries and updates',
    (tester) async {
      await signIn(tester, '/seller/orders/abc123');
      expect(find.text('Service unavailable'), findsOneWidget);
      expect(find.text('No orders yet'), findsNothing);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('#abc123'), findsOneWidget);
      await tester.tap(find.text('Confirm order'));
      await tester.pumpAndSettle();
      expect(find.text('Start preparing'), findsOneWidget);
    },
  );
}

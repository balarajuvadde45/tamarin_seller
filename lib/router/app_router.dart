import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/auth/login_screen.dart';
import '../screens/admin/admin_applications_screen.dart';
import '../screens/legal/legal_screens.dart';
import '../screens/profile/delete_account_screen.dart';
import '../screens/seller/seller_dashboard_screen.dart';
import '../screens/seller/seller_entry_screen.dart';
import '../screens/seller/seller_onboard_screen.dart';
import '../screens/seller/seller_orders_screen.dart';
import '../screens/seller/seller_products_screen.dart';
import '../screens/shell/seller_shell.dart';
import '../screens/splash/splash_screen.dart';

/// Routes for the Tamarin Partner (seller) application. The customer-facing
/// shop routes live in app_router.dart and ship in the separate customer app.
final GlobalKey<NavigatorState> _sellerRootKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _sellerShellKey = GlobalKey<NavigatorState>();

GoRouter createSellerAppRouter() {
  return GoRouter(
    navigatorKey: _sellerRootKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) =>
            const SplashScreen(initialRoute: '/sell'),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          sellerMode: true,
          nextPath: state.uri.queryParameters['next'],
        ),
      ),
      GoRoute(
        path: '/account/delete',
        builder: (context, state) => const DeleteAccountScreen(),
      ),
      GoRoute(
        path: '/legal/privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/legal/terms',
        builder: (context, state) => const TermsOfServiceScreen(),
      ),
      // Partner landing: motivation + business setup + status.
      GoRoute(
        path: '/sell',
        builder: (context, state) => const SellerEntryScreen(),
      ),
      GoRoute(
        path: '/sell/setup',
        builder: (context, state) => const SellerBusinessSetupScreen(),
      ),
      GoRoute(path: '/become-seller', redirect: (context, state) => '/sell'),
      GoRoute(path: '/home', redirect: (context, state) => '/sell'),
      GoRoute(
        path: '/admin/applications',
        builder: (context, state) => const AdminApplicationsScreen(),
      ),
      ShellRoute(
        navigatorKey: _sellerShellKey,
        builder: (context, state, child) {
          return SellerShell(location: state.uri.toString(), child: child);
        },
        routes: [
          GoRoute(
            path: '/seller',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SellerDashboardScreen()),
          ),
          GoRoute(
            path: '/seller/onboard',
            redirect: (context, state) => '/sell/setup',
          ),
          GoRoute(
            path: '/seller/products',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SellerProductsScreen()),
          ),
          GoRoute(
            path: '/seller/products/new',
            builder: (context, state) => const SellerProductFormScreen(),
          ),
          GoRoute(
            path: '/seller/products/:id/edit',
            builder: (context, state) =>
                SellerProductFormScreen(productId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/seller/orders',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SellerOrdersScreen()),
          ),
          GoRoute(
            path: '/seller/orders/:id',
            builder: (context, state) =>
                SellerOrdersScreen(orderId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: '/seller/store',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SellerStoreSettingsScreen()),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Not found')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text('Page not found: ${state.uri}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/sell'),
              child: const Text('Back to partner home'),
            ),
          ],
        ),
      ),
    ),
  );
}

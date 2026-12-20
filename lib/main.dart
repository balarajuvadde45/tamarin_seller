import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/config/app_config.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/order_provider.dart';
import 'providers/seller_provider.dart';
import 'router/app_router.dart';
import 'services/api_client.dart';
import 'services/socket_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const TamarinPartnerApp());
}

/// Entry point for the Tamarin Partner (seller) application: seller
/// onboarding, storefront, products, orders and the admin console. The
/// customer shop lives in the separate Tamarin project.
class TamarinPartnerApp extends StatefulWidget {
  const TamarinPartnerApp({super.key});

  @override
  State<TamarinPartnerApp> createState() => _TamarinPartnerAppState();
}

class _TamarinPartnerAppState extends State<TamarinPartnerApp> {
  late final ApiClient _api = ApiClient();
  late final SocketService _socket = SocketService();
  late final _router = createSellerAppRouter();

  @override
  void dispose() {
    _socket.disconnect();
    _api.close();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _api),
        Provider<SocketService>.value(value: _socket),
        // CatalogProvider is kept because product saves refresh the shared
        // home cache (see seller_products_screen).
        ChangeNotifierProvider(create: (_) => CatalogProvider(_api)),
        ChangeNotifierProvider(create: (_) => AuthProvider(_api, _socket)..init()),
        ChangeNotifierProvider(create: (_) => OrderProvider(_api, _socket)),
        ChangeNotifierProvider(create: (_) => SellerProvider(_api, _socket)),
      ],
      child: MaterialApp.router(
        title: AppConstants.partnerAppName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
      ),
    );
  }
}

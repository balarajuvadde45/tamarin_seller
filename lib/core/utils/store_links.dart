import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';

/// The customer and partner experiences ship as two separate apps. In-app
/// CTAs cross-promote the companion app through its store listing.
Future<void> openPartnerAppStore(BuildContext context) =>
    _openStore(context, AppConstants.partnerAppStoreUrl);

Future<void> openCustomerAppStore(BuildContext context) =>
    _openStore(context, AppConstants.customerAppStoreUrl);

Future<void> _openStore(BuildContext context, String url) async {
  final local = kIsWeb && ['localhost', '127.0.0.1'].contains(Uri.base.host);
  final uri = local
      ? Uri(scheme: 'http', host: '127.0.0.1', port: url == AppConstants.partnerAppStoreUrl ? 8081 : 8080)
      : Uri.tryParse(url);
  if (uri == null) return;
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) _toast(context);
  } catch (_) {
    if (context.mounted) _toast(context);
  }
}

void _toast(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Open your app store and search for Tamarin')),
  );
}

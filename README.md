<img src="assets/brand/app-icon.png" width="88" alt="Tamarin Partner">

# Tamarin Partner

**Run your local shop on Tamarin.**

Tamarin Partner gives kitchens, boutiques, makers and wholesale suppliers a place to manage their storefront and fulfil orders. Use your Tamarin login to open a business and follow each sale from confirmation to delivery.

<p>
  <img src="assets/brand/shop-preview.png" width="230" alt="Tamarin shop showing local departments and product categories">
  <img src="assets/brand/partner-preview.png" width="230" alt="Tamarin Partner showing seller sign-in and shop setup">
</p>

## Your working day

| Area | What you can do |
| --- | --- |
| Store | Submit your business details for review and manage your storefront. |
| Products | List products, set prices and stock, and specify wholesale quantities and case packs. |
| Orders | Confirm new orders, update preparation and delivery status, and record cash collection. |
| Earnings | Review sales and earnings from the dashboard. |

Authorised administrators can also review seller applications and supporting business documents.

## Try a sample order

Keep the customer repository `../tamarin` beside this one. Its `SETUP.md` describes the shared API, PostgreSQL database and Windows preview launcher.

1. Start the preview and place a cash order in [Tamarin](http://127.0.0.1:8080/) as `buyer@tamarin.test`.
2. Open [Partner](http://127.0.0.1:8081/) as `seller@tamarin.test`. The local password is in `../tamarin/.local-preview/demo-password.txt`.
3. Open **Orders**, confirm the order and update its status. Check **My Orders** in the customer app to see the same changes.

Use sample data only. The preview keeps changes between restarts.

## Run the Flutter app

With the API running on port 4000 and port 8081 free, run the following from this repository.

```sh
flutter pub get
flutter run -d chrome --web-port=8081 --dart-define=API_BASE_URL=http://localhost:4000
```

For an Android emulator, use `http://10.0.2.2:4000` as the API base URL.

## Project guide

- **App identity** ? `in.tamarin.partner` ? [Entry point](lib/main.dart) ? [Routes](lib/router/app_router.dart)
- **Seller workspace** ? [Screens](lib/screens/seller/) ? [Navigation](lib/screens/shell/seller_shell.dart)
- **Application review** ? [Admin screens](lib/screens/admin/)
- **Brand** ? The [market awning and leaf](lib/core/theme/tamarin_mark.dart) use terracotta (`#A44024`) to distinguish Partner from the teal shopping app.

The two Flutter apps ship separately. Check model changes against the shared API in `../tamarin/backend` and both apps before release.

## Verify a change

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
```

Run `flutter test tool/generate_brand_assets_test.dart` after editing the logo. For production configuration, see `../tamarin/INTEGRATIONS.md` and `../tamarin/docs/RELEASE_READINESS.md`.

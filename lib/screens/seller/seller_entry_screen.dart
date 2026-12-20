import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tamarin_mark.dart';
import '../../core/utils/store_links.dart';
import '../../core/utils/responsive.dart';
import '../../providers/auth_provider.dart';

/// Motivation + gateway from Buyer app to Seller surface.
class SellerEntryScreen extends StatelessWidget {
  const SellerEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pad = Responsive.contentPadding(context);
    final wide = Responsive.isWide(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Sell on Tamarin'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Back to shopping',
          onPressed: () async {
            await openCustomerAppStore(context);
          },
        ),
      ),
      body: Responsive.constrained(
        child: ListView(
          padding: EdgeInsets.all(pad),
          children: [
            Container(
              padding: EdgeInsets.all(wide ? 32 : 22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primarySoft,
                    AppColors.primaryLight,
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TamarinMark(60),
                  const SizedBox(height: 18),
                  const Text(
                    'Open your local shop',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 26,
                      height: 1.2,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Create a storefront, list your products and take orders from customers nearby.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.45,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (auth.hasBusiness) ...[
              ElevatedButton.icon(
                onPressed: () {
                  auth.enterSellerMode();
                  context.go('/seller');
                },
                icon: const Icon(Icons.dashboard_rounded),
                label: const Text('Open Seller Dashboard'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.secondary,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () async {
                  await openCustomerAppStore(context);
                },
                child: const Text('Continue shopping as buyer'),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: () {
                  if (!auth.isLoggedIn) {
                    context.push('/login?next=/sell/setup');
                    return;
                  }
                  context.push('/sell/setup');
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(
                  auth.isLoggedIn
                      ? 'Create my business account'
                      : 'Sign in to start selling',
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.secondary,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (!auth.isLoggedIn)
                const Text(
                  'Use your Tamarin account to open or manage a shop.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
            ],
            const SizedBox(height: 22),
            const Text(
              'Why sell on Tamarin?',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            const SizedBox(height: 12),
            _reason(
              Icons.store_mall_directory_outlined,
              'List what you sell',
              'List products from a kitchen, shop, boutique, workshop, or warehouse.',
            ),
            _reason(
              Icons.groups_outlined,
              'Reach nearby shoppers',
              'Help customers find your products in their delivery area.',
            ),
            _reason(
              Icons.dashboard_customize_outlined,
              'Your own seller dashboard',
              'Track orders, update stock and manage your storefront in one place.',
            ),
            _reason(
              Icons.link_rounded,
              'Linked to your buyer account',
              'Use your existing Tamarin login to set up your business.',
            ),
            const SizedBox(height: 28),
            TextButton(
              onPressed: () {
                auth.enterBuyerMode();
                openCustomerAppStore(context);
              },
              child: const Text('← Back to Tamarin shop'),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _reason(IconData icon, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: AppColors.secondaryLight,
            child: Icon(icon, color: AppColors.secondary),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(body, style: const TextStyle(height: 1.35)),
        ),
      ),
    );
  }
}

/// Create business on top of logged-in buyer account.
class SellerBusinessSetupScreen extends StatefulWidget {
  const SellerBusinessSetupScreen({super.key});

  @override
  State<SellerBusinessSetupScreen> createState() =>
      _SellerBusinessSetupScreenState();
}

class _SellerBusinessSetupScreenState extends State<SellerBusinessSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _tagline = TextEditingController();
  final _desc = TextEditingController();
  final _area = TextEditingController();
  final _city = TextEditingController(text: 'Hyderabad');
  final _businessAddress = TextEditingController();
  final _pincode = TextEditingController();
  final _gstin = TextEditingController();
  final _pan = TextEditingController();
  final _fssai = TextEditingController();
  String _type = 'PICKLES_AND_PACKAGED_FOOD';
  String _premisesType = 'BUSINESS_PLACE';
  bool _gstInvoiceAvailable = false;
  bool _acceptsWholesale = false;

  static const _types = {
    'PICKLES_AND_PACKAGED_FOOD': 'Pickles / packaged food',
    'SWEETS_SNACKS': 'Sweets / snacks',
    'FOOD_OUTLET': 'Food outlet',
    'CLOUD_KITCHEN': 'Cloud Kitchen',
    'HOME_COOK': 'Home Kitchen / Food',
    'FMCG_DISTRIBUTOR': 'FMCG distributor',
    'BOUTIQUE': 'Boutique / fashion',
    'HANDMADE_PRODUCTS': 'Handmade products',
    'HOME_BUSINESS': 'General local business',
  };

  static const _premisesTypes = {
    'BUSINESS_PLACE': 'Business place',
    'SHOP': 'Shop',
    'CLOUD_KITCHEN': 'Cloud kitchen',
    'WAREHOUSE': 'Warehouse',
    'HOME_KITCHEN': 'Home kitchen',
  };

  @override
  void dispose() {
    _name.dispose();
    _tagline.dispose();
    _desc.dispose();
    _area.dispose();
    _city.dispose();
    _businessAddress.dispose();
    _pincode.dispose();
    _gstin.dispose();
    _pan.dispose();
    _fssai.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pad = Responsive.contentPadding(context);

    if (!auth.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/login?next=/sell/setup');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create business account'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/sell'),
        ),
      ),
      body: Responsive.constrained(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(pad),
            children: [
              Card(
                color: AppColors.primaryLight,
                child: ListTile(
                  leading: const Icon(Icons.person, color: AppColors.primary),
                  title: Text(auth.user?.name ?? 'Buyer'),
                  subtitle: Text(
                    '${auth.user?.email ?? ''} · Buyer account',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your business is linked to this buyer login. Shopping and selling stay separate in the app.',
                style: TextStyle(color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Business name *',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().length < 2 ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tagline,
                decoration: const InputDecoration(
                  labelText: 'Tagline (optional)',
                  hintText: 'e.g. Homemade with love',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'About your business (optional)',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Business type *'),
                items: _types.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _premisesType,
                decoration: const InputDecoration(
                  labelText: 'Premises type *',
                  prefixIcon: Icon(Icons.business_outlined),
                ),
                items: _premisesTypes.entries
                    .map(
                      (e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)),
                    )
                    .toList(),
                onChanged: (v) =>
                    setState(() => _premisesType = v ?? _premisesType),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _area,
                decoration: const InputDecoration(
                  labelText: 'Area / locality *',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
                validator: (v) =>
                    v == null || v.trim().length < 2 ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _city,
                decoration: const InputDecoration(labelText: 'City *'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _businessAddress,
                decoration: const InputDecoration(
                  labelText: 'Business address (optional)',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pincode,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Pincode'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fssai,
                decoration: const InputDecoration(labelText: 'FSSAI license'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _gstin,
                      decoration: const InputDecoration(labelText: 'GSTIN'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _pan,
                      decoration: const InputDecoration(labelText: 'PAN'),
                    ),
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('GST invoice available'),
                value: _gstInvoiceAvailable,
                onChanged: (v) => setState(() => _gstInvoiceAvailable = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Accept wholesale orders'),
                value: _acceptsWholesale,
                onChanged: (v) => setState(() => _acceptsWholesale = v),
              ),
              if (auth.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  auth.error!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: auth.isLoading
                    ? null
                    : () async {
                        if (!(_formKey.currentState?.validate() ?? false)) {
                          return;
                        }
                        final ok = await auth.openBusiness(
                          businessName: _name.text.trim(),
                          area: _area.text.trim(),
                          city: _city.text.trim(),
                          businessType: _type,
                          tagline: _tagline.text.trim().isEmpty
                              ? null
                              : _tagline.text.trim(),
                          description: _desc.text.trim().isEmpty
                              ? null
                              : _desc.text.trim(),
                          businessAddress: _businessAddress.text.trim().isEmpty
                              ? null
                              : _businessAddress.text.trim(),
                          pincode: _pincode.text.trim().isEmpty
                              ? null
                              : _pincode.text.trim(),
                          premisesType: _premisesType,
                          gstin: _gstin.text.trim().isEmpty
                              ? null
                              : _gstin.text.trim(),
                          pan: _pan.text.trim().isEmpty
                              ? null
                              : _pan.text.trim(),
                          fssaiLicense: _fssai.text.trim().isEmpty
                              ? null
                              : _fssai.text.trim(),
                          gstInvoiceAvailable: _gstInvoiceAvailable,
                          acceptsWholesale: _acceptsWholesale,
                        );
                        if (!context.mounted) return;
                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Business created! Welcome to Seller Dashboard.',
                              ),
                            ),
                          );
                          context.go('/seller');
                        }
                      },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.secondary,
                ),
                child: auth.isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Create business & open dashboard'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

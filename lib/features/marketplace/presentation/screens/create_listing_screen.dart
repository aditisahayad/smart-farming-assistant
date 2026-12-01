import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/marketplace_models.dart';

class CreateListingScreen extends ConsumerStatefulWidget {
  const CreateListingScreen({super.key});

  @override
  ConsumerState<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends ConsumerState<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _cropController = TextEditingController(text: 'Sharbati Wheat (DEMO)');
  final _varietyController = TextEditingController(text: 'C-306 Golden');
  final _quantityController = TextEditingController(text: '150');
  final _priceController = TextEditingController(text: '2850');
  final _harvestDateController = TextEditingController(text: '2024-11-20');
  final _districtController = TextEditingController(text: 'Anand');
  final _stateController = TextEditingController(text: 'Gujarat');

  String _unit = 'Quintals';
  String _grade = 'Grade A Premium';
  bool _isLoading = false;

  final List<String> _gradeOptions = [
    'Grade A Premium',
    'Grade A',
    'Grade B Standard',
    'Organic Certified (NPOP)',
    'Fair Average Quality (FAQ)',
  ];

  @override
  void dispose() {
    _cropController.dispose();
    _varietyController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _harvestDateController.dispose();
    _districtController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  void _handleSubmitListing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final user = ref.read(currentUserProvider);
    final listing = CropListing(
      id: 'lst-${DateTime.now().millisecondsSinceEpoch}',
      farmerId: user?.id ?? 'demo-farmer-01',
      farmerName: user?.name ?? 'Ramesh Patel',
      cropName: _cropController.text.trim(),
      variety: _varietyController.text.trim(),
      quantityQuintals: double.tryParse(_quantityController.text.trim()) ?? 100.0,
      unit: _unit,
      grade: _grade,
      expectedPricePerUnit: double.tryParse(_priceController.text.trim()) ?? 2500.0,
      harvestDate: _harvestDateController.text.trim(),
      pickupDistrict: _districtController.text.trim(),
      state: _stateController.text.trim(),
      photoUrls: ['mock_assets/wheat_harvest.jpg'],
      status: ListingStatus.active,
      createdAt: DateTime.now(),
      hiddenFarmerPhone: user?.phoneNumber ?? '9876543210',
      hiddenExactAddress: 'Mogri Village Farm Plot 14, Anand, Gujarat',
    );

    final marketRepo = ref.read(marketplaceRepositoryProvider);
    await marketRepo.createListing(listing);

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Crop listing created successfully and published to verified buyers.'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createListingTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Create crop listing. Enter your crop name, variety, quantity in quintals, quality grade, and expected price. Your phone number and exact address remain hidden until you accept an offer.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Privacy Protection Notice Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.primaryGreen, width: 1.5),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lock_outline, color: AppColors.primaryGreen, size: 26),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.privacyAddressMasked,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.primaryGreenDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Reference Price Guidance Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.trending_up, color: AppColors.accentAmberDark, size: 24),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Agmarknet Daily Reference Price: Anand Mandi Sharbati Wheat Modal Price ₹2,800/qtl (Source: agmarknet.gov.in, 24 Nov 2024)',
                          style: TextStyle(fontSize: 12, color: AppColors.textLight),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Crop Name & Variety
                TextFormField(
                  controller: _cropController,
                  decoration: InputDecoration(
                    labelText: l10n.cropNameLabel,
                    prefixIcon: const Icon(Icons.eco, color: AppColors.primaryGreen),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _varietyController,
                  decoration: InputDecoration(
                    labelText: l10n.varietyLabel,
                    prefixIcon: const Icon(Icons.grass, color: AppColors.primaryGreen),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Quantity & Unit
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.quantityLabel,
                          prefixIcon: const Icon(Icons.scale, color: AppColors.primaryGreen),
                        ),
                        validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        value: _unit,
                        decoration: const InputDecoration(labelText: 'Unit'),
                        items: const [
                          DropdownMenuItem(value: 'Quintals', child: Text('Quintals')),
                          DropdownMenuItem(value: 'MT', child: Text('Metric Tons')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _unit = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Quality Grade Dropdown
                DropdownButtonFormField<String>(
                  value: _grade,
                  decoration: InputDecoration(
                    labelText: l10n.gradeLabel,
                    prefixIcon: const Icon(Icons.verified, color: AppColors.primaryGreen),
                  ),
                  items: _gradeOptions
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _grade = val);
                  },
                ),
                const SizedBox(height: 16),

                // Expected Price per Unit
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.pricePerUnitLabel,
                    prefixIcon: const Icon(Icons.currency_rupee, color: AppColors.primaryGreen),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),

                // Harvest Date & Pickup District
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _harvestDateController,
                        decoration: InputDecoration(
                          labelText: l10n.harvestDateLabel,
                          prefixIcon: const Icon(Icons.calendar_today, color: AppColors.primaryGreen),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _districtController,
                        decoration: InputDecoration(
                          labelText: l10n.pickupDistrictLabel,
                          prefixIcon: const Icon(Icons.location_city, color: AppColors.primaryGreen),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Photo Placeholder Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.photo_library, color: AppColors.primaryGreen),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Produce Photo Attached: wheat_harvest.jpg (480 KB)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                AccessibleButton(
                  label: 'Publish Listing to Verified Buyers',
                  icon: Icons.publish,
                  isLoading: _isLoading,
                  variant: ButtonVariant.primary,
                  onPressed: _handleSubmitListing,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

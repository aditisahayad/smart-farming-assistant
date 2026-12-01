import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/profile_models.dart';

class FarmerProfileSetupScreen extends ConsumerStatefulWidget {
  const FarmerProfileSetupScreen({super.key});

  @override
  ConsumerState<FarmerProfileSetupScreen> createState() =>
      _FarmerProfileSetupScreenState();
}

class _FarmerProfileSetupScreenState
    extends ConsumerState<FarmerProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(text: 'Ramesh Patel');
  final _stateController = TextEditingController(text: 'Gujarat');
  final _districtController = TextEditingController(text: 'Anand');
  final _villageController = TextEditingController(text: 'Mogri');
  final _pinController = TextEditingController(text: '388345');
  final _landAreaController = TextEditingController(text: '4.5');
  final _sowingDateController = TextEditingController(text: '2024-11-15');

  LandOwnershipType _ownership = LandOwnershipType.owner;
  IrrigationType _irrigation = IrrigationType.drip;
  String _season = 'Rabi 2024-25';

  final List<String> _availableCrops = [
    'Wheat',
    'Cotton',
    'Paddy (Rice)',
    'Tomato',
    'Onion',
    'Castor',
    'Soybean',
    'Mustard',
    'Gram (Chana)',
  ];

  final Set<String> _selectedCrops = {'Wheat', 'Cotton', 'Castor'};
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _stateController.dispose();
    _districtController.dispose();
    _villageController.dispose();
    _pinController.dispose();
    _landAreaController.dispose();
    _sowingDateController.dispose();
    super.dispose();
  }

  void _handleSaveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCrops.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one crop grown on your farm.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final profile = FarmerProfile(
      id: 'demo-farmer-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      state: _stateController.text.trim(),
      district: _districtController.text.trim(),
      village: _villageController.text.trim(),
      pinCode: _pinController.text.trim(),
      language: ref.read(currentLocaleProvider).languageCode,
      landAreaAcres: double.tryParse(_landAreaController.text.trim()) ?? 2.0,
      ownershipType: _ownership,
      cropsGrown: _selectedCrops.toList(),
      season: _season,
      sowingDate: _sowingDateController.text.trim(),
      irrigation: _irrigation,
    );

    final profileRepo = ref.read(profileRepositoryProvider);
    await profileRepo.saveFarmerProfile(profile);

    // Update currentUser state
    final current = ref.read(currentUserProvider);
    if (current != null) {
      ref.read(currentUserProvider.notifier).setUser(
            current.copyWith(
              name: profile.name,
              state: profile.state,
              district: profile.district,
              village: profile.village,
              pinCode: profile.pinCode,
            ),
          );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    // Navigate to Farmer Home Shell
    context.go(RouteNames.farmerHome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Profile Setup'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Please fill in your agricultural profile: name, village, land area, ownership, and crops. Email is never requested.',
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
                const SizedBox(height: 8),
                const Text(
                  'Your Farm & Crop Details',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'This information helps match mandi buyers, schemes, and disease diagnostics.',
                  style: TextStyle(fontSize: 14, color: AppColors.textMutedLight),
                ),
                const SizedBox(height: 20),

                // Full Name
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person, color: AppColors.primaryGreen),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Enter your full name' : null,
                ),
                const SizedBox(height: 16),

                // State & District Row
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stateController,
                        decoration: const InputDecoration(
                          labelText: 'State',
                          prefixIcon: Icon(Icons.map, color: AppColors.primaryGreen),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _districtController,
                        decoration: const InputDecoration(
                          labelText: 'District',
                          prefixIcon: Icon(Icons.location_city, color: AppColors.primaryGreen),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Village & PIN
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _villageController,
                        decoration: const InputDecoration(
                          labelText: 'Village',
                          prefixIcon: Icon(Icons.home, color: AppColors.primaryGreen),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: const InputDecoration(
                          labelText: 'PIN Code',
                          counterText: '',
                          prefixIcon: Icon(Icons.pin_drop, color: AppColors.primaryGreen),
                        ),
                        validator: (val) =>
                            val == null || val.length != 6 ? '6 digits' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Land Area & Ownership
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _landAreaController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Land Area (Acres)',
                          prefixIcon: Icon(Icons.landscape, color: AppColors.primaryGreen),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Required';
                          if (double.tryParse(val) == null) return 'Invalid';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<LandOwnershipType>(
                        value: _ownership,
                        decoration: const InputDecoration(
                          labelText: 'Ownership',
                          prefixIcon: Icon(Icons.badge, color: AppColors.primaryGreen),
                        ),
                        items: const [
                          DropdownMenuItem(value: LandOwnershipType.owner, child: Text('Owner')),
                          DropdownMenuItem(value: LandOwnershipType.tenant, child: Text('Tenant')),
                          DropdownMenuItem(value: LandOwnershipType.sharecropper, child: Text('Sharecropper')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _ownership = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Crops Grown Multi-Select
                const Text(
                  'Crops Grown on Your Land:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableCrops.map((crop) {
                    final isSelected = _selectedCrops.contains(crop);
                    return FilterChip(
                      label: Text(crop),
                      selected: isSelected,
                      selectedColor: AppColors.primaryGreen.withOpacity(0.18),
                      checkmarkColor: AppColors.primaryGreen,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.primaryGreenDark : AppColors.textLight,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedCrops.add(crop);
                          } else {
                            _selectedCrops.remove(crop);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),

                // Irrigation & Season
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<IrrigationType>(
                        value: _irrigation,
                        decoration: const InputDecoration(
                          labelText: 'Irrigation',
                          prefixIcon: Icon(Icons.water_drop, color: AppColors.primaryGreen),
                        ),
                        items: const [
                          DropdownMenuItem(value: IrrigationType.drip, child: Text('Drip Irrigation')),
                          DropdownMenuItem(value: IrrigationType.borewell, child: Text('Borewell / Tube')),
                          DropdownMenuItem(value: IrrigationType.canal, child: Text('Canal Water')),
                          DropdownMenuItem(value: IrrigationType.sprinkler, child: Text('Sprinkler')),
                          DropdownMenuItem(value: IrrigationType.rainfed, child: Text('Rainfed')),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _irrigation = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _sowingDateController,
                        decoration: const InputDecoration(
                          labelText: 'Sowing Date',
                          prefixIcon: Icon(Icons.calendar_today, color: AppColors.primaryGreen),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                AccessibleButton(
                  label: 'Save & Go to Home',
                  icon: Icons.check,
                  isLoading: _isLoading,
                  variant: ButtonVariant.primary,
                  onPressed: _handleSaveProfile,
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

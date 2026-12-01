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
import '../../../auth/domain/auth_models.dart';
import '../../domain/profile_models.dart';

class BusinessProfileSetupScreen extends ConsumerStatefulWidget {
  const BusinessProfileSetupScreen({super.key});

  @override
  ConsumerState<BusinessProfileSetupScreen> createState() =>
      _BusinessProfileSetupScreenState();
}

class _BusinessProfileSetupScreenState
    extends ConsumerState<BusinessProfileSetupScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();

  // Step 1: Contact & Emails
  final _contactPersonController = TextEditingController(text: 'Sunil Deshmukh');
  final _designationController = TextEditingController(text: 'Procurement Head');
  final _personalEmailController = TextEditingController(text: 'sunil.deshmukh@mockmail.com');
  final _companyEmailController = TextEditingController(text: 'procure@kisanagrotraders.mock');
  final _authLetterDocName = 'authorization_letter_board_resolution_mock.pdf';

  // Step 2: Entity & Registration
  final _legalNameController = TextEditingController(text: 'Kisan Agro Traders Pvt Ltd');
  final _tradeNameController = TextEditingController(text: 'Kisan Agro Traders');
  BusinessType _businessType = BusinessType.privateLimited;
  final _panController = TextEditingController(text: 'ABCDE1234F');
  final _gstinController = TextEditingController(text: '27ABCDE1234F1Z5');
  final _registrationNumberController = TextEditingController(text: 'U01111MH2020PTC123456');

  // Step 3: Addresses
  final _registeredAddressController = TextEditingController(text: 'Plot 42, MIDC Ambad, Nashik, Maharashtra');
  final _warehouseAddressController = TextEditingController(text: 'Survey 108, Pimpalgaon Mandi Road, Nashik, Maharashtra');

  // Step 4: Procurement Requirements
  final _targetCrops = ['Wheat', 'Onion', 'Soybean', 'Cotton'];
  final _annualQuantityController = TextEditingController(text: '5000');
  final _procurementRegionsController = TextEditingController(text: 'Nashik, Ahmednagar, Anand, Indore');

  bool _isLoading = false;

  @override
  void dispose() {
    _contactPersonController.dispose();
    _designationController.dispose();
    _personalEmailController.dispose();
    _companyEmailController.dispose();
    _legalNameController.dispose();
    _tradeNameController.dispose();
    _panController.dispose();
    _gstinController.dispose();
    _registrationNumberController.dispose();
    _registeredAddressController.dispose();
    _warehouseAddressController.dispose();
    _annualQuantityController.dispose();
    _procurementRegionsController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      // Validate emails must be different!
      final personal = _personalEmailController.text.trim().toLowerCase();
      final company = _companyEmailController.text.trim().toLowerCase();
      if (personal == company) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Personal email and company email must be different.'),
            backgroundColor: AppColors.errorRed,
          ),
        );
        return;
      }
    }

    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      _submitBusinessProfile();
    }
  }

  void _submitBusinessProfile() async {
    setState(() => _isLoading = true);

    final profile = BusinessProfile(
      id: 'demo-biz-${DateTime.now().millisecondsSinceEpoch}',
      contactPersonName: _contactPersonController.text.trim(),
      designation: _designationController.text.trim(),
      personalEmail: _personalEmailController.text.trim(),
      companyEmail: _companyEmailController.text.trim(),
      legalEntityName: _legalNameController.text.trim(),
      tradeName: _tradeNameController.text.trim(),
      businessType: _businessType,
      panNumber: _panController.text.trim(),
      gstinNumber: _gstinController.text.trim(),
      registrationNumber: _registrationNumberController.text.trim(),
      registeredAddress: _registeredAddressController.text.trim(),
      warehouseAddress: _warehouseAddressController.text.trim(),
      targetCrops: _targetCrops,
      annualProcurementTargetQuintals:
          double.tryParse(_annualQuantityController.text.trim()) ?? 1000.0,
      procurementRegions: _procurementRegionsController.text
          .split(',')
          .map((s) => s.trim())
          .toList(),
      authorizationLetterDocName: _authLetterDocName,
    );

    final profileRepo = ref.read(profileRepositoryProvider);
    await profileRepo.saveBusinessProfile(profile);

    // Update currentUser state to pending verification
    final current = ref.read(currentUserProvider);
    if (current != null) {
      ref.read(currentUserProvider.notifier).setUser(
            current.copyWith(
              name: profile.tradeName,
              businessStatus: BusinessVerificationStatus.pending,
            ),
          );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    // Navigate to Verification status screen
    context.go(RouteNames.businessVerificationStatus);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business KYC Onboarding'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Complete your 4-step business profile including company details, PAN, GSTIN, warehouse address, and procurement targets.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Stepper indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppColors.surfaceCardLight,
              child: Row(
                children: [
                  _stepDot(0, 'Contact'),
                  _stepLine(0),
                  _stepDot(1, 'Entity'),
                  _stepLine(1),
                  _stepDot(2, 'Addresses'),
                  _stepLine(2),
                  _stepDot(3, 'Crops'),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: _buildCurrentStepContent(),
                ),
              ),
            ),

            // Navigation Buttons
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  if (_currentStep > 0) ...[
                    Expanded(
                      child: AccessibleButton(
                        label: 'Back',
                        icon: Icons.arrow_back,
                        variant: ButtonVariant.outline,
                        onPressed: () => setState(() => _currentStep--),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: AccessibleButton(
                      label: _currentStep == 3
                          ? 'Submit for Verification'
                          : 'Next Step',
                      icon: _currentStep == 3 ? Icons.check_circle : Icons.arrow_forward,
                      isLoading: _isLoading,
                      variant: ButtonVariant.primary,
                      onPressed: _nextStep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepDot(int index, String label) {
    final isActive = _currentStep == index;
    final isDone = _currentStep > index;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.primaryGreen
                  : (isActive ? AppColors.accentAmber : AppColors.borderLight),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isDone
                  ? const Icon(Icons.check, size: 18, color: Colors.white)
                  : Text(
                      '${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isActive ? AppColors.textLight : Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? AppColors.primaryGreenDark : AppColors.textMutedLight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _stepLine(int index) {
    final isDone = _currentStep > index;
    return Container(
      width: 20,
      height: 2,
      color: isDone ? AppColors.primaryGreen : AppColors.borderLight,
      margin: const EdgeInsets.only(bottom: 16),
    );
  }

  Widget _buildCurrentStepContent() {
    switch (_currentStep) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Step 1: Contact Person & Verification Emails',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Personal email and company email must be different (both verified by mock).',
              style: TextStyle(fontSize: 14, color: AppColors.textMutedLight),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _contactPersonController,
              decoration: const InputDecoration(
                labelText: 'Contact Person Name',
                prefixIcon: Icon(Icons.person, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _designationController,
              decoration: const InputDecoration(
                labelText: 'Designation in Company',
                prefixIcon: Icon(Icons.badge, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _personalEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Personal Email (e.g. name@mockmail.com)',
                prefixIcon: Icon(Icons.email_outlined, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyEmailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Official Company Email (e.g. procure@company.mock)',
                prefixIcon: Icon(Icons.mail, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceCardLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.attach_file, color: AppColors.primaryGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Authorisation Letter: $_authLetterDocName',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Step 2: Company Legal Entity Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _legalNameController,
              decoration: const InputDecoration(
                labelText: 'Legal Entity Name',
                prefixIcon: Icon(Icons.business, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _tradeNameController,
              decoration: const InputDecoration(
                labelText: 'Trade Name (Display Name)',
                prefixIcon: Icon(Icons.store, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BusinessType>(
              value: _businessType,
              decoration: const InputDecoration(
                labelText: 'Business Type',
                prefixIcon: Icon(Icons.account_balance, color: AppColors.primaryGreen),
              ),
              items: const [
                DropdownMenuItem(value: BusinessType.privateLimited, child: Text('Private Limited Company')),
                DropdownMenuItem(value: BusinessType.partnership, child: Text('Partnership Firm')),
                DropdownMenuItem(value: BusinessType.proprietorship, child: Text('Sole Proprietorship')),
                DropdownMenuItem(value: BusinessType.fpo, child: Text('Farmer Producer Company (FPO)')),
                DropdownMenuItem(value: BusinessType.cooperative, child: Text('Cooperative Society')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _businessType = val);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _panController,
              decoration: const InputDecoration(
                labelText: 'Company PAN Number',
                prefixIcon: Icon(Icons.credit_card, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _gstinController,
              decoration: const InputDecoration(
                labelText: 'GSTIN (or Exemption Reason)',
                prefixIcon: Icon(Icons.receipt_long, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _registrationNumberController,
              decoration: const InputDecoration(
                labelText: 'CIN / LLPIN / Udyam Registration No.',
                prefixIcon: Icon(Icons.verified, color: AppColors.primaryGreen),
              ),
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Step 3: Addresses & Warehousing',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _registeredAddressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Registered Office Address',
                prefixIcon: Icon(Icons.business_center, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _warehouseAddressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Primary Mandi Warehouse / Delivery Address',
                prefixIcon: Icon(Icons.warehouse, color: AppColors.primaryGreen),
              ),
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Step 4: Procurement Requirements',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Target Crops Sought:',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _targetCrops
                  .map((crop) => Chip(
                        label: Text(crop),
                        backgroundColor: AppColors.primaryGreen.withOpacity(0.15),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _annualQuantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimated Annual Target (Quintals)',
                prefixIcon: Icon(Icons.scale, color: AppColors.primaryGreen),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _procurementRegionsController,
              decoration: const InputDecoration(
                labelText: 'Target Procurement Mandis / Districts',
                prefixIcon: Icon(Icons.place, color: AppColors.primaryGreen),
              ),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

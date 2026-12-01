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
import '../../../../core/widgets/loading_state_view.dart';
import '../../domain/insurance_models.dart';

class InsuranceApplyScreen extends ConsumerStatefulWidget {
  final String planId;

  const InsuranceApplyScreen({
    super.key,
    required this.planId,
  });

  @override
  ConsumerState<InsuranceApplyScreen> createState() => _InsuranceApplyScreenState();
}

class _InsuranceApplyScreenState extends ConsumerState<InsuranceApplyScreen> {
  int _currentStep = 0;
  bool _isLoading = false;
  bool _isSuccess = false;

  // Step 1: Crop and Farm Selection
  String _selectedCrop = 'Sharbati Wheat';
  double _farmAreaAcres = 4.5;
  final TextEditingController _khasraController =
      TextEditingController(text: 'Khasra Plot 142/B, Village Mogri');

  // Step 2: Documents Upload Simulation
  bool _sowingCertificateUploaded = true;
  bool _landRecordUploaded = true;

  // Step 3: Consent Checkboxes (Never pre-ticked)
  bool _consentAccuracy = false;
  bool _consentDemoOnly = false;

  // Resulting issued policy
  UserPolicy? _issuedPolicy;

  // Base rate per acre for demo parametric plan
  double get _baseRatePerAcre => widget.planId.contains('02') ? 1000.0 : 750.0;
  double get _calculatedPremium => _farmAreaAcres * _baseRatePerAcre;
  bool get _meetsMinimumPremium =>
      _calculatedPremium >= InsuranceRepository.privatePlanMinPremium;

  @override
  void dispose() {
    _khasraController.dispose();
    super.dispose();
  }

  void _handleSimulatePayment() async {
    if (!_meetsMinimumPremium) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot proceed: Private plan minimum premium is ₹3,000.',
          ),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(insuranceRepositoryProvider);
      final policy = await repo.applyForPrivatePlan(
        planId: widget.planId,
        cropName: _selectedCrop,
        calculatedPremium: _calculatedPremium,
        farmAreaAcres: _farmAreaAcres,
      );

      if (!mounted) return;
      setState(() {
        _issuedPolicy = policy;
        _isLoading = false;
        _isSuccess = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment Error: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final readAloud =
        'Private crop insurance application. Selected crop is $_selectedCrop for $_farmAreaAcres acres. Calculated premium is ₹${_calculatedPremium.toInt()}. Private plans require a minimum premium of ₹3,000. No real money is charged. Payment alone never means active cover.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insurance Proposal (Demo)'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: readAloud,
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const LoadingStateView(message: 'Processing mock payment & issuing proposal...')
            : _isSuccess
                ? _buildSuccessView()
                : _buildStepperForm(l10n),
      ),
    );
  }

  Widget _buildStepperForm(AppLocalizations l10n) {
    return Column(
      children: [
        // Payment Safety Banner
        const DemoBanner(
          isPaymentMock: true,
        ),

        Expanded(
          child: Stepper(
            currentStep: _currentStep,
            type: StepperType.vertical,
            elevation: 0,
            controlsBuilder: (context, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Row(
                  children: [
                    if (_currentStep < 3)
                      Expanded(
                        child: AccessibleButton(
                          label: 'Next Step',
                          icon: Icons.arrow_forward,
                          onPressed: () {
                            if (_currentStep == 0 && !_meetsMinimumPremium) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Increase land area to meet ₹3,000 minimum premium rule.',
                                  ),
                                  backgroundColor: AppColors.errorRed,
                                ),
                              );
                              return;
                            }
                            setState(() => _currentStep++);
                          },
                        ),
                      )
                    else
                      Expanded(
                        child: AccessibleButton(
                          label: 'Simulate Mock Payment (₹${_calculatedPremium.toInt()})',
                          icon: Icons.payment,
                          variant: ButtonVariant.accent,
                          onPressed: (_consentAccuracy &&
                                  _consentDemoOnly &&
                                  _meetsMinimumPremium)
                              ? _handleSimulatePayment
                              : null,
                        ),
                      ),
                    const SizedBox(width: 12),
                    if (_currentStep > 0)
                      Expanded(
                        child: AccessibleButton(
                          label: 'Previous',
                          icon: Icons.arrow_back,
                          variant: ButtonVariant.outline,
                          onPressed: () => setState(() => _currentStep--),
                        ),
                      ),
                  ],
                ),
              );
            },
            steps: [
              // Step 0: Crop & Land Area (Calculates Premium)
              Step(
                title: const Text(
                  'Crop & Farm Sown Area',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                isActive: _currentStep >= 0,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Select Insured Crop:'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _selectedCrop,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'Sharbati Wheat', child: Text('Sharbati Wheat')),
                        DropdownMenuItem(value: 'Hybrid Cotton', child: Text('Hybrid Cotton')),
                        DropdownMenuItem(value: 'Yellow Mustard', child: Text('Yellow Mustard')),
                        DropdownMenuItem(value: 'Soybean', child: Text('Soybean')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCrop = val);
                      },
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Insured Land Area:',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${_farmAreaAcres.toStringAsFixed(1)} Acres',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _farmAreaAcres,
                      min: 1.0,
                      max: 12.0,
                      divisions: 22,
                      activeColor: AppColors.primaryGreen,
                      onChanged: (val) => setState(() => _farmAreaAcres = val),
                    ),
                    const SizedBox(height: 8),

                    // ₹3000 Minimum Rule Live Calculator Badge
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _meetsMinimumPremium
                            ? AppColors.primaryGreen.withOpacity(0.08)
                            : AppColors.errorRed.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _meetsMinimumPremium
                              ? AppColors.primaryGreen
                              : AppColors.errorRed,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Calculated Premium:',
                                  style: TextStyle(fontWeight: FontWeight.bold)),
                              Text(
                                '₹${_calculatedPremium.toInt()}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: _meetsMinimumPremium
                                      ? AppColors.primaryGreenDark
                                      : AppColors.errorRed,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          if (!_meetsMinimumPremium)
                            Text(
                              'Validation Error: Private partner insurance requires a minimum premium of ₹${InsuranceRepository.privatePlanMinPremium.toInt()}. Please increase insured area.',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.errorRed,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          else
                            const Text(
                              'Complies with ₹3,000 minimum premium requirement.',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primaryGreenDark,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text('Land Survey / Khasra Plot Identifier:'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _khasraController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),

              // Step 1: Documents Upload Simulation
              Step(
                title: const Text(
                  'Document Verification (Mock)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                isActive: _currentStep >= 1,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Attach land record and sowing certificate for underwriter review (simulated):',
                      style: TextStyle(fontSize: 13.5, color: AppColors.textMutedLight),
                    ),
                    const SizedBox(height: 12),

                    _buildMockDocItem(
                      title: 'Sowing Certificate / Patwari Panchnama',
                      fileName: 'sowing_cert_mogri_plot14.pdf',
                      isUploaded: _sowingCertificateUploaded,
                    ),
                    const SizedBox(height: 8),

                    _buildMockDocItem(
                      title: 'Land Record Extract (RoR 7/12)',
                      fileName: 'ror_khasra_142B_signed.pdf',
                      isUploaded: _landRecordUploaded,
                    ),
                  ],
                ),
              ),

              // Step 2: Premium & Coverage Summary
              Step(
                title: const Text(
                  'Coverage & Benefit Breakdown',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                isActive: _currentStep >= 2,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        children: [
                          _buildSummaryRow('Insured Crop', _selectedCrop),
                          _buildSummaryRow('Insured Area', '${_farmAreaAcres.toStringAsFixed(1)} Acres'),
                          _buildSummaryRow(
                              'Sum Insured', '₹${(_farmAreaAcres * 30000).toInt()}'),
                          const Divider(),
                          _buildSummaryRow(
                            'Calculated Premium',
                            '₹${_calculatedPremium.toInt()}',
                            isBold: true,
                            valueColor: AppColors.primaryGreenDark,
                          ),
                          _buildSummaryRow('Statutory GST', '₹0 (Agricultural Exemption)'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Step 3: Consent & Declarations
              Step(
                title: const Text(
                  'Consent & Mock Payment',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                isActive: _currentStep >= 3,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Consent Checkbox 1
                    CheckboxListTile(
                      value: _consentAccuracy,
                      onChanged: (val) => setState(() => _consentAccuracy = val ?? false),
                      title: const Text(
                        'I declare that the sown crop and acreage information provided is true and accurate.',
                        style: TextStyle(fontSize: 14),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),

                    // Consent Checkbox 2
                    CheckboxListTile(
                      value: _consentDemoOnly,
                      onChanged: (val) => setState(() => _consentDemoOnly = val ?? false),
                      title: const Text(
                        'I understand that this is a DEMO application and no real insurance policy or financial charge is incurred.',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 12),

                    // Zero Card/Bank Details Assurance Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCardLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.lock, color: AppColors.primaryGreen, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Zero Data Collection: No bank account, credit/debit card, or UPI details are requested or stored.',
                              style: TextStyle(fontSize: 12.5, color: AppColors.textLight),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMockDocItem({
    required String title,
    required String fileName,
    required bool isUploaded,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          const Icon(Icons.picture_as_pdf, color: AppColors.errorRed, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                Text(
                  fileName,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMutedLight),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AppColors.primaryGreen, size: 22),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isBold ? AppColors.textLight : AppColors.textMutedLight,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: valueColor ?? AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(
            child: Icon(Icons.check_circle, size: 76, color: AppColors.primaryGreen),
          ),
          const SizedBox(height: 16),
          const Text(
            'Mock Proposal Submitted Successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreenDark,
            ),
          ),
          const SizedBox(height: 12),

          // Mandatory Notice on Policy Status
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.demoBannerBg,
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(color: AppColors.accentAmberDark),
            ),
            child: const Text(
              'Important Rule: Payment alone never means active cover. Status is currently "Pending Underwriting". The simulated insurer validates survey numbers before final approval.',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: AppColors.demoBannerText,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryRow(
                    'Policy Proposal #', _issuedPolicy?.policyNumber ?? 'POL-DEMO-9912'),
                _buildSummaryRow(
                    'Mock Receipt #', _issuedPolicy?.mockReceiptId ?? 'MOCK-RCPT-5511'),
                _buildSummaryRow('Insured Crop', _issuedPolicy?.cropName ?? _selectedCrop),
                _buildSummaryRow('Premium Paid', '₹${_issuedPolicy?.premiumPaid.toInt() ?? 0}'),
                _buildSummaryRow(
                  'Initial Status',
                  'Pending Underwriting Verification',
                  isBold: true,
                  valueColor: AppColors.accentAmberDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          AccessibleButton(
            label: 'Download Mock Proposal PDF',
            icon: Icons.download,
            variant: ButtonVariant.outline,
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mock insurance receipt downloaded to storage.'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
          ),
          const SizedBox(height: 12),

          AccessibleButton(
            label: 'Return to Insurance Home',
            icon: Icons.arrow_back,
            variant: ButtonVariant.primary,
            onPressed: () {
              context.go(RouteNames.insuranceHome);
            },
          ),
        ],
      ),
    );
  }
}

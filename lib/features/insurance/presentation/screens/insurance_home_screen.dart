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
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/error_state_view.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../../../core/widgets/loading_state_view.dart';
import '../../domain/insurance_models.dart';

class InsuranceHomeScreen extends ConsumerStatefulWidget {
  const InsuranceHomeScreen({super.key});

  @override
  ConsumerState<InsuranceHomeScreen> createState() => _InsuranceHomeScreenState();
}

class _InsuranceHomeScreenState extends ConsumerState<InsuranceHomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  String? _errorMessage;

  InsurancePlan? _pmfbyPlan;
  List<InsurancePlan> _privatePlans = [];
  List<UserPolicy> _myPolicies = [];
  List<CropLossReport> _lossReports = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAllInsuranceData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAllInsuranceData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(insuranceRepositoryProvider);
      final pmfby = await repo.getPmfbyInfo();
      final private = await repo.getPrivatePartnerPlans();
      final policies = await repo.getMyPolicies();
      final reports = await repo.getLossReports();

      if (!mounted) return;
      setState(() {
        _pmfbyPlan = pmfby;
        _privatePlans = private;
        _myPolicies = policies;
        _lossReports = reports;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _showHelplineDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk, color: AppColors.primaryGreen, size: 28),
            SizedBox(width: 10),
            Text('Official PMFBY Helpline'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Toll-Free National Crop Insurance Helpline:',
              style: TextStyle(fontSize: 15, color: AppColors.textMutedLight),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surfaceCardLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primaryGreen),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.call, color: AppColors.primaryGreen),
                  SizedBox(width: 8),
                  Text(
                    '14447',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Available 24x7 in multiple Indian languages for claim intimation and scheme information.',
              style: TextStyle(fontSize: 14, color: AppColors.textLight),
            ),
          ],
        ),
        actions: [
          AccessibleButton(
            label: 'Close',
            icon: Icons.check,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  void _showOfficialPortalNotice() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.open_in_new, color: AppColors.primaryGreen),
            SizedBox(width: 10),
            Text('Official PMFBY Portal'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Official Website:',
              style: TextStyle(fontSize: 14, color: AppColors.textMutedLight),
            ),
            SizedBox(height: 4),
            Text(
              'https://pmfby.gov.in',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreen,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Safety & Compliance Rule:\nPMFBY enrollment is performed through commercial banks, CSCs, or the government portal. This application never collects money for government PMFBY.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
        ),
        actions: [
          AccessibleButton(
            label: 'Understood',
            icon: Icons.check,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(PolicyStatus status) {
    switch (status) {
      case PolicyStatus.activeDemo:
        return AppColors.successGreen;
      case PolicyStatus.policyPending:
        return AppColors.accentAmberDark;
      case PolicyStatus.paymentFailed:
      case PolicyStatus.refundPending:
        return AppColors.errorRed;
    }
  }

  String _getStatusText(PolicyStatus status) {
    switch (status) {
      case PolicyStatus.activeDemo:
        return 'Active (Demo Cover)';
      case PolicyStatus.policyPending:
        return 'Pending Underwriting Verification';
      case PolicyStatus.paymentFailed:
        return 'Payment Failed (Simulated)';
      case PolicyStatus.refundPending:
        return 'Refund Pending';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final readAloud =
        'Crop Insurance overview. Pradhan Mantri Fasal Bima Yojana offers government subsidized protection with farmer premium of 1.5 to 2 percent. Call 14447 for official helpline. Fictional private partner parametric plans enforce a minimum premium of 3000 rupees. Payment alone never guarantees active cover.';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.insuranceTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: readAloud,
              compact: true,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryGreen,
          labelColor: AppColors.primaryGreenDark,
          unselectedLabelColor: AppColors.textMutedLight,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(icon: Icon(Icons.shield_outlined), text: 'Explore Plans'),
            Tab(icon: Icon(Icons.assignment_outlined), text: 'My Policies'),
            Tab(icon: Icon(Icons.report_problem_outlined), text: 'Loss Claims'),
          ],
        ),
      ),
      body: _isLoading
          ? const LoadingStateView(message: 'Loading insurance schemes & policies...')
          : _errorMessage != null
              ? ErrorStateView(
                  message: _errorMessage!,
                  onRetry: _loadAllInsuranceData,
                )
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildExplorePlansTab(l10n),
                    _buildMyPoliciesTab(l10n),
                    _buildLossClaimsTab(l10n),
                  ],
                ),
    );
  }

  Widget _buildExplorePlansTab(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mandatory Demo Banner
          const DemoBanner(
            customMessage:
                'DEMO DATA. Crop insurance is simulated. Real coverage requires statutory IRDAI licenses and land record verification.',
          ),
          const SizedBox(height: 12),

          // -------------------------------------------------------------
          // SECTION 1: PMFBY (GOVERNMENT SUBSIDIZED SCHEME)
          // -------------------------------------------------------------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(color: AppColors.primaryGreen, width: 2.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.account_balance,
                          color: AppColors.primaryGreen, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.pmfbySectionTitle,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Government Subsidized (Scale of Finance)',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMutedLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Subsidized Premium Rate Badges
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _buildSubsidizedBadge('1.5% Rabi Crops', Icons.grass),
                    _buildSubsidizedBadge('2.0% Kharif Crops', Icons.wb_sunny),
                    _buildSubsidizedBadge('5.0% Horticulture / Cash', Icons.apple),
                  ],
                ),
                const SizedBox(height: 12),

                const Text(
                  'Key Covered Calamities:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 6),
                if (_pmfbyPlan != null)
                  ..._pmfbyPlan!.coveredRisks.map(
                    (risk) => Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle,
                              size: 16, color: AppColors.primaryGreen),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              risk,
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.textLight),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: AppColors.primaryGreen, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Enrollment Note: PMFBY application must be completed through designated banks, Common Service Centers (CSC), or official PMFBY portal.',
                          style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textLight,
                              height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // PMFBY Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: AccessibleButton(
                        label: 'Call 14447',
                        icon: Icons.phone_in_talk,
                        variant: ButtonVariant.primary,
                        onPressed: _showHelplineDialog,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AccessibleButton(
                        label: 'Official Portal',
                        icon: Icons.open_in_new,
                        variant: ButtonVariant.outline,
                        onPressed: _showOfficialPortalNotice,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // -------------------------------------------------------------
          // SECTION 2: PRIVATE PARTNER PLANS (FICTIONAL / DEMO)
          // -------------------------------------------------------------
          Text(
            l10n.privatePlansSectionTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 6),

          // Mandatory Minimum Premium Rule Callout
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.accentAmberLight.withOpacity(0.35),
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(color: AppColors.accentAmberDark),
            ),
            child: Row(
              children: [
                const Icon(Icons.rule, color: AppColors.accentAmberDark, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Mandatory Private Plan Rule: All fictional partner plans enforce a configurable minimum premium of ₹${InsuranceRepository.privatePlanMinPremium.toInt()}.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // List of Private Partner Plans
          ..._privatePlans.map((plan) => _buildPrivatePlanCard(plan)),
        ],
      ),
    );
  }

  Widget _buildSubsidizedBadge(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primaryGreen),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreenDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivatePlanCard(InsurancePlan plan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.planName,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      plan.insurerName,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMutedLight,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.accentAmberLight.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '₹${plan.premiumAmount.toInt()} / Base',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            'Sum Insured: ₹${plan.sumInsured.toInt()} | Parametric Index Trigger',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryGreenDark,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            plan.claimProcessSummary,
            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
          ),
          const SizedBox(height: 14),

          AccessibleButton(
            label: 'Apply for Plan (Mock Demo)',
            icon: Icons.shield,
            variant: ButtonVariant.primary,
            onPressed: () {
              context.push('/insurance/apply/${plan.id}');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMyPoliciesTab(AppLocalizations l10n) {
    if (_myPolicies.isEmpty) {
      return const EmptyStateView(
        title: 'No Policies Found',
        message: 'You have not enrolled in any mock crop insurance plans yet.',
        icon: Icons.assignment_late_outlined,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mandatory Status Explanation Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceCardLight,
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(color: AppColors.primaryGreen, width: 1.2),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.verified_user_outlined,
                    color: AppColors.primaryGreen, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Statutory Insurance Notice: Payment alone never guarantees active cover. In regulated insurance, coverage begins only after insurer underwriting verification and survey number audit.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.primaryGreenDark,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          ..._myPolicies.map((policy) => _buildPolicyCard(policy)),
        ],
      ),
    );
  }

  Widget _buildPolicyCard(UserPolicy policy) {
    final statusColor = _getStatusColor(policy.status);
    final statusText = _getStatusText(policy.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  policy.planName,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withOpacity(0.4)),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            'Policy #: ${policy.policyNumber}',
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textMutedLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Insured Crop: ${policy.cropName} | Sum Insured: ₹${policy.sumInsured.toInt()}',
            style: const TextStyle(fontSize: 14, color: AppColors.textLight),
          ),
          const SizedBox(height: 4),
          Text(
            'Premium Paid: ₹${policy.premiumPaid.toInt()} (Mock Receipt: ${policy.mockReceiptId})',
            style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
          ),
          const SizedBox(height: 14),

          // Action Button: Report Calamity
          AccessibleButton(
            label: 'Report Crop Loss (72h Window)',
            icon: Icons.warning_amber_rounded,
            variant: ButtonVariant.outline,
            onPressed: () {
              context.push('/insurance/report-loss');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLossClaimsTab(AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 72-Hour PMFBY Reporting Rule Warning Banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.errorRed.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(color: AppColors.errorRed.withOpacity(0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.timer, color: AppColors.errorRed, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'CRITICAL RULE: Under PMFBY and insurance guidelines, crop loss must be intimated within 72 HOURS of the event.',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.errorRed,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          AccessibleButton(
            label: 'Intimate New Crop Loss',
            icon: Icons.add_alert,
            variant: ButtonVariant.primary,
            onPressed: () {
              context.push('/insurance/report-loss');
            },
          ),
          const SizedBox(height: 20),

          if (_lossReports.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 36.0),
                child: Text(
                  'No crop loss intimations submitted yet.',
                  style: TextStyle(fontSize: 15, color: AppColors.textMutedLight),
                ),
              ),
            )
          else
            ..._lossReports.map((report) => _buildLossReportCard(report)),
        ],
      ),
    );
  }

  Widget _buildLossReportCard(CropLossReport report) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                report.calamityType,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  report.status.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Report ID: ${report.reportId} | Policy: ${report.policyNumber}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMutedLight),
          ),
          const SizedBox(height: 4),
          Text(
            'GPS Coordinates: ${report.geoTagCoordinates}',
            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
          ),
          const SizedBox(height: 6),
          Text(
            report.lossDescription,
            style: const TextStyle(fontSize: 13.5, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}

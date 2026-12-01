import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../auth/domain/auth_models.dart';

class BusinessVerificationScreen extends ConsumerStatefulWidget {
  const BusinessVerificationScreen({super.key});

  @override
  ConsumerState<BusinessVerificationScreen> createState() =>
      _BusinessVerificationScreenState();
}

class _BusinessVerificationScreenState
    extends ConsumerState<BusinessVerificationScreen> {
  BusinessVerificationStatus _status = BusinessVerificationStatus.pending;
  String _rejectionReason =
      'Submitted GSTIN does not match legal entity name in state registry.';

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider);
    if (user != null) {
      _status = user.businessStatus;
    }
  }

  void _simulateApprove() {
    setState(() => _status = BusinessVerificationStatus.approved);
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.read(currentUserProvider.notifier).setUser(
            user.copyWith(businessStatus: BusinessVerificationStatus.approved),
          );
    }
  }

  void _simulateReject() {
    setState(() => _status = BusinessVerificationStatus.rejected);
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.read(currentUserProvider.notifier).setUser(
            user.copyWith(
              businessStatus: BusinessVerificationStatus.rejected,
              rejectionReason: _rejectionReason,
            ),
          );
    }
  }

  void _simulatePending() {
    setState(() => _status = BusinessVerificationStatus.pending);
    final user = ref.read(currentUserProvider);
    if (user != null) {
      ref.read(currentUserProvider.notifier).setUser(
            user.copyWith(businessStatus: BusinessVerificationStatus.pending),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Corporate Verification Status'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DemoBanner(
                customMessage:
                    'DEMO DATA: Store reviewer controls below can simulate Approved, Pending, or Rejected states.',
              ),
              const SizedBox(height: 20),

              Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _getStatusBgColor().withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getStatusIcon(),
                    size: 64,
                    color: _getStatusBgColor(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                _getStatusTitle(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                _getStatusDescription(),
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textMutedLight,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Pending Warning Box
              if (_status == BusinessVerificationStatus.pending)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.demoBannerBg,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_clock,
                          color: AppColors.accentAmberDark, size: 28),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Notice: Marketplace access and farmer direct bidding are restricted until manual KYC verification is approved by administration.',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.demoBannerText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (_status == BusinessVerificationStatus.rejected)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.errorRedLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.errorRed, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.error_outline,
                              color: AppColors.errorRed, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'Reason for Rejection:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.errorRed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _rejectionReason,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 28),

              // Action button depending on status
              if (_status == BusinessVerificationStatus.approved) ...[
                AccessibleButton(
                  label: 'Go to Business Dashboard',
                  icon: Icons.dashboard,
                  variant: ButtonVariant.primary,
                  onPressed: () => context.go(RouteNames.businessHome),
                ),
                const SizedBox(height: 16),
              ],

              // Reviewer Simulation Controls
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Store Reviewer Status Switcher (Demo)',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _simulatePending,
                            child: const Text('Simulate Pending'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryGreen,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _simulateApprove,
                            child: const Text('Simulate Approve'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.errorRed,
                        side: const BorderSide(color: AppColors.errorRed),
                      ),
                      onPressed: _simulateReject,
                      child: const Text('Simulate Rejection with Reason'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusBgColor() {
    switch (_status) {
      case BusinessVerificationStatus.approved:
        return AppColors.successGreen;
      case BusinessVerificationStatus.rejected:
        return AppColors.errorRed;
      case BusinessVerificationStatus.pending:
      default:
        return AppColors.accentAmberDark;
    }
  }

  IconData _getStatusIcon() {
    switch (_status) {
      case BusinessVerificationStatus.approved:
        return Icons.verified;
      case BusinessVerificationStatus.rejected:
        return Icons.cancel_outlined;
      case BusinessVerificationStatus.pending:
      default:
        return Icons.hourglass_top;
    }
  }

  String _getStatusTitle() {
    switch (_status) {
      case BusinessVerificationStatus.approved:
        return 'Business Account Approved';
      case BusinessVerificationStatus.rejected:
        return 'Corporate Verification Rejected';
      case BusinessVerificationStatus.pending:
      default:
        return 'Corporate Verification Pending';
    }
  }

  String _getStatusDescription() {
    switch (_status) {
      case BusinessVerificationStatus.approved:
        return 'Your company KYC documents and trade licenses have been validated. You can now post buying requirements and purchase crops directly from farmers.';
      case BusinessVerificationStatus.rejected:
        return 'We were unable to verify your company details. Please review the reason below and submit updated documentation.';
      case BusinessVerificationStatus.pending:
      default:
        return 'Your company documents (PAN, GSTIN, Authorisation letter) are under review by our compliance team. Review usually takes up to 24 business hours.';
    }
  }
}

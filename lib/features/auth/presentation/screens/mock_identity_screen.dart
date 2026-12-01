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
import '../../domain/auth_repository.dart';

class MockIdentityScreen extends ConsumerStatefulWidget {
  final String userId;
  final String role;

  const MockIdentityScreen({
    super.key,
    required this.userId,
    this.role = 'farmer',
  });

  @override
  ConsumerState<MockIdentityScreen> createState() => _MockIdentityScreenState();
}

class _MockIdentityScreenState extends ConsumerState<MockIdentityScreen> {
  bool _isLoading = false;
  IdentityVerificationResult? _lastResult;

  void _runSimulation(IdentitySimulationType type) async {
    setState(() {
      _isLoading = true;
      _lastResult = null;
    });

    final identityRepo = ref.read(identityRepositoryProvider);
    final result = await identityRepo.simulateVerification(
      userId: widget.userId,
      type: type,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _lastResult = result;
    });

    if (result.isVerified) {
      // Short delay for visual feedback before navigation
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;

      if (widget.role == 'business') {
        context.go(RouteNames.businessProfileSetup);
      } else {
        context.go(RouteNames.farmerProfileSetup);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        // Mandate: Titled "Demo identity check (mock)"
        title: Text(l10n.mockIdentityCheckTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  '${l10n.mockIdentityCheckTitle}. ${l10n.mockIdentityDescription}',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),

              // Mandatory Safety & Demo Banner
              const DemoBanner(
                customMessage:
                    'SAFETY NOTICE: No Aadhaar number or real document is ever collected or stored. This is purely a simulation.',
              ),
              const SizedBox(height: 16),

              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    size: 52,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                l10n.mockIdentityCheckTitle,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.mockIdentityDescription,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textMutedLight,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Simulation Feedback Box (if result exists)
              if (_lastResult != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _lastResult!.isVerified
                        ? AppColors.primaryGreen.withOpacity(0.12)
                        : AppColors.errorRedLight,
                    borderRadius:
                        BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(
                      color: _lastResult!.isVerified
                          ? AppColors.primaryGreen
                          : AppColors.errorRed,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _lastResult!.isVerified
                            ? Icons.check_circle
                            : Icons.cancel,
                        color: _lastResult!.isVerified
                            ? AppColors.primaryGreen
                            : AppColors.errorRed,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _lastResult!.statusMessage,
                          style: TextStyle(
                            color: _lastResult!.isVerified
                                ? AppColors.primaryGreenDark
                                : AppColors.errorRed,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              const Text(
                'Select a simulation case below:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 16),

              // Mandate: 3 buttons: Simulate success, Simulate failure, Simulate duplicate user
              AccessibleButton(
                label: l10n.simulateSuccess,
                icon: Icons.check_circle_outline,
                isLoading: _isLoading,
                variant: ButtonVariant.primary,
                onPressed: () => _runSimulation(IdentitySimulationType.success),
              ),
              const SizedBox(height: 14),

              AccessibleButton(
                label: l10n.simulateFailure,
                icon: Icons.highlight_off,
                isLoading: _isLoading,
                variant: ButtonVariant.danger,
                onPressed: () => _runSimulation(IdentitySimulationType.failure),
              ),
              const SizedBox(height: 14),

              AccessibleButton(
                label: l10n.simulateDuplicate,
                icon: Icons.people_outline,
                isLoading: _isLoading,
                variant: ButtonVariant.secondary,
                onPressed: () =>
                    _runSimulation(IdentitySimulationType.duplicate),
              ),
              const SizedBox(height: 24),

              const Text(
                'Real product requirement: Aadhaar verification will be performed through a legally approved UIDAI method without storing card images or biometrics.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMutedLight,
                  fontStyle: FontStyle.italic,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
import '../../data/mock_auth_repository.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              // App Brand Header
              Center(
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryGreen.withOpacity(0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.eco,
                    size: 56,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.appTitle,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreenDark,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Digital Partner for Indian Farmers & Grain Buyers',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textMutedLight,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Safety & Demo Banner
              const DemoBanner(
                customMessage:
                    'DEMO BUILD: Store Reviewer & Evaluation Mode. All data is simulated.',
              ),
              const SizedBox(height: 24),

              // Standard Onboarding Flow
              AccessibleButton(
                label: 'Get Started (New User)',
                icon: Icons.arrow_forward,
                variant: ButtonVariant.primary,
                onPressed: () => context.go(RouteNames.locationOnboarding),
              ),
              const SizedBox(height: 14),
              AccessibleButton(
                label: 'Already Registered? Login',
                icon: Icons.login,
                variant: ButtonVariant.outline,
                onPressed: () => context.go(RouteNames.login),
              ),
              const SizedBox(height: 32),

              // Store Reviewer Fast-Pass Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.shield_outlined,
                            color: AppColors.primaryGreen, size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Store Reviewer Fast-Pass (Demo)',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Jump directly into pre-configured demo user accounts without SMS OTP:',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textMutedLight,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AccessibleButton(
                      label: 'Demo Farmer (Ramesh Patel)',
                      icon: Icons.agriculture,
                      variant: ButtonVariant.secondary,
                      onPressed: () {
                        ref.read(currentUserProvider.notifier).setUser(
                              DemoStoreAccounts.demoFarmer,
                            );
                        context.go(RouteNames.farmerHome);
                      },
                    ),
                    const SizedBox(height: 10),
                    AccessibleButton(
                      label: 'Demo Verified Business (Kisan Agro)',
                      icon: Icons.business,
                      variant: ButtonVariant.primary,
                      onPressed: () {
                        ref.read(currentUserProvider.notifier).setUser(
                              DemoStoreAccounts.demoBusiness,
                            );
                        context.go(RouteNames.businessHome);
                      },
                    ),
                    const SizedBox(height: 10),
                    AccessibleButton(
                      label: 'Demo Pending Business (Review)',
                      icon: Icons.pending_actions,
                      variant: ButtonVariant.outline,
                      onPressed: () {
                        ref.read(currentUserProvider.notifier).setUser(
                              DemoStoreAccounts.demoPendingBusiness,
                            );
                        context.go(RouteNames.businessVerificationStatus);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

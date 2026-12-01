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
import '../../../../core/widgets/offline_status_bar.dart';

class BusinessHomeScreen extends ConsumerWidget {
  const BusinessHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyer Portal'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Welcome to the Business Procurement Portal. Find verified farmer grain lots, post buying requirements, and track procurement orders.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const OfflineStatusBar(showDebugSwitch: true),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Business Company Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceCardLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.business,
                                color: AppColors.primaryGreen, size: 30),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Kisan Agro Traders',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.verified,
                                        size: 16, color: AppColors.successGreen),
                                    const SizedBox(width: 4),
                                    const Text(
                                      'Verified Corporate Buyer',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.successGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    const DemoBanner(
                      customMessage:
                          'DEMO DATA: Corporate marketplace contracts and escrow funds are simulated.',
                    ),
                    const SizedBox(height: 16),

                    // Quick Search Box
                    InkWell(
                      onTap: () => context.go(RouteNames.businessFindCrops),
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCardLight,
                          borderRadius:
                              BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.search, color: AppColors.primaryGreen),
                            SizedBox(width: 12),
                            Text(
                              'Search crops by mandi, grade, or state...',
                              style: TextStyle(
                                fontSize: 15,
                                color: AppColors.textMutedLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Post Buying Requirement Banner
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        border: Border.all(color: AppColors.primaryGreen, width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.post_add, color: AppColors.primaryGreen),
                              SizedBox(width: 8),
                              Text(
                                'Post Bulk Procurement Requirement',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryGreenDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Notify verified farmers in your target districts about your quantity and quality criteria.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textLight,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          AccessibleButton(
                            label: 'Post New Requirement',
                            icon: Icons.add_circle_outline,
                            variant: ButtonVariant.primary,
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Requirement posted for 500 Quintals Wheat in Anand & Nashik (DEMO).'),
                                  backgroundColor: AppColors.primaryGreen,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Active Procurement Orders Summary
                    const Text(
                      'Recent Procurement Orders',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'ORD-MOCK-9912',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.accentAmber,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'Inspection Scheduled',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Sharbati Wheat (Grade A) • 100 Quintals @ ₹2,800/qtl',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Farmer: Ramesh Patel (Mogri, Anand) • Total: ₹2,80,000 (Mock Escrow)',
                            style: TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

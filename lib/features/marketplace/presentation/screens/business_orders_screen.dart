import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/marketplace_models.dart';

class BusinessOrdersScreen extends ConsumerWidget {
  const BusinessOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final marketRepo = ref.watch(marketplaceRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navOrders),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Procurement Orders. Track active grain contracts, assay inspection appointments, and simulated escrow payments.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const DemoBanner(
              isPaymentMock: true,
              customMessage: 'MOCK ESCROW: Trade contracts and escrow transfers are simulated.',
            ),
            Expanded(
              child: FutureBuilder<List<MarketplaceOrder>>(
                future: marketRepo.getOrders(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final orders = snapshot.data ?? [];

                  if (orders.isEmpty) {
                    return const Center(
                      child: Text('No active procurement contracts yet.'),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: orders.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final ord = orders[index];

                      return Container(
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
                                  ord.orderId,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.successGreen.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Inspection Scheduled',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.successGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ord.cropName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryGreenDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${ord.agreedQuantity.toInt()} Quintals @ ₹${ord.agreedPrice.toInt()}/qtl • Total: ₹${ord.totalAmount.toInt()}',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Farmer Partner: ${ord.farmerName} (Anand, Gujarat)',
                              style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                            ),
                            const SizedBox(height: 12),
                            AccessibleButton(
                              label: 'Track & View Contract Record',
                              icon: Icons.receipt_long,
                              variant: ButtonVariant.primary,
                              onPressed: () => context.push('/market/orders/${ord.orderId}', extra: ord),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

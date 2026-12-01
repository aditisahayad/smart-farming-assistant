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

class OrderTrackingScreen extends ConsumerStatefulWidget {
  final String orderId;
  final MarketplaceOrder? initialOrder;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
    this.initialOrder,
  });

  @override
  ConsumerState<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  int _rating = 5;
  bool _isReported = false;

  void _showDisputeDialog() {
    final disputeController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.report_problem, color: AppColors.errorRed),
            SizedBox(width: 8),
            Text('Raise Trade Dispute'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Dispute will be arbitrated by the agricultural mandi grievance nodal officer:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: disputeController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Describe issue with quality, weighing, or pickup delay...',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Dispute registered (DEMO). Grievance ticket #DISP-9921.'),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            },
            child: const Text('File Formal Dispute'),
          ),
        ],
      ),
    );
  }

  void _downloadTradeRecord() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Downloaded: MOCK_SALE_CONTRACT_ORD9912.pdf (124 KB)'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final ord = widget.initialOrder ??
        MarketplaceOrder(
          orderId: widget.orderId,
          listingId: 'lst-101',
          cropName: 'Sharbati Wheat (DEMO)',
          agreedPrice: 2800.0,
          agreedQuantity: 100.0,
          totalAmount: 280000.0,
          farmerName: 'Ramesh Patel',
          buyerName: 'Kisan Agro Traders Pvt Ltd',
          status: OrderFulfillmentStatus.qualityInspectionScheduled,
          mockPaymentStatus: 'Payment Secured in Mock Escrow (₹2,80,000)',
          orderDate: DateTime.now().subtract(const Duration(days: 2)),
        );

    final readAloud =
        'Order ${ord.orderId}. ${ord.cropName}. Agreed quantity: ${ord.agreedQuantity.toInt()} quintals at ₹${ord.agreedPrice.toInt()} per quintal. Total ₹${ord.totalAmount.toInt()}. Status: Quality Inspection Scheduled.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Tracking & Record'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Mandatory Mock Payment Banner
              const DemoBanner(
                isPaymentMock: true,
                customMessage:
                    'MOCK ESCROW: No real money is transferred. Escrow contract is simulated.',
              ),
              const SizedBox(height: 12),

              // Order Overview Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          ord.orderId,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Binding Contract',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.successGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(
                      ord.cropName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Agreed Price: ₹${ord.agreedPrice.toInt()}/qtl • Quantity: ${ord.agreedQuantity.toInt()} Quintals',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Trade Value: ₹${ord.totalAmount.toInt()}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Farmer: ${ord.farmerName} • Buyer: ${ord.buyerName}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Fulfillment Milestones Stepper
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
                    const Text(
                      'Fulfillment Progress:',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    _milestoneStep(
                      title: 'Mutual Terms Confirmed',
                      subtitle: 'Price, quality, and pickup accepted by both parties',
                      isCompleted: true,
                      isActive: false,
                    ),
                    _milestoneLine(true),
                    _milestoneStep(
                      title: 'Quality Inspection & Weighing',
                      subtitle: 'Assay surveyor scheduled for tomorrow 10:00 AM',
                      isCompleted: false,
                      isActive: true,
                    ),
                    _milestoneLine(false),
                    _milestoneStep(
                      title: 'Logistics Pickup at Farmer Gate',
                      subtitle: 'Buyer truck dispatch',
                      isCompleted: false,
                      isActive: false,
                    ),
                    _milestoneLine(false),
                    _milestoneStep(
                      title: 'Delivery & Escrow Release',
                      subtitle: 'Final settlement to farmer bank account (MOCK)',
                      isCompleted: false,
                      isActive: false,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Downloadable Record Action
              AccessibleButton(
                label: 'Download Signed Trade Record (PDF)',
                icon: Icons.picture_as_pdf,
                variant: ButtonVariant.primary,
                onPressed: _downloadTradeRecord,
              ),
              const SizedBox(height: 12),

              // Rate Counterparty Section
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
                    const Text(
                      'Rate Trading Experience:',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(5, (idx) {
                        return IconButton(
                          icon: Icon(
                            idx < _rating ? Icons.star : Icons.star_border,
                            color: AppColors.accentAmberDark,
                            size: 32,
                          ),
                          onPressed: () {
                            setState(() => _rating = idx + 1);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Feedback saved: $_rating Stars (DEMO)'),
                                backgroundColor: AppColors.primaryGreen,
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Dispute & Block Options
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.report_problem, color: AppColors.errorRed),
                      label: const Text(
                        'Raise Dispute',
                        style: TextStyle(color: AppColors.errorRed),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.errorRed),
                      ),
                      onPressed: _showDisputeDialog,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.block, color: AppColors.textMutedLight),
                      label: const Text(
                        'Block User',
                        style: TextStyle(color: AppColors.textMutedLight),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Buyer blocked from future interactions.'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _milestoneStep({
    required String title,
    required String subtitle,
    required bool isCompleted,
    required bool isActive,
  }) {
    Color iconColor;
    if (isCompleted) {
      iconColor = AppColors.primaryGreen;
    } else if (isActive) {
      iconColor = AppColors.accentAmberDark;
    } else {
      iconColor = AppColors.borderLight;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: iconColor, width: 2),
          ),
          child: Center(
            child: Icon(
              isCompleted ? Icons.check : (isActive ? Icons.sync : Icons.circle),
              size: 16,
              color: iconColor,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isActive ? AppColors.primaryGreenDark : AppColors.textLight,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AppColors.textMutedLight),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _milestoneLine(bool isDone) {
    return Container(
      margin: const EdgeInsets.only(left: 13, top: 4, bottom: 4),
      width: 2,
      height: 20,
      color: isDone ? AppColors.primaryGreen : AppColors.borderLight,
    );
  }
}

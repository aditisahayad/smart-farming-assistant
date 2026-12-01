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
import '../../../../core/widgets/listen_button.dart';
import '../../domain/marketplace_models.dart';

class FarmerMarketScreen extends ConsumerStatefulWidget {
  const FarmerMarketScreen({super.key});

  @override
  ConsumerState<FarmerMarketScreen> createState() => _FarmerMarketScreenState();
}

class _FarmerMarketScreenState extends ConsumerState<FarmerMarketScreen> {
  int _selectedTabIndex = 0; // 0 = My Listings, 1 = Offers & Orders

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final marketRepo = ref.watch(marketplaceRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.marketplaceTitle),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Crop Marketplace. Create listings for your harvest, review offers from verified buyers, and negotiate fair prices directly.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const DemoBanner(
              customMessage: 'DEMO DATA: Crop trade prices, escrow, and orders are simulated.',
            ),

            // Segmented Tab Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('My Listings', style: TextStyle(fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.list_alt),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('Offers & Orders', style: TextStyle(fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.handshake),
                  ),
                ],
                selected: {_selectedTabIndex},
                onSelectionChanged: (set) {
                  setState(() => _selectedTabIndex = set.first);
                },
              ),
            ),

            Expanded(
              child: _selectedTabIndex == 0
                  ? _buildMyListingsTab(marketRepo)
                  : _buildOffersAndOrdersTab(marketRepo),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text(
                'Create Listing',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              onPressed: () => context.push(RouteNames.createListing),
            )
          : null,
    );
  }

  Widget _buildMyListingsTab(MarketplaceRepository marketRepo) {
    return FutureBuilder<List<CropListing>>(
      future: marketRepo.getListings(farmerId: 'demo-farmer-01'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final listings = snapshot.data ?? [];

        if (listings.isEmpty) {
          return EmptyStateView(
            icon: Icons.storefront_outlined,
            title: 'No Crop Listings Yet',
            description: 'List your wheat, cotton, or onion produce directly to verified buyers.',
            actionLabel: 'Create First Listing',
            actionIcon: Icons.add,
            onAction: () => context.push(RouteNames.createListing),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: listings.length,
          separatorBuilder: (context, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = listings[index];
            final isPaused = item.status == ListingStatus.paused;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                border: Border.all(
                  color: isPaused ? AppColors.textMutedLight : AppColors.primaryGreen,
                  width: 1.5,
                ),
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
                          item.cropName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isPaused
                              ? AppColors.borderLight
                              : AppColors.successGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isPaused ? 'Paused' : 'Active Listing',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isPaused ? AppColors.textMutedLight : AppColors.successGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Variety: ${item.variety} • ${item.grade}',
                    style: const TextStyle(fontSize: 14, color: AppColors.textMutedLight),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quantity Available',
                              style: TextStyle(fontSize: 12, color: AppColors.textMutedLight)),
                          Text(
                            '${item.quantityQuintals.toInt()} ${item.unit}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(width: 32),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Expected Price',
                              style: TextStyle(fontSize: 12, color: AppColors.textMutedLight)),
                          Text(
                            '₹${item.expectedPricePerUnit.toInt()}/qtl',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pickup: ${item.pickupDistrict}, ${item.state} • Harvest: ${item.harvestDate}',
                    style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      TextButton.icon(
                        icon: Icon(
                          isPaused ? Icons.play_arrow : Icons.pause,
                          size: 18,
                        ),
                        label: Text(isPaused ? 'Resume Listing' : 'Pause Listing'),
                        onPressed: () async {
                          await marketRepo.toggleListingPause(item.id);
                          setState(() {});
                        },
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.handshake, size: 18),
                        label: const Text('View Offers (1)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentAmber,
                          foregroundColor: AppColors.textLight, // Dark text on amber
                        ),
                        onPressed: () => context.push('/market/listing/${item.id}'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildOffersAndOrdersTab(MarketplaceRepository marketRepo) {
    return FutureBuilder<List<MarketplaceOrder>>(
      future: marketRepo.getOrders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = snapshot.data ?? [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Active Offer Awaiting Farmer Action Card
            const Text(
              'Negotiation Offers in Progress',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Counter-Offer Received',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.accentAmberDark,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Action Needed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Buyer: Kisan Agro Traders Pvt Ltd',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Revised Offer: ₹2,750/qtl for 150 quintals Sharbati Wheat (Total ₹4,12,500)',
                    style: TextStyle(fontSize: 14, color: AppColors.textLight),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/market/listing/lst-101'),
                          child: const Text('Review Timeline'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => context.push('/market/listing/lst-101'),
                          child: const Text('Respond / Accept'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Confirmed Binding Orders Section
            const Text(
              'Confirmed Binding Orders',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...orders.map((ord) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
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
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Quality Inspection',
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
                      '${ord.cropName} • ${ord.agreedQuantity.toInt()} Quintals @ ₹${ord.agreedPrice.toInt()}/qtl',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Buyer: ${ord.buyerName} • Total: ₹${ord.totalAmount.toInt()}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                    ),
                    const SizedBox(height: 12),
                    AccessibleButton(
                      label: 'Track Order & Download Record',
                      icon: Icons.receipt_long,
                      variant: ButtonVariant.outline,
                      onPressed: () => context.push('/market/orders/${ord.orderId}', extra: ord),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

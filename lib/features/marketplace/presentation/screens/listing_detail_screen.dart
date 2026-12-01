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
import '../../domain/marketplace_models.dart';

class ListingDetailScreen extends ConsumerStatefulWidget {
  final String listingId;
  final CropListing? initialListing;

  const ListingDetailScreen({
    super.key,
    required this.listingId,
    this.initialListing,
  });

  @override
  ConsumerState<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends ConsumerState<ListingDetailScreen> {
  CropListing? _listing;
  List<MarketplaceOffer> _offers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _listing = widget.initialListing;
    _loadData();
  }

  void _loadData() async {
    setState(() => _isLoading = true);
    final marketRepo = ref.read(marketplaceRepositoryProvider);

    _listing ??= await marketRepo.getListingById(widget.listingId);
    _offers = await marketRepo.getOffersForListing(widget.listingId);

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  void _handleAcceptOffer(MarketplaceOffer offer) async {
    final marketRepo = ref.read(marketplaceRepositoryProvider);
    final order = await marketRepo.acceptOffer(offer.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Binding trade order created! Escrow payment secured.'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );

    context.push('/market/orders/${order.orderId}', extra: order);
  }

  void _showCounterOfferDialog(MarketplaceOffer offer) {
    final priceController =
        TextEditingController(text: '${offer.offeredPricePerUnit + 50}');
    final qtyController =
        TextEditingController(text: '${offer.offeredQuantityQuintals}');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.swap_horiz, color: AppColors.primaryGreen),
            SizedBox(width: 8),
            Text('Submit Counter-Offer'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Specify your proposed counter-price and quantity:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Counter Price per Quintal (₹)',
                prefixText: '₹ ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity (Quintals)',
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
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final newPrice = double.tryParse(priceController.text) ?? 2800.0;
              final newQty = double.tryParse(qtyController.text) ?? 150.0;
              final marketRepo = ref.read(marketplaceRepositoryProvider);

              await marketRepo.counterOffer(
                offerId: offer.id,
                newPrice: newPrice,
                newQuantity: newQty,
                counterPartyName: 'Ramesh Patel (Farmer)',
              );

              Navigator.pop(ctx);
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Counter-offer sent to buyer.'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            child: const Text('Submit Counter-Offer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final isFarmer = user?.isFarmer ?? true;

    if (_isLoading || _listing == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Crop Listing')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final l = _listing!;
    final readAloud =
        '${l.cropName}. Variety: ${l.variety}. Available quantity: ${l.quantityQuintals.toInt()} ${l.unit}. Expected price: ₹${l.expectedPricePerUnit.toInt()} per quintal. Pickup district: ${l.pickupDistrict}.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listing & Negotiation'),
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
              // Mandatory Demo Banner
              const DemoBanner(
                customMessage: 'DEMO DATA: Agricultural trade biddings and escrow are simulated.',
              ),
              const SizedBox(height: 12),

              // Crop Overview Card
              Container(
                padding: const EdgeInsets.all(18),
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
                          l.cropName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '₹${l.expectedPricePerUnit.toInt()}/qtl',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Variety: ${l.variety} • Quality Grade: ${l.grade}',
                      style: const TextStyle(fontSize: 14, color: AppColors.textMutedLight),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoCol('Available Quantity', '${l.quantityQuintals.toInt()} ${l.unit}'),
                        _infoCol('Harvest Date', l.harvestDate),
                        _infoCol('District', '${l.pickupDistrict}, ${l.state}'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Reference Mandi Price
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCardLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.insights, size: 18, color: AppColors.accentAmberDark),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Agmarknet Daily Reference: Anand Mandi Modal Price ₹2,800/qtl (24 Nov 2024)',
                              style: TextStyle(fontSize: 12, color: AppColors.textLight),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Privacy Protection Notice
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.primaryGreen),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.primaryGreen, size: 24),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.privacyAddressMasked,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Offer & Counter-Offer Timeline Section
              Row(
                children: [
                  const Icon(Icons.history_toggle_off, color: AppColors.primaryGreen),
                  const SizedBox(width: 8),
                  Text(
                    l10n.offerTimelineTitle,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                l10n.orderFormedNotice,
                style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
              ),
              const SizedBox(height: 12),

              // Offers List
              if (_offers.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: const Center(
                    child: Text(
                      'No offers received yet for this listing.',
                      style: TextStyle(color: AppColors.textMutedLight),
                    ),
                  ),
                )
              else
                ..._offers.map((offer) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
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
                            Text(
                              offer.buyerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.accentAmber,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Counter-Offer Active',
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
                        Text(
                          'Current Proposed: ₹${offer.offeredPricePerUnit.toInt()}/qtl for ${offer.offeredQuantityQuintals.toInt()} quintals',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Quality: ${offer.qualityTerms}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                        ),
                        Text(
                          'Pickup: ${offer.pickupTerms}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                        ),
                        Text(
                          'Payment: ${offer.paymentTerms}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                        ),
                        const Divider(height: 20),

                        // Timeline Events
                        const Text(
                          'Negotiation Audit Trail:',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        ...offer.timeline.map((ev) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.circle, size: 8, color: AppColors.primaryGreen),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${ev.partyName}: ${ev.actionDescription}',
                                    style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 16),

                        // Negotiation Actions
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _showCounterOfferDialog(offer),
                                child: const Text('Counter-Offer'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryGreen,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => _handleAcceptOffer(offer),
                                child: const Text('Accept Terms'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 12),

              // Open Negotiation Chat Button
              AccessibleButton(
                label: 'Open Negotiation Chat with Buyer',
                icon: Icons.chat,
                variant: ButtonVariant.primary,
                onPressed: () => context.push('/chat/th-101'),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoCol(String title, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textMutedLight)),
        const SizedBox(height: 2),
        Text(val, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

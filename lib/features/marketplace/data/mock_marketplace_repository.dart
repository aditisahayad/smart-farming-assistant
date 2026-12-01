import '../domain/marketplace_models.dart';

class MockMarketplaceRepository implements MarketplaceRepository {
  final List<CropListing> _listings = [
    CropListing(
      id: 'lst-101',
      farmerId: 'demo-farmer-01',
      farmerName: 'Ramesh Patel',
      cropName: 'Sharbati Wheat (DEMO)',
      variety: 'C-306 Golden',
      quantityQuintals: 150.0,
      grade: 'Grade A Premium',
      expectedPricePerUnit: 2850.0,
      harvestDate: '2024-11-20',
      pickupDistrict: 'Anand',
      state: 'Gujarat',
      photoUrls: ['mock_assets/wheat_harvest.jpg'],
      status: ListingStatus.active,
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      hiddenFarmerPhone: '9876543210',
      hiddenExactAddress: 'Farm 14, Near Mogri Canal, Anand, Gujarat',
    ),
    CropListing(
      id: 'lst-102',
      farmerId: 'farmer-02',
      farmerName: 'Balwinder Singh',
      cropName: 'Basmati Paddy 1121 (DEMO)',
      variety: 'Pusa 1121',
      quantityQuintals: 220.0,
      grade: 'Grade A',
      expectedPricePerUnit: 3400.0,
      harvestDate: '2024-11-10',
      pickupDistrict: 'Ludhiana',
      state: 'Punjab',
      photoUrls: ['mock_assets/paddy_harvest.jpg'],
      status: ListingStatus.active,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      hiddenFarmerPhone: '9812345678',
      hiddenExactAddress: 'Village Sahnewal, GT Road, Ludhiana, Punjab',
    ),
    CropListing(
      id: 'lst-103',
      farmerId: 'farmer-03',
      farmerName: 'Kailash Patil',
      cropName: 'Red Onion (Nashik Garwa) - DEMO',
      variety: 'Garwa Winter',
      quantityQuintals: 300.0,
      grade: 'Export Grade (55mm+)',
      expectedPricePerUnit: 2600.0,
      harvestDate: '2024-11-22',
      pickupDistrict: 'Nashik',
      state: 'Maharashtra',
      photoUrls: ['mock_assets/onion_harvest.jpg'],
      status: ListingStatus.active,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      hiddenFarmerPhone: '9765432109',
      hiddenExactAddress: 'Gut No 55, Lasalgaon Road, Niphad, Nashik',
    ),
  ];

  final List<MarketplaceOffer> _offers = [
    MarketplaceOffer(
      id: 'ofr-501',
      listingId: 'lst-101',
      buyerId: 'demo-biz-01',
      buyerName: 'Kisan Agro Traders Pvt Ltd',
      offeredPricePerUnit: 2750.0,
      offeredQuantityQuintals: 150.0,
      qualityTerms: 'Moisture < 12%, no foreign matter > 0.5%',
      pickupTerms: 'Buyer arranges truck pickup at farmer gate within 48h',
      paymentTerms: '50% on weighbridge slip, 50% upon warehouse dispatch',
      status: OfferStatus.counteredByFarmer,
      timeline: [
        OfferTimelineEvent(
          partyName: 'Kisan Agro Traders',
          actionDescription: 'Initial offer of ₹2,700/qtl for 150 quintals',
          price: 2700.0,
          quantity: 150.0,
          timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        ),
        OfferTimelineEvent(
          partyName: 'Ramesh Patel (Farmer)',
          actionDescription: 'Counter-offered ₹2,800/qtl for 150 quintals',
          price: 2800.0,
          quantity: 150.0,
          timestamp: DateTime.now().subtract(const Duration(hours: 18)),
        ),
        OfferTimelineEvent(
          partyName: 'Kisan Agro Traders',
          actionDescription: 'Revised offer to ₹2,750/qtl',
          price: 2750.0,
          quantity: 150.0,
          timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        ),
      ],
    ),
  ];

  final List<MarketplaceOrder> _orders = [
    MarketplaceOrder(
      orderId: 'ORD-MOCK-9912',
      listingId: 'lst-101',
      cropName: 'Sharbati Wheat (DEMO)',
      agreedPrice: 2800.0,
      agreedQuantity: 100.0,
      totalAmount: 280000.0,
      farmerName: 'Ramesh Patel',
      buyerName: 'Kisan Agro Traders Pvt Ltd',
      status: OrderFulfillmentStatus.qualityInspectionScheduled,
      mockPaymentStatus: 'Payment Secured in Mock Escrow (₹2,80,000)',
      orderDate: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];

  @override
  Future<List<CropListing>> getListings({
    String? crop,
    String? district,
    String? grade,
    String? farmerId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    var results = List<CropListing>.from(_listings);

    if (farmerId != null) {
      results = results.where((l) => l.farmerId == farmerId).toList();
    }
    if (crop != null && crop.isNotEmpty) {
      results = results
          .where((l) => l.cropName.toLowerCase().contains(crop.toLowerCase()))
          .toList();
    }
    if (district != null && district.isNotEmpty) {
      results = results
          .where((l) => l.pickupDistrict.toLowerCase().contains(district.toLowerCase()))
          .toList();
    }
    return results;
  }

  @override
  Future<CropListing?> getListingById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _listings.firstWhere((l) => l.id == id);
  }

  @override
  Future<CropListing> createListing(CropListing listing) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _listings.insert(0, listing);
    return listing;
  }

  @override
  Future<void> toggleListingPause(String id) async {
    final idx = _listings.indexWhere((l) => l.id == id);
    if (idx != -1) {
      final current = _listings[idx];
      _listings[idx] = current.copyWith(
        status: current.status == ListingStatus.active
            ? ListingStatus.paused
            : ListingStatus.active,
      );
    }
  }

  @override
  Future<List<MarketplaceOffer>> getOffersForListing(String listingId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _offers.where((o) => o.listingId == listingId).toList();
  }

  @override
  Future<MarketplaceOffer> submitOffer(MarketplaceOffer offer) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _offers.add(offer);
    return offer;
  }

  @override
  Future<MarketplaceOffer> counterOffer({
    required String offerId,
    required double newPrice,
    required double newQuantity,
    required String counterPartyName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _offers.indexWhere((o) => o.id == offerId);
    if (idx != -1) {
      final old = _offers[idx];
      final newTimeline = List<OfferTimelineEvent>.from(old.timeline)
        ..add(OfferTimelineEvent(
          partyName: counterPartyName,
          actionDescription: 'Counter-offered ₹$newPrice/qtl for $newQuantity quintals',
          price: newPrice,
          quantity: newQuantity,
          timestamp: DateTime.now(),
        ));
      final updated = MarketplaceOffer(
        id: old.id,
        listingId: old.listingId,
        buyerId: old.buyerId,
        buyerName: old.buyerName,
        offeredPricePerUnit: newPrice,
        offeredQuantityQuintals: newQuantity,
        qualityTerms: old.qualityTerms,
        pickupTerms: old.pickupTerms,
        paymentTerms: old.paymentTerms,
        status: OfferStatus.counteredByFarmer,
        timeline: newTimeline,
      );
      _offers[idx] = updated;
      return updated;
    }
    throw Exception('Offer not found');
  }

  @override
  Future<MarketplaceOrder> acceptOffer(String offerId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final offer = _offers.firstWhere((o) => o.id == offerId);
    final listing = _listings.firstWhere((l) => l.id == offer.listingId);

    final order = MarketplaceOrder(
      orderId: 'ORD-MOCK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      listingId: listing.id,
      cropName: listing.cropName,
      agreedPrice: offer.offeredPricePerUnit,
      agreedQuantity: offer.offeredQuantityQuintals,
      totalAmount: offer.offeredPricePerUnit * offer.offeredQuantityQuintals,
      farmerName: listing.farmerName,
      buyerName: offer.buyerName,
      status: OrderFulfillmentStatus.confirmed,
      mockPaymentStatus: 'Mock Escrow Initiated - No Real Money Charged',
      orderDate: DateTime.now(),
    );
    _orders.insert(0, order);
    return order;
  }

  @override
  Future<List<MarketplaceOrder>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_orders);
  }
}

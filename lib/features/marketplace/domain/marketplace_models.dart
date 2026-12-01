enum ListingStatus { active, paused, soldOut, draft }

enum OfferStatus {
  submitted,
  counteredByFarmer,
  counteredByBuyer,
  acceptedBoth,
  declined,
}

enum OrderFulfillmentStatus {
  confirmed,
  qualityInspectionScheduled,
  logisticsDispatched,
  delivered,
  disputed,
}

class CropListing {
  final String id;
  final String farmerId;
  final String farmerName;
  final String cropName;
  final String variety;
  final double quantityQuintals;
  final String unit; // 'Quintals', 'Metric Tons'
  final String grade; // Grade A, Grade B, Organic Certified
  final double expectedPricePerUnit;
  final String harvestDate;
  final String pickupDistrict;
  final String state;
  final List<String> photoUrls;
  final ListingStatus status;
  final DateTime createdAt;
  final String? hiddenFarmerPhone; // Hidden until mutual agreement
  final String? hiddenExactAddress; // Hidden until mutual agreement

  const CropListing({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.cropName,
    required this.variety,
    required this.quantityQuintals,
    this.unit = 'Quintals',
    required this.grade,
    required this.expectedPricePerUnit,
    required this.harvestDate,
    required this.pickupDistrict,
    required this.state,
    required this.photoUrls,
    this.status = ListingStatus.active,
    required this.createdAt,
    this.hiddenFarmerPhone,
    this.hiddenExactAddress,
  });

  CropListing copyWith({ListingStatus? status}) {
    return CropListing(
      id: id,
      farmerId: farmerId,
      farmerName: farmerName,
      cropName: cropName,
      variety: variety,
      quantityQuintals: quantityQuintals,
      unit: unit,
      grade: grade,
      expectedPricePerUnit: expectedPricePerUnit,
      harvestDate: harvestDate,
      pickupDistrict: pickupDistrict,
      state: state,
      photoUrls: photoUrls,
      status: status ?? this.status,
      createdAt: createdAt,
      hiddenFarmerPhone: hiddenFarmerPhone,
      hiddenExactAddress: hiddenExactAddress,
    );
  }
}

class MarketplaceOffer {
  final String id;
  final String listingId;
  final String buyerId;
  final String buyerName;
  final double offeredPricePerUnit;
  final double offeredQuantityQuintals;
  final String qualityTerms;
  final String pickupTerms;
  final String paymentTerms;
  final OfferStatus status;
  final List<OfferTimelineEvent> timeline;

  const MarketplaceOffer({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.buyerName,
    required this.offeredPricePerUnit,
    required this.offeredQuantityQuintals,
    required this.qualityTerms,
    required this.pickupTerms,
    required this.paymentTerms,
    required this.status,
    required this.timeline,
  });
}

class OfferTimelineEvent {
  final String partyName;
  final String actionDescription;
  final double price;
  final double quantity;
  final DateTime timestamp;

  const OfferTimelineEvent({
    required this.partyName,
    required this.actionDescription,
    required this.price,
    required this.quantity,
    required this.timestamp,
  });
}

class MarketplaceOrder {
  final String orderId;
  final String listingId;
  final String cropName;
  final double agreedPrice;
  final double agreedQuantity;
  final double totalAmount;
  final String farmerName;
  final String buyerName;
  final OrderFulfillmentStatus status;
  final String mockPaymentStatus; // "Escrow secured (MOCK)", "Released"
  final DateTime orderDate;

  const MarketplaceOrder({
    required this.orderId,
    required this.listingId,
    required this.cropName,
    required this.agreedPrice,
    required this.agreedQuantity,
    required this.totalAmount,
    required this.farmerName,
    required this.buyerName,
    required this.status,
    required this.mockPaymentStatus,
    required this.orderDate,
  });
}

abstract class MarketplaceRepository {
  Future<List<CropListing>> getListings({
    String? crop,
    String? district,
    String? grade,
    String? farmerId,
  });
  Future<CropListing?> getListingById(String id);
  Future<CropListing> createListing(CropListing listing);
  Future<void> toggleListingPause(String id);
  Future<List<MarketplaceOffer>> getOffersForListing(String listingId);
  Future<MarketplaceOffer> submitOffer(MarketplaceOffer offer);
  Future<MarketplaceOffer> counterOffer({
    required String offerId,
    required double newPrice,
    required double newQuantity,
    required String counterPartyName,
  });
  Future<MarketplaceOrder> acceptOffer(String offerId);
  Future<List<MarketplaceOrder>> getOrders();
}

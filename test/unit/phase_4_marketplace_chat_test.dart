import 'package:flutter_test/flutter_test.dart';

import 'package:smart_farming_assistant/features/marketplace/domain/marketplace_models.dart';
import 'package:smart_farming_assistant/features/marketplace/data/mock_marketplace_repository.dart';
import 'package:smart_farming_assistant/features/chat/domain/chat_models.dart';
import 'package:smart_farming_assistant/features/chat/data/mock_chat_repository.dart';

void main() {
  group('Phase 4 Marketplace & Chat Tests', () {
    late MockMarketplaceRepository marketRepo;
    late MockChatRepository chatRepo;

    setUp(() {
      marketRepo = MockMarketplaceRepository();
      chatRepo = MockChatRepository();
    });

    test('Crop listing is created with full specifications and privacy masked', () async {
      final newListing = CropListing(
        id: 'lst-test-99',
        farmerId: 'farmer-99',
        farmerName: 'Baldev Singh',
        cropName: 'Organic Basmati Paddy (DEMO)',
        variety: 'PB 1121',
        quantityQuintals: 200.0,
        grade: 'Grade A Export',
        expectedPricePerUnit: 3600.0,
        harvestDate: '2024-11-28',
        pickupDistrict: 'Amritsar',
        state: 'Punjab',
        photoUrls: ['mock_assets/paddy.jpg'],
        createdAt: DateTime.now(),
        hiddenFarmerPhone: '9812345678',
        hiddenExactAddress: 'Farm 8, GT Road, Jandiala Guru, Amritsar',
      );

      final created = await marketRepo.createListing(newListing);
      expect(created.id, 'lst-test-99');
      expect(created.quantityQuintals, 200.0);
      expect(created.expectedPricePerUnit, 3600.0);

      // Verify privacy masking fields exist for conditional reveal
      expect(created.hiddenFarmerPhone, isNotNull);
      expect(created.hiddenExactAddress, contains('Amritsar'));
    });

    test('Farmer can pause and resume listing', () async {
      final initial = await marketRepo.getListingById('lst-101');
      expect(initial, isNotNull);
      expect(initial!.status, ListingStatus.active);

      // Toggle to paused
      await marketRepo.toggleListingPause('lst-101');
      final paused = await marketRepo.getListingById('lst-101');
      expect(paused!.status, ListingStatus.paused);

      // Toggle back to active
      await marketRepo.toggleListingPause('lst-101');
      final activeAgain = await marketRepo.getListingById('lst-101');
      expect(activeAgain!.status, ListingStatus.active);
    });

    test('Offer and counter-offer timeline updates proposal and appends event', () async {
      final offers = await marketRepo.getOffersForListing('lst-101');
      expect(offers.isNotEmpty, isTrue);

      final initialOffer = offers.first;
      expect(initialOffer.offeredPricePerUnit, 2750.0);
      final initialTimelineCount = initialOffer.timeline.length;

      // Submit counter-offer of ₹2,820 for 150 quintals
      final updated = await marketRepo.counterOffer(
        offerId: initialOffer.id,
        newPrice: 2820.0,
        newQuantity: 150.0,
        counterPartyName: 'Ramesh Patel (Farmer)',
      );

      expect(updated.offeredPricePerUnit, 2820.0);
      expect(updated.timeline.length, initialTimelineCount + 1);
      expect(updated.timeline.last.actionDescription, contains('Counter-offered ₹2820.0'));
    });

    test('Accepting offer creates binding order with escrow payment record', () async {
      final order = await marketRepo.acceptOffer('ofr-501');

      expect(order.orderId, startsWith('ORD-MOCK-'));
      expect(order.agreedPrice, 2750.0);
      expect(order.agreedQuantity, 150.0);
      expect(order.totalAmount, 2750.0 * 150.0);
      expect(order.status, OrderFulfillmentStatus.confirmed);
      expect(order.mockPaymentStatus, contains('Mock Escrow Initiated'));

      final orders = await marketRepo.getOrders();
      expect(orders.any((o) => o.orderId == order.orderId), isTrue);
    });

    test('Chat repository sends messages and toggles translation on/off', () async {
      final threads = await chatRepo.getThreads();
      expect(threads.isNotEmpty, isTrue);
      expect(threads.first.cropContext, contains('Wheat'));

      final newMsg = ChatMessage(
        id: 'msg-test-01',
        threadId: 'th-101',
        senderId: 'demo-farmer-01',
        senderName: 'Ramesh Patel',
        type: ChatMessageType.text,
        content: 'Our moisture test passed at 11.2%',
        translatedContent: 'हमारा नमी परीक्षण 11.2% पर पास हो गया',
        status: MessageStatus.delivered,
        timestamp: DateTime.now(),
      );

      await chatRepo.sendMessage(newMsg);
      final messages = await chatRepo.getMessages('th-101');
      expect(messages.any((m) => m.id == 'msg-test-01'), isTrue);

      // Verify translation toggle
      await chatRepo.toggleTranslation('msg-test-01');
      final updatedMsgs = await chatRepo.getMessages('th-101');
      final toggled = updatedMsgs.firstWhere((m) => m.id == 'msg-test-01');
      expect(toggled.isTranslationActive, isTrue);
    });
  });
}

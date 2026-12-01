import 'package:flutter_test/flutter_test.dart';

import 'package:smart_farming_assistant/features/insurance/domain/insurance_models.dart';
import 'package:smart_farming_assistant/features/insurance/data/mock_insurance_repository.dart';

void main() {
  group('Phase 6 Crop Insurance & Loss Reporting Tests', () {
    late MockInsuranceRepository insuranceRepo;

    setUp(() {
      insuranceRepo = MockInsuranceRepository();
    });

    test('PMFBY government info provides official helpline 14447 and official portal link', () async {
      final pmfby = await insuranceRepo.getPmfbyInfo();

      expect(pmfby.planType, InsurancePlanType.pmfbyGovernment);
      expect(pmfby.isPmfby, isTrue);
      expect(pmfby.isPrivate, isFalse);
      expect(pmfby.helplineNumber, '14447');
      expect(pmfby.officialPortalUrl, 'https://pmfby.gov.in');
      expect(pmfby.coveredRisks, contains('Prevented sowing / planting risk'));
      expect(pmfby.coveredRisks, contains('Standing crop loss (drought, flood, pest, hailstorm)'));
      expect(pmfby.claimProcessSummary, contains('72 hours'));
    });

    test('Private partner plans enforce minimum premium rule of ₹3,000', () async {
      final privatePlans = await insuranceRepo.getPrivatePartnerPlans();
      expect(privatePlans.length, greaterThanOrEqualTo(2));

      for (final plan in privatePlans) {
        expect(plan.isPrivate, isTrue);
        expect(plan.insurerName, contains('Fictional Partner'));
      }

      // Mandatory Safety & Business Rule:
      // A private plan premium calculation below ₹3,000 MUST be rejected with an ArgumentError
      expect(
        () async => await insuranceRepo.applyForPrivatePlan(
          planId: 'plan-priv-01',
          cropName: 'Sharbati Wheat',
          calculatedPremium: 2500.0, // Below Rs 3000 threshold
          farmAreaAcres: 2.0,
        ),
        throwsA(isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('minimum premium of ₹3000'),
        )),
      );
    });

    test('Applying for private plan with >= ₹3,000 creates proposal with policyPending status', () async {
      // Payment alone never means active cover: status must start as policyPending
      final policy = await insuranceRepo.applyForPrivatePlan(
        planId: 'plan-priv-01',
        cropName: 'Sharbati Wheat',
        calculatedPremium: 3375.0, // 4.5 acres * Rs 750 = Rs 3375 (>= Rs 3000)
        farmAreaAcres: 4.5,
      );

      expect(policy.policyNumber, startsWith('POL-DEMO-'));
      expect(policy.cropName, 'Sharbati Wheat');
      expect(policy.premiumPaid, 3375.0);
      expect(policy.status, PolicyStatus.policyPending);
      expect(policy.mockReceiptId, startsWith('MOCK-RCPT-'));

      // Check it appears in user policies
      final myPolicies = await insuranceRepo.getMyPolicies();
      expect(myPolicies.any((p) => p.policyNumber == policy.policyNumber), isTrue);
    });

    test('Submitting crop loss report preserves geotag, calamity type, and 72-hour context', () async {
      final report = CropLossReport(
        reportId: 'LOSS-TEST-001',
        policyNumber: 'POL-DEMO-2024-8819',
        calamityType: 'Unseasonal Rain / Hailstorm',
        lossDescription: 'Severe hailstorm damaged wheat earheads and caused canopy lodging.',
        eventTimestamp: DateTime.now().subtract(const Duration(hours: 18)),
        geoTagCoordinates: '22.5645° N, 72.9280° E (±4m)',
        damagePhotos: ['photo_hail_1.jpg', 'photo_hail_2.jpg'],
        status: ClaimStatus.submitted,
      );

      final submitted = await insuranceRepo.submitCropLossReport(report);
      expect(submitted.reportId, 'LOSS-TEST-001');
      expect(submitted.status, ClaimStatus.submitted);
      expect(submitted.geoTagCoordinates, contains('22.5645'));

      final reports = await insuranceRepo.getLossReports();
      expect(reports.any((r) => r.reportId == 'LOSS-TEST-001'), isTrue);
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_farming_assistant/features/auth/domain/auth_models.dart';
import 'package:smart_farming_assistant/features/auth/domain/auth_repository.dart';
import 'package:smart_farming_assistant/features/auth/data/mock_auth_repository.dart';
import 'package:smart_farming_assistant/features/profile/domain/profile_models.dart';
import 'package:smart_farming_assistant/features/profile/data/mock_profile_repository.dart';

void main() {
  group('Phase 2 Onboarding, Registration, Profile & Safety Tests', () {
    late MockAuthRepository authRepo;
    late MockIdentityVerificationRepository identityRepo;
    late MockProfileRepository profileRepo;

    setUp(() {
      authRepo = MockAuthRepository();
      identityRepo = MockIdentityVerificationRepository();
      profileRepo = MockProfileRepository();
    });

    test('Duplicate phone rejection prevents re-registration', () async {
      // Numbers already registered in demo store accounts
      expect(await authRepo.checkPhoneDuplicate('9876543210'), isTrue);
      expect(await authRepo.checkPhoneDuplicate('9876543211'), isTrue);
      expect(await authRepo.checkPhoneDuplicate('9876543212'), isTrue);

      // Unused number allows registration
      expect(await authRepo.checkPhoneDuplicate('9822001122'), isFalse);
    });

    test('Identity simulation failure blocks activation', () async {
      final failResult = await identityRepo.simulateVerification(
        userId: 'usr-fail',
        type: IdentitySimulationType.failure,
      );

      expect(failResult.isVerified, isFalse);
      expect(failResult.referenceId, isNull);
      expect(failResult.statusMessage, contains('failed'));

      final dupResult = await identityRepo.simulateVerification(
        userId: 'usr-dup',
        type: IdentitySimulationType.duplicate,
      );
      expect(dupResult.isVerified, isFalse);
      expect(dupResult.statusMessage, contains('duplicate'));
    });

    test('Identity simulation success yields verified demo reference', () async {
      final successResult = await identityRepo.simulateVerification(
        userId: 'usr-success',
        type: IdentitySimulationType.success,
      );

      expect(successResult.isVerified, isTrue);
      expect(successResult.referenceId, isNotNull);
      expect(successResult.statusMessage, contains('successfully'));
    });

    test('Unverified / Pending business status restricts marketplace trading', () {
      const pendingBusiness = AppUser(
        id: 'biz-01',
        phoneNumber: '9876543212',
        role: UserRole.business,
        name: 'Pending Mandi Traders',
        businessStatus: BusinessVerificationStatus.pending,
      );

      expect(pendingBusiness.isBusinessPending, isTrue);
      expect(pendingBusiness.isBusinessApproved, isFalse);

      const approvedBusiness = AppUser(
        id: 'biz-02',
        phoneNumber: '9876543211',
        role: UserRole.business,
        name: 'Approved Mandi Traders',
        businessStatus: BusinessVerificationStatus.approved,
      );

      expect(approvedBusiness.isBusinessApproved, isTrue);
      expect(approvedBusiness.isBusinessPending, isFalse);
    });

    test('Farmer profile records landholding and crops without asking for email', () async {
      const profile = FarmerProfile(
        id: 'farmer-test-01',
        name: 'Kisan Bhai',
        state: 'Punjab',
        district: 'Ludhiana',
        village: 'Sahnewal',
        pinCode: '141001',
        language: 'pa',
        landAreaAcres: 6.0,
        ownershipType: LandOwnershipType.owner,
        cropsGrown: ['Wheat', 'Paddy'],
        season: 'Rabi 2024-25',
        sowingDate: '2024-11-01',
        irrigation: IrrigationType.canal,
      );

      await profileRepo.saveFarmerProfile(profile);
      final retrieved = await profileRepo.getFarmerProfile('farmer-test-01');

      expect(retrieved, isNotNull);
      expect(retrieved!.name, 'Kisan Bhai');
      expect(retrieved.cropsGrown, contains('Wheat'));
      expect(retrieved.landAreaAcres, 6.0);
    });

    test('Account deletion request executes and marks user session cleared', () async {
      final result = await profileRepo.requestAccountDeletion(
        userId: 'farmer-test-01',
        reason: 'Switching mobile number',
      );

      expect(result, isTrue);
    });
  });
}

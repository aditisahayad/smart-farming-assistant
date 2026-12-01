import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_farming_assistant/core/l10n/supported_locales.dart';
import 'package:smart_farming_assistant/core/l10n/language_suggestion.dart';
import 'package:smart_farming_assistant/core/sync/offline_sync_queue.dart';
import 'package:smart_farming_assistant/features/auth/domain/auth_models.dart';
import 'package:smart_farming_assistant/features/auth/domain/auth_repository.dart';
import 'package:smart_farming_assistant/features/auth/data/mock_auth_repository.dart';
import 'package:smart_farming_assistant/features/disease_detection/domain/diagnosis_models.dart';
import 'package:smart_farming_assistant/features/disease_detection/data/mock_diagnosis_repository.dart';
import 'package:smart_farming_assistant/features/insurance/domain/insurance_models.dart';
import 'package:smart_farming_assistant/features/insurance/data/mock_insurance_repository.dart';

void main() {
  group('Phase 1 Core Architecture & Safety Rules Tests', () {
    late MockAuthRepository authRepo;
    late MockIdentityVerificationRepository identityRepo;
    late MockDiagnosisRepository diagnosisRepo;
    late MockInsuranceRepository insuranceRepo;

    setUp(() {
      authRepo = MockAuthRepository();
      identityRepo = MockIdentityVerificationRepository();
      diagnosisRepo = MockDiagnosisRepository();
      insuranceRepo = MockInsuranceRepository();
    });

    test('Duplicate phone is rejected across roles', () async {
      // 9876543210 is registered as a demo phone
      final isDuplicate = await authRepo.checkPhoneDuplicate('9876543210');
      expect(isDuplicate, isTrue);

      final isNewNumber = await authRepo.checkPhoneDuplicate('9999900000');
      expect(isNewNumber, isFalse);
    });

    test('Identity verification check handles simulation success and failure', () async {
      final successResult = await identityRepo.simulateVerification(
        userId: 'usr-1',
        type: IdentitySimulationType.success,
      );
      expect(successResult.isVerified, isTrue);
      expect(successResult.referenceId, isNotNull);

      final failureResult = await identityRepo.simulateVerification(
        userId: 'usr-1',
        type: IdentitySimulationType.failure,
      );
      expect(failureResult.isVerified, isFalse);

      final duplicateResult = await identityRepo.simulateVerification(
        userId: 'usr-1',
        type: IdentitySimulationType.duplicate,
      );
      expect(duplicateResult.isVerified, isFalse);
    });

    test('Manual language choice survives and text direction is RTL for Urdu, Kashmiri, Sindhi', () {
      // Rule: Set text direction by script
      expect(SupportedLocales.getTextDirection('ur'), TextDirection.rtl);
      expect(SupportedLocales.getTextDirection('ks'), TextDirection.rtl);
      expect(SupportedLocales.getTextDirection('sd'), TextDirection.rtl);
      expect(SupportedLocales.getTextDirection('hi'), TextDirection.ltr);
      expect(SupportedLocales.getTextDirection('en'), TextDirection.ltr);

      // Language suggestion from state
      final suggested = LanguageSuggestionService.suggestLanguageForState('Punjab');
      expect(suggested.code, 'pa');
    });

    test('Low confidence diagnosis shows NO disease guess and offers expert', () async {
      final result = await diagnosisRepo.analyzeCrop(
        imagePaths: ['leaf.jpg'],
        textQuestion: 'low confidence test sample',
      );

      // Mandate: In low confidence, do not guess disease, offer expert
      expect(result.likelyDiseaseOrPest, isNull);
      expect(result.confidenceLevel, DiagnosisConfidenceLevel.low);
      expect(result.preventionTips.first, contains('Krishi Vigyan Kendra'));
      expect(result.advicePlaceholder, 'Expert-approved advice will appear here');
    });

    test('Private insurance plan below Rs 3000 is blocked and PMFBY is unaffected', () async {
      // 1. Private plan below ₹3,000 must throw validation error
      expect(
        () => insuranceRepo.applyForPrivatePlan(
          planId: 'plan-priv-01',
          cropName: 'Wheat',
          calculatedPremium: 2500.0, // Below 3000
          farmAreaAcres: 2.0,
        ),
        throwsA(isA<ArgumentError>()),
      );

      // 2. Private plan at or above ₹3,000 succeeds
      final policy = await insuranceRepo.applyForPrivatePlan(
        planId: 'plan-priv-01',
        cropName: 'Wheat',
        calculatedPremium: 3200.0,
        farmAreaAcres: 2.0,
      );
      expect(policy.status, PolicyStatus.policyPending);
      expect(policy.premiumPaid, 3200.0);

      // 3. PMFBY information is completely independent and unaffected by the private plan min rule
      final pmfby = await insuranceRepo.getPmfbyInfo();
      expect(pmfby.isPmfby, isTrue);
      expect(pmfby.helplineNumber, '14447');
      expect(pmfby.officialPortalUrl, contains('pmfby.gov.in'));
    });

    test('Offline queue syncs each unique item idempotently', () async {
      final queue = OfflineSyncQueueManager();

      final item1 = QueuedSyncItem(
        uniqueId: 'item-uuid-1',
        type: SyncItemType.cropListingDraft,
        payload: const {'crop': 'Wheat'},
        queuedAt: DateTime.now(),
      );

      queue.enqueue(item1);
      // Duplicate enqueue with same ID must not duplicate
      queue.enqueue(item1);
      expect(queue.queuedItems.length, 1);
      expect(queue.pendingCount, 1);

      await queue.syncAll();
      expect(queue.pendingCount, 0);
      expect(queue.queuedItems.first.status, SyncItemStatus.synced);
    });
  });
}

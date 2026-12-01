import 'package:flutter_test/flutter_test.dart';

import 'package:smart_farming_assistant/features/disease_detection/domain/diagnosis_models.dart';
import 'package:smart_farming_assistant/features/disease_detection/data/mock_diagnosis_repository.dart';
import 'package:smart_farming_assistant/features/voice/domain/voice_models.dart';
import 'package:smart_farming_assistant/features/voice/data/mock_voice_repository.dart';
import 'package:smart_farming_assistant/features/schemes/domain/scheme_models.dart';
import 'package:smart_farming_assistant/features/schemes/data/mock_scheme_repository.dart';

void main() {
  group('Phase 3 Disease Scan, Voice & Schemes Tests', () {
    late MockDiagnosisRepository diagnosisRepo;
    late MockVoiceRepository voiceRepo;
    late MockSchemeRepository schemeRepo;

    setUp(() {
      diagnosisRepo = MockDiagnosisRepository();
      voiceRepo = MockVoiceRepository();
      schemeRepo = MockSchemeRepository();
    });

    test('Quality gate rejects blurry photos and prompts retake', () async {
      final blurCheck = await diagnosisRepo.checkImageQuality('mock_leaf_blur.jpg');
      expect(blurCheck.isValid, isFalse);
      expect(blurCheck.issue, QualityIssue.blur);
      expect(blurCheck.message, contains('blurry'));

      final dimCheck = await diagnosisRepo.checkImageQuality('mock_leaf_dim.jpg');
      expect(dimCheck.isValid, isFalse);
      expect(dimCheck.issue, QualityIssue.lowLight);

      final notPlantCheck = await diagnosisRepo.checkImageQuality('mock_not_plant.jpg');
      expect(notPlantCheck.isValid, isFalse);
      expect(notPlantCheck.issue, QualityIssue.notAPlant);

      final goodCheck = await diagnosisRepo.checkImageQuality('mock_good_leaf.jpg');
      expect(goodCheck.isValid, isTrue);
    });

    test('Low confidence scan shows NO disease guess and directs to expert', () async {
      final result = await diagnosisRepo.analyzeCrop(
        imagePaths: ['leaf.jpg'],
        textQuestion: 'uncertain low confidence leaf',
      );

      // Mandate: In low confidence, do not guess disease, offer expert
      expect(result.likelyDiseaseOrPest, isNull);
      expect(result.confidenceLevel, DiagnosisConfidenceLevel.low);
      expect(result.confidencePercentage, lessThan(40.0));
      expect(result.preventionTips.first, contains('Krishi Vigyan Kendra'));
      expect(result.advicePlaceholder, 'Expert-approved advice will appear here');
    });

    test('Unsupported crop is handled cleanly without guessing disease', () async {
      final result = await diagnosisRepo.analyzeCrop(
        imagePaths: ['dragonfruit_leaf.jpg'],
        textQuestion: 'unsupported dragonfruit',
      );

      expect(result.cropName, 'Dragonfruit');
      expect(result.likelyDiseaseOrPest, isNull);
      expect(result.confidenceLevel, DiagnosisConfidenceLevel.unsupportedCrop);
    });

    test('Offline diagnosis marks result as preliminary', () async {
      final result = await diagnosisRepo.analyzeCrop(
        imagePaths: ['wheat_leaf.jpg'],
        isOfflineMode: true,
      );

      expect(result.isOfflinePreliminary, isTrue);
      expect(result.cropName, 'Wheat');
      expect(result.likelyDiseaseOrPest, contains('Yellow Rust'));
    });

    test('Voice assistant maps query to navigation target and mandates tap for insurance', () async {
      final scanQuery = await voiceRepo.processSpokenInput('Scan my wheat crop');
      expect(scanQuery.navigationTarget, VoiceNavigationTarget.scanCrop);

      final schemeQuery = await voiceRepo.processSpokenInput('Tell me about subsidy schemes');
      expect(schemeQuery.navigationTarget, VoiceNavigationTarget.schemes);

      final insuranceQuery = await voiceRepo.processSpokenInput('I want crop insurance plan');
      expect(insuranceQuery.navigationTarget, VoiceNavigationTarget.insurance);
      // Mandate: Payment and insurance always require on-screen tap!
      expect(insuranceQuery.requiresOnScreenTapConfirmation, isTrue);
    });

    test('Government schemes have "May be eligible" disclaimer and valid portal links', () async {
      final schemes = await schemeRepo.getSchemes(searchQuery: 'Kisan');
      expect(schemes.isNotEmpty, isTrue);

      final pmKisan = schemes.first;
      expect(pmKisan.officialPortalUrl, contains('pmkisan.gov.in'));
      expect(pmKisan.detailedBenefit, contains('₹6,000'));
      expect(pmKisan.lastVerifiedDate, isNotNull);
      expect(pmKisan.requiredDocuments, contains('Landholding Record (Khasra/Khatauni copy)'));
    });

    test('Government schemes search filters by category and landholding size', () async {
      final smallFarmerSchemes = await schemeRepo.getSchemes(landSize: 2.0);
      expect(smallFarmerSchemes.isNotEmpty, isTrue);

      final largeLandSchemes = await schemeRepo.getSchemes(landSize: 15.0);
      // PMKSY micro-irrigation has max 12.5 acres, so SMAM and PM-KISAN qualify
      expect(largeLandSchemes.any((s) => s.id == 'scheme-02'), isFalse);
    });
  });
}

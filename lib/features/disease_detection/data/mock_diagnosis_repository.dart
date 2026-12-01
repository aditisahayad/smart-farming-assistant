import '../domain/diagnosis_models.dart';

class MockDiagnosisRepository implements DiagnosisRepository {
  final List<DiagnosisRecord> _history = [
    DiagnosisRecord(
      id: 'diag-101',
      cropName: 'Tomato',
      likelyDiseaseOrPest: 'Early Blight (Alternaria solani) - DEMO',
      confidencePercentage: 88.5,
      confidenceLevel: DiagnosisConfidenceLevel.high,
      severity: 'Moderate',
      symptoms: [
        'Dark concentric rings on lower leaves',
        'Yellowing surrounding target-like spots',
        'Stem lesions near soil line',
      ],
      preventionTips: [
        'Ensure proper spacing for air circulation',
        'Avoid overhead watering on foliage',
        'Rotate crops with non-solanaceous crops next season',
      ],
      photoPaths: ['mock_assets/tomato_leaf.jpg'],
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      consentForModelTraining: true,
    ),
  ];

  @override
  Future<QualityCheckResult> checkImageQuality(String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Simulate image quality gate
    if (imagePath.contains('blur')) {
      return const QualityCheckResult(
        isValid: false,
        issue: QualityIssue.blur,
        message: 'Image is too blurry. Please retake steady photo.',
      );
    }
    if (imagePath.contains('dim')) {
      return const QualityCheckResult(
        isValid: false,
        issue: QualityIssue.lowLight,
        message: 'Lighting is too dim. Please use torch or sunlight.',
      );
    }
    if (imagePath.contains('car') || imagePath.contains('not_plant')) {
      return const QualityCheckResult(
        isValid: false,
        issue: QualityIssue.notAPlant,
        message: 'No plant detected. Please frame crop leaves clearly.',
      );
    }
    return QualityCheckResult.pass();
  }

  @override
  Future<DiagnosisRecord> analyzeCrop({
    required List<String> imagePaths,
    String? voiceQuestion,
    String? textQuestion,
    bool isOfflineMode = false,
    bool consentForTraining = false,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    // Handle special demo scenarios triggered by user question/keywords
    final question = (textQuestion ?? voiceQuestion ?? '').toLowerCase();

    if (question.contains('low') || question.contains('uncertain')) {
      // Mandate: low confidence shows NO disease guess, offers expert
      final record = DiagnosisRecord(
        id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
        cropName: 'Paddy',
        likelyDiseaseOrPest: null, // No disease guess!
        confidencePercentage: 38.0,
        confidenceLevel: DiagnosisConfidenceLevel.low,
        severity: 'Undetermined',
        symptoms: ['Discoloration noticed on leaf tip'],
        preventionTips: ['Consult local Krishi Vigyan Kendra specialist.'],
        photoPaths: imagePaths,
        timestamp: DateTime.now(),
        isOfflinePreliminary: isOfflineMode,
        consentForModelTraining: consentForTraining,
      );
      _history.insert(0, record);
      return record;
    }

    if (question.contains('dragonfruit') || question.contains('unsupported')) {
      final record = DiagnosisRecord(
        id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
        cropName: 'Dragonfruit',
        likelyDiseaseOrPest: null,
        confidencePercentage: 0.0,
        confidenceLevel: DiagnosisConfidenceLevel.unsupportedCrop,
        severity: 'N/A',
        symptoms: [],
        preventionTips: [],
        photoPaths: imagePaths,
        timestamp: DateTime.now(),
        isOfflinePreliminary: isOfflineMode,
        consentForModelTraining: consentForTraining,
      );
      _history.insert(0, record);
      return record;
    }

    final record = DiagnosisRecord(
      id: 'diag-${DateTime.now().millisecondsSinceEpoch}',
      cropName: 'Wheat',
      likelyDiseaseOrPest: 'Yellow Rust (Puccinia striiformis) - DEMO',
      confidencePercentage: isOfflineMode ? 74.0 : 92.4,
      confidenceLevel: DiagnosisConfidenceLevel.high,
      severity: 'Mild to Moderate',
      symptoms: [
        'Yellow stripes of pustules on leaf blades',
        'Stunted growth in affected clusters',
      ],
      preventionTips: [
        'Plant certified rust-resistant wheat varieties',
        'Monitor fields regularly during cool, humid spells',
      ],
      photoPaths: imagePaths,
      timestamp: DateTime.now(),
      isOfflinePreliminary: isOfflineMode,
      consentForModelTraining: consentForTraining,
    );
    _history.insert(0, record);
    return record;
  }

  @override
  Future<List<DiagnosisRecord>> getHistory() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return List.unmodifiable(_history);
  }

  @override
  Future<void> saveRecord(DiagnosisRecord record) async {
    if (!_history.any((r) => r.id == record.id)) {
      _history.insert(0, record);
    }
  }
}

enum QualityIssue { none, blur, lowLight, notAPlant }

enum DiagnosisConfidenceLevel { high, medium, low, unsupportedCrop }

class QualityCheckResult {
  final bool isValid;
  final QualityIssue issue;
  final String message;

  const QualityCheckResult({
    required this.isValid,
    required this.issue,
    required this.message,
  });

  factory QualityCheckResult.pass() => const QualityCheckResult(
        isValid: true,
        issue: QualityIssue.none,
        message: 'Photo quality is good.',
      );
}

class DiagnosisRecord {
  final String id;
  final String cropName;
  final String? likelyDiseaseOrPest;
  final double confidencePercentage;
  final DiagnosisConfidenceLevel confidenceLevel;
  final String severity; // Mild, Moderate, Severe
  final List<String> symptoms;
  final List<String> preventionTips;
  final String advicePlaceholder;
  final List<String> photoPaths;
  final DateTime timestamp;
  final bool isOfflinePreliminary;
  final bool consentForModelTraining;

  const DiagnosisRecord({
    required this.id,
    required this.cropName,
    this.likelyDiseaseOrPest,
    required this.confidencePercentage,
    required this.confidenceLevel,
    required this.severity,
    required this.symptoms,
    required this.preventionTips,
    this.advicePlaceholder = 'Expert-approved advice will appear here',
    required this.photoPaths,
    required this.timestamp,
    this.isOfflinePreliminary = false,
    this.consentForModelTraining = false,
  });
}

abstract class DiagnosisRepository {
  Future<QualityCheckResult> checkImageQuality(String imagePath);
  Future<DiagnosisRecord> analyzeCrop({
    required List<String> imagePaths,
    String? voiceQuestion,
    String? textQuestion,
    bool isOfflineMode = false,
    bool consentForTraining = false,
  });
  Future<List<DiagnosisRecord>> getHistory();
  Future<void> saveRecord(DiagnosisRecord record);
}

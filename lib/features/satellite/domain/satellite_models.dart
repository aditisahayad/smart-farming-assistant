class GeoPoint {
  final double latitude;
  final double longitude;

  const GeoPoint(this.latitude, this.longitude);
}

class FarmBoundary {
  final String farmId;
  final String farmName;
  final List<GeoPoint> polygonPoints;
  final double calculatedAreaAcres;

  const FarmBoundary({
    required this.farmId,
    required this.farmName,
    required this.polygonPoints,
    required this.calculatedAreaAcres,
  });
}

class NdviTrendPoint {
  final DateTime date;
  final double ndviValue; // 0.0 to 1.0 (Healthy green foliage is ~0.6 to 0.85)
  final String vegetationHealthClass; // Vigorous, Normal, Moderate, Stressed
  final bool isCloudCovered;

  const NdviTrendPoint({
    required this.date,
    required this.ndviValue,
    required this.vegetationHealthClass,
    this.isCloudCovered = false,
  });
}

class SatelliteObservationData {
  final String farmId;
  final String intendedDataSource; // "ISRO VEDAS / Bhuvan Open Data (Intended Source)"
  final DateTime observationDate;
  final double currentNdviValue;
  final String vegetationHealthSummary;
  final List<NdviTrendPoint> weeklyHistory;
  final bool hasCloudGapWarning;
  final bool hasSmallFieldResolutionWarning;
  final bool isCachedOffline;

  const SatelliteObservationData({
    required this.farmId,
    this.intendedDataSource = 'ISRO VEDAS / Bhuvan Open Data (Intended Source - DEMO)',
    required this.observationDate,
    required this.currentNdviValue,
    required this.vegetationHealthSummary,
    required this.weeklyHistory,
    this.hasCloudGapWarning = false,
    this.hasSmallFieldResolutionWarning = false,
    this.isCachedOffline = false,
  });
}

abstract class SatelliteRepository {
  Future<FarmBoundary?> getFarmBoundary(String farmId);
  Future<void> saveFarmBoundary(FarmBoundary boundary);
  Future<SatelliteObservationData> getVegetationNdviData(String farmId);
}

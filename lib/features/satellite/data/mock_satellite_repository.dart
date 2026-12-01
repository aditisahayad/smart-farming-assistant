import '../domain/satellite_models.dart';

class MockSatelliteRepository implements SatelliteRepository {
  FarmBoundary? _storedBoundary = const FarmBoundary(
    farmId: 'farm-patel-01',
    farmName: 'Mogri North Field (Plot 14)',
    polygonPoints: [
      GeoPoint(22.5645, 72.9280),
      GeoPoint(22.5658, 72.9305),
      GeoPoint(22.5630, 72.9312),
      GeoPoint(22.5622, 72.9288),
    ],
    calculatedAreaAcres: 4.5,
  );

  @override
  Future<FarmBoundary?> getFarmBoundary(String farmId) async {
    await Future.delayed(const Duration(milliseconds: 250));
    return _storedBoundary;
  }

  @override
  Future<void> saveFarmBoundary(FarmBoundary boundary) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _storedBoundary = boundary;
  }

  @override
  Future<SatelliteObservationData> getVegetationNdviData(String farmId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return SatelliteObservationData(
      farmId: farmId,
      intendedDataSource: 'ISRO VEDAS / Bhuvan Open Data (Intended Source - DEMO)',
      observationDate: DateTime.now().subtract(const Duration(days: 1)),
      currentNdviValue: 0.72,
      vegetationHealthSummary: 'Vigorous Vegetative Vigor (Foliage density in top 80%)',
      hasCloudGapWarning: false,
      hasSmallFieldResolutionWarning: false,
      isCachedOffline: false,
      weeklyHistory: [
        NdviTrendPoint(
          date: DateTime.now().subtract(const Duration(days: 28)),
          ndviValue: 0.35,
          vegetationHealthClass: 'Early Emergence',
        ),
        NdviTrendPoint(
          date: DateTime.now().subtract(const Duration(days: 21)),
          ndviValue: 0.48,
          vegetationHealthClass: 'Moderate Growth',
        ),
        NdviTrendPoint(
          date: DateTime.now().subtract(const Duration(days: 14)),
          ndviValue: 0.61,
          vegetationHealthClass: 'Normal Healthy Canopy',
        ),
        NdviTrendPoint(
          date: DateTime.now().subtract(const Duration(days: 7)),
          ndviValue: 0.69,
          vegetationHealthClass: 'Vigorous Foliage',
        ),
        NdviTrendPoint(
          date: DateTime.now().subtract(const Duration(days: 1)),
          ndviValue: 0.72,
          vegetationHealthClass: 'Vigorous Vegetative Vigor',
        ),
      ],
    );
  }
}

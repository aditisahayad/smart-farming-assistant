class GovtScheme {
  final String id;
  final String title;
  final String ministryOrDepartment;
  final String state; // 'Central' or specific state name
  final String shortSummary;
  final String detailedBenefit;
  final List<String> eligibilityCriteria;
  final List<String> requiredDocuments;
  final String applicationDeadline;
  final String officialPortalUrl;
  final String officialSourceName;
  final DateTime lastVerifiedDate;
  final bool isSaved;
  final double maxLandSizeAcres;
  final List<String> applicableFarmerCategories; // Small & Marginal, Women, SC/ST, General

  const GovtScheme({
    required this.id,
    required this.title,
    required this.ministryOrDepartment,
    required this.state,
    required this.shortSummary,
    required this.detailedBenefit,
    required this.eligibilityCriteria,
    required this.requiredDocuments,
    required this.applicationDeadline,
    required this.officialPortalUrl,
    required this.officialSourceName,
    required this.lastVerifiedDate,
    this.isSaved = false,
    this.maxLandSizeAcres = 50.0,
    required this.applicableFarmerCategories,
  });

  GovtScheme copyWith({bool? isSaved}) {
    return GovtScheme(
      id: id,
      title: title,
      ministryOrDepartment: ministryOrDepartment,
      state: state,
      shortSummary: shortSummary,
      detailedBenefit: detailedBenefit,
      eligibilityCriteria: eligibilityCriteria,
      requiredDocuments: requiredDocuments,
      applicationDeadline: applicationDeadline,
      officialPortalUrl: officialPortalUrl,
      officialSourceName: officialSourceName,
      lastVerifiedDate: lastVerifiedDate,
      isSaved: isSaved ?? this.isSaved,
      maxLandSizeAcres: maxLandSizeAcres,
      applicableFarmerCategories: applicableFarmerCategories,
    );
  }
}

abstract class SchemeRepository {
  Future<List<GovtScheme>> getSchemes({
    String? state,
    String? crop,
    double? landSize,
    String? category,
    String? searchQuery,
  });
  Future<GovtScheme?> getSchemeById(String id);
  Future<void> toggleSaveScheme(String schemeId);
  Future<DateTime> getLastSyncDate();
}

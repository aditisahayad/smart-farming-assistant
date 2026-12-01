enum InsurancePlanType { pmfbyGovernment, privatePartnerMock }

enum PolicyStatus {
  paymentFailed,
  refundPending,
  policyPending,
  activeDemo,
}

enum ClaimStatus { submitted, underReview, approvedDemo, rejectedDemo }

class InsurancePlan {
  final String id;
  final String planName;
  final String insurerName; // Must be fictional for private plans
  final InsurancePlanType planType;
  final double premiumAmount;
  final double sumInsured;
  final List<String> coveredRisks;
  final List<String> exclusions;
  final String enrollmentDeadline;
  final String claimProcessSummary;
  final String? officialPortalUrl;
  final String? helplineNumber;

  const InsurancePlan({
    required this.id,
    required this.planName,
    required this.insurerName,
    required this.planType,
    required this.premiumAmount,
    required this.sumInsured,
    required this.coveredRisks,
    required this.exclusions,
    required this.enrollmentDeadline,
    required this.claimProcessSummary,
    this.officialPortalUrl,
    this.helplineNumber,
  });

  bool get isPmfby => planType == InsurancePlanType.pmfbyGovernment;
  bool get isPrivate => planType == InsurancePlanType.privatePartnerMock;
}

class UserPolicy {
  final String policyNumber;
  final String planId;
  final String planName;
  final String cropName;
  final double premiumPaid;
  final double sumInsured;
  final PolicyStatus status;
  final DateTime purchaseDate;
  final String mockReceiptId;

  const UserPolicy({
    required this.policyNumber,
    required this.planId,
    required this.planName,
    required this.cropName,
    required this.premiumPaid,
    required this.sumInsured,
    required this.status,
    required this.purchaseDate,
    required this.mockReceiptId,
  });
}

class CropLossReport {
  final String reportId;
  final String policyNumber;
  final String calamityType; // Drought, Unseasonal Hailstorm, Flood, Pest Outbreak
  final String lossDescription;
  final DateTime eventTimestamp;
  final String geoTagCoordinates;
  final List<String> damagePhotos;
  final ClaimStatus status;

  const CropLossReport({
    required this.reportId,
    required this.policyNumber,
    required this.calamityType,
    required this.lossDescription,
    required this.eventTimestamp,
    required this.geoTagCoordinates,
    required this.damagePhotos,
    required this.status,
  });
}

abstract class InsuranceRepository {
  // Configurable minimum premium for private plans: ₹3,000
  static const double privatePlanMinPremium = 3000.0;
  static const String pmfbyOfficialHelpline = '14447';

  Future<InsurancePlan> getPmfbyInfo();
  Future<List<InsurancePlan>> getPrivatePartnerPlans();
  Future<UserPolicy> applyForPrivatePlan({
    required String planId,
    required String cropName,
    required double calculatedPremium,
    required double farmAreaAcres,
  });
  Future<List<UserPolicy>> getMyPolicies();
  Future<CropLossReport> submitCropLossReport(CropLossReport report);
  Future<List<CropLossReport>> getLossReports();
}

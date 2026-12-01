import '../domain/insurance_models.dart';

class MockInsuranceRepository implements InsuranceRepository {
  final List<UserPolicy> _policies = [
    UserPolicy(
      policyNumber: 'POL-DEMO-2024-8819',
      planId: 'plan-priv-01',
      planName: 'Kisan Weather Index Shield (DEMO)',
      cropName: 'Sharbati Wheat',
      premiumPaid: 3600.0,
      sumInsured: 75000.0,
      status: PolicyStatus.activeDemo,
      purchaseDate: DateTime.now().subtract(const Duration(days: 15)),
      mockReceiptId: 'MOCK-RCPT-4401',
    ),
  ];

  final List<CropLossReport> _lossReports = [];

  @override
  Future<InsurancePlan> getPmfbyInfo() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return const InsurancePlan(
      id: 'pmfby-official',
      planName: 'Pradhan Mantri Fasal Bima Yojana (PMFBY)',
      insurerName: 'Ministry of Agriculture & Farmers Welfare, Govt of India',
      planType: InsurancePlanType.pmfbyGovernment,
      // PMFBY does not have private plan min premium, farmer pays only 1.5% - 2%
      premiumAmount: 0.0, // Subsidized rate based on crop & district scale of finance
      sumInsured: 50000.0,
      coveredRisks: [
        'Prevented sowing / planting risk',
        'Standing crop loss (drought, flood, pest, hailstorm)',
        'Post-harvest losses up to 14 days after cutting',
        'Localized localized calamities (landslide, cloudburst)',
      ],
      exclusions: [
        'War, nuclear risks, malicious damage, theft',
        'Cattle grazing damage',
      ],
      enrollmentDeadline: '31st December for Rabi crops / 31st July for Kharif',
      claimProcessSummary:
          'Intimate loss within 72 hours via Crop Insurance App, call 14447, or visit local bank branch.',
      officialPortalUrl: 'https://pmfby.gov.in',
      helplineNumber: InsuranceRepository.pmfbyOfficialHelpline,
    );
  }

  @override
  Future<List<InsurancePlan>> getPrivatePartnerPlans() async {
    await Future.delayed(const Duration(milliseconds: 250));
    return const [
      InsurancePlan(
        id: 'plan-priv-01',
        planName: 'Kisan Weather Index Shield (DEMO)',
        insurerName: 'Suraksha General Insurance Ltd (Fictional Partner)',
        planType: InsurancePlanType.privatePartnerMock,
        premiumAmount: 3200.0, // Above minimum Rs 3000
        sumInsured: 65000.0,
        coveredRisks: [
          'Deficit rainfall during vegetative stage',
          'Excess continuous rain during flowering',
          'Temperature spikes above 38°C during grain filling',
        ],
        exclusions: ['Human negligence', 'Unregistered land plots'],
        enrollmentDeadline: '15th December 2024',
        claimProcessSummary:
          'Automated satellite and weather-station trigger settlement within 10 days.',
      ),
      InsurancePlan(
        id: 'plan-priv-02',
        planName: 'High-Value Horticulture Crop Protection (DEMO)',
        insurerName: 'Gramin Raksha Insurance Co (Fictional Partner)',
        planType: InsurancePlanType.privatePartnerMock,
        premiumAmount: 4500.0,
        sumInsured: 120000.0,
        coveredRisks: [
          'Hailstorm damage to fruit blossoms',
          'Sudden frost / sub-zero cold waves',
          'Cyclone wind speeds exceeding 60 km/h',
        ],
        exclusions: ['Routine fungal infections manageable by sprays'],
        enrollmentDeadline: '30th December 2024',
        claimProcessSummary:
          'Surveyor inspection assisted by drone geotag within 48 hours.',
      ),
    ];
  }

  @override
  Future<UserPolicy> applyForPrivatePlan({
    required String planId,
    required String cropName,
    required double calculatedPremium,
    required double farmAreaAcres,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Mandate: Fictional private plans have a configurable minimum premium of Rs 3000
    if (calculatedPremium < InsuranceRepository.privatePlanMinPremium) {
      throw ArgumentError(
        'Private partner insurance requires a minimum premium of ₹${InsuranceRepository.privatePlanMinPremium.toInt()}.',
      );
    }

    final policy = UserPolicy(
      policyNumber: 'POL-DEMO-${DateTime.now().millisecondsSinceEpoch.toString().substring(6)}',
      planId: planId,
      planName: 'Kisan Weather Shield (DEMO)',
      cropName: cropName,
      premiumPaid: calculatedPremium,
      sumInsured: farmAreaAcres * 30000.0,
      status: PolicyStatus.policyPending, // Starts as pending; payment alone never means active cover
      purchaseDate: DateTime.now(),
      mockReceiptId: 'MOCK-RCPT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    _policies.insert(0, policy);
    return policy;
  }

  @override
  Future<List<UserPolicy>> getMyPolicies() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_policies);
  }

  @override
  Future<CropLossReport> submitCropLossReport(CropLossReport report) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _lossReports.insert(0, report);
    return report;
  }

  @override
  Future<List<CropLossReport>> getLossReports() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_lossReports);
  }
}

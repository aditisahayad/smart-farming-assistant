import '../domain/scheme_models.dart';

class MockSchemeRepository implements SchemeRepository {
  DateTime _lastSyncDate = DateTime.now().subtract(const Duration(hours: 4));

  final List<GovtScheme> _schemes = [
    GovtScheme(
      id: 'scheme-01',
      title: 'PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)',
      ministryOrDepartment: 'Ministry of Agriculture & Farmers Welfare',
      state: 'Central',
      shortSummary: 'Financial benefit of ₹6,000 per year in 3 equal installments.',
      detailedBenefit:
          'Eligible farmer families receive direct income support of ₹2,000 every 4 months directly into their verified bank accounts.',
      eligibilityCriteria: [
        'Small and marginal landholder farmer families',
        'Valid landownership records registered in state revenue portals',
        'Institutional landholders and income-tax payers excluded',
      ],
      requiredDocuments: [
        'Landholding Record (Khasra/Khatauni copy)',
        'Active Bank Passbook copy',
        'Self-declaration certificate',
      ],
      applicationDeadline: 'Open enrollment throughout year',
      officialPortalUrl: 'https://pmkisan.gov.in',
      officialSourceName: 'Department of Agriculture and Farmers Welfare (DA&FW)',
      lastVerifiedDate: DateTime(2024, 11, 1),
      maxLandSizeAcres: 100.0,
      applicableFarmerCategories: ['Small & Marginal', 'General', 'Women', 'SC/ST'],
    ),
    GovtScheme(
      id: 'scheme-02',
      title: 'Pradhan Mantri Krishi Sinchayee Yojana (Micro Irrigation)',
      ministryOrDepartment: 'Department of Agriculture & Farmers Welfare',
      state: 'Central',
      shortSummary: 'Up to 55% subsidy on Drip and Sprinkler irrigation systems.',
      detailedBenefit:
          'Financial assistance up to 55% for small/marginal farmers and 45% for other farmers for installing water-saving micro-irrigation equipment.',
      eligibilityCriteria: [
        'Farmers with assured irrigation source (borewell/canal/pond)',
        'Land area from 0.5 acre to 12.5 acres',
        'Must not have received micro-irrigation subsidy in past 7 years',
      ],
      requiredDocuments: [
        'Land 7/12 & 8A extract or State land passbook',
        'Water source test/electricity bill of pump',
        'Quotation from empanelled micro-irrigation vendor',
      ],
      applicationDeadline: '31st March 2025',
      officialPortalUrl: 'https://pmksy.gov.in',
      officialSourceName: 'PMKSY Official Portal',
      lastVerifiedDate: DateTime(2024, 10, 20),
      maxLandSizeAcres: 12.5,
      applicableFarmerCategories: ['Small & Marginal', 'General', 'Women', 'SC/ST'],
    ),
    GovtScheme(
      id: 'scheme-03',
      title: 'Sub-Mission on Agricultural Mechanization (SMAM)',
      ministryOrDepartment: 'Ministry of Agriculture & Farmers Welfare',
      state: 'Central',
      shortSummary: '40% to 50% subsidy on procurement of farm equipment and tractors.',
      detailedBenefit:
          'Financial subsidy to promote farm mechanization among smallholder farmers, custom hiring centers, and women self-help groups.',
      eligibilityCriteria: [
        'Priority to SC/ST, small/marginal and women farmers',
        'Farmer must not have availed tractor subsidy in last 5 years',
      ],
      requiredDocuments: [
        'Land records showing agricultural cultivation',
        'Bank account details and vendor proforma invoice',
      ],
      applicationDeadline: '15th February 2025',
      officialPortalUrl: 'https://agrimachinery.nic.in',
      officialSourceName: 'Agricultural Mechanization Portal (SMAM)',
      lastVerifiedDate: DateTime(2024, 10, 15),
      maxLandSizeAcres: 25.0,
      applicableFarmerCategories: ['Small & Marginal', 'Women', 'SC/ST'],
    ),
  ];

  @override
  Future<List<GovtScheme>> getSchemes({
    String? state,
    String? crop,
    double? landSize,
    String? category,
    String? searchQuery,
  }) async {
    await Future.delayed(const Duration(milliseconds: 350));
    var results = List<GovtScheme>.from(_schemes);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      results = results.where((s) =>
          s.title.toLowerCase().contains(q) ||
          s.shortSummary.toLowerCase().contains(q)).toList();
    }

    if (landSize != null && landSize > 0) {
      results = results.where((s) => s.maxLandSizeAcres >= landSize).toList();
    }

    return results;
  }

  @override
  Future<GovtScheme?> getSchemeById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _schemes.firstWhere((s) => s.id == id);
  }

  @override
  Future<void> toggleSaveScheme(String schemeId) async {
    final index = _schemes.indexWhere((s) => s.id == schemeId);
    if (index != -1) {
      _schemes[index] = _schemes[index].copyWith(
        isSaved: !_schemes[index].isSaved,
      );
    }
  }

  @override
  Future<DateTime> getLastSyncDate() async {
    return _lastSyncDate;
  }
}

import '../domain/profile_models.dart';

class MockProfileRepository implements ProfileRepository {
  FarmerProfile? _farmerProfile = const FarmerProfile(
    id: 'demo-farmer-01',
    name: 'Ramesh Patel',
    state: 'Gujarat',
    district: 'Anand',
    village: 'Mogri',
    pinCode: '388345',
    language: 'gu',
    landAreaAcres: 4.5,
    ownershipType: LandOwnershipType.owner,
    cropsGrown: ['Wheat', 'Cotton', 'Castor'],
    season: 'Rabi 2024-25',
    sowingDate: '2024-11-15',
    irrigation: IrrigationType.drip,
    optionalFarmGeoLocation: '22.5645, 72.9289',
  );

  BusinessProfile? _businessProfile = const BusinessProfile(
    id: 'demo-biz-01',
    contactPersonName: 'Sunil Deshmukh',
    designation: 'Procurement Head',
    personalEmail: 'sunil.deshmukh@mockmail.com',
    companyEmail: 'procure@kisanagrotraders.mock',
    legalEntityName: 'Kisan Agro Traders Pvt Ltd (DEMO)',
    tradeName: 'Kisan Agro Traders',
    businessType: BusinessType.privateLimited,
    panNumber: 'ABCDE1234F',
    gstinNumber: '27ABCDE1234F1Z5',
    registrationNumber: 'U01111MH2020PTC123456',
    registeredAddress: 'Plot 42, MIDC Ambad, Nashik, Maharashtra',
    warehouseAddress: 'Survey 108, Pimpalgaon Mandi Road, Nashik, Maharashtra',
    targetCrops: ['Wheat', 'Onion', 'Soybean', 'Cotton'],
    annualProcurementTargetQuintals: 5000,
    procurementRegions: ['Nashik', 'Ahmednagar', 'Anand', 'Indore'],
    authorizationLetterDocName: 'auth_board_resolution_mock.pdf',
  );

  @override
  Future<FarmerProfile?> getFarmerProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _farmerProfile;
  }

  @override
  Future<void> saveFarmerProfile(FarmerProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _farmerProfile = profile;
  }

  @override
  Future<BusinessProfile?> getBusinessProfile(String userId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _businessProfile;
  }

  @override
  Future<void> saveBusinessProfile(BusinessProfile profile) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _businessProfile = profile;
  }

  @override
  Future<bool> requestAccountDeletion({
    required String userId,
    required String reason,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Simulated successful deletion initiation
    return true;
  }
}

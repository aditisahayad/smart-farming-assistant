enum LandOwnershipType { owner, tenant, sharecropper }

enum IrrigationType { canal, borewell, drip, rainfed, sprinkler }

enum BusinessType { privateLimited, partnership, proprietorship, fpo, cooperative }

class FarmerProfile {
  final String id;
  final String name;
  final String state;
  final String district;
  final String village;
  final String pinCode;
  final String language;
  final double landAreaAcres;
  final LandOwnershipType ownershipType;
  final List<String> cropsGrown;
  final String season;
  final String sowingDate;
  final IrrigationType irrigation;
  final String? optionalFarmGeoLocation;

  const FarmerProfile({
    required this.id,
    required this.name,
    required this.state,
    required this.district,
    required this.village,
    required this.pinCode,
    required this.language,
    required this.landAreaAcres,
    required this.ownershipType,
    required this.cropsGrown,
    required this.season,
    required this.sowingDate,
    required this.irrigation,
    this.optionalFarmGeoLocation,
  });
}

class BusinessProfile {
  final String id;
  final String contactPersonName;
  final String designation;
  final String personalEmail;
  final String companyEmail;
  final String legalEntityName;
  final String tradeName;
  final BusinessType businessType;
  final String panNumber;
  final String? gstinNumber;
  final String? gstinExemptionReason;
  final String? registrationNumber; // CIN/LLPIN/Udyam
  final String registeredAddress;
  final String warehouseAddress;
  final List<String> targetCrops;
  final double annualProcurementTargetQuintals;
  final List<String> procurementRegions;
  final String authorizationLetterDocName;

  const BusinessProfile({
    required this.id,
    required this.contactPersonName,
    required this.designation,
    required this.personalEmail,
    required this.companyEmail,
    required this.legalEntityName,
    required this.tradeName,
    required this.businessType,
    required this.panNumber,
    this.gstinNumber,
    this.gstinExemptionReason,
    this.registrationNumber,
    required this.registeredAddress,
    required this.warehouseAddress,
    required this.targetCrops,
    required this.annualProcurementTargetQuintals,
    required this.procurementRegions,
    required this.authorizationLetterDocName,
  });
}

abstract class ProfileRepository {
  Future<FarmerProfile?> getFarmerProfile(String userId);
  Future<void> saveFarmerProfile(FarmerProfile profile);
  Future<BusinessProfile?> getBusinessProfile(String userId);
  Future<void> saveBusinessProfile(BusinessProfile profile);
  Future<bool> requestAccountDeletion({required String userId, required String reason});
}

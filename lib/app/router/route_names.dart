class RouteNames {
  RouteNames._();

  // Root & Onboarding
  static const String splash = '/';
  static const String locationOnboarding = '/onboarding/location';
  static const String languagePicker = '/onboarding/language';
  static const String roleSelection = '/onboarding/role';
  static const String privacyConsent = '/onboarding/consent';

  // Auth & Identity Verification
  static const String phoneAuth = '/auth/phone';
  static const String identityCheck = '/auth/identity-check';
  static const String farmerProfileSetup = '/auth/farmer-profile-setup';
  static const String businessProfileSetup = '/auth/business-profile-setup';
  static const String businessVerificationStatus = '/auth/business-verification';
  static const String login = '/auth/login';

  // Farmer Bottom Navigation Shell
  static const String farmerHome = '/farmer/home';
  static const String farmerMyCrops = '/farmer/my-crops';
  static const String farmerMarket = '/farmer/market';
  static const String farmerMessages = '/farmer/messages';
  static const String farmerProfile = '/farmer/profile';

  // Business Bottom Navigation Shell
  static const String businessHome = '/business/home';
  static const String businessFindCrops = '/business/find-crops';
  static const String businessOrders = '/business/orders';
  static const String businessMessages = '/business/messages';
  static const String businessProfile = '/business/profile';

  // Shared Feature Routes
  static const String scanCrop = '/scan';
  static const String scanResult = '/scan/result';
  static const String scanHistory = '/scan/history';
  static const String voiceAssistant = '/voice';
  static const String schemesList = '/schemes';
  static const String schemeDetail = '/schemes/:id';
  static const String createListing = '/market/create-listing';
  static const String listingDetail = '/market/listing/:id';
  static const String chatDetail = '/chat/:threadId';
  static const String activeCall = '/call/:callId';
  static const String insuranceHome = '/insurance';
  static const String insuranceApply = '/insurance/apply/:planId';
  static const String cropLossReport = '/insurance/report-loss';
  static const String farmBoundaryMap = '/satellite/farm-map';
  static const String offlinePacks = '/settings/offline-packs';
  static const String consentHistory = '/settings/consent-history';
  static const String deleteAccount = '/settings/delete-account';
}

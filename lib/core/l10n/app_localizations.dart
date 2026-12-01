import 'package:flutter/material.dart';
import 'supported_locales.dart';

/// Comprehensive localization system for Smart Farming Assistant.
/// Complete support for English (en) and Hindi (hi).
/// All other 21 Indian languages seamlessly fall back to English with clear 'translation pending' marking.
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  bool get isHindi => locale.languageCode == 'hi';
  bool get isEnglish => locale.languageCode == 'en';
  bool get isTranslationPending => !isHindi && !isEnglish;

  String _t(String en, String hi) {
    if (isHindi) return hi;
    if (isTranslationPending) return '$en [translation pending]';
    return en;
  }

  // General & App Titles
  String get appTitle => _t('Smart Farming Assistant', 'स्मार्ट कृषि सहायक');
  String get demoDataTag => _t('DEMO DATA', 'डेमो डेटा');
  String get mockNoMoneyBanner => _t(
      'MOCK - No real money is charged or transferred',
      'मॉक - कोई वास्तविक पैसा काटा या लिया नहीं जाता');
  String get expertAdvicePlaceholder => _t(
      'Expert-approved advice will appear here',
      'विशेषज्ञ द्वारा अनुमोदित सलाह यहां दिखाई देगी');
  String get listenAudioButton => _t('Listen', 'सुनें');
  String get stopAudioButton => _t('Stop', 'रोकें');
  String get retry => _t('Retry', 'पुनः प्रयास करें');
  String get save => _t('Save', 'सहेजें');
  String get cancel => _t('Cancel', 'रद्द करें');
  String get submit => _t('Submit', 'जमा करें');
  String get continueBtn => _t('Continue', 'आगे बढ़ें');
  String get confirm => _t('Confirm', 'पुष्टि करें');
  String get delete => _t('Delete', 'हटाएं');
  String get close => _t('Close', 'बंद करें');
  String get back => _t('Back', 'वापस');

  // Network & Offline Status
  String get statusOnline => _t('Online', 'ऑनलाइन');
  String get statusSlow => _t('Slow Network', 'धीमा नेटवर्क');
  String get statusOffline => _t('Offline Mode', 'ऑफ़लाइन मोड');
  String get statusSyncing => _t('Syncing updates...', 'अपडेट सिंक हो रहा है...');
  String get statusSyncFailed => _t('Sync failed. Tap to retry.', 'सिंक विफल। पुनः प्रयास करें।');
  String get offlineFeatureDisabled => _t(
      'Feature disabled in offline mode. Available online.',
      'ऑफ़लाइन मोड में यह सुविधा अक्षम है। ऑनलाइन होने पर उपलब्ध होगी।');

  // Onboarding & Roles
  String get selectLanguageTitle => _t('Select Your Language', 'अपनी भाषा चुनें');
  String get suggestedLanguage => _t('Suggested for your state', 'आपके राज्य के लिए सुझाई गई भाषा');
  String get roleSelectionTitle => _t('Choose Your Role', 'अपनी भूमिका चुनें');
  String get farmerRoleTitle => _t('I am a Farmer', 'मैं एक किसान हूँ');
  String get farmerRoleSubtitle => _t('Sell crops, scan plant health, find schemes & insurance', 'फसलें बेचें, पौधों की बीमारी जांचें, योजनाएं व बीमा खोजें');
  String get businessRoleTitle => _t('I am a Business Buyer', 'मैं एक व्यापारी/खरीदार हूँ');
  String get businessRoleSubtitle => _t('Procure quality crops directly from verified farmers', 'सत्यापित किसानों से सीधे गुणवत्तापूर्ण फसलें खरीदें');
  String get locationRationale => _t(
      'We use your approximate location to suggest regional language, nearby mandi prices, and weather alerts.',
      'हम क्षेत्रीय भाषा, नजदीकी मंडी भाव और मौसम की चेतावनी का सुझाव देने के लिए अनुमानित स्थान का उपयोग करते हैं।');
  String get allowLocation => _t('Allow Location', 'स्थान की अनुमति दें');
  String get enterLocationManually => _t('Enter State Manually', 'राज्य स्वयं चुनें');

  // Privacy & Consent
  String get privacyConsentTitle => _t('Privacy & Purpose Consent', 'गोपनीयता और उद्देश्य सहमति');
  String get consentNotice => _t(
      'Your privacy is our priority. Please review and choose which permissions to grant. Nothing is pre-selected.',
      'आपकी गोपनीयता हमारी प्राथमिकता है। कृपया समीक्षा करें और अनुमति चुनें। कुछ भी पहले से चुना हुआ नहीं है।');
  String get consentCropAdvisory => _t('Allow crop photo processing for plant disease diagnosis', 'पौधों की बीमारी जांच के लिए फसल फोटो प्रसंस्करण की अनुमति दें');
  String get consentMarketplaceMatch => _t('Allow sharing crop listings and district with verified buyers', 'सत्यापित खरीदारों के साथ फसल सूची और जिला साझा करने की अनुमति दें');
  String get consentModelTraining => _t('Optional: Allow crop photos to help train agriculture AI models', 'वैकल्पिक: कृषि एआई मॉडल को प्रशिक्षित करने के लिए फसल तस्वीरों की अनुमति दें');

  // Auth & Identity (Strict Mock Aadhaar Safety)
  String get phoneVerificationTitle => _t('Phone Number & OTP', 'फ़ोन नंबर और ओटीपी');
  String get enterPhoneLabel => _t('Mobile Number', 'मोबाइल नंबर');
  String get otpDemoHelper => _t('Demo OTP: Enter 123456 to continue', 'डेमो ओटीपी: आगे बढ़ने के लिए 123456 दर्ज करें');
  String get verifyOtp => _t('Verify OTP', 'ओटीपी सत्यापित करें');
  String get resendOtp => _t('Resend OTP', 'ओटीपी पुनः भेजें');
  String get duplicatePhoneError => _t('This phone number is already registered.', 'यह फ़ोन नंबर पहले से पंजीकृत है।');
  String get mockIdentityCheckTitle => _t('Demo identity check (mock)', 'डेमो पहचान जांच (मॉक)');
  String get mockIdentityDescription => _t(
      'Simulate official identity verification. No real Aadhaar or document is ever collected or stored.',
      'आधिकारिक पहचान सत्यापन का अनुकरण करें। कोई वास्तविक आधार या दस्तावेज़ कभी एकत्र या संग्रहीत नहीं किया जाता है।');
  String get simulateSuccess => _t('Simulate success', 'सफलता का अनुकरण करें');
  String get simulateFailure => _t('Simulate failure', 'विफलता का अनुकरण करें');
  String get simulateDuplicate => _t('Simulate duplicate user', 'डुप्लिकेट उपयोगकर्ता का अनुकरण करें');

  // Farmer Navigation Tabs
  String get navHome => _t('Home', 'होम');
  String get navMyCrops => _t('My Crops', 'मेरी फसलें');
  String get navMarket => _t('Market', 'बाजार');
  String get navMessages => _t('Messages', 'संदेश');
  String get navProfile => _t('Profile', 'प्रोफ़ाइल');

  // Business Navigation Tabs
  String get navFindCrops => _t('Find Crops', 'फसलें खोजें');
  String get navOrders => _t('Orders', 'ऑर्डर');

  // Farmer Home Tiles
  String get tileScanCrop => _t('Scan Crop', 'फसल जांचें');
  String get tileAskVoice => _t('Ask by Voice', 'बोलकर पूछें');
  String get tileGovtSchemes => _t('Govt Schemes', 'सरकारी योजनाएं');
  String get tileSellCrop => _t('Sell Crop', 'फसल बेचें');
  String get tileInsurance => _t('Crop Insurance', 'फसल बीमा');
  String get tileMessages => _t('Chat & Calls', 'बातचीत व कॉल');

  // Disease Detection
  String get scanPlantGuide => _t('Position the affected leaf inside the frame', 'प्रभावित पत्ते को फ्रेम के अंदर रखें');
  String get qualityCheckTitle => _t('Photo Quality Check', 'फोटो गुणवत्ता जांच');
  String get qualityBlurError => _t('Image is too blurry. Please retake steady photo.', 'तस्वीर बहुत धुंधली है। कृपया स्थिर फोटो दोबारा लें।');
  String get qualityLightingError => _t('Lighting is too dim. Please use torch or move to sunlight.', 'रोशनी बहुत कम है। कृपया टॉर्च जलाएं या धूप में जाएं।');
  String get qualityNotPlantError => _t('No plant detected in photo. Please frame crop leaves clearly.', 'फोटो में कोई पौधा नहीं दिखा। कृपया पत्तियों को स्पष्ट दिखाएं।');
  String get retakePhoto => _t('Retake Photo', 'दोबारा फोटो लें');
  String get analyzingCrop => _t('Analyzing crop health...', 'फसल स्वास्थ्य का विश्लेषण किया जा रहा है...');
  String get diagnosisResultTitle => _t('Crop Diagnosis Result', 'फसल निदान परिणाम');
  String get likelyIssue => _t('Likely Disease / Pest', 'संभावित रोग / कीट');
  String get confidenceScore => _t('Confidence', 'सटीकता');
  String get severityLabel => _t('Severity', 'गंभीरता');
  String get symptomsLabel => _t('Symptoms', 'लक्षण');
  String get preventionLabel => _t('Prevention Tips', 'रोकथाम के उपाय');
  String get askExpert => _t('Ask Krishi Expert', 'कृषि विशेषज्ञ से पूछें');
  String get lowConfidenceNotice => _t(
      'Unable to identify disease with high confidence. We recommend consulting a local Krishi Vigyan Kendra expert.',
      'सटीकता के साथ रोग की पहचान नहीं हो सकी। हम नजदीकी कृषि विज्ञान केंद्र के विशेषज्ञ से सलाह लेने की सलाह देते हैं।');
  String get unsupportedCropNotice => _t('Crop not yet covered by offline AI model.', 'यह फसल वर्तमान में एआई मॉडल द्वारा समर्थित नहीं है।');

  // Voice Assistant
  String get voiceAssistantTitle => _t('Voice Krishi Assistant', 'बोलकर कृषि सहायक');
  String get voiceIdle => _t('Tap microphone and ask your farming question', 'माइक दबाएं और अपनी खेती से जुड़ा सवाल पूछें');
  String get voiceListening => _t('Listening to your voice...', 'आपकी आवाज सुनी जा रही है...');
  String get voiceProcessing => _t('Understanding question...', 'सवाल समझा जा रहा है...');
  String get voiceSpeaking => _t('Speaking answer...', 'जवाब सुनाया जा रहा है...');
  String get voiceNotUnderstood => _t('Could not understand clearly. Please speak again.', 'स्पष्ट समझ नहीं आया। कृपया दोबारा बोलें।');
  String get voiceSpeedControl => _t('Voice Speed', 'आवाज की गति');
  String get replayVoice => _t('Replay', 'दोबारा सुनें');

  // Government Schemes
  String get schemesTitle => _t('Government Schemes', 'सरकारी योजनाएं');
  String get eligibilityDisclaimer => _t(
      'Disclaimer: "May be eligible". Final grant is determined solely by the government nodal agency.',
      'अस्वीकरण: "पात्र हो सकते हैं"। अंतिम निर्णय पूरी तरह से संबंधित सरकारी एजेंसी का होता है।');
  String get filterSchemes => _t('Filter Schemes', 'योजनाएं छांटें');
  String get officialLink => _t('Official Portal Link', 'आधिकारिक पोर्टल लिंक');
  String get lastVerifiedDate => _t('Last verified by agronomist', 'कृषि विशेषज्ञ द्वारा अंतिम सत्यापित तारीख');

  // Marketplace
  String get marketplaceTitle => _t('Farmer-Business Marketplace', 'किसान-व्यापारी बाजार');
  String get createListingTitle => _t('Create Crop Listing', 'फसल बिक्री सूची बनाएं');
  String get cropNameLabel => _t('Crop Name', 'फसल का नाम');
  String get varietyLabel => _t('Variety', 'किस्म');
  String get quantityLabel => _t('Quantity (Quintals)', 'मात्रा (क्विंटल)');
  String get gradeLabel => _t('Quality Grade', 'गुणवत्ता श्रेणी');
  String get pricePerUnitLabel => _t('Expected Price per Quintal (₹)', 'अपेक्षित मूल्य प्रति क्विंटल (₹)');
  String get harvestDateLabel => _t('Harvest Date', 'कटाई की तारीख');
  String get pickupDistrictLabel => _t('Pickup District', 'पिकअप जिला');
  String get offerTimelineTitle => _t('Offer & Counter-Offer Timeline', 'प्रस्ताव और प्रति-प्रस्ताव समयरेखा');
  String get orderFormedNotice => _t(
      'Binding order forms only after mutual acceptance of price, quantity, quality, pickup, and payment terms.',
      'बाध्यकारी ऑर्डर केवल मूल्य, मात्रा, गुणवत्ता, पिकअप और भुगतान शर्तों की पारस्परिक स्वीकृति के बाद ही बनता है।');
  String get privacyAddressMasked => _t(
      'Farmer phone number and exact village address remain hidden until farmer accepts offer.',
      'किसान का फोन नंबर और सटीक पता तब तक छिपा रहता है जब तक किसान प्रस्ताव स्वीकार नहीं करता।');

  // Chat & Calls
  String get chatTitle => _t('Negotiation Chat', 'बातचीत चैट');
  String get sendVoiceNote => _t('Hold to record voice note', 'वॉइस नोट रिकॉर्ड करने के लिए दबाकर रखें');
  String get toggleTranslation => _t('Translate to my language', 'मेरी भाषा में अनुवाद करें');
  String get originalMessage => _t('Original message', 'मूल संदेश');
  String get callVoiceTitle => _t('Encrypted Audio Call', 'एन्क्रिप्टेड ऑडियो कॉल');
  String get callVideoTitle => _t('Crop Inspection Video Call', 'फसल निरीक्षण वीडियो कॉल');
  String get callWeakNetworkFallback => _t(
      'Weak network detected. Switching to clear audio call.',
      'कमजोर नेटवर्क का पता चला। स्पष्ट ऑडियो कॉल पर स्विच किया जा रहा है।');

  // Crop Insurance
  String get insuranceTitle => _t('Crop Insurance (Mock)', 'फसल बीमा (मॉक)');
  String get pmfbySectionTitle => _t('Pradhan Mantri Fasal Bima Yojana (PMFBY)', 'प्रधानमंत्री फसल बीमा योजना (पीएमएफबीवाई)');
  String get pmfbyHelpline => _t('Official PMFBY Toll-Free Helpline: 14447', 'आधिकारिक पीएमएफबीवाई टोल-फ्री हेल्पलाइन: 14447');
  String get pmfbyOfficialPortalLink => _t('Visit official PMFBY portal (pmfby.gov.in)', 'आधिकारिक पीएमएफबीवाई पोर्टल पर जाएं');
  String get privatePlansSectionTitle => _t('Fictional Partner Parametric Plans (DEMO)', 'काल्पनिक पार्टनर पैरामीट्रिक योजनाएं (डेमो)');
  String get privateMinPremiumError => _t(
      'Private partner insurance requires minimum premium of ₹3,000.',
      'निजी पार्टनर बीमा के लिए न्यूनतम प्रीमियम ₹3,000 आवश्यक है।');
  String get reportCropLoss => _t('Report Crop Loss with Geotag', 'जियोटैग के साथ फसल नुकसान की रिपोर्ट करें');

  // Satellite & Farm Map
  String get farmBoundaryTitle => _t('Farm Boundary & NDVI Vegetation (DEMO)', 'खेत की सीमा और एनडीवीआई वनस्पति (डेमो)');
  String get satelliteDemoNotice => _t(
      'DEMO SATELLITE LAYER. Intended data sources: ISRO VEDAS / Bhuvan open data. Satellite vegetation index is an advisory indicator, never a disease diagnosis.',
      'डेमो सैटेलाइट परत। लक्षित डेटा स्रोत: इसरो वेदास / भुवन खुला डेटा। उपग्रह वनस्पति सूचकांक केवल एक संकेतक है, बीमारी का निदान नहीं।');
  String get cloudCoverWarning => _t('Cloud-gap warning: Recent overcast sky may affect reading accuracy.', 'बादल चेतावनी: हालिया बादल छाए रहने से सटीकता प्रभावित हो सकती है।');

  // Profile & Settings
  String get editProfile => _t('Edit Profile', 'प्रोफ़ाइल संपादित करें');
  String get offlinePacksTitle => _t('Offline Regional & Crop Packs', 'ऑफ़लाइन क्षेत्रीय व फसल पैक');
  String get consentHistory => _t('Consent History & Withdrawal', 'सहमति इतिहास और वापसी');
  String get exportMyData => _t('View & Export My Data', 'मेरा डेटा देखें और निर्यात करें');
  String get deleteAccount => _t('Request Account Deletion', 'खाता हटाने का अनुरोध करें');
  String get deleteAccountWarning => _t(
      'Deleting your account permanently removes your profile and listings. Regulatory transaction records may be retained as required by law.',
      'अपना खाता हटाने से आपकी प्रोफ़ाइल और सूचियां स्थायी रूप से हट जाती हैं। कानूनी आवश्यकतानुसार लेनदेन रिकॉर्ड बनाए रखे जा सकते हैं।');
  String get logout => _t('Logout', 'लॉग आउट');
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return SupportedLocales.all.any((l) => l.code == locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

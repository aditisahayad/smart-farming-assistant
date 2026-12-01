import 'package:flutter/material.dart';

/// Representation of each supported Indian official language.
class AppLocaleInfo {
  final String code;
  final String scriptCode;
  final String englishName;
  final String nativeName;
  final TextDirection textDirection;
  final List<String> primaryStates;
  final bool isComplete;

  const AppLocaleInfo({
    required this.code,
    this.scriptCode = '',
    required this.englishName,
    required this.nativeName,
    this.textDirection = TextDirection.ltr,
    required this.primaryStates,
    this.isComplete = false,
  });

  Locale get locale => Locale(code);
}

class SupportedLocales {
  SupportedLocales._();

  static const List<AppLocaleInfo> all = [
    AppLocaleInfo(
      code: 'en',
      englishName: 'English',
      nativeName: 'English',
      primaryStates: ['All India', 'Urban Centres'],
      isComplete: true,
    ),
    AppLocaleInfo(
      code: 'hi',
      englishName: 'Hindi',
      nativeName: 'हिन्दी',
      primaryStates: ['Uttar Pradesh', 'Madhya Pradesh', 'Bihar', 'Rajasthan', 'Haryana', 'Himachal Pradesh', 'Delhi', 'Chhattisgarh', 'Jharkhand', 'Uttarakhand'],
      isComplete: true,
    ),
    AppLocaleInfo(
      code: 'pa',
      englishName: 'Punjabi',
      nativeName: 'ਪੰਜਾਬੀ',
      primaryStates: ['Punjab', 'Chandigarh'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'gu',
      englishName: 'Gujarati',
      nativeName: 'ગુજરાતી',
      primaryStates: ['Gujarat'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'mr',
      englishName: 'Marathi',
      nativeName: 'मराठी',
      primaryStates: ['Maharashtra', 'Goa'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'bn',
      englishName: 'Bengali',
      nativeName: 'বাংলা',
      primaryStates: ['West Bengal', 'Tripura'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'te',
      englishName: 'Telugu',
      nativeName: 'తెలుగు',
      primaryStates: ['Andhra Pradesh', 'Telangana'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'ta',
      englishName: 'Tamil',
      nativeName: 'தமிழ்',
      primaryStates: ['Tamil Nadu', 'Puducherry'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'kn',
      englishName: 'Kannada',
      nativeName: 'ಕನ್ನಡ',
      primaryStates: ['Karnataka'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'ml',
      englishName: 'Malayalam',
      nativeName: 'മലയാളം',
      primaryStates: ['Kerala', 'Lakshadweep'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'or',
      englishName: 'Odia',
      nativeName: 'ଓଡ଼ିଆ',
      primaryStates: ['Odisha'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'as',
      englishName: 'Assamese',
      nativeName: 'অসমীয়া',
      primaryStates: ['Assam'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'ur',
      englishName: 'Urdu',
      nativeName: 'اردو',
      textDirection: TextDirection.rtl, // RTL Script
      primaryStates: ['Jammu and Kashmir', 'Telangana', 'Uttar Pradesh'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'ks',
      englishName: 'Kashmiri',
      nativeName: 'کٲشُر',
      textDirection: TextDirection.rtl, // RTL Nastaliq Script
      primaryStates: ['Jammu and Kashmir'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'sd',
      englishName: 'Sindhi',
      nativeName: 'سنڌي',
      textDirection: TextDirection.rtl, // RTL Perso-Arabic Script
      primaryStates: ['Gujarat', 'Maharashtra', 'Rajasthan'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'mai',
      englishName: 'Maithili',
      nativeName: 'मैथिली',
      primaryStates: ['Bihar', 'Jharkhand'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'kok',
      englishName: 'Konkani',
      nativeName: 'कोंकणी',
      primaryStates: ['Goa', 'Karnataka', 'Maharashtra'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'ne',
      englishName: 'Nepali',
      nativeName: 'नेपाली',
      primaryStates: ['Sikkim', 'West Bengal'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'sa',
      englishName: 'Sanskrit',
      nativeName: 'संस्कृतम्',
      primaryStates: ['Uttarakhand'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'sat',
      englishName: 'Santali',
      nativeName: 'ᱥᱟᱱᱛᱟᱲᱤ', // Ol Chiki script
      primaryStates: ['Jharkhand', 'Odisha', 'West Bengal'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'brx',
      englishName: 'Bodo',
      nativeName: 'बड़ो',
      primaryStates: ['Assam'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'doi',
      englishName: 'Dogri',
      nativeName: 'डोगरी',
      primaryStates: ['Jammu and Kashmir', 'Himachal Pradesh'],
      isComplete: false,
    ),
    AppLocaleInfo(
      code: 'mni',
      englishName: 'Manipuri',
      nativeName: 'ꯃꯤꯇꯩꯂꯣꯟ', // Meetei Mayek script
      primaryStates: ['Manipur'],
      isComplete: false,
    ),
  ];

  static AppLocaleInfo getByCode(String code) {
    return all.firstWhere(
      (loc) => loc.code.toLowerCase() == code.toLowerCase(),
      orElse: () => all.first, // Fallback to English
    );
  }

  static TextDirection getTextDirection(String code) {
    final info = getByCode(code);
    return info.textDirection;
  }
}

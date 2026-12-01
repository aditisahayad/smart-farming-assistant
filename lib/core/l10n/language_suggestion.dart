import 'supported_locales.dart';

/// Service to determine suggested language based on detected state,
/// while upholding the rule that manual user choice is permanent and never overridden.
class LanguageSuggestionService {
  LanguageSuggestionService._();

  static const Map<String, String> _stateToLocaleCode = {
    'punjab': 'pa',
    'gujarat': 'gu',
    'maharashtra': 'mr',
    'west bengal': 'bn',
    'tripura': 'bn',
    'andhra pradesh': 'te',
    'telangana': 'te',
    'tamil nadu': 'ta',
    'karnataka': 'kn',
    'kerala': 'ml',
    'odisha': 'or',
    'assam': 'as',
    'jammu and kashmir': 'ks',
    'manipur': 'mni',
    'goa': 'kok',
    'sikkim': 'ne',
    'bihar': 'hi',
    'uttar pradesh': 'hi',
    'madhya pradesh': 'hi',
    'rajasthan': 'hi',
    'haryana': 'hi',
    'himachal pradesh': 'hi',
    'chhattisgarh': 'hi',
    'jharkhand': 'hi',
    'uttarakhand': 'hi',
    'delhi': 'hi',
  };

  /// Returns suggested language code from state name, default to Hindi or English.
  static AppLocaleInfo suggestLanguageForState(String? stateName) {
    if (stateName == null || stateName.trim().isEmpty) {
      return SupportedLocales.getByCode('hi');
    }
    final normalized = stateName.toLowerCase().trim();
    for (final entry in _stateToLocaleCode.entries) {
      if (normalized.contains(entry.key)) {
        return SupportedLocales.getByCode(entry.value);
      }
    }
    return SupportedLocales.getByCode('hi');
  }
}

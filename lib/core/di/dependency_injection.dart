import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/domain/auth_models.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/data/mock_auth_repository.dart';
import '../../features/profile/domain/profile_models.dart';
import '../../features/profile/data/mock_profile_repository.dart';
import '../../features/disease_detection/domain/diagnosis_models.dart';
import '../../features/disease_detection/data/mock_diagnosis_repository.dart';
import '../../features/voice/domain/voice_models.dart';
import '../../features/voice/data/mock_voice_repository.dart';
import '../../features/schemes/domain/scheme_models.dart';
import '../../features/schemes/data/mock_scheme_repository.dart';
import '../../features/marketplace/domain/marketplace_models.dart';
import '../../features/marketplace/data/mock_marketplace_repository.dart';
import '../../features/chat/domain/chat_models.dart';
import '../../features/chat/data/mock_chat_repository.dart';
import '../../features/calls/domain/call_models.dart';
import '../../features/calls/data/mock_call_service.dart';
import '../../features/insurance/domain/insurance_models.dart';
import '../../features/insurance/data/mock_insurance_repository.dart';
import '../../features/satellite/domain/satellite_models.dart';
import '../../features/satellite/data/mock_satellite_repository.dart';
import '../notifications/notification_service.dart';
import '../l10n/supported_locales.dart';

// Repository Providers
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return MockAuthRepository();
});

final identityRepositoryProvider = Provider<IdentityVerificationRepository>((ref) {
  return MockIdentityVerificationRepository();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return MockProfileRepository();
});

final diagnosisRepositoryProvider = Provider<DiagnosisRepository>((ref) {
  return MockDiagnosisRepository();
});

final voiceRepositoryProvider = Provider<VoiceRepository>((ref) {
  return MockVoiceRepository();
});

final schemeRepositoryProvider = Provider<SchemeRepository>((ref) {
  return MockSchemeRepository();
});

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MockMarketplaceRepository();
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return MockChatRepository();
});

final callServiceProvider = Provider<CallService>((ref) {
  return MockCallService();
});

final insuranceRepositoryProvider = Provider<InsuranceRepository>((ref) {
  return MockInsuranceRepository();
});

final satelliteRepositoryProvider = Provider<SatelliteRepository>((ref) {
  return MockSatelliteRepository();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return MockNotificationService();
});

// App State Notifiers
class CurrentUserNotifier extends StateNotifier<AppUser?> {
  CurrentUserNotifier() : super(null);

  void setUser(AppUser? user) => state = user;
  void clear() => state = null;
}

final currentUserProvider =
    StateNotifierProvider<CurrentUserNotifier, AppUser?>((ref) {
  return CurrentUserNotifier();
});

class CurrentLocaleNotifier extends StateNotifier<Locale> {
  CurrentLocaleNotifier() : super(const Locale('en'));

  void setLocale(Locale newLocale) {
    state = newLocale;
  }

  void setByCode(String code) {
    state = SupportedLocales.getByCode(code).locale;
  }
}

final currentLocaleProvider =
    StateNotifierProvider<CurrentLocaleNotifier, Locale>((ref) {
  return CurrentLocaleNotifier();
});

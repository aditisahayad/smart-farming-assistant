import '../domain/auth_models.dart';

abstract class AuthRepository {
  Future<bool> sendOtp(String phoneNumber);
  Future<AppUser> verifyOtp(String phoneNumber, String otp);
  Future<AppUser?> getCurrentSession();
  Future<void> logout();
  Future<bool> checkPhoneDuplicate(String phoneNumber);
  Future<AppUser> setRole(String userId, UserRole role);
  Future<AppUser> updateProfile(AppUser updatedUser);
}

abstract class IdentityVerificationRepository {
  Future<IdentityVerificationResult> simulateVerification({
    required String userId,
    required IdentitySimulationType type,
  });
}

enum IdentitySimulationType { success, failure, duplicate }

class IdentityVerificationResult {
  final bool isVerified;
  final String statusMessage;
  final String? referenceId;

  const IdentityVerificationResult({
    required this.isVerified,
    required this.statusMessage,
    this.referenceId,
  });
}

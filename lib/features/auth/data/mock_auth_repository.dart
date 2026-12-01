import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

/// Predefined Store Reviewer Demo Accounts (Isolated mock data)
class DemoStoreAccounts {
  DemoStoreAccounts._();

  static const AppUser demoFarmer = AppUser(
    id: 'demo-farmer-01',
    phoneNumber: '9876543210',
    role: UserRole.farmer,
    name: 'Ramesh Patel (Demo Farmer)',
    state: 'Gujarat',
    district: 'Anand',
    village: 'Mogri',
    pinCode: '388345',
    preferredLanguage: 'gu',
    isDemoUser: true,
  );

  static const AppUser demoBusiness = AppUser(
    id: 'demo-biz-01',
    phoneNumber: '9876543211',
    role: UserRole.business,
    name: 'Kisan Agro Traders (Demo)',
    state: 'Maharashtra',
    district: 'Nashik',
    pinCode: '422001',
    preferredLanguage: 'mr',
    businessStatus: BusinessVerificationStatus.approved,
    isDemoUser: true,
  );

  static const AppUser demoPendingBusiness = AppUser(
    id: 'demo-biz-pending',
    phoneNumber: '9876543212',
    role: UserRole.business,
    name: 'Green Mandi Enterprises (Pending)',
    state: 'Punjab',
    district: 'Ludhiana',
    pinCode: '141001',
    preferredLanguage: 'pa',
    businessStatus: BusinessVerificationStatus.pending,
    isDemoUser: true,
  );
}

class MockAuthRepository implements AuthRepository {
  AppUser? _currentUser;
  final Set<String> _registeredPhones = {
    '9876543210',
    '9876543211',
    '9876543212',
  };

  @override
  Future<bool> sendOtp(String phoneNumber) async {
    await Future.delayed(const Duration(milliseconds: 400));
    return true;
  }

  @override
  Future<AppUser> verifyOtp(String phoneNumber, String otp) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (otp != '123456') {
      throw Exception('Invalid OTP. Please enter demo OTP 123456.');
    }

    if (phoneNumber == DemoStoreAccounts.demoFarmer.phoneNumber) {
      _currentUser = DemoStoreAccounts.demoFarmer;
      return _currentUser!;
    }
    if (phoneNumber == DemoStoreAccounts.demoBusiness.phoneNumber) {
      _currentUser = DemoStoreAccounts.demoBusiness;
      return _currentUser!;
    }

    _currentUser = AppUser(
      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
      phoneNumber: phoneNumber,
      role: UserRole.farmer, // Default, can be switched during role screen
      name: 'Farmer Partner (Demo)',
      state: 'Uttar Pradesh',
      district: 'Varanasi',
      village: 'Shivpur',
      pinCode: '221002',
      preferredLanguage: 'hi',
    );
    _registeredPhones.add(phoneNumber);
    return _currentUser!;
  }

  @override
  Future<AppUser?> getCurrentSession() async {
    return _currentUser;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }

  @override
  Future<bool> checkPhoneDuplicate(String phoneNumber) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _registeredPhones.contains(phoneNumber);
  }

  @override
  Future<AppUser> setRole(String userId, UserRole role) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(role: role);
      return _currentUser!;
    }
    throw Exception('No active session.');
  }

  @override
  Future<AppUser> updateProfile(AppUser updatedUser) async {
    _currentUser = updatedUser;
    return _currentUser!;
  }

  void loginAsDemoFarmer() {
    _currentUser = DemoStoreAccounts.demoFarmer;
  }

  void loginAsDemoBusiness() {
    _currentUser = DemoStoreAccounts.demoBusiness;
  }

  void loginAsDemoPendingBusiness() {
    _currentUser = DemoStoreAccounts.demoPendingBusiness;
  }
}

class MockIdentityVerificationRepository
    implements IdentityVerificationRepository {
  @override
  Future<IdentityVerificationResult> simulateVerification({
    required String userId,
    required IdentitySimulationType type,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    switch (type) {
      case IdentitySimulationType.success:
        return const IdentityVerificationResult(
          isVerified: true,
          statusMessage: 'Demo identity verified successfully (MOCK ID-88219).',
          referenceId: 'MOCK-VERIFIED-88219',
        );
      case IdentitySimulationType.failure:
        return const IdentityVerificationResult(
          isVerified: false,
          statusMessage:
              'Simulated verification failed. Demo document/record could not be validated.',
        );
      case IdentitySimulationType.duplicate:
        return const IdentityVerificationResult(
          isVerified: false,
          statusMessage:
              'Simulated duplicate identity detected. This identity is already linked to an existing account.',
        );
    }
  }
}

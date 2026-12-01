enum UserRole { farmer, business, guest }

enum BusinessVerificationStatus { notSubmitted, pending, approved, rejected }

class AppUser {
  final String id;
  final String phoneNumber;
  final UserRole role;
  final String name;
  final String? state;
  final String? district;
  final String? village;
  final String? pinCode;
  final String? preferredLanguage;
  final BusinessVerificationStatus businessStatus;
  final String? rejectionReason;
  final bool isDemoUser;

  const AppUser({
    required this.id,
    required this.phoneNumber,
    required this.role,
    required this.name,
    this.state,
    this.district,
    this.village,
    this.pinCode,
    this.preferredLanguage,
    this.businessStatus = BusinessVerificationStatus.notSubmitted,
    this.rejectionReason,
    this.isDemoUser = false,
  });

  bool get isFarmer => role == UserRole.farmer;
  bool get isBusiness => role == UserRole.business;
  bool get isBusinessApproved =>
      role == UserRole.business && businessStatus == BusinessVerificationStatus.approved;
  bool get isBusinessPending =>
      role == UserRole.business && businessStatus == BusinessVerificationStatus.pending;

  AppUser copyWith({
    String? id,
    String? phoneNumber,
    UserRole? role,
    String? name,
    String? state,
    String? district,
    String? village,
    String? pinCode,
    String? preferredLanguage,
    BusinessVerificationStatus? businessStatus,
    String? rejectionReason,
    bool? isDemoUser,
  }) {
    return AppUser(
      id: id ?? this.id,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      name: name ?? this.name,
      state: state ?? this.state,
      district: district ?? this.district,
      village: village ?? this.village,
      pinCode: pinCode ?? this.pinCode,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      businessStatus: businessStatus ?? this.businessStatus,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      isDemoUser: isDemoUser ?? this.isDemoUser,
    );
  }
}

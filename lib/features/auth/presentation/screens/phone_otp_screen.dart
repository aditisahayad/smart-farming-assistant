import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/auth_models.dart';

class PhoneOtpScreen extends ConsumerStatefulWidget {
  final String role;

  const PhoneOtpScreen({super.key, this.role = 'farmer'});

  @override
  ConsumerState<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

class _PhoneOtpScreenState extends ConsumerState<PhoneOtpScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  bool _isOtpSent = false;
  bool _isLoading = false;
  String? _phoneError;
  String? _otpError;

  int _resendCountdown = 30;
  Timer? _timer;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    setState(() => _resendCountdown = 30);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  void _handleSendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(phone)) {
      setState(() => _phoneError = 'Please enter a valid 10-digit mobile number');
      return;
    }

    setState(() {
      _isLoading = true;
      _phoneError = null;
    });

    final authRepo = ref.read(authRepositoryProvider);

    // Rule: Check duplicate phone across both roles
    final isDuplicate = await authRepo.checkPhoneDuplicate(phone);
    if (isDuplicate) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _phoneError =
            'This phone number is already registered across another account. Please login instead.';
      });
      return;
    }

    await authRepo.sendOtp(phone);
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _isOtpSent = true;
      // Auto-populate or assist demo testing
      _otpController.text = '123456';
    });
    _startResendTimer();
  }

  void _handleVerifyOtp() async {
    final otp = _otpController.text.trim();
    if (otp.length != 6) {
      setState(() => _otpError = 'Please enter the 6-digit OTP');
      return;
    }

    setState(() {
      _isLoading = true;
      _otpError = null;
    });

    final authRepo = ref.read(authRepositoryProvider);

    try {
      final user = await authRepo.verifyOtp(_phoneController.text.trim(), otp);
      final role = widget.role == 'business' ? UserRole.business : UserRole.farmer;
      final updatedUser = user.copyWith(role: role);

      ref.read(currentUserProvider.notifier).setUser(updatedUser);

      if (!mounted) return;
      context.go(
        '${RouteNames.identityCheck}?userId=${updatedUser.id}&role=${widget.role}',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _otpError = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.phoneVerificationTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Enter your 10-digit mobile number. For demo testing, use OTP 123456.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Text(
                _isOtpSent ? 'Enter Verification Code' : 'Enter Mobile Number',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _isOtpSent
                    ? 'A 6-digit code was sent to +91 ${_phoneController.text}'
                    : 'We will send a demo OTP to verify your account',
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textMutedLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Demo Helper Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.demoBannerBg,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info, color: AppColors.demoBannerText, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.otpDemoHelper,
                        style: const TextStyle(
                          color: AppColors.demoBannerText,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Phone Number Input
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                enabled: !_isOtpSent,
                decoration: InputDecoration(
                  labelText: l10n.enterPhoneLabel,
                  prefixText: '+91 ',
                  prefixIcon: const Icon(Icons.phone_android,
                      color: AppColors.primaryGreen),
                  errorText: _phoneError,
                ),
              ),

              if (_isOtpSent) ...[
                const SizedBox(height: 16),
                // OTP Input
                TextField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: '6-Digit OTP',
                    prefixIcon: const Icon(Icons.lock_clock,
                        color: AppColors.primaryGreen),
                    errorText: _otpError,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Change Number'),
                      onPressed: () {
                        setState(() {
                          _isOtpSent = false;
                          _otpController.clear();
                        });
                      },
                    ),
                    Text(
                      _resendCountdown > 0
                          ? 'Resend in ${_resendCountdown}s'
                          : '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textMutedLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_resendCountdown == 0)
                      TextButton(
                        onPressed: _handleSendOtp,
                        child: Text(
                          l10n.resendOtp,
                          style: const TextStyle(
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ],

              const SizedBox(height: 32),

              AccessibleButton(
                label: _isOtpSent ? l10n.verifyOtp : 'Send OTP',
                icon: _isOtpSent ? Icons.check_circle : Icons.send,
                isLoading: _isLoading,
                variant: ButtonVariant.primary,
                onPressed: _isOtpSent ? _handleVerifyOtp : _handleSendOtp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

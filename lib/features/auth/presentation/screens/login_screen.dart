import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../data/mock_auth_repository.dart';
import '../../domain/auth_models.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController(text: '9876543210');
  final _otpController = TextEditingController(text: '123456');
  bool _useBiometric = false;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final phone = _phoneController.text.trim();
    final otp = _otpController.text.trim();

    if (phone.length != 10) {
      setState(() => _error = 'Enter valid 10-digit registered number');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final authRepo = ref.read(authRepositoryProvider);

    try {
      final user = await authRepo.verifyOtp(phone, otp);
      ref.read(currentUserProvider.notifier).setUser(user);

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (user.isFarmer) {
        context.go(RouteNames.farmerHome);
      } else if (user.isBusinessApproved) {
        context.go(RouteNames.businessHome);
      } else {
        context.go(RouteNames.businessVerificationStatus);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  void _handleSimulateBiometric() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    // Fast-pass biometric login as Demo Farmer
    ref.read(currentUserProvider.notifier).setUser(DemoStoreAccounts.demoFarmer);
    if (!mounted) return;
    setState(() => _isLoading = false);
    context.go(RouteNames.farmerHome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login to Account'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Login with your registered 10-digit mobile number and demo OTP 123456, or use biometric fingerprint.',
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
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_open,
                    size: 48,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Welcome Back',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'Access your farming dashboard and marketplace listings',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textMutedLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              const DemoBanner(
                customMessage:
                    'DEMO CREDENTIALS: Use 9876543210 (Farmer) or 9876543211 (Business) with OTP 123456.',
              ),
              const SizedBox(height: 20),

              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: InputDecoration(
                  labelText: l10n.enterPhoneLabel,
                  prefixText: '+91 ',
                  prefixIcon: const Icon(Icons.phone_android, color: AppColors.primaryGreen),
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 14),

              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: 'OTP or 6-digit PIN',
                  prefixIcon: Icon(Icons.lock_outline, color: AppColors.primaryGreen),
                ),
              ),
              const SizedBox(height: 10),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Enable Device Biometric (Fingerprint/Face)',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Quick login without waiting for SMS on future visits',
                  style: TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                ),
                value: _useBiometric,
                activeColor: AppColors.primaryGreen,
                onChanged: (val) => setState(() => _useBiometric = val),
              ),
              const SizedBox(height: 24),

              AccessibleButton(
                label: 'Login with OTP',
                icon: Icons.login,
                isLoading: _isLoading,
                variant: ButtonVariant.primary,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 14),

              AccessibleButton(
                label: 'Simulate Biometric Login (Demo)',
                icon: Icons.fingerprint,
                variant: ButtonVariant.secondary,
                onPressed: _handleSimulateBiometric,
              ),
              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: () => context.go(RouteNames.locationOnboarding),
                  child: const Text(
                    'Don\'t have an account? Register as New User',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

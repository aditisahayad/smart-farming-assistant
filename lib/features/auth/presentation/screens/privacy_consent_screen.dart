import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';

class PrivacyConsentScreen extends ConsumerStatefulWidget {
  final String role;

  const PrivacyConsentScreen({super.key, this.role = 'farmer'});

  @override
  ConsumerState<PrivacyConsentScreen> createState() =>
      _PrivacyConsentScreenState();
}

class _PrivacyConsentScreenState extends ConsumerState<PrivacyConsentScreen> {
  // Mandate: Nothing is pre-ticked. No personal data before consent.
  bool _consentCropDiagnosis = false;
  bool _consentMarketplace = false;
  bool _consentModelTraining = false;

  bool get _hasRequiredConsent => _consentCropDiagnosis || _consentMarketplace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyConsentTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  '${l10n.consentNotice}. You must actively select which purposes you agree to. Nothing is pre-ticked.',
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.security,
                      color: AppColors.primaryGreen,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Data, Your Consent',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'We do not sell your personal data.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMutedLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight, width: 1.2),
                ),
                child: Text(
                  l10n.consentNotice,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textLight,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Purpose-Wise Consent Options:',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 12),

              // Purpose 1: Crop Diagnosis
              _ConsentCheckboxTile(
                title: 'Crop Health Advisory',
                description: l10n.consentCropAdvisory,
                value: _consentCropDiagnosis,
                onChanged: (val) =>
                    setState(() => _consentCropDiagnosis = val ?? false),
              ),
              const SizedBox(height: 12),

              // Purpose 2: Marketplace matching
              _ConsentCheckboxTile(
                title: 'Farmer-Buyer Marketplace Trade',
                description: l10n.consentMarketplaceMatch,
                value: _consentMarketplace,
                onChanged: (val) =>
                    setState(() => _consentMarketplace = val ?? false),
              ),
              const SizedBox(height: 12),

              // Purpose 3: Optional AI training
              _ConsentCheckboxTile(
                title: 'Agricultural AI Research (Optional)',
                description: l10n.consentModelTraining,
                value: _consentModelTraining,
                onChanged: (val) =>
                    setState(() => _consentModelTraining = val ?? false),
              ),
              const SizedBox(height: 28),

              if (!_hasRequiredConsent)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorRedLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.errorRed, width: 1),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: AppColors.errorRed, size: 22),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Please grant at least one service consent (Crop Advisory or Marketplace) to proceed.',
                          style: TextStyle(
                            color: AppColors.errorRed,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              AccessibleButton(
                label: l10n.continueBtn,
                icon: Icons.arrow_forward,
                variant: ButtonVariant.primary,
                onPressed: _hasRequiredConsent
                    ? () {
                        context.go(
                          '${RouteNames.phoneAuth}?role=${widget.role}&diagConsent=$_consentCropDiagnosis&mktConsent=$_consentMarketplace',
                        );
                      }
                    : null,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentCheckboxTile extends StatelessWidget {
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool?> onChanged;

  const _ConsentCheckboxTile({
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(
          color: value ? AppColors.primaryGreen : AppColors.borderLight,
          width: value ? 2 : 1,
        ),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryGreen,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textLight,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMutedLight,
              height: 1.35,
            ),
          ),
        ),
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }
}

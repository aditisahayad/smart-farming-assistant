import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../l10n/app_localizations.dart';

/// Mandatory safety banners to ensure all mock data, payments, and simulated features
/// are transparent to low-literacy users, reviewers, and compliance auditors.
class DemoBanner extends StatelessWidget {
  final String? customMessage;
  final bool isPaymentMock;

  const DemoBanner({
    super.key,
    this.customMessage,
    this.isPaymentMock = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final message = customMessage ??
        (isPaymentMock ? l10n.mockNoMoneyBanner : l10n.demoDataTag);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.demoBannerBg,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.info_outline,
            color: AppColors.demoBannerText,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.demoBannerText,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Expert advice placeholder enforced by Safety Rule 5:
/// "Do not invent pesticide names or doses. Use the placeholder 'Expert-approved advice will appear here'."
class ExpertAdvicePlaceholderWidget extends StatelessWidget {
  const ExpertAdvicePlaceholderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCardLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.primaryGreen, width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_outlined,
            color: AppColors.primaryGreen,
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.expertAdvicePlaceholder,
              style: const TextStyle(
                color: AppColors.primaryGreenDark,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

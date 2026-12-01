import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/supported_locales.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../../auth/domain/auth_models.dart';

class FarmerProfileScreen extends ConsumerStatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  ConsumerState<FarmerProfileScreen> createState() => _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends ConsumerState<FarmerProfileScreen> {
  // Offline pack download states
  bool _gujaratiPackDownloaded = true;
  bool _wheatDiseasePackDownloaded = true;

  double _textScale = 1.0;
  bool _pushNotifications = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider);
    final locale = ref.watch(currentLocaleProvider);
    final localeInfo = SupportedLocales.getByCode(locale.languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navProfile),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Profile and settings. You can edit your farm info, download offline packs, adjust text size, export data, or manage consent.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Summary Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: AppColors.surfaceCardLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person,
                          size: 36, color: AppColors.primaryGreen),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'Ramesh Patel',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '+91 ${user?.phoneNumber ?? "9876543210"}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textMutedLight,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${user?.village ?? "Mogri"}, ${user?.district ?? "Anand"}, ${user?.state ?? "Gujarat"}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.primaryGreenDark,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: AppColors.primaryGreen),
                      onPressed: () => context.push(RouteNames.farmerProfileSetup),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Section 1: Language & Accessibility
              _sectionHeader('Language & Display'),
              _settingsTile(
                icon: Icons.translate,
                title: 'App Language',
                subtitle: '${localeInfo.nativeName} (${localeInfo.englishName})',
                onTap: () => context.push(RouteNames.languagePicker),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Text Scaling (Accessibility)',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Enlarge on-screen text up to 200% for easier reading',
                      style: TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                    ),
                    Slider(
                      value: _textScale,
                      min: 1.0,
                      max: 2.0,
                      divisions: 4,
                      activeColor: AppColors.primaryGreen,
                      label: '${(_textScale * 100).toInt()}%',
                      onChanged: (val) {
                        setState(() => _textScale = val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Section 2: Offline Regional & Crop Packs
              _sectionHeader(l10n.offlinePacksTitle),
              _offlinePackTile(
                name: 'Regional Language Voice Pack (Gujarati)',
                size: '14.2 MB',
                isDownloaded: _gujaratiPackDownloaded,
                onToggle: () {
                  setState(() => _gujaratiPackDownloaded = !_gujaratiPackDownloaded);
                },
              ),
              _offlinePackTile(
                name: 'Field Disease AI Model (Wheat & Tomato)',
                size: '32.8 MB',
                isDownloaded: _wheatDiseasePackDownloaded,
                onToggle: () {
                  setState(() =>
                      _wheatDiseasePackDownloaded = !_wheatDiseasePackDownloaded);
                },
              ),
              const SizedBox(height: 16),

              // Section 3: Privacy, Consent & Data Rights
              _sectionHeader('Privacy & Data Governance'),
              _settingsTile(
                icon: Icons.history_edu,
                title: l10n.consentHistory,
                subtitle: 'Review purpose-wise consent or withdraw anytime',
                onTap: () => context.push(RouteNames.privacyConsent),
              ),
              _settingsTile(
                icon: Icons.file_download,
                title: l10n.exportMyData,
                subtitle: 'Download your profile and listing records as JSON/PDF',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data export generated: farmer_records_mock.json (48 KB)'),
                      backgroundColor: AppColors.primaryGreen,
                    ),
                  );
                },
              ),
              _settingsTile(
                icon: Icons.delete_forever,
                title: l10n.deleteAccount,
                subtitle: 'Permanently remove your account and listings',
                titleColor: AppColors.errorRed,
                onTap: () => context.push(RouteNames.deleteAccount),
              ),
              const SizedBox(height: 16),

              // Section 4: Help, Helpline & Logout
              _sectionHeader('Support & Helplines'),
              _settingsTile(
                icon: Icons.phone_in_talk,
                title: 'Kisan Call Centre (Toll Free)',
                subtitle: 'Dial 1800-180-1551 (6:00 AM - 10:00 PM)',
                onTap: () {},
              ),
              _settingsTile(
                icon: Icons.contact_support,
                title: 'PMFBY Crop Insurance Helpline',
                subtitle: 'Dial 14447',
                onTap: () {},
              ),
              const SizedBox(height: 24),

              AccessibleButton(
                label: l10n.logout,
                icon: Icons.logout,
                variant: ButtonVariant.outline,
                onPressed: () {
                  ref.read(currentUserProvider.notifier).clear();
                  context.go(RouteNames.splash);
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0, bottom: 8.0, top: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryGreenDark,
        ),
      ),
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListTile(
        leading: Icon(icon, color: titleColor ?? AppColors.primaryGreen),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: titleColor ?? AppColors.textLight,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  Widget _offlinePackTile({
    required String name,
    required String size,
    required bool isDownloaded,
    required VoidCallback onToggle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(
            isDownloaded ? Icons.download_done : Icons.cloud_download,
            color: isDownloaded ? AppColors.successGreen : AppColors.textMutedLight,
            size: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Size: $size • ${isDownloaded ? "Installed for offline use" : "Not downloaded"}',
                  style: TextStyle(
                    fontSize: 13,
                    color: isDownloaded
                        ? AppColors.successGreen
                        : AppColors.textMutedLight,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isDownloaded ? Icons.delete_outline : Icons.download,
              color: isDownloaded ? AppColors.errorRed : AppColors.primaryGreen,
            ),
            onPressed: onToggle,
            tooltip: isDownloaded ? 'Delete Pack' : 'Download Pack',
          ),
        ],
      ),
    );
  }
}

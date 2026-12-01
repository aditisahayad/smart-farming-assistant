import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/scheme_models.dart';

class SchemeDetailScreen extends ConsumerStatefulWidget {
  final String schemeId;
  final GovtScheme? initialScheme;

  const SchemeDetailScreen({
    super.key,
    required this.schemeId,
    this.initialScheme,
  });

  @override
  ConsumerState<SchemeDetailScreen> createState() => _SchemeDetailScreenState();
}

class _SchemeDetailScreenState extends ConsumerState<SchemeDetailScreen> {
  GovtScheme? _scheme;
  bool _isLoading = false;
  bool _alertSet = false;

  @override
  void initState() {
    super.initState();
    _scheme = widget.initialScheme;
    if (_scheme == null) {
      _loadScheme();
    }
  }

  void _loadScheme() async {
    setState(() => _isLoading = true);
    final repo = ref.read(schemeRepositoryProvider);
    final s = await repo.getSchemeById(widget.schemeId);
    if (!mounted) return;
    setState(() {
      _scheme = s;
      _isLoading = false;
    });
  }

  void _openOfficialPortal(String url) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.open_in_browser, color: AppColors.primaryGreen),
            SizedBox(width: 8),
            Text('Official Portal'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'You are leaving the app to visit the authorized government portal:',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 10),
            SelectableText(
              url,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.infoBlue,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'No login details or passwords are requested by Smart Farming Assistant.',
              style: TextStyle(fontSize: 12, color: AppColors.textMutedLight),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Opening official portal: $url (DEMO)'),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
            },
            child: const Text('Proceed to Portal'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_isLoading || _scheme == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Government Scheme')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final s = _scheme!;
    final readAloudText =
        '${s.title}. ${s.shortSummary}. ${s.detailedBenefit}. Note: Final grant is decided solely by the government nodal agency.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scheme Details'),
        actions: [
          IconButton(
            icon: Icon(s.isSaved ? Icons.bookmark : Icons.bookmark_border),
            tooltip: 'Bookmark Scheme',
            onPressed: () async {
              final repo = ref.read(schemeRepositoryProvider);
              await repo.toggleSaveScheme(s.id);
              setState(() {
                _scheme = s.copyWith(isSaved: !s.isSaved);
              });
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: readAloudText,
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
              // Mandatory Disclaimer
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.demoBannerBg,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined,
                        color: AppColors.demoBannerText, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.eligibilityDisclaimer,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.demoBannerText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Title & Department Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.ministryOrDepartment,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textMutedLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Divider(height: 20),
                    const Text(
                      'Financial & Subsidy Benefit:',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      s.detailedBenefit,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textLight,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Eligibility Criteria Checklist
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.rule, color: AppColors.primaryGreen),
                        SizedBox(width: 8),
                        Text(
                          'Eligibility Criteria:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...s.eligibilityCriteria.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.check_circle_outline,
                                  color: AppColors.primaryGreen, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  c,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Required Documents List
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.folder_outlined, color: AppColors.accentAmberDark),
                        SizedBox(width: 8),
                        Text(
                          'Required Documents:',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...s.requiredDocuments.map((doc) => Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: Row(
                            children: [
                              const Icon(Icons.description, size: 18, color: AppColors.textMutedLight),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  doc,
                                  style: const TextStyle(fontSize: 14, color: AppColors.textLight),
                                ),
                              ),
                            ],
                          ),
                        )),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Verification Metadata & Official Portal
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_outlined, size: 20, color: AppColors.primaryGreen),
                        const SizedBox(width: 8),
                        Text(
                          '${l10n.lastVerifiedDate}: ${s.lastVerifiedDate.day}/${s.lastVerifiedDate.month}/${s.lastVerifiedDate.year}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Official Source: ${s.officialSourceName}',
                      style: const TextStyle(fontSize: 12, color: AppColors.textMutedLight),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Application Deadline: ${s.applicationDeadline}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.errorRed,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Official Portal Link Button
              AccessibleButton(
                label: 'Visit Official Portal (${s.officialPortalUrl.replaceAll("https://", "")})',
                icon: Icons.open_in_browser,
                variant: ButtonVariant.primary,
                onPressed: () => _openOfficialPortal(s.officialPortalUrl),
              ),
              const SizedBox(height: 12),

              // Deadline Reminder Action
              AccessibleButton(
                label: _alertSet ? 'Deadline Alert Active' : 'Set Deadline Reminder Alert',
                icon: _alertSet ? Icons.notifications_active : Icons.notification_add,
                variant: ButtonVariant.outline,
                onPressed: () {
                  setState(() => _alertSet = true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Reminder set: You will be notified 7 days before deadline.'),
                      backgroundColor: AppColors.primaryGreen,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

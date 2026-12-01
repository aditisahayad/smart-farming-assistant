import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/language_suggestion.dart';
import '../../../../core/l10n/supported_locales.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';

class LanguagePickerScreen extends ConsumerStatefulWidget {
  final String? detectedState;

  const LanguagePickerScreen({super.key, this.detectedState});

  @override
  ConsumerState<LanguagePickerScreen> createState() =>
      _LanguagePickerScreenState();
}

class _LanguagePickerScreenState extends ConsumerState<LanguagePickerScreen> {
  AppLocaleInfo? _suggestedLocale;
  String _selectedCode = 'en';

  @override
  void initState() {
    super.initState();
    if (widget.detectedState != null) {
      _suggestedLocale =
          LanguageSuggestionService.suggestLanguageForState(widget.detectedState);
      _selectedCode = _suggestedLocale!.code;
    } else {
      _selectedCode = ref.read(currentLocaleProvider).languageCode;
    }
  }

  void _onConfirmLanguage() {
    // Manual choice permanently applied to app state
    ref.read(currentLocaleProvider.notifier).setByCode(_selectedCode);
    context.go(RouteNames.roleSelection);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectLanguageTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: '${l10n.selectLanguageTitle}. Please choose your regional language.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Suggested Language Box (if detected from location)
            if (_suggestedLocale != null)
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.accentAmber, width: 2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: AppColors.accentAmberDark, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.suggestedLanguage} (${widget.detectedState})',
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textMutedLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${_suggestedLocale!.nativeName} (${_suggestedLocale!.englishName})',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Radio<String>(
                      value: _suggestedLocale!.code,
                      groupValue: _selectedCode,
                      activeColor: AppColors.primaryGreen,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCode = val);
                      },
                    ),
                  ],
                ),
              ),

            // Header for all 23 languages
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  const Icon(Icons.translate, color: AppColors.primaryGreen),
                  const SizedBox(width: 8),
                  Text(
                    'All Languages (${SupportedLocales.all.length})',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),

            // Full 23 Languages Grid with Native Names
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: SupportedLocales.all.length,
                separatorBuilder: (context, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final localeInfo = SupportedLocales.all[index];
                  final isSelected = localeInfo.code == _selectedCode;

                  return InkWell(
                    onTap: () {
                      setState(() {
                        _selectedCode = localeInfo.code;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryGreen.withOpacity(0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localeInfo.nativeName,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? AppColors.primaryGreenDark
                                        : AppColors.textLight,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${localeInfo.englishName} • ${localeInfo.isComplete ? "Complete" : "Translation pending"}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: localeInfo.isComplete
                                        ? AppColors.primaryGreen
                                        : AppColors.textMutedLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Radio<String>(
                            value: localeInfo.code,
                            groupValue: _selectedCode,
                            activeColor: AppColors.primaryGreen,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedCode = val);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Confirm Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: AccessibleButton(
                label: l10n.continueBtn,
                icon: Icons.check,
                variant: ButtonVariant.primary,
                onPressed: _onConfirmLanguage,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

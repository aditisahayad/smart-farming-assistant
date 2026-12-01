import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/l10n/language_suggestion.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';

class LocationOnboardingScreen extends ConsumerStatefulWidget {
  const LocationOnboardingScreen({super.key});

  @override
  ConsumerState<LocationOnboardingScreen> createState() =>
      _LocationOnboardingScreenState();
}

class _LocationOnboardingScreenState
    extends ConsumerState<LocationOnboardingScreen> {
  bool _isLoading = false;
  String? _selectedManualState;

  static const List<String> indianStates = [
    'Andhra Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu and Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];

  void _handleAllowLocation() async {
    setState(() => _isLoading = true);
    // Simulate approximate location resolution
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);

    // Default simulated location: Gujarat (can suggest Gujarati)
    context.go('${RouteNames.languagePicker}?detectedState=Gujarat');
  }

  void _handleManualSelect(String stateName) {
    context.go('${RouteNames.languagePicker}?detectedState=$stateName');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.locationRationale.substring(0, 22) + '...'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: l10n.locationRationale,
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on,
                    size: 56,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Help Us Personalize Your Experience',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.locationRationale,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textMutedLight,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Note: We only use approximate location. No continuous background tracking.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMutedLight,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),

              // Primary Action: Allow Location
              AccessibleButton(
                label: l10n.allowLocation,
                icon: Icons.my_location,
                isLoading: _isLoading,
                variant: ButtonVariant.primary,
                onPressed: _handleAllowLocation,
              ),
              const SizedBox(height: 16),

              // Secondary Action: Enter State Manually
              AccessibleButton(
                label: l10n.enterLocationManually,
                icon: Icons.edit_location_alt,
                variant: ButtonVariant.outline,
                onPressed: () {
                  _showStateSelectionBottomSheet(context);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _showStateSelectionBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'Select Your State',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: indianStates.length,
                    itemBuilder: (context, index) {
                      final state = indianStates[index];
                      final suggested =
                          LanguageSuggestionService.suggestLanguageForState(state);

                      return ListTile(
                        leading: const Icon(Icons.location_city,
                            color: AppColors.primaryGreen),
                        title: Text(
                          state,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Suggested: ${suggested.englishName} (${suggested.nativeName})',
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.pop(ctx);
                          _handleManualSelect(state);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

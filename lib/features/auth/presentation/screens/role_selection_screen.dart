import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/auth_models.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole _selectedRole = UserRole.farmer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.roleSelectionTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: '${l10n.roleSelectionTitle}. Choose Farmer to sell produce and diagnose crops, or Business Buyer to purchase crops.',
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
              Text(
                l10n.roleSelectionTitle,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Please select how you intend to use Smart Farming Assistant',
                style: TextStyle(
                  fontSize: 16,
                  color: AppColors.textMutedLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // Farmer Role Card
              _RoleChoiceCard(
                title: l10n.farmerRoleTitle,
                subtitle: l10n.farmerRoleSubtitle,
                icon: Icons.agriculture,
                isSelected: _selectedRole == UserRole.farmer,
                onTap: () => setState(() => _selectedRole = UserRole.farmer),
              ),
              const SizedBox(height: 16),

              // Business Role Card
              _RoleChoiceCard(
                title: l10n.businessRoleTitle,
                subtitle: l10n.businessRoleSubtitle,
                icon: Icons.storefront,
                isSelected: _selectedRole == UserRole.business,
                onTap: () => setState(() => _selectedRole = UserRole.business),
              ),

              const Spacer(),

              AccessibleButton(
                label: l10n.continueBtn,
                icon: Icons.arrow_forward,
                variant: ButtonVariant.primary,
                onPressed: () {
                  context.go(
                    '${RouteNames.privacyConsent}?role=${_selectedRole.name}',
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      label: '$title: $subtitle',
      child: Material(
        color: isSelected ? AppColors.surfaceLight : AppColors.surfaceCardLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        elevation: isSelected ? 3 : 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          child: Container(
            constraints: const BoxConstraints(minHeight: 100),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(
                color: isSelected ? AppColors.primaryGreen : AppColors.borderLight,
                width: isSelected ? 2.5 : 1.2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primaryGreen
                        : AppColors.borderLight.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 32,
                    color: isSelected ? Colors.white : AppColors.primaryGreen,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? AppColors.primaryGreenDark
                              : AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textMutedLight,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isSelected ? AppColors.primaryGreen : AppColors.textMutedLight,
                  size: 26,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

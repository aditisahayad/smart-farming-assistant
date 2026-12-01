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

class AccountDeletionScreen extends ConsumerStatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  ConsumerState<AccountDeletionScreen> createState() =>
      _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends ConsumerState<AccountDeletionScreen> {
  bool _understandRetention = false;
  bool _isLoading = false;
  String _selectedReason = 'No longer cultivating crops this season';

  final List<String> _reasons = [
    'No longer cultivating crops this season',
    'Switching to a different mobile phone number',
    'Found buyers outside the marketplace',
    'Privacy concerns regarding data storage',
    'Other personal reasons',
  ];

  void _handleConfirmDelete() async {
    final l10n = AppLocalizations.of(context);

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: AppColors.errorRed, size: 28),
            const SizedBox(width: 8),
            Text(l10n.deleteAccount),
          ],
        ),
        content: const Text(
          'Are you sure you want to permanently delete your account? This action cannot be undone.',
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    setState(() => _isLoading = true);

    final user = ref.read(currentUserProvider);
    final profileRepo = ref.read(profileRepositoryProvider);

    await profileRepo.requestAccountDeletion(
      userId: user?.id ?? 'demo-user',
      reason: _selectedReason,
    );

    ref.read(currentUserProvider.notifier).clear();

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Your account deletion request has been registered.'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );

    context.go(RouteNames.splash);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.deleteAccount),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Account deletion notice. ${l10n.deleteAccountWarning}',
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
                  padding: const EdgeInsets.all(18),
                  decoration: const BoxDecoration(
                    color: AppColors.errorRedLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_forever,
                    size: 56,
                    color: AppColors.errorRed,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.deleteAccount,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.errorRed,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),

              // Mandatory Data Retention Explanation
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, color: AppColors.primaryGreen),
                        SizedBox(width: 8),
                        Text(
                          'What Happens to Your Data:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.deleteAccountWarning,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textLight,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '• Immediately Removed: Your profile name, mobile login credentials, active marketplace crop listings, farm boundary maps, and disease photos.\n'
                      '• Retained as Required by Law: Tax invoices, completed payment receipts, and statutory transaction audit logs (mandated by agricultural marketing regulations).',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMutedLight,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'Please select a reason for leaving:',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedReason,
                isExpanded: true,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.help_outline, color: AppColors.primaryGreen),
                ),
                items: _reasons
                    .map((r) => DropdownMenuItem(
                          value: r,
                          child: Text(r, style: const TextStyle(fontSize: 14)),
                        ))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedReason = val);
                },
              ),
              const SizedBox(height: 20),

              // Confirmation Checkbox
              CheckboxListTile(
                value: _understandRetention,
                activeColor: AppColors.errorRed,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'I understand that my account will be permanently deleted and this action cannot be reversed.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                onChanged: (val) =>
                    setState(() => _understandRetention = val ?? false),
              ),
              const SizedBox(height: 28),

              AccessibleButton(
                label: 'Confirm & Delete Account',
                icon: Icons.delete_forever,
                isLoading: _isLoading,
                variant: ButtonVariant.danger,
                onPressed: _understandRetention ? _handleConfirmDelete : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

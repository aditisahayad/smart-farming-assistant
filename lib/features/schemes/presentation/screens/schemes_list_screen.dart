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
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/scheme_models.dart';

class SchemesListScreen extends ConsumerStatefulWidget {
  const SchemesListScreen({super.key});

  @override
  ConsumerState<SchemesListScreen> createState() => _SchemesListScreenState();
}

class _SchemesListScreenState extends ConsumerState<SchemesListScreen> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _selectedState = 'Central';

  final List<String> _categories = [
    'All',
    'Small & Marginal',
    'Women Farmers',
    'SC/ST',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final schemeRepo = ref.watch(schemeRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.schemesTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Government Schemes and Subsidies for farmers. Filter by landholding, category, or crop. Final grant is determined by the nodal agency.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search Input Field
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search schemes by keyword (e.g. Kisan, Drip, Tractor)...',
                  prefixIcon: const Icon(Icons.search, color: AppColors.primaryGreen),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Category Filter Chips Strip
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(cat),
                      selected: isSelected,
                      selectedColor: AppColors.primaryGreen.withOpacity(0.18),
                      checkmarkColor: AppColors.primaryGreen,
                      labelStyle: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? AppColors.primaryGreenDark : AppColors.textLight,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedCategory = cat);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            // Mandatory "May be eligible" Disclaimer & Last Sync Bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceCardLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: AppColors.primaryGreen),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'May be eligible • Official links provided • Last synced: Today',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMutedLight,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Schemes List
            Expanded(
              child: FutureBuilder<List<GovtScheme>>(
                future: schemeRepo.getSchemes(
                  searchQuery: _searchController.text.trim(),
                  category: _selectedCategory == 'All' ? null : _selectedCategory,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final schemes = snapshot.data ?? [];

                  if (schemes.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.account_balance_outlined,
                      title: 'No Matching Schemes Found',
                      description: 'Try adjusting your search keywords or category filters.',
                      actionLabel: 'Reset Filters',
                      actionIcon: Icons.refresh,
                      onAction: () {
                        setState(() {
                          _searchController.clear();
                          _selectedCategory = 'All';
                        });
                      },
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: schemes.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final scheme = schemes[index];

                      return InkWell(
                        onTap: () => context.push('/schemes/${scheme.id}', extra: scheme),
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                            border: Border.all(color: AppColors.borderLight),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      scheme.title,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textLight,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      scheme.isSaved
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: AppColors.primaryGreen,
                                    ),
                                    onPressed: () async {
                                      await schemeRepo.toggleSaveScheme(scheme.id);
                                      setState(() {});
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                scheme.ministryOrDepartment,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMutedLight,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                scheme.shortSummary,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textLight,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreen.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'May Be Eligible',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryGreenDark,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    'View Eligibility',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios,
                                      size: 14, color: AppColors.primaryGreen),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

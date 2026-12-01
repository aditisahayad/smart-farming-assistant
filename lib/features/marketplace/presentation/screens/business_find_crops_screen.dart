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
import '../../domain/marketplace_models.dart';

class BusinessFindCropsScreen extends ConsumerStatefulWidget {
  const BusinessFindCropsScreen({super.key});

  @override
  ConsumerState<BusinessFindCropsScreen> createState() =>
      _BusinessFindCropsScreenState();
}

class _BusinessFindCropsScreenState extends ConsumerState<BusinessFindCropsScreen> {
  final _searchController = TextEditingController();
  String _selectedCropFilter = 'All';

  final List<String> _cropFilters = [
    'All',
    'Wheat',
    'Paddy',
    'Onion',
    'Cotton',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final marketRepo = ref.watch(marketplaceRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navFindCrops),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Find crops. Browse verified lots directly from farmers. Filter by crop, grade, and pickup district.',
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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by crop, variety, or district...',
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

            // Quick Crop Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: _cropFilters.map((crop) {
                  final isSelected = _selectedCropFilter == crop;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(crop),
                      selected: isSelected,
                      selectedColor: AppColors.primaryGreen.withOpacity(0.18),
                      checkmarkColor: AppColors.primaryGreen,
                      labelStyle: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? AppColors.primaryGreenDark : AppColors.textLight,
                      ),
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedCropFilter = crop);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            // Privacy & Mandi Benchmark Notice
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceCardLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield, size: 18, color: AppColors.primaryGreen),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Farmer identity & farm address masked until offer accepted. Escrow secured.',
                      style: TextStyle(fontSize: 12, color: AppColors.textMutedLight),
                    ),
                  ),
                ],
              ),
            ),

            // Listings List
            Expanded(
              child: FutureBuilder<List<CropListing>>(
                future: marketRepo.getListings(
                  crop: _selectedCropFilter == 'All' ? null : _selectedCropFilter,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var listings = snapshot.data ?? [];

                  if (_searchController.text.trim().isNotEmpty) {
                    final q = _searchController.text.trim().toLowerCase();
                    listings = listings
                        .where((l) =>
                            l.cropName.toLowerCase().contains(q) ||
                            l.pickupDistrict.toLowerCase().contains(q) ||
                            l.variety.toLowerCase().contains(q))
                        .toList();
                  }

                  if (listings.isEmpty) {
                    return EmptyStateView(
                      icon: Icons.search_off,
                      title: 'No Matching Crops Found',
                      description: 'Try adjusting your crop filters or search term.',
                      actionLabel: 'Reset Search',
                      actionIcon: Icons.refresh,
                      onAction: () {
                        setState(() {
                          _searchController.clear();
                          _selectedCropFilter = 'All';
                        });
                      },
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: listings.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final l = listings[index];

                      return InkWell(
                        onTap: () => context.push('/market/listing/${l.id}', extra: l),
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l.cropName,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textLight,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${l.variety} • ${l.grade}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppColors.textMutedLight,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreen.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '₹${l.expectedPricePerUnit.toInt()}/qtl',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryGreenDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  const Icon(Icons.scale, size: 18, color: AppColors.primaryGreen),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${l.quantityQuintals.toInt()} ${l.unit}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  const Icon(Icons.place, size: 18, color: AppColors.accentAmberDark),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${l.pickupDistrict}, ${l.state}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Harvested: ${l.harvestDate} • Farmer: Verified Partner',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMutedLight,
                                ),
                              ),
                              const Divider(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    'Address & Phone: Protected',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMutedLight,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  ElevatedButton.icon(
                                    icon: const Icon(Icons.gavel, size: 16),
                                    label: const Text('Make Offer'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accentAmber,
                                      foregroundColor: AppColors.textLight,
                                    ),
                                    onPressed: () =>
                                        context.push('/market/listing/${l.id}', extra: l),
                                  ),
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

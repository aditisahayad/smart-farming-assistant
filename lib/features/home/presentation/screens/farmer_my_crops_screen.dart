import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';

class FarmerMyCropsScreen extends ConsumerWidget {
  const FarmerMyCropsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    final crops = [
      {
        'crop': 'Sharbati Wheat',
        'variety': 'C-306 Golden',
        'area': '2.5 Acres',
        'sownDate': '15 Nov 2024',
        'stage': 'Vegetative Canopy',
        'status': 'Healthy',
      },
      {
        'crop': 'BT Cotton',
        'variety': 'Bollgard II',
        'area': '1.5 Acres',
        'sownDate': '20 Jul 2024',
        'stage': 'Boll Maturation',
        'status': 'Monitor Pests',
      },
      {
        'crop': 'Castor',
        'variety': 'GCH-7 Hybrid',
        'area': '0.5 Acres',
        'sownDate': '10 Aug 2024',
        'stage': 'Capsule Filling',
        'status': 'Healthy',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Crops & Field Health'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'My Crops screen. Track the health of your planted crops, view satellite vegetation health index, or scan a leaf for pests.',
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
              // Satellite NDVI Quick Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.primaryGreen, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.satellite_alt, color: AppColors.primaryGreen, size: 26),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Satellite Crop Health (DEMO)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.successGreen.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'NDVI 0.72 (Vigorous)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.successGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Field Plot 14 (4.5 Acres, Mogri): Canopy greenness is optimal. Intended Source: ISRO VEDAS / Bhuvan open data.',
                      style: TextStyle(fontSize: 13, color: AppColors.textLight, height: 1.35),
                    ),
                    const SizedBox(height: 12),
                    AccessibleButton(
                      label: 'View Farm Boundary & Trend Map',
                      icon: Icons.map,
                      variant: ButtonVariant.outline,
                      onPressed: () => context.push(RouteNames.farmBoundaryMap),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Active Farm Crops (Rabi 2024-25)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Crops list
              ...crops.map((c) {
                final isWarning = c['status'] != 'Healthy';
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(
                      color: isWarning ? AppColors.warningOrange : AppColors.borderLight,
                      width: isWarning ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            c['crop']!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isWarning
                                  ? AppColors.warningOrange.withOpacity(0.15)
                                  : AppColors.successGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              c['status']!,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isWarning ? AppColors.warningOrange : AppColors.successGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Variety: ${c['variety']} • Area: ${c['area']}',
                        style: const TextStyle(fontSize: 14, color: AppColors.textMutedLight),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sowing: ${c['sownDate']} • Current Stage: ${c['stage']}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.camera_alt, size: 18),
                              label: const Text('Scan Leaf'),
                              onPressed: () => context.push(RouteNames.scanCrop),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.storefront, size: 18),
                              label: const Text('Sell Harvest'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => context.go(RouteNames.farmerMarket),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

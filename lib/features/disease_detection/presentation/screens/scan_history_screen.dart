import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../domain/diagnosis_models.dart';

class ScanHistoryScreen extends ConsumerWidget {
  const ScanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diagnosisRepo = ref.watch(diagnosisRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Diagnosis History'),
      ),
      body: FutureBuilder<List<DiagnosisRecord>>(
        future: diagnosisRepo.getHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final records = snapshot.data ?? [];

          if (records.isEmpty) {
            return EmptyStateView(
              icon: Icons.camera_alt_outlined,
              title: 'No Plant Scans Yet',
              description: 'Take a photo of any crop leaf showing spots or pests to get an automated health check.',
              actionLabel: 'Scan a Crop Leaf',
              actionIcon: Icons.camera_alt,
              onAction: () => context.push(RouteNames.scanCrop),
            );
          }

          return Column(
            children: [
              const DemoBanner(
                customMessage: 'DEMO DATA: Past plant disease history stored locally on device.',
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: records.length,
                  separatorBuilder: (context, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final r = records[index];
                    return InkWell(
                      onTap: () => context.push(RouteNames.scanResult, extra: r),
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.eco, color: AppColors.primaryGreen, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        r.cropName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${r.timestamp.day}/${r.timestamp.month}/${r.timestamp.year}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMutedLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    r.likelyDiseaseOrPest ?? 'Uncertain (Expert Advised)',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: r.likelyDiseaseOrPest != null
                                          ? AppColors.textLight
                                          : AppColors.accentAmberDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Text(
                                        'Confidence: ${r.confidencePercentage.toInt()}%',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMutedLight,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        '• ${r.severity}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.primaryGreenDark,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMutedLight),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

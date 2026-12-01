import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/satellite_models.dart';

class FarmBoundaryMapScreen extends ConsumerStatefulWidget {
  const FarmBoundaryMapScreen({super.key});

  @override
  ConsumerState<FarmBoundaryMapScreen> createState() =>
      _FarmBoundaryMapScreenState();
}

class _FarmBoundaryMapScreenState extends ConsumerState<FarmBoundaryMapScreen> {
  int _selectedViewMode = 0; // 0 = Boundary Drawing, 1 = NDVI Vegetation Index
  final List<Offset> _polygonPoints = [
    const Offset(60, 60),
    const Offset(260, 40),
    const Offset(290, 220),
    const Offset(80, 240),
  ];

  bool _isLoading = false;
  SatelliteObservationData? _ndviData;

  @override
  void initState() {
    super.initState();
    _loadSatelliteData();
  }

  void _loadSatelliteData() async {
    final satelliteRepo = ref.read(satelliteRepositoryProvider);
    final data = await satelliteRepo.getVegetationNdviData('farm-patel-01');
    if (!mounted) return;
    setState(() {
      _ndviData = data;
    });
  }

  void _handleCanvasTap(TapUpDetails details) {
    if (_selectedViewMode == 0 && _polygonPoints.length < 8) {
      setState(() {
        _polygonPoints.add(details.localPosition);
      });
    }
  }

  void _clearPoints() {
    setState(() {
      _polygonPoints.clear();
    });
  }

  void _saveBoundary() async {
    setState(() => _isLoading = true);
    final satelliteRepo = ref.read(satelliteRepositoryProvider);

    final boundary = FarmBoundary(
      farmId: 'farm-patel-01',
      farmName: 'Mogri North Field (Plot 14)',
      polygonPoints: _polygonPoints.map((p) => GeoPoint(22.56 + p.dx / 10000, 72.92 + p.dy / 10000)).toList(),
      calculatedAreaAcres: 4.5,
    );

    await satelliteRepo.saveFarmBoundary(boundary);

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Farm boundary polygon saved successfully (4.5 Acres calculated).'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final readAloud =
        'Satellite Farm Boundary and Vegetation Index. Current NDVI is 0.72, showing vigorous vegetative foliage. Intended data source is ISRO VEDAS and Bhuvan open data. Satellite data is never a disease diagnosis.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Boundary & NDVI'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: readAloud,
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
              // Mandatory Demo Notice with ISRO VEDAS / Bhuvan Citation
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.demoBannerBg,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.satellite_outlined,
                        color: AppColors.demoBannerText, size: 26),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.satelliteDemoNotice,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.demoBannerText,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // View Mode Selector Segmented Button
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(
                    value: 0,
                    label: Text('Edit Boundary Map', style: TextStyle(fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.edit_location_alt),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text('NDVI Health Trend', style: TextStyle(fontWeight: FontWeight.bold)),
                    icon: Icon(Icons.show_chart),
                  ),
                ],
                selected: {_selectedViewMode},
                onSelectionChanged: (set) {
                  setState(() => _selectedViewMode = set.first);
                },
              ),
              const SizedBox(height: 16),

              if (_selectedViewMode == 0) ...[
                // Boundary Drawing Canvas Mode
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Tap map to set corner boundary points:',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.refresh, size: 16),
                            label: const Text('Reset Points'),
                            onPressed: _clearPoints,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Interactive Map Canvas Placeholder
                      GestureDetector(
                        onTapUp: _handleCanvasTap,
                        child: Container(
                          width: double.infinity,
                          height: 280,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primaryGreen, width: 2),
                          ),
                          child: CustomPaint(
                            painter: _PolygonCanvasPainter(points: _polygonPoints),
                            child: Stack(
                              children: [
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.85),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Points: ${_polygonPoints.length} • Area: ~4.5 Acres',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryGreenDark,
                                      ),
                                    ),
                                  ),
                                ),
                                const Center(
                                  child: Text(
                                    'Plot 14 - Mogri North Field\n(Placeholder Farm Canvas)',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Color(0xFF2E7D32),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                AccessibleButton(
                  label: 'Save Farm Boundary Polygon',
                  icon: Icons.check,
                  isLoading: _isLoading,
                  variant: ButtonVariant.primary,
                  onPressed: _saveBoundary,
                ),
              ] else ...[
                // NDVI Satellite Trend Mode
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.borderLight, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Current Foliage Health',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.successGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'NDVI 0.72 (Vigorous)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.successGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Observation Date: ${_ndviData?.observationDate.day}/${_ndviData?.observationDate.month}/${_ndviData?.observationDate.year}',
                        style: const TextStyle(fontSize: 13, color: AppColors.textMutedLight),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Source: ${_ndviData?.intendedDataSource}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryGreenDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Divider(height: 24),

                      // Weekly Trend Progression Bar Chart (KaTeX / Bar representation)
                      const Text(
                        '4-Week NDVI Progression Trend:',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ...?_ndviData?.weeklyHistory.map((pt) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${pt.date.day}/${pt.date.month}: ${pt.vegetationHealthClass}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  Text(
                                    'NDVI ${pt.ndviValue.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryGreenDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: pt.ndviValue,
                                  minHeight: 8,
                                  backgroundColor: AppColors.borderLight,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    pt.ndviValue > 0.6
                                        ? AppColors.primaryGreen
                                        : AppColors.accentAmberDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 16),

                      // Cloud-Gap & Small Field Warnings
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCardLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.cloud_queue, size: 18, color: AppColors.accentAmberDark),
                                SizedBox(width: 6),
                                Text(
                                  'Cloud-Gap & Resolution Guidance:',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.cloudCoverWarning,
                              style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Plots under 0.5 ha require ground verification as satellite pixel resolution averages 10-30 meters.',
                              style: TextStyle(fontSize: 12, color: AppColors.textMutedLight),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolygonCanvasPainter extends CustomPainter {
  final List<Offset> points;

  _PolygonCanvasPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final fillPaint = Paint()
      ..color = AppColors.primaryGreen.withOpacity(0.25)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = AppColors.primaryGreen
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final pointPaint = Paint()
      ..color = AppColors.accentAmberDark
      ..style = PaintingStyle.fill;

    if (points.length >= 3) {
      final path = Path();
      path.moveTo(points.first.dx, points.first.dy);
      for (int i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      path.close();
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, borderPaint);
    } else if (points.length == 2) {
      canvas.drawLine(points[0], points[1], borderPaint);
    }

    for (final pt in points) {
      canvas.drawCircle(pt, 6, pointPaint);
      canvas.drawCircle(pt, 7, borderPaint..strokeWidth = 1.5);
    }
  }

  @override
  bool shouldRepaint(covariant _PolygonCanvasPainter oldDelegate) {
    return oldDelegate.points.length != points.length;
  }
}

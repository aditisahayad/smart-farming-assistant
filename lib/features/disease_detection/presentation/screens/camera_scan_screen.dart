import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/widgets/accessible_button.dart';
import '../../../../core/widgets/demo_banner.dart';
import '../../../../core/widgets/listen_button.dart';
import '../../domain/diagnosis_models.dart';

class CameraScanScreen extends ConsumerStatefulWidget {
  const CameraScanScreen({super.key});

  @override
  ConsumerState<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends ConsumerState<CameraScanScreen> {
  bool _isTorchOn = false;
  final List<String> _capturedPhotos = [];
  final _questionController = TextEditingController();

  bool _isAnalyzing = false;
  QualityCheckResult? _qualityError;
  bool _consentTraining = true;

  @override
  void initState() {
    super.initState();
    // Start with 1 default simulated captured photo
    _capturedPhotos.add('mock_assets/crop_leaf_sample_1.jpg');
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  void _capturePhoto(String simulatedType) {
    if (_capturedPhotos.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 3 photos allowed for one scan analysis.'),
          backgroundColor: AppColors.accentAmberDark,
        ),
      );
      return;
    }

    setState(() {
      _qualityError = null;
      _capturedPhotos.add('mock_assets/crop_${simulatedType}_${_capturedPhotos.length + 1}.jpg');
    });
  }

  void _removePhoto(int index) {
    setState(() {
      _capturedPhotos.removeAt(index);
      _qualityError = null;
    });
  }

  void _runAnalysis({String? testScenario}) async {
    if (_capturedPhotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please capture at least 1 leaf photo first.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    final diagnosisRepo = ref.read(diagnosisRepositoryProvider);
    final lastPhoto = _capturedPhotos.last;

    // Quality gate check
    final quality = await diagnosisRepo.checkImageQuality(
      testScenario != null ? 'mock_$testScenario' : lastPhoto,
    );

    if (!quality.isValid) {
      setState(() {
        _qualityError = quality;
      });
      return;
    }

    // Pass quality gate -> analyzing state
    setState(() {
      _qualityError = null;
      _isAnalyzing = true;
    });

    final isOffline = globalNetworkNotifier.isOffline;

    final record = await diagnosisRepo.analyzeCrop(
      imagePaths: _capturedPhotos,
      textQuestion: testScenario ?? _questionController.text.trim(),
      isOfflineMode: isOffline,
      consentForTraining: _consentTraining,
    );

    if (!mounted) return;
    setState(() => _isAnalyzing = false);

    // Navigate to scan result
    context.push(RouteNames.scanResult, extra: record);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (_isAnalyzing) {
      return Scaffold(
        backgroundColor: AppColors.backgroundLight,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(
                      width: 90,
                      height: 90,
                      child: CircularProgressIndicator(
                        strokeWidth: 4,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
                      ),
                    ),
                    const Icon(
                      Icons.eco,
                      size: 44,
                      color: AppColors.primaryGreen,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  l10n.analyzingCrop,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreenDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Running computer vision crop health model on leaf patterns & symptoms...',
                  style: TextStyle(fontSize: 15, color: AppColors.textMutedLight, height: 1.4),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Crop Leaf'),
        actions: [
          IconButton(
            icon: Icon(
              _isTorchOn ? Icons.flash_on : Icons.flash_off,
              color: _isTorchOn ? AppColors.accentAmber : Colors.white,
            ),
            tooltip: 'Toggle Flash / Torch',
            onPressed: () {
              setState(() => _isTorchOn = !_isTorchOn);
            },
          ),
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: 'Past Scans',
            onPressed: () => context.push(RouteNames.scanHistory),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ListenButton(
              textToSpeak:
                  'Position the diseased leaf clearly within the on-screen framing guide. You can take up to 3 photos.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Quality Check Warning (if triggered)
            if (_qualityError != null)
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.errorRedLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.errorRed, width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.errorRed, size: 28),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.qualityCheckTitle,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.errorRed,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _qualityError!.message,
                            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.errorRed,
                        backgroundColor: Colors.white,
                      ),
                      onPressed: () => setState(() => _qualityError = null),
                      child: Text(l10n.retakePhoto),
                    ),
                  ],
                ),
              ),

            // Camera Viewfinder Area with Framing Guide
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Simulated Camera Viewfinder Background
                  Container(
                    width: double.infinity,
                    color: Colors.grey.shade900,
                    child: Center(
                      child: Icon(
                        Icons.photo_camera_back,
                        size: 100,
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                  ),

                  // Framing Guide Box (Target area for leaf)
                  Container(
                    width: MediaQuery.of(context).size.width * 0.82,
                    height: MediaQuery.of(context).size.width * 0.82,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _qualityError != null
                            ? AppColors.errorRed
                            : AppColors.primaryGreen,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              l10n.scanPlantGuide,
                              style: const TextStyle(color: Colors.white, fontSize: 13),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        // Corner framing notches
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            'Hold camera steady • 15 cm distance',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Torch indicator overlay
                  if (_isTorchOn)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.lightbulb, size: 16, color: AppColors.textLight),
                            SizedBox(width: 4),
                            Text('Torch On',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textLight)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Bottom Control Panel (Photos strip, question input, capture actions)
            Container(
              color: AppColors.surfaceLight,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  // Captured Photo Thumbnails Strip (Up to 3 photos)
                  Row(
                    children: [
                      const Text(
                        'Photos (Up to 3):',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 10),
                      ...List.generate(_capturedPhotos.length, (idx) {
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceCardLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.primaryGreen, width: 1.5),
                          ),
                          child: Stack(
                            children: [
                              const Center(
                                child: Icon(Icons.eco, color: AppColors.primaryGreen, size: 22),
                              ),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: InkWell(
                                  onTap: () => _removePhoto(idx),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: AppColors.errorRed,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (_capturedPhotos.length < 3)
                        InkWell(
                          onTap: () => _capturePhoto('leaf'),
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCardLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.borderLight, width: 1.5),
                            ),
                            child: const Icon(Icons.add_a_photo,
                                size: 20, color: AppColors.primaryGreen),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Optional Text or Voice Question
                  TextField(
                    controller: _questionController,
                    decoration: InputDecoration(
                      hintText: 'Optional: Ask specific question (or tap mic)...',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.mic, color: AppColors.primaryGreen),
                        tooltip: 'Ask by Voice',
                        onPressed: () {
                          _questionController.text =
                              'Are these yellow spots early blight or rust?';
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Capture Action & Quality Test Triggers
                  Row(
                    children: [
                      // Gallery Picker Button
                      IconButton.outlined(
                        icon: const Icon(Icons.photo_library, color: AppColors.primaryGreen),
                        tooltip: 'Choose from Gallery',
                        onPressed: () => _capturePhoto('gallery_leaf'),
                      ),
                      const SizedBox(width: 8),

                      // Primary Action: Analyze Crop
                      Expanded(
                        child: AccessibleButton(
                          label: 'Diagnose Crop (${_capturedPhotos.length} Photo${_capturedPhotos.length == 1 ? '' : 's'})',
                          icon: Icons.search,
                          variant: ButtonVariant.primary,
                          onPressed: () => _runAnalysis(),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Quality Gate Simulator Popup (for Reviewers)
                      PopupMenuButton<String>(
                        tooltip: 'Simulate Edge Cases (Reviewer)',
                        icon: const Icon(Icons.science, color: AppColors.accentAmberDark),
                        onSelected: (val) => _runAnalysis(testScenario: val),
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'blur',
                            child: Text('Simulate: Blurry Photo'),
                          ),
                          const PopupMenuItem(
                            value: 'dim',
                            child: Text('Simulate: Low Light / Dim'),
                          ),
                          const PopupMenuItem(
                            value: 'not_plant',
                            child: Text('Simulate: Not a Plant (Object)'),
                          ),
                          const PopupMenuItem(
                            value: 'low confidence',
                            child: Text('Simulate: Low Confidence (<40%)'),
                          ),
                          const PopupMenuItem(
                            value: 'unsupported crop',
                            child: Text('Simulate: Unsupported Crop'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

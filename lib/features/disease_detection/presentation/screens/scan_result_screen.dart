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
import '../../../../core/widgets/listen_button.dart';
import '../../domain/diagnosis_models.dart';

class ScanResultScreen extends ConsumerStatefulWidget {
  final DiagnosisRecord record;

  const ScanResultScreen({super.key, required this.record});

  @override
  ConsumerState<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends ConsumerState<ScanResultScreen> {
  late bool _consentTraining;
  bool _isSaved = false;
  bool? _isHelpfulFeedback;

  @override
  void initState() {
    super.initState();
    _consentTraining = widget.record.consentForModelTraining;
  }

  void _handleAskExpert() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.support_agent, color: AppColors.primaryGreen),
            SizedBox(width: 8),
            Text('Consult Krishi Expert'),
          ],
        ),
        content: Text(
          'Your scan photos and leaf observations have been queued for Krishi Vigyan Kendra specialist review. A certified agronomist will respond within 4 business hours.',
          style: const TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _handleSaveRecord() async {
    final diagnosisRepo = ref.read(diagnosisRepositoryProvider);
    await diagnosisRepo.saveRecord(widget.record);
    setState(() => _isSaved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Diagnosis saved to your scan history.'),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = widget.record;

    // Speech text for rural accessibility "Listen" button
    final readAloudText = r.confidenceLevel == DiagnosisConfidenceLevel.low
        ? 'Low confidence result for ${r.cropName}. Unable to identify disease with certainty. Please ask an expert.'
        : 'Diagnosis result for ${r.cropName}: ${r.likelyDiseaseOrPest ?? "Healthy"}. Severity: ${r.severity}. Confidence: ${r.confidencePercentage.toInt()} percent.';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.diagnosisResultTitle),
        actions: [
          IconButton(
            icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border),
            tooltip: 'Save Result',
            onPressed: _handleSaveRecord,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak: readAloudText,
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
              // Mandatory Safety & Demo Banner
              const DemoBanner(
                customMessage:
                    'DEMO DATA: Simulated diagnostic result. Real agronomist advice required before applying treatments.',
              ),
              const SizedBox(height: 12),

              // Offline preliminary banner (if diagnosed in offline mode)
              if (r.isOfflinePreliminary)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCardLight,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(color: AppColors.infoBlue, width: 1.5),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.offline_pin, color: AppColors.infoBlue, size: 24),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Offline Preliminary Result (On-device model). Will re-sync when internet reconnects.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.infoBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Main Diagnostic Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          r.cropName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _getSeverityColor(r.severity).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Severity: ${r.severity}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _getSeverityColor(r.severity),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // State 1: Low Confidence (<40%) -> NO disease guess, offer expert
                    if (r.confidenceLevel == DiagnosisConfidenceLevel.low) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.accentAmber.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.accentAmberDark, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.help_outline,
                                color: AppColors.accentAmberDark, size: 30),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.lowConfidenceNotice,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textLight,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AccessibleButton(
                        label: l10n.askExpert,
                        icon: Icons.support_agent,
                        variant: ButtonVariant.primary,
                        onPressed: _handleAskExpert,
                      ),
                    ]
                    // State 2: Unsupported Crop
                    else if (r.confidenceLevel == DiagnosisConfidenceLevel.unsupportedCrop) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCardLight,
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.borderLight, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.textMutedLight, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.unsupportedCropNotice,
                                style: const TextStyle(fontSize: 14, color: AppColors.textLight),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      AccessibleButton(
                        label: l10n.askExpert,
                        icon: Icons.support_agent,
                        variant: ButtonVariant.primary,
                        onPressed: _handleAskExpert,
                      ),
                    ]
                    // State 3: Normal Diagnosis (High/Medium Confidence)
                    else ...[
                      Text(
                        l10n.likelyIssue,
                        style: const TextStyle(fontSize: 14, color: AppColors.textMutedLight),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r.likelyDiseaseOrPest ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textLight,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Confidence Meter in Words & %
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: r.confidencePercentage / 100,
                                minHeight: 8,
                                backgroundColor: AppColors.borderLight,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primaryGreen,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'High (${r.confidencePercentage.toInt()}%)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryGreenDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Symptoms checklist
                      Text(
                        l10n.symptomsLabel,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...r.symptoms.map((symptom) => Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle,
                                    size: 18, color: AppColors.primaryGreen),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    symptom,
                                    style: const TextStyle(fontSize: 14, color: AppColors.textLight),
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 16),

                      // Prevention Tips
                      Text(
                        l10n.preventionLabel,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...r.preventionTips.map((tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 6.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.shield_outlined,
                                    size: 18, color: AppColors.accentAmberDark),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: const TextStyle(fontSize: 14, color: AppColors.textLight),
                                  ),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 16),

                      // Mandate: Safety Placeholder (Do not invent chemical doses)
                      const Text(
                        'Chemical & Pest Advice:',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      const ExpertAdvicePlaceholderWidget(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Opt-in Consent for AI Training
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: CheckboxListTile(
                  value: _consentTraining,
                  activeColor: AppColors.primaryGreen,
                  title: const Text(
                    'Contribute Photo for AI Model Improvement',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Optional: Allow anonymized crop leaf image to help improve plant health detection accuracy for other farmers.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMutedLight),
                  ),
                  onChanged: (val) {
                    setState(() => _consentTraining = val ?? false);
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Helpful Feedback Section
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceCardLight,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Was this diagnosis accurate?',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _isHelpfulFeedback == true
                            ? Icons.thumb_up
                            : Icons.thumb_up_alt_outlined,
                        color: _isHelpfulFeedback == true
                            ? AppColors.primaryGreen
                            : AppColors.textMutedLight,
                      ),
                      onPressed: () => setState(() => _isHelpfulFeedback = true),
                    ),
                    IconButton(
                      icon: Icon(
                        _isHelpfulFeedback == false
                            ? Icons.thumb_down
                            : Icons.thumb_down_alt_outlined,
                        color: _isHelpfulFeedback == false
                            ? AppColors.errorRed
                            : AppColors.textMutedLight,
                      ),
                      onPressed: () => setState(() => _isHelpfulFeedback = false),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Action Buttons
              AccessibleButton(
                label: 'Save & Return to Home',
                icon: Icons.check,
                variant: ButtonVariant.primary,
                onPressed: () {
                  _handleSaveRecord();
                  context.go(RouteNames.farmerHome);
                },
              ),
              const SizedBox(height: 10),
              AccessibleButton(
                label: 'Scan Another Leaf',
                icon: Icons.camera_alt,
                variant: ButtonVariant.outline,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'mild':
        return AppColors.successGreen;
      case 'moderate':
      case 'mild to moderate':
        return AppColors.warningOrange;
      case 'severe':
        return AppColors.errorRed;
      default:
        return AppColors.textMutedLight;
    }
  }
}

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
import '../../../../core/widgets/loading_state_view.dart';
import '../../domain/insurance_models.dart';

class CropLossReportScreen extends ConsumerStatefulWidget {
  const CropLossReportScreen({super.key});

  @override
  ConsumerState<CropLossReportScreen> createState() =>
      _CropLossReportScreenState();
}

class _CropLossReportScreenState extends ConsumerState<CropLossReportScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedPolicyNumber = 'POL-DEMO-2024-8819';
  String _selectedCalamity = 'Unseasonal Rain / Hailstorm';
  double _damagePercentage = 60.0;
  DateTime _eventTimestamp = DateTime.now().subtract(const Duration(hours: 14));
  final String _simulatedGps = '22.5645° N, 72.9280° E (±4m)';

  final TextEditingController _descriptionController = TextEditingController(
    text:
        'Sudden severe hailstorm occurred yesterday evening. Approximately 60% of wheat earheads have lodged and broken.',
  );

  bool _isVoiceRecording = false;
  bool _isSubmitting = false;
  final List<String> _simulatedPhotos = [
    'hail_damage_wheat_plot14_01.jpg',
    'lodged_canopy_plot14_02.jpg',
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  bool get _isExceeding72Hours {
    final diff = DateTime.now().difference(_eventTimestamp);
    return diff.inHours > 72;
  }

  void _handleSubmitReport() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final repo = ref.read(insuranceRepositoryProvider);
      final report = CropLossReport(
        reportId: 'LOSS-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        policyNumber: _selectedPolicyNumber,
        calamityType: _selectedCalamity,
        lossDescription: _descriptionController.text.trim(),
        eventTimestamp: _eventTimestamp,
        geoTagCoordinates: _simulatedGps,
        damagePhotos: _simulatedPhotos,
        status: ClaimStatus.submitted,
      );

      final submitted = await repo.submitCropLossReport(report);

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      _showSubmissionSuccessDialog(submitted);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit loss report: $e'),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  void _showSubmissionSuccessDialog(CropLossReport report) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.primaryGreen, size: 28),
            SizedBox(width: 10),
            Text('Loss Intimated'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Reference ID: ${report.reportId}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your crop loss intimation has been registered under mock PMFBY / Partner guidelines.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceCardLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Next Steps:\n1. Maintain field condition as-is.\n2. An agricultural loss surveyor will visit within 48 to 72 hours.\n3. Keep your sowing certificate ready.',
                style: TextStyle(fontSize: 12.5, height: 1.4),
              ),
            ),
          ],
        ),
        actions: [
          AccessibleButton(
            label: 'Done',
            icon: Icons.check,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.pop();
            },
          ),
        ],
      ),
    );
  }

  void _showHelplineCallDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk, color: AppColors.primaryGreen),
            SizedBox(width: 8),
            Text('Dial PMFBY Helpline'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Official National Toll-Free Number:'),
            SizedBox(height: 8),
            Text(
              '14447',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreenDark,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'In case of network issues, you can also dial 14447 directly from any phone within 72 hours to record your claim.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          AccessibleButton(
            label: 'OK',
            icon: Icons.check,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final readAloud =
        'Crop loss intimation form. Crucial rule: Crop damage must be reported within 72 hours of the event. Selected calamity is $_selectedCalamity with estimated $_damagePercentage percent damage. Geotag location recorded. You can call PMFBY 14447.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Intimate Crop Loss'),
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
        child: _isSubmitting
            ? const LoadingStateView(message: 'Submitting crop loss intimation with geotag...')
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Mandatory 72-Hour Warning Banner
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.errorRed),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.timer_outlined,
                                color: AppColors.errorRed, size: 28),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'PMFBY 72-HOUR MANDATE',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.errorRed,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Crop loss must be intimated within 72 hours of the calamity occurrence. Claims reported later may be rejected under government rules.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textLight,
                                      height: 1.35,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: _showHelplineCallDialog,
                                    child: const Row(
                                      children: [
                                        Icon(Icons.call,
                                            size: 16, color: AppColors.primaryGreen),
                                        SizedBox(width: 6),
                                        Text(
                                          'Urgent Helpline: Call 14447',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryGreen,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Policy Selection
                      const Text(
                        'Select Active Policy:',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _selectedPolicyNumber,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardBorderRadius),
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'POL-DEMO-2024-8819',
                            child: Text('POL-DEMO-2024-8819 (Sharbati Wheat - Plot 14)'),
                          ),
                          DropdownMenuItem(
                            value: 'PMFBY-GOV-2024-0012',
                            child: Text('PMFBY-GOV-2024-0012 (Rabi Scale of Finance)'),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedPolicyNumber = val);
                        },
                      ),
                      const SizedBox(height: 16),

                      // Calamity Type Selector
                      const Text(
                        'Nature of Calamity / Peril:',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'Unseasonal Rain / Hailstorm',
                          'Drought / Dry Spell',
                          'Flood / Inundation',
                          'Pest Outbreak',
                          'Fire / Lightning',
                        ].map((calamity) {
                          final isSelected = _selectedCalamity == calamity;
                          return ChoiceChip(
                            label: Text(calamity),
                            selected: isSelected,
                            selectedColor: AppColors.primaryGreen.withOpacity(0.2),
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? AppColors.primaryGreenDark
                                  : AppColors.textLight,
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedCalamity = calamity);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Event Timestamp Picker
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Occurrence Time:',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 16),
                            label: Text(
                              '${_eventTimestamp.day}/${_eventTimestamp.month} at ${_eventTimestamp.hour}:${_eventTimestamp.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: _eventTimestamp,
                                firstDate:
                                    DateTime.now().subtract(const Duration(days: 7)),
                                lastDate: DateTime.now(),
                              );
                              if (pickedDate != null && mounted) {
                                setState(() {
                                  _eventTimestamp = DateTime(
                                    pickedDate.year,
                                    pickedDate.month,
                                    pickedDate.day,
                                    _eventTimestamp.hour,
                                    _eventTimestamp.minute,
                                  );
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      if (_isExceeding72Hours)
                        Container(
                          margin: const EdgeInsets.only(top: 4, bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.errorRed.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Warning: Event date is older than 72 hours. An explanatory waiver will be required by the surveyor.',
                            style: TextStyle(fontSize: 12.5, color: AppColors.errorRed),
                          ),
                        ),
                      const SizedBox(height: 12),

                      // Estimated Damage Percentage Slider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Estimated Crop Damage:',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${_damagePercentage.toInt()}% Loss',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.errorRed,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _damagePercentage,
                        min: 10.0,
                        max: 100.0,
                        divisions: 18,
                        activeColor: AppColors.errorRed,
                        onChanged: (val) => setState(() => _damagePercentage = val),
                      ),
                      const SizedBox(height: 12),

                      // Geotag Coordinates Display
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.my_location,
                                color: AppColors.primaryGreen, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Field GPS Geotag (Auto-Recorded):',
                                    style: TextStyle(
                                        fontSize: 12, color: AppColors.textMutedLight),
                                  ),
                                  Text(
                                    _simulatedGps,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Damage Photos Strip
                      const Text(
                        'Geo-Tagged Photos (Max 3):',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ..._simulatedPhotos.map(
                            (p) => Container(
                              margin: const EdgeInsets.only(right: 10),
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceCardLight,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.primaryGreen),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image,
                                      color: AppColors.primaryGreen, size: 28),
                                  Text(
                                    'Geo-Tag OK',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryGreenDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (_simulatedPhotos.length < 3)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _simulatedPhotos.add(
                                    'additional_damage_plot14_0${_simulatedPhotos.length + 1}.jpg',
                                  );
                                });
                              },
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLight,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                    style: BorderStyle.solid,
                                  ),
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo,
                                        color: AppColors.textMutedLight, size: 26),
                                    SizedBox(height: 4),
                                    Text('Add Photo', style: TextStyle(fontSize: 10)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description and Voice Input
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Describe Damage Details:',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          TextButton.icon(
                            icon: Icon(
                              _isVoiceRecording ? Icons.mic : Icons.mic_none,
                              color: _isVoiceRecording
                                  ? AppColors.errorRed
                                  : AppColors.primaryGreen,
                            ),
                            label: Text(
                              _isVoiceRecording ? 'Listening...' : 'Voice Input',
                              style: TextStyle(
                                color: _isVoiceRecording
                                    ? AppColors.errorRed
                                    : AppColors.primaryGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () {
                              setState(() => _isVoiceRecording = !_isVoiceRecording);
                              if (_isVoiceRecording) {
                                Future.delayed(const Duration(seconds: 2), () {
                                  if (mounted) {
                                    setState(() {
                                      _isVoiceRecording = false;
                                      _descriptionController.text =
                                          'Heavy hailstorm and thunderstorm damaged standing wheat canopy yesterday at 5 PM. Approximately 60% crop lodged.';
                                    });
                                  }
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.cardBorderRadius),
                          ),
                          hintText: 'Describe crop condition and damage observations...',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please provide a brief description of the damage.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Submit Intimation Button
                      AccessibleButton(
                        label: 'Submit Loss Intimation',
                        icon: Icons.send,
                        variant: ButtonVariant.primary,
                        onPressed: _handleSubmitReport,
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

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
import '../../domain/voice_models.dart';

class VoiceAssistantScreen extends ConsumerStatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  ConsumerState<VoiceAssistantScreen> createState() =>
      _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends ConsumerState<VoiceAssistantScreen> {
  VoiceState _state = VoiceState.idle;
  String _transcript = '';
  VoiceAssistantResponse? _response;
  double _speechSpeed = 1.0; // 0.75x, 1.0x, 1.25x

  final List<String> _sampleQueries = [
    'How do I treat yellow leaf spots on wheat?',
    'Show me subsidies for drip irrigation',
    'I want to sell 150 quintals wheat',
    'Explain PMFBY crop insurance',
  ];

  void _startListening() async {
    setState(() {
      _state = VoiceState.listening;
      _transcript = '';
      _response = null;
    });

    // Simulate listening for 2.5 seconds
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    _processSpokenQuery('How do I treat yellow leaf spots on wheat?');
  }

  void _processSpokenQuery(String text) async {
    setState(() {
      _state = VoiceState.processing;
      _transcript = text;
    });

    final voiceRepo = ref.read(voiceRepositoryProvider);
    final resp = await voiceRepo.processSpokenInput(text);

    if (!mounted) return;
    setState(() {
      _state = VoiceState.speaking;
      _response = resp;
    });
  }

  void _simulateNotUnderstood() {
    setState(() {
      _state = VoiceState.notUnderstood;
      _transcript = '...';
      _response = null;
    });
  }

  void _simulateVoiceUnavailable() {
    setState(() {
      _state = VoiceState.voiceUnavailable;
      _transcript = '';
      _response = null;
    });
  }

  void _executeVoiceNavigation(VoiceNavigationTarget target) {
    switch (target) {
      case VoiceNavigationTarget.scanCrop:
        context.push(RouteNames.scanCrop);
        break;
      case VoiceNavigationTarget.schemes:
        context.push('/schemes/scheme-01');
        break;
      case VoiceNavigationTarget.market:
        context.go(RouteNames.farmerMarket);
        break;
      case VoiceNavigationTarget.insurance:
        context.push(RouteNames.insuranceHome);
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.voiceAssistantTitle),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Simulate Voice States (Reviewer)',
            icon: const Icon(Icons.tune),
            onSelected: (val) {
              if (val == 'not_understood') _simulateNotUnderstood();
              if (val == 'unavailable') _simulateVoiceUnavailable();
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'not_understood',
                child: Text('Simulate: Not Understood'),
              ),
              const PopupMenuItem(
                value: 'unavailable',
                child: Text('Simulate: Voice Engine Unavailable'),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: ListenButton(
              textToSpeak:
                  'Voice Krishi Assistant. Tap the large microphone button and ask any question in your language.',
              compact: true,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const DemoBanner(
              customMessage: 'DEMO DATA: Voice synthesis & Indian NLP intents are simulated.',
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Visual State Status Indicator
                    _buildStateIndicator(l10n),
                    const SizedBox(height: 20),

                    // Transcript Card (if user spoke)
                    if (_transcript.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCardLight,
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.record_voice_over,
                                    size: 18, color: AppColors.primaryGreen),
                                SizedBox(width: 6),
                                Text(
                                  'You asked:',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textMutedLight,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '"$_transcript"',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Answer Response Card
                    if (_response != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                          border: Border.all(color: AppColors.primaryGreen, width: 1.5),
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
                              children: [
                                const Icon(Icons.smart_toy_outlined,
                                    color: AppColors.primaryGreen),
                                const SizedBox(width: 8),
                                const Text(
                                  'Krishi AI Assistant:',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryGreenDark,
                                  ),
                                ),
                                const Spacer(),
                                ListenButton(
                                  textToSpeak: _response!.answerText,
                                  compact: true,
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            Text(
                              _response!.answerText,
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.textLight,
                                height: 1.45,
                              ),
                            ),

                            // Mandatory Rule: Orders, payment, insurance and data sharing
                            // always need an on-screen tap!
                            if (_response!.requiresOnScreenTapConfirmation) ...[
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.demoBannerBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.accentAmberDark),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(Icons.touch_app,
                                        color: AppColors.demoBannerText, size: 20),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Safety Rule: Payment, order, and insurance actions always require your physical on-screen tap.',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.demoBannerText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Navigation CTA Button if query triggered a target
                            if (_response!.navigationTarget !=
                                VoiceNavigationTarget.none) ...[
                              const SizedBox(height: 16),
                              AccessibleButton(
                                label: 'Open Screen',
                                icon: Icons.open_in_new,
                                variant: ButtonVariant.primary,
                                onPressed: () => _executeVoiceNavigation(
                                  _response!.navigationTarget,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Speech Speed Controls
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.speed, color: AppColors.primaryGreen, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                '${l10n.voiceSpeedControl}:',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SegmentedButton<double>(
                            segments: const [
                              ButtonSegment(value: 0.75, label: Text('0.75x')),
                              ButtonSegment(value: 1.0, label: Text('1.0x')),
                              ButtonSegment(value: 1.25, label: Text('1.25x')),
                            ],
                            selected: {_speechSpeed},
                            onSelectionChanged: (set) {
                              setState(() => _speechSpeed = set.first);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Quick Sample Question Chips
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Or tap a sample question:',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _sampleQueries.map((q) {
                        return ActionChip(
                          avatar: const Icon(Icons.chat_bubble_outline, size: 16),
                          label: Text(q, style: const TextStyle(fontSize: 13)),
                          backgroundColor: AppColors.surfaceCardLight,
                          onPressed: () => _processSpokenQuery(q),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Large Animated Microphone Button Area
            Container(
              padding: const EdgeInsets.all(20),
              color: AppColors.surfaceLight,
              child: Column(
                children: [
                  Semantics(
                    button: true,
                    label: 'Microphone. Tap to speak your farming question.',
                    child: GestureDetector(
                      onTap: _startListening,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: _state == VoiceState.listening
                              ? AppColors.errorRed
                              : AppColors.primaryGreen,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_state == VoiceState.listening
                                      ? AppColors.errorRed
                                      : AppColors.primaryGreen)
                                  .withOpacity(0.35),
                              blurRadius: 20,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          _state == VoiceState.listening ? Icons.mic : Icons.mic_none,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _state == VoiceState.listening
                        ? 'Listening... Speak now'
                        : 'Tap mic to ask question',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: _state == VoiceState.listening
                          ? AppColors.errorRed
                          : AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStateIndicator(AppLocalizations l10n) {
    switch (_state) {
      case VoiceState.listening:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.graphic_eq, color: AppColors.errorRed, size: 28),
            const SizedBox(width: 8),
            Text(
              l10n.voiceListening,
              style: const TextStyle(
                fontSize: 17,
                color: AppColors.errorRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case VoiceState.processing:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.voiceProcessing,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case VoiceState.speaking:
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.volume_up, color: AppColors.primaryGreen, size: 24),
            const SizedBox(width: 8),
            Text(
              l10n.voiceSpeaking,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case VoiceState.notUnderstood:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.errorRedLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(Icons.hearing_disabled, color: AppColors.errorRed),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.voiceNotUnderstood,
                  style: const TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      case VoiceState.voiceUnavailable:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.demoBannerBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Row(
            children: [
              Icon(Icons.keyboard, color: AppColors.demoBannerText),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Voice engine unavailable for selected dialect. Text search is available.',
                  style: TextStyle(color: AppColors.demoBannerText, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        );
      case VoiceState.idle:
      default:
        return Text(
          l10n.voiceIdle,
          style: const TextStyle(fontSize: 15, color: AppColors.textMutedLight),
          textAlign: TextAlign.center,
        );
    }
  }
}

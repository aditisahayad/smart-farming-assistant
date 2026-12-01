import 'dart:async';
import '../domain/voice_models.dart';

class MockVoiceRepository implements VoiceRepository {
  final _stateController = StreamController<VoiceState>.broadcast();

  @override
  Stream<VoiceState> get stateStream => _stateController.stream;

  @override
  Future<void> startListening({required String localeCode}) async {
    _stateController.add(VoiceState.listening);
  }

  @override
  Future<VoiceAssistantResponse> processSpokenInput(String transcript) async {
    _stateController.add(VoiceState.processing);
    await Future.delayed(const Duration(milliseconds: 700));

    final query = transcript.toLowerCase();
    VoiceAssistantResponse response;

    if (query.contains('scan') || query.contains('photo') || query.contains('disease') || query.contains('फसल')) {
      response = const VoiceAssistantResponse(
        userTranscript: 'Scan my crop disease',
        answerText: 'Opening crop disease camera scanner now.',
        navigationTarget: VoiceNavigationTarget.scanCrop,
      );
    } else if (query.contains('scheme') || query.contains('subsidy') || query.contains('योजना')) {
      response = const VoiceAssistantResponse(
        userTranscript: 'Tell me about government schemes',
        answerText: 'Here are government schemes relevant to your landholding and state.',
        navigationTarget: VoiceNavigationTarget.schemes,
      );
    } else if (query.contains('insurance') || query.contains('बीमा')) {
      response = const VoiceAssistantResponse(
        userTranscript: 'Check crop insurance plans',
        answerText: 'Showing official PMFBY details and private partner plans. Remember: any enrollment requires your explicit on-screen tap.',
        navigationTarget: VoiceNavigationTarget.insurance,
        requiresOnScreenTapConfirmation: true,
      );
    } else if (query.contains('sell') || query.contains('market') || query.contains('बेच')) {
      response = const VoiceAssistantResponse(
        userTranscript: 'I want to sell my wheat harvest',
        answerText: 'Navigating to crop marketplace where you can review offers from verified buyers.',
        navigationTarget: VoiceNavigationTarget.market,
      );
    } else {
      response = VoiceAssistantResponse(
        userTranscript: transcript,
        answerText: 'For your query on "$transcript", Krishi advisory recommends balanced soil nutrients and observing proper watering intervals.',
      );
    }

    _stateController.add(VoiceState.speaking);
    return response;
  }

  @override
  Future<void> stopListening() async {
    _stateController.add(VoiceState.idle);
  }

  @override
  Future<void> cancel() async {
    _stateController.add(VoiceState.idle);
  }
}

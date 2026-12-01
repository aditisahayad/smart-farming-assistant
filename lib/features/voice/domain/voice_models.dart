enum VoiceState {
  idle,
  listening,
  processing,
  speaking,
  notUnderstood,
  voiceUnavailable,
}

enum VoiceNavigationTarget {
  none,
  scanCrop,
  schemes,
  market,
  insurance,
  weather,
  messages,
}

class VoiceAssistantResponse {
  final String userTranscript;
  final String answerText;
  final VoiceNavigationTarget navigationTarget;
  final String? audioUrl;
  final bool requiresOnScreenTapConfirmation;

  const VoiceAssistantResponse({
    required this.userTranscript,
    required this.answerText,
    this.navigationTarget = VoiceNavigationTarget.none,
    this.audioUrl,
    this.requiresOnScreenTapConfirmation = false,
  });
}

abstract class VoiceRepository {
  Stream<VoiceState> get stateStream;
  Future<void> startListening({required String localeCode});
  Future<VoiceAssistantResponse> processSpokenInput(String transcript);
  Future<void> stopListening();
  Future<void> cancel();
}

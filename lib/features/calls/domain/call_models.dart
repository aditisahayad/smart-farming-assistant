enum CallState {
  idle,
  outgoingRinging,
  incomingRinging,
  connecting,
  connected,
  reconnecting,
  ended,
}

enum CallMediaType { audioOnly, videoWithAudio }

class CallSession {
  final String callId;
  final String remoteParticipantId;
  final String remoteParticipantName;
  final CallMediaType mediaType;
  final CallState state;
  final bool isMuted;
  final bool isSpeakerOn;
  final bool isFrontCamera;
  final bool isDegradedToAudioDueToWeakNetwork;
  final DateTime? startTime;

  const CallSession({
    required this.callId,
    required this.remoteParticipantId,
    required this.remoteParticipantName,
    required this.mediaType,
    required this.state,
    this.isMuted = false,
    this.isSpeakerOn = false,
    this.isFrontCamera = true,
    this.isDegradedToAudioDueToWeakNetwork = false,
    this.startTime,
  });

  CallSession copyWith({
    CallState? state,
    bool? isMuted,
    bool? isSpeakerOn,
    bool? isFrontCamera,
    bool? isDegradedToAudioDueToWeakNetwork,
    DateTime? startTime,
  }) {
    return CallSession(
      callId: callId,
      remoteParticipantId: remoteParticipantId,
      remoteParticipantName: remoteParticipantName,
      mediaType: mediaType,
      state: state ?? this.state,
      isMuted: isMuted ?? this.isMuted,
      isSpeakerOn: isSpeakerOn ?? this.isSpeakerOn,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      isDegradedToAudioDueToWeakNetwork:
          isDegradedToAudioDueToWeakNetwork ?? this.isDegradedToAudioDueToWeakNetwork,
      startTime: startTime ?? this.startTime,
    );
  }
}

/// Abstract contract for VoIP / Video calling.
/// Ready to back real WebRTC, iOS CallKit, and Android Telecom / FCM push notifications.
abstract class CallService {
  Stream<CallSession?> get callStateStream;
  CallSession? get currentCall;

  Future<void> startCall({
    required String remoteParticipantId,
    required String remoteParticipantName,
    required CallMediaType mediaType,
  });
  Future<void> answerCall();
  Future<void> endCall();
  Future<void> toggleMute();
  Future<void> toggleSpeaker();
  Future<void> switchCamera();
  Future<void> simulateNetworkDropAndFallback();
}

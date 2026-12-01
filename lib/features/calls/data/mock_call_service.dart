import 'dart:async';
import '../domain/call_models.dart';

class MockCallService implements CallService {
  final _callController = StreamController<CallSession?>.broadcast();
  CallSession? _currentSession;

  @override
  Stream<CallSession?> get callStateStream => _callController.stream;

  @override
  CallSession? get currentCall => _currentSession;

  void _update(CallSession? session) {
    _currentSession = session;
    _callController.add(session);
  }

  @override
  Future<void> startCall({
    required String remoteParticipantId,
    required String remoteParticipantName,
    required CallMediaType mediaType,
  }) async {
    final session = CallSession(
      callId: 'call-${DateTime.now().millisecondsSinceEpoch}',
      remoteParticipantId: remoteParticipantId,
      remoteParticipantName: remoteParticipantName,
      mediaType: mediaType,
      state: CallState.outgoingRinging,
    );
    _update(session);

    // Simulate answer after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (_currentSession != null && _currentSession!.state == CallState.outgoingRinging) {
        _update(_currentSession!.copyWith(
          state: CallState.connected,
          startTime: DateTime.now(),
        ));
      }
    });
  }

  @override
  Future<void> answerCall() async {
    if (_currentSession != null) {
      _update(_currentSession!.copyWith(
        state: CallState.connected,
        startTime: DateTime.now(),
      ));
    }
  }

  @override
  Future<void> endCall() async {
    if (_currentSession != null) {
      _update(_currentSession!.copyWith(state: CallState.ended));
      await Future.delayed(const Duration(milliseconds: 400));
      _update(null);
    }
  }

  @override
  Future<void> toggleMute() async {
    if (_currentSession != null) {
      _update(_currentSession!.copyWith(isMuted: !_currentSession!.isMuted));
    }
  }

  @override
  Future<void> toggleSpeaker() async {
    if (_currentSession != null) {
      _update(_currentSession!.copyWith(isSpeakerOn: !_currentSession!.isSpeakerOn));
    }
  }

  @override
  Future<void> switchCamera() async {
    if (_currentSession != null) {
      _update(_currentSession!.copyWith(isFrontCamera: !_currentSession!.isFrontCamera));
    }
  }

  @override
  Future<void> simulateNetworkDropAndFallback() async {
    if (_currentSession != null && _currentSession!.state == CallState.connected) {
      _update(_currentSession!.copyWith(state: CallState.reconnecting));
      await Future.delayed(const Duration(seconds: 2));
      _update(_currentSession!.copyWith(
        state: CallState.connected,
        isDegradedToAudioDueToWeakNetwork: true,
      ));
    }
  }
}

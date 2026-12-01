import 'package:flutter_test/flutter_test.dart';

import 'package:smart_farming_assistant/features/calls/domain/call_models.dart';
import 'package:smart_farming_assistant/features/calls/data/mock_call_service.dart';
import 'package:smart_farming_assistant/features/satellite/domain/satellite_models.dart';
import 'package:smart_farming_assistant/features/satellite/data/mock_satellite_repository.dart';

void main() {
  group('Phase 5 Calls & Satellite Tests', () {
    late MockCallService callService;
    late MockSatelliteRepository satelliteRepo;

    setUp(() {
      callService = MockCallService();
      satelliteRepo = MockSatelliteRepository();
    });

    test('CallService initiates video call with outgoing ringing state', () async {
      await callService.startCall(
        remoteParticipantId: 'biz-agro-01',
        remoteParticipantName: 'Kisan Agro Traders',
        mediaType: CallMediaType.videoWithAudio,
      );

      final current = callService.currentCall;
      expect(current, isNotNull);
      expect(current!.remoteParticipantName, 'Kisan Agro Traders');
      expect(current.mediaType, CallMediaType.videoWithAudio);
      expect(current.state, CallState.outgoingRinging);
      expect(current.isMuted, isFalse);
      expect(current.isSpeakerOn, isFalse);
      expect(current.isFrontCamera, isTrue);
    });

    test('CallService answering call transitions to connected with startTime', () async {
      await callService.startCall(
        remoteParticipantId: 'farmer-ramesh',
        remoteParticipantName: 'Ramesh Patel',
        mediaType: CallMediaType.audioOnly,
      );

      await callService.answerCall();
      final connected = callService.currentCall;
      expect(connected, isNotNull);
      expect(connected!.state, CallState.connected);
      expect(connected.startTime, isNotNull);
    });

    test('CallService toggles audio mute, speaker, and camera', () async {
      await callService.startCall(
        remoteParticipantId: 'biz-01',
        remoteParticipantName: 'Partner',
        mediaType: CallMediaType.videoWithAudio,
      );
      await callService.answerCall();

      // Toggle Mute
      await callService.toggleMute();
      expect(callService.currentCall!.isMuted, isTrue);
      await callService.toggleMute();
      expect(callService.currentCall!.isMuted, isFalse);

      // Toggle Speaker
      await callService.toggleSpeaker();
      expect(callService.currentCall!.isSpeakerOn, isTrue);

      // Switch Camera
      await callService.switchCamera();
      expect(callService.currentCall!.isFrontCamera, isFalse);
    });

    test('Weak network drop degrades video call to audio fallback', () async {
      await callService.startCall(
        remoteParticipantId: 'biz-01',
        remoteParticipantName: 'Kisan Agro Traders',
        mediaType: CallMediaType.videoWithAudio,
      );
      await callService.answerCall();
      expect(callService.currentCall!.state, CallState.connected);
      expect(callService.currentCall!.isDegradedToAudioDueToWeakNetwork, isFalse);

      // Trigger network drop simulation
      await callService.simulateNetworkDropAndFallback();

      final degradedSession = callService.currentCall;
      expect(degradedSession, isNotNull);
      expect(degradedSession!.state, CallState.connected);
      expect(degradedSession.isDegradedToAudioDueToWeakNetwork, isTrue);
    });

    test('Ending call sets ended state and clears session', () async {
      await callService.startCall(
        remoteParticipantId: 'biz-01',
        remoteParticipantName: 'Partner',
        mediaType: CallMediaType.audioOnly,
      );
      await callService.answerCall();

      await callService.endCall();
      expect(callService.currentCall, isNull);
    });

    test('SatelliteRepository returns boundary polygon and calculated acreage', () async {
      final boundary = await satelliteRepo.getFarmBoundary('farm-patel-01');
      expect(boundary, isNotNull);
      expect(boundary!.farmName, contains('Mogri North Field'));
      expect(boundary.calculatedAreaAcres, 4.5);
      expect(boundary.polygonPoints.length, 4);
      expect(boundary.polygonPoints.first.latitude, closeTo(22.56, 0.05));
    });

    test('SatelliteRepository saves updated polygon points and recalculates area', () async {
      final updatedBoundary = const FarmBoundary(
        farmId: 'farm-patel-01',
        farmName: 'Mogri North Field (Plot 14 & 15 Expanded)',
        polygonPoints: [
          GeoPoint(22.5645, 72.9280),
          GeoPoint(22.5660, 72.9310),
          GeoPoint(22.5635, 72.9320),
          GeoPoint(22.5615, 72.9300),
          GeoPoint(22.5620, 72.9275),
        ],
        calculatedAreaAcres: 6.2,
      );

      await satelliteRepo.saveFarmBoundary(updatedBoundary);
      final retrieved = await satelliteRepo.getFarmBoundary('farm-patel-01');

      expect(retrieved, isNotNull);
      expect(retrieved!.farmName, contains('Expanded'));
      expect(retrieved.calculatedAreaAcres, 6.2);
      expect(retrieved.polygonPoints.length, 5);
    });

    test('SatelliteRepository provides NDVI vegetation trend with official source citation', () async {
      final ndviData = await satelliteRepo.getVegetationNdviData('farm-patel-01');

      // Mandatory Safety & Source Rules:
      // ISRO VEDAS and Bhuvan must be cited as intended source
      expect(ndviData.intendedDataSource, contains('ISRO VEDAS / Bhuvan Open Data'));
      expect(ndviData.currentNdviValue, 0.72);
      expect(ndviData.vegetationHealthSummary, contains('Vigorous'));

      // Weekly trend verification
      expect(ndviData.weeklyHistory.length, 5);
      expect(ndviData.weeklyHistory.first.ndviValue, 0.35); // Early emergence
      expect(ndviData.weeklyHistory.last.ndviValue, 0.72); // Peak vigor
    });
  });
}

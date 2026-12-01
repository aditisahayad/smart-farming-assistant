import 'dart:async';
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
import '../../domain/call_models.dart';

class CallScreen extends ConsumerStatefulWidget {
  final String callId;
  final String remoteParticipantName;
  final bool isVideoCall;

  const CallScreen({
    super.key,
    required this.callId,
    this.remoteParticipantName = 'Kisan Agro Traders',
    this.isVideoCall = false,
  });

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  CallState _callState = CallState.outgoingRinging;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  bool _isFrontCamera = true;
  bool _isDegradedToAudio = false;

  int _callDurationSeconds = 0;
  Timer? _durationTimer;
  Timer? _autoConnectTimer;

  @override
  void initState() {
    super.initState();
    // Simulate remote ringing then connection after 2.5 seconds
    _autoConnectTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted && _callState == CallState.outgoingRinging) {
        setState(() {
          _callState = CallState.connected;
        });
        _startDurationTimer();
      }
    });
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    _autoConnectTimer?.cancel();
    super.dispose();
  }

  void _startDurationTimer() {
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _callDurationSeconds++);
      }
    });
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _handleEndCall() {
    setState(() => _callState = CallState.ended);
    _durationTimer?.cancel();
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) context.pop();
    });
  }

  void _simulateNetworkDrop() {
    setState(() {
      _callState = CallState.reconnecting;
    });

    // Simulate reconnection with audio degradation fallback
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _callState = CallState.connected;
          _isDegradedToAudio = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isVideoActive = widget.isVideoCall && !_isDegradedToAudio;

    return Scaffold(
      backgroundColor: isVideoActive ? Colors.black : AppColors.backgroundDark,
      body: SafeArea(
        child: Stack(
          children: [
            // Video Background (if active)
            if (isVideoActive)
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.grey.shade900,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.videocam,
                        size: 80,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Simulated High-Definition Crop Inspection Feed',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Main Content Area
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header with Security Disclaimers
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.lock, size: 16, color: Colors.white70),
                          const SizedBox(width: 6),
                          Text(
                            widget.isVideoCall ? l10n.callVideoTitle : l10n.callVoiceTitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      // Network drop simulation trigger (for testers/reviewers)
                      PopupMenuButton<String>(
                        tooltip: 'Simulate Network Edge Cases',
                        icon: const Icon(Icons.signal_cellular_alt, color: Colors.white70),
                        onSelected: (val) {
                          if (val == 'drop') _simulateNetworkDrop();
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(
                            value: 'drop',
                            child: Text('Simulate: Weak Network & Fallback'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Weak Network Degradation Warning Banner
                if (_isDegradedToAudio)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber,
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.signal_wifi_bad, color: AppColors.textLight, size: 24),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.callWeakNetworkFallback,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.textLight,
                          ),
                          onPressed: () {
                            context.pop(); // Returns to negotiation chat
                          },
                          child: const Text('Open Chat'),
                        ),
                      ],
                    ),
                  ),

                // Notice: No recording without notice and consent
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: const Text(
                    'Phone number hidden • No call recording without mutual consent',
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),

                const Spacer(),

                // Center Calling Identity & Status Display
                Center(
                  child: Column(
                    children: [
                      // Avatar
                      Container(
                        width: 108,
                        height: 108,
                        decoration: BoxDecoration(
                          color: _callState == CallState.connected
                              ? AppColors.primaryGreen
                              : AppColors.accentAmberDark,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: (_callState == CallState.connected
                                      ? AppColors.primaryGreen
                                      : AppColors.accentAmberDark)
                                  .withOpacity(0.3),
                              blurRadius: 24,
                              spreadRadius: 6,
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.isVideoCall ? Icons.videocam : Icons.person,
                          size: 54,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Remote Participant Name
                      Text(
                        widget.remoteParticipantName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Verified Trading Partner (Anand Mandi)',
                        style: TextStyle(fontSize: 14, color: Colors.white70),
                      ),
                      const SizedBox(height: 12),

                      // Call Status or Duration
                      _buildCallStatusBadge(),
                    ],
                  ),
                ),

                const Spacer(),

                // In-Call Action Control Buttons Strip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Mute Toggle
                          _CallControlButton(
                            icon: _isMuted ? Icons.mic_off : Icons.mic,
                            label: _isMuted ? 'Muted' : 'Mute',
                            isActive: _isMuted,
                            onPressed: () => setState(() => _isMuted = !_isMuted),
                          ),

                          // Speaker Toggle
                          _CallControlButton(
                            icon: _isSpeakerOn ? Icons.volume_up : Icons.volume_down,
                            label: _isSpeakerOn ? 'Speaker On' : 'Speaker',
                            isActive: _isSpeakerOn,
                            onPressed: () => setState(() => _isSpeakerOn = !_isSpeakerOn),
                          ),

                          // Camera Switch (if video)
                          if (widget.isVideoCall && !_isDegradedToAudio)
                            _CallControlButton(
                              icon: Icons.flip_camera_ios,
                              label: _isFrontCamera ? 'Front Cam' : 'Back Cam',
                              isActive: false,
                              onPressed: () =>
                                  setState(() => _isFrontCamera = !_isFrontCamera),
                            ),

                          // End Call Button (Prominent Red, accessible target)
                          Semantics(
                            button: true,
                            label: 'End Call',
                            child: InkWell(
                              onTap: _handleEndCall,
                              borderRadius: BorderRadius.circular(36),
                              child: Container(
                                width: 68,
                                height: 68,
                                decoration: const BoxDecoration(
                                  color: AppColors.errorRed,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.call_end,
                                  color: Colors.white,
                                  size: 34,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCallStatusBadge() {
    switch (_callState) {
      case CallState.outgoingRinging:
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.accentAmber,
              ),
            ),
            SizedBox(width: 8),
            Text(
              'Ringing remote partner...',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.accentAmber,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case CallState.reconnecting:
        return const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sync, color: AppColors.warningOrange, size: 18),
            SizedBox(width: 6),
            Text(
              'Reconnecting network...',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.warningOrange,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      case CallState.ended:
        return const Text(
          'Call Ended',
          style: TextStyle(fontSize: 16, color: Colors.white60),
        );
      case CallState.connected:
      default:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _formatDuration(_callDurationSeconds),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1.2,
            ),
          ),
        );
    }
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onPressed;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(28),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isActive ? Colors.white : Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isActive ? AppColors.textLight : Colors.white,
                size: 26,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

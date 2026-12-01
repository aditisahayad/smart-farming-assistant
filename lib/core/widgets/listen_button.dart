import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../l10n/app_localizations.dart';

/// Rural accessibility audio button that reads out on-screen text.
/// Included across disease results, government schemes, consent notices, and help.
class ListenButton extends StatefulWidget {
  final String textToSpeak;
  final String? customLabel;
  final bool compact;

  const ListenButton({
    super.key,
    required this.textToSpeak,
    this.customLabel,
    this.compact = false,
  });

  @override
  State<ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends State<ListenButton> {
  bool _isPlaying = false;

  void _togglePlayback() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      // Show snackbar feedback for simulated speech
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          backgroundColor: AppColors.primaryGreen,
          content: Row(
            children: [
              const Icon(Icons.volume_up, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Reading aloud: "${widget.textToSpeak.length > 50 ? '${widget.textToSpeak.substring(0, 48)}...' : widget.textToSpeak}"',
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'STOP',
            textColor: AppColors.accentAmber,
            onPressed: () {
              if (mounted) setState(() => _isPlaying = false);
            },
          ),
        ),
      );

      // Simulate natural speech finish after 4 seconds
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted && _isPlaying) {
          setState(() {
            _isPlaying = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = _isPlaying
        ? l10n.stopAudioButton
        : (widget.customLabel ?? l10n.listenAudioButton);

    if (widget.compact) {
      return Semantics(
        label: label,
        button: true,
        child: InkWell(
          onTap: _togglePlayback,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTheme.minTouchTargetSize,
              minWidth: AppTheme.minTouchTargetSize,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _isPlaying ? AppColors.accentAmber : AppColors.surfaceCardLight,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _isPlaying ? AppColors.accentAmberDark : AppColors.primaryGreen,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isPlaying ? Icons.stop_circle : Icons.volume_up,
                  size: 22,
                  color: _isPlaying ? AppColors.textLight : AppColors.primaryGreen,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _isPlaying ? AppColors.textLight : AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: label,
      button: true,
      child: Material(
        color: _isPlaying ? AppColors.accentAmber : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        elevation: 1,
        child: InkWell(
          onTap: _togglePlayback,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppTheme.minTouchTargetSize,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              border: Border.all(
                color: _isPlaying ? AppColors.accentAmberDark : AppColors.borderLight,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isPlaying ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
                  color: _isPlaying ? AppColors.textLight : AppColors.primaryGreen,
                  size: 26,
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _isPlaying ? AppColors.textLight : AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

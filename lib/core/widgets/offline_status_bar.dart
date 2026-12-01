import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../l10n/app_localizations.dart';
import '../network/network_info.dart';

/// Live network status bar that displays connection state and provides a debug switcher
/// to simulate online, slow, offline, syncing, and sync failed states.
class OfflineStatusBar extends StatelessWidget {
  final bool showDebugSwitch;

  const OfflineStatusBar({
    super.key,
    this.showDebugSwitch = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: globalNetworkNotifier,
      builder: (context, _) {
        final status = globalNetworkNotifier.status;
        final l10n = AppLocalizations.of(context);

        Color barColor;
        Color textColor = Colors.white;
        IconData icon;
        String message;

        switch (status) {
          case NetworkStatus.online:
            // When perfectly online, we can show a minimal subtle bar or nothing,
            // but if debug switch is active, keep it accessible.
            barColor = AppColors.successGreen;
            icon = Icons.wifi;
            message = l10n.statusOnline;
            break;
          case NetworkStatus.slow:
            barColor = AppColors.warningOrange;
            icon = Icons.network_check;
            message = l10n.statusSlow;
            break;
          case NetworkStatus.offline:
            barColor = AppColors.errorRed;
            icon = Icons.cloud_off;
            message = l10n.statusOffline;
            break;
          case NetworkStatus.syncing:
            barColor = AppColors.infoBlue;
            icon = Icons.sync;
            message = l10n.statusSyncing;
            break;
          case NetworkStatus.syncFailed:
            barColor = AppColors.errorRed;
            icon = Icons.sync_problem;
            message = l10n.statusSyncFailed;
            break;
        }

        // Only hide if online and debug switch is off
        if (status == NetworkStatus.online && !showDebugSwitch) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          color: barColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Row(
            children: [
              Icon(icon, color: textColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (status == NetworkStatus.syncFailed)
                InkWell(
                  onTap: () => globalNetworkNotifier.simulateSync(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      l10n.retry,
                      style: const TextStyle(
                        color: AppColors.errorRed,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              if (showDebugSwitch) ...[
                const SizedBox(width: 8),
                PopupMenuButton<NetworkStatus>(
                  tooltip: 'Simulate Network State (Debug)',
                  icon: const Icon(Icons.tune, color: Colors.white, size: 20),
                  onSelected: (newStatus) {
                    globalNetworkNotifier.setStatus(newStatus);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: NetworkStatus.online,
                      child: Row(
                        children: [
                          Icon(Icons.wifi, color: AppColors.successGreen),
                          SizedBox(width: 8),
                          Text('Online'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: NetworkStatus.slow,
                      child: Row(
                        children: [
                          Icon(Icons.network_check, color: AppColors.warningOrange),
                          SizedBox(width: 8),
                          Text('Slow Network'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: NetworkStatus.offline,
                      child: Row(
                        children: [
                          Icon(Icons.cloud_off, color: AppColors.errorRed),
                          SizedBox(width: 8),
                          Text('Offline'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: NetworkStatus.syncing,
                      child: Row(
                        children: [
                          Icon(Icons.sync, color: AppColors.infoBlue),
                          SizedBox(width: 8),
                          Text('Syncing'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: NetworkStatus.syncFailed,
                      child: Row(
                        children: [
                          Icon(Icons.sync_problem, color: AppColors.errorRed),
                          SizedBox(width: 8),
                          Text('Sync Failed'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

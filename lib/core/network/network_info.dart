import 'package:flutter/material.dart';

enum NetworkStatus { online, slow, offline, syncing, syncFailed }

/// Network state model and simulated debug manager.
class NetworkStateNotifier extends ChangeNotifier {
  NetworkStatus _status = NetworkStatus.online;

  NetworkStatus get status => _status;

  bool get isOnline => _status == NetworkStatus.online;
  bool get isSlow => _status == NetworkStatus.slow;
  bool get isOffline => _status == NetworkStatus.offline;
  bool get isSyncing => _status == NetworkStatus.syncing;
  bool get isSyncFailed => _status == NetworkStatus.syncFailed;

  void setStatus(NetworkStatus status) {
    if (_status != status) {
      _status = status;
      notifyListeners();
    }
  }

  void simulateSync() async {
    setStatus(NetworkStatus.syncing);
    await Future.delayed(const Duration(seconds: 2));
    setStatus(NetworkStatus.online);
  }
}

final globalNetworkNotifier = NetworkStateNotifier();

import 'package:flutter/foundation.dart';

enum SyncItemType { cropListingDraft, chatMessage, cropLossReport, feedback }

enum SyncItemStatus { queued, syncing, synced, failed }

class QueuedSyncItem {
  final String uniqueId; // Idempotent UUID
  final SyncItemType type;
  final Map<String, dynamic> payload;
  final DateTime queuedAt;
  final SyncItemStatus status;
  final String? errorMessage;
  final int retryCount;

  const QueuedSyncItem({
    required this.uniqueId,
    required this.type,
    required this.payload,
    required this.queuedAt,
    this.status = SyncItemStatus.queued,
    this.errorMessage,
    this.retryCount = 0,
  });

  QueuedSyncItem copyWith({
    SyncItemStatus? status,
    String? errorMessage,
    int? retryCount,
  }) {
    return QueuedSyncItem(
      uniqueId: uniqueId,
      type: type,
      payload: payload,
      queuedAt: queuedAt,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}

class OfflineSyncQueueManager extends ChangeNotifier {
  final Map<String, QueuedSyncItem> _queue = {};

  List<QueuedSyncItem> get queuedItems => _queue.values.toList();
  int get pendingCount =>
      _queue.values.where((item) => item.status == SyncItemStatus.queued || item.status == SyncItemStatus.failed).length;

  void enqueue(QueuedSyncItem item) {
    // Idempotent by uniqueId: will never duplicate if already queued
    if (!_queue.containsKey(item.uniqueId)) {
      _queue[item.uniqueId] = item;
      notifyListeners();
    }
  }

  Future<void> syncAll() async {
    final pending = _queue.values
        .where((item) =>
            item.status == SyncItemStatus.queued || item.status == SyncItemStatus.failed)
        .toList();

    for (final item in pending) {
      _queue[item.uniqueId] = item.copyWith(status: SyncItemStatus.syncing);
      notifyListeners();

      // Simulate network sync request
      await Future.delayed(const Duration(milliseconds: 600));

      _queue[item.uniqueId] = item.copyWith(
        status: SyncItemStatus.synced,
      );
      notifyListeners();
    }
  }

  void retryItem(String uniqueId) {
    final item = _queue[uniqueId];
    if (item != null) {
      _queue[uniqueId] = item.copyWith(
        status: SyncItemStatus.queued,
        retryCount: item.retryCount + 1,
      );
      notifyListeners();
    }
  }

  void clearSynced() {
    _queue.removeWhere((_, item) => item.status == SyncItemStatus.synced);
    notifyListeners();
  }
}

final globalSyncQueueManager = OfflineSyncQueueManager();

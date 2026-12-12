import 'dart:async';
import 'package:flutter/services.dart';

/// One status/progress event from the native foreground service.
/// state matches the vocabulary the Kotlin side broadcasts:
/// running, paused, completed, failed, cancelled, restarting, waitingToRetry, waitingForNetwork
class NativeDownloadStatus {
  final String taskId;
  final String state;
  final int bytesWritten;
  final int totalBytes;
  final int percent;
  final String? error;
  final String? finalUri;

  NativeDownloadStatus({
    required this.taskId,
    required this.state,
    required this.bytesWritten,
    required this.totalBytes,
    required this.percent,
    this.error,
    this.finalUri,
  });

  factory NativeDownloadStatus.fromMap(Map<dynamic, dynamic> map) {
    return NativeDownloadStatus(
      taskId: map['taskId'] as String,
      state: map['state'] as String,
      bytesWritten: (map['bytesWritten'] as num?)?.toInt() ?? 0,
      totalBytes: (map['totalBytes'] as num?)?.toInt() ?? -1,
      percent: (map['percent'] as num?)?.toInt() ?? 0,
      error: map['error'] as String?,
      finalUri: map['finalUri'] as String?,
    );
  }

  bool get isTerminal =>
      state == 'completed' || state == 'failed' || state == 'cancelled';

  bool get isTapped => state == 'tapped';

  @override
  String toString() =>
      'NativeDownloadStatus(taskId: $taskId, state: $state, $bytesWritten/$totalBytes, $percent%, error: $error, finalUri: $finalUri)';
}

/// Bridge to the native foreground-service downloader.
/// This talks to DownloadForegroundService.kt via MainActivity.kt's channels.
class PesumsNativeDownloader {
  PesumsNativeDownloader._();
  static final PesumsNativeDownloader instance = PesumsNativeDownloader._();

  static const _methodChannel = MethodChannel('com.pesums.browser/download_service');
  static const _eventChannel = EventChannel('com.pesums.browser/download_events');

  Stream<NativeDownloadStatus>? _statusStream;

  /// Stream of ALL task events. Filter by taskId in your listener.
  Stream<NativeDownloadStatus> get statusStream {
    _statusStream ??= _eventChannel.receiveBroadcastStream().map(
          (event) => NativeDownloadStatus.fromMap(event as Map<dynamic, dynamic>),
        );
    return _statusStream!;
  }





  /// Fires only when a download's notification is tapped by the user.
  /// Filter by taskId if you're listening for a specific download.
  Stream<String> get onNotificationTapped {
    return statusStream
        .where((event) => event.isTapped)
        .map((event) => event.taskId);
  }




/// Saves raw bytes directly to the public Downloads folder via MediaStore,
/// bypassing the network-fetch download engine entirely. Used for blob:
/// URLs where the bytes already exist in the WebView's JS context and
/// there's no real network resource to fetch.
Future<String?> saveBytes({
  required Uint8List bytes,
  required String fileName,
  String mimeType = 'application/octet-stream',
}) async {
  final result = await _methodChannel.invokeMethod('saveBytes', {
    'bytes': bytes,
    'fileName': fileName,
    'mimeType': mimeType,
  });
  return result as String?;
}



  /// [filePath] here is just the DISPLAY filename (e.g. "movie.mp4"), not a
  /// real filesystem path — the native side writes to a private temp file
  /// during transfer and only uses this as the name to publish under in the
  /// public Downloads folder once the download completes.
  Future<void> start({
    required String taskId,
    required String url,
    required String filePath,
    String mimeType = 'application/octet-stream',
  }) {
    return _methodChannel.invokeMethod('start', {
      'taskId': taskId,
      'url': url,
      'filePath': filePath,
      'mimeType': mimeType,
    });
  }

  Future<void> pause(String taskId) {
    return _methodChannel.invokeMethod('pause', {'taskId': taskId});
  }

  Future<void> resume(String taskId) {
    return _methodChannel.invokeMethod('resume', {'taskId': taskId});
  }

  /// Stops the task and deletes the partial/complete file. Use this for an
  /// actively running or paused download.
  Future<void> cancel(String taskId) {
    return _methodChannel.invokeMethod('cancel', {'taskId': taskId});
  }

  /// Clears the notification + internal tracking for a task that has already
  /// reached a terminal state (completed/failed/cancelled). Never touches the
  /// file, never stops a running task. Use this to let the user clear a
  /// finished download from the list without deleting anything.
  Future<void> dismiss(String taskId) {
    return _methodChannel.invokeMethod('dismiss', {'taskId': taskId});
  }

  Future<void> stopAll() {
    return _methodChannel.invokeMethod('stopAll');
  }
}
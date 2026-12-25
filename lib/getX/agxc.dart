// ignore_for_file: unnecessary_late

import 'package:pesums/pesums_color.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pesums/achilles/achilles.dart';
import 'package:pesums/main.dart';
import 'package:pesums/main_browser_pesums/shield/useragents.dart';
import 'package:pesums/perfectDownloader/perfectdownloader.dart';
import 'package:pesums/pesums_native_downloader.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:pesums/perfectDownloader/iface.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

late PAS pas = Get.find();
final nav = Get.find<NavController>();

class _SpeedSample {
  final int bytesWritten;
  final int timestampMs;
  _SpeedSample(this.bytesWritten, this.timestampMs);
}

final Achilles achilles = Get.find();
String get randomMobileUA =>
    vopawet_androidPool[Random().nextInt(vopawet_androidPool.length)];

String get randomDesktopUA =>
    vopawet_desktopPool[Random().nextInt(vopawet_desktopPool.length)];

class NotADownloadableFileException implements Exception {
  final String url;
  final String contentType;
  NotADownloadableFileException(this.url, this.contentType);

  @override
  String toString() => 'Not a downloadable file ($contentType): $url';
}

// ── Formatters ────────────────────────────────────────────────────────────

String formatSize(int bytes) {
  if (bytes <= 0) return '0 bytes';
  if (bytes < 1024) return '$bytes bytes';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024)
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

String formatTime(int seconds) {
  if (seconds <= 0) return '0 sec';
  if (seconds < 60) return '$seconds sec';
  if (seconds < 3600) return '${(seconds / 60).toStringAsFixed(1)} min';
  if (seconds < 86400) return '${(seconds / 3600).toStringAsFixed(1)} hr';
  return '${(seconds / 86400).round()} days';
}

// ── Global list — UI reads this directly ────────────────────────────────
List<DownloadingModel> pestabs = [];

// ── DownloadManager ──────────────────────────────────────────────────────
class DownloadManager extends GetxController {
  final PerfectDownloader _db = Get.find<PerfectDownloader>();
  final _downloader = PesumsNativeDownloader.instance;
  final Map<String, dynamic> pendingBlobs = {};
  // taskId (string) ↔ modelId (int) bridge — rebuilt from DB every app start
  final Map<String, int> _taskIdToModelId = {};

// Add near your other per-task maps (alongside _taskIdToModelId)
  final Map<String, _SpeedSample> _lastSampleByTask = {};

  String _computeLeftTime(String taskId, int bytesWritten, int totalBytes) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final prev = _lastSampleByTask[taskId];
    _lastSampleByTask[taskId] = _SpeedSample(bytesWritten, now);

    if (totalBytes <= 0) return 'Calculating...';
    if (prev == null) return 'Calculating...';

    final deltaBytes = bytesWritten - prev.bytesWritten;
    final deltaMs = now - prev.timestampMs;
    if (deltaMs <= 0 || deltaBytes <= 0) return 'Calculating...';

    final bytesPerSecond = deltaBytes / (deltaMs / 1000.0);
    final bytesRemaining = totalBytes - bytesWritten;
    if (bytesPerSecond <= 0) return 'Calculating...';

    final secondsLeft = (bytesRemaining / bytesPerSecond).round();

    if (secondsLeft < 60) return '$secondsLeft sec left';
    final minutesLeft = (secondsLeft / 60).round();
    if (minutesLeft < 60)
      return '$minutesLeft min${minutesLeft == 1 ? '' : 's'} left';
    final hours = minutesLeft ~/ 60;
    final mins = minutesLeft % 60;
    return mins > 0 ? '${hours}h ${mins}m left' : '${hours}h left';
  }

  int _idCounter = 0;
  bool _idInitialized = false;
  bool _initComplete = false;
  final Completer<void> _initCompleter = Completer<void>();
  Future<void> get ready => _initCompleter.future;

  StreamSubscription<NativeDownloadStatus>? _statusSub;

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    try {
      await _db.initializeDatabase();
      print('[DM _init()] db done');
      await _loadExistingDownloads();
      print('[DM _init()] loads done');
      _statusSub = _downloader.statusStream.listen(_onNativeStatus);

      print('[DM _init()] native listener attached');
      _initComplete = true;
      _initCompleter.complete();
    } catch (e, st) {
      print('[DM _init()] INIT FAILED: $e\n$st');
      if (!_initCompleter.isCompleted) _initCompleter.completeError(e, st);
    }
  }

  @override
  void onClose() {
    _statusSub?.cancel();
    super.onClose();
  }

  // ── Load DB rows + rebuild task bridge ──────────────────────────────────
  Future<void> _loadExistingDownloads() async {
    if (_idInitialized) return;

    final rows = await _db.getEmpList();
    pestabs = rows.map((r) => DownloadingModel.toEmp(r)).toList();

    for (final model in pestabs) {
      if (model.taskId.isNotEmpty && model.id != null) {
        _taskIdToModelId[model.taskId] = model.id!;
      }
    }

    _idCounter = pestabs.fold(0, (max, e) => (e.id ?? 0) > max ? e.id! : max);
    _idInitialized = true;
    update();
  }

  Future<int> _getNewId() async {
    if (!_idInitialized) await _loadExistingDownloads();
    _idCounter++;
    return _idCounter;
  }

  String _extractShortFilename(String path,
      {int headLen = 12, int tailLen = 3}) {
    final filename = path.split('/').last;

    final dotIndex = filename.lastIndexOf('.');
    final hasExt = dotIndex > 0 && dotIndex < filename.length - 1;

    final ext = hasExt ? filename.substring(dotIndex) : '';
    final nameOnly = hasExt ? filename.substring(0, dotIndex) : filename;

    if (nameOnly.length <= headLen + tailLen) {
      return filename; // already short enough, nothing to cut
    }

    final head = nameOnly.substring(0, headLen);
    final tail = nameOnly.substring(nameOnly.length - tailLen);

    return '$head..$tail$ext';
  }

  void showTopBanner(String message) {
    final ctx = Get.context;
    if (ctx == null) return;

    final navigatorState = Navigator.of(ctx);
    final overlayState = navigatorState.overlay;
    if (overlayState == null) return;

    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 84,
        left: 12,
        right: 12,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
                width: 0.3, color: const Color.fromARGB(255, 246, 246, 246).pt),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(93, 31, 31, 31).sh,
                blurRadius: 6,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.white.pt, // opaque color now lives on Material
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias, // clips ink splash to rounded corners
            child: ListTile(
              contentPadding: EdgeInsets.fromLTRB(6, 0, 6, 0),
              leading: message.contains('storage/emulated')
                  ? SvgPicture.asset('img/check-svgrepo-com.svg',
                      height: 27,
                      color: const Color.fromARGB(255, 31, 135, 255))
                  : SvgPicture.asset('img/xDown.svg',
                      height: 27,
                      color: const Color.fromARGB(255, 255, 69, 27)),
              title: message.contains('storage/emulated')
                  ? Text(
                      'Download Completed',
                      style: TextStyle(
                        color: Color.fromARGB(255, 75, 75, 75).pt,
                        fontSize: 12,
                        fontFamily: 'BBQ',
                        letterSpacing: -2,
                        wordSpacing: 3,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.none,
                      ),
                    )
                  : Text(
                      'Downloading Started',
                      style: TextStyle(
                        color: Color.fromARGB(255, 75, 75, 75).pt,
                        fontSize: 12,
                        fontFamily: 'BBQ',
                        letterSpacing: -2,
                        wordSpacing: 3,
                        fontWeight: FontWeight.w500,
                        decoration: TextDecoration.none,
                      ),
                    ),
              subtitle: Text(
                _extractShortFilename(message),
                style: TextStyle(
                  color: message.contains('storage/emulated')
                      ? Color.fromARGB(255, 36, 113, 255)
                      : Color.fromARGB(255, 255, 102, 36),
                  fontSize: 10,
                  fontFamily: 'BBQ',
                  letterSpacing: -2,
                  overflow: TextOverflow.ellipsis,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                ),
              ),
              trailing: TextButton(
                style: ButtonStyle(
                  surfaceTintColor: WidgetStateProperty.all(Colors.white.pt),
                  overlayColor: WidgetStateProperty.all(Colors.white.pt),
                  shadowColor: WidgetStateProperty.all(Colors.white.pt),
                  backgroundColor: WidgetStateProperty.all(Colors.white.pt),
                  foregroundColor: WidgetStateProperty.all(
                    const Color.fromARGB(255, 9, 9, 9).pt,
                  ),
                  shape: WidgetStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  padding: WidgetStateProperty.all(
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  ),
                  elevation: WidgetStateProperty.all(0),
                ),
                onPressed: () {
                  entry.remove();
    final ctx = Get.context;

                  Navigator.push(
      ctx!,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => FileStuff(),
        transitionDuration: Duration.zero,
      ),
    );
                },
                child: Text(
                  'Details',
                  style: TextStyle(
                    color: message.contains('storage/emulated')
                        ? Color.fromARGB(255, 36, 113, 255)
                        : Color.fromARGB(255, 255, 102, 36),
                    fontSize: 17,
                    fontFamily: 'OCRF',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    overlayState.insert(entry);

    Future.delayed(const Duration(seconds: 2), () {
      entry.remove();
    });
  }

  Future<void> downloadBlob({
    required InAppWebViewController controller,
    required String blobUrl,
    required String suggestedFileName,
    String mimeType = 'application/octet-stream',
  }) async {
    if (!pas.downloading) {
      Fluttertoast.showToast(
          msg:
              'Downloading is disabled\nTo dnabled it\nGo to Settings > Privacy Controls');
      return;
    }

    try {
      print('[DM] downloadBlob called: $blobUrl');
      if (!_initComplete) await _initCompleter.future;

      final hasPermission = await _checkStoragePermission();
      if (!hasPermission) {
        print('[DM] permission not granted, aborting blob download');
        return;
      }

      showTopBanner(suggestedFileName);

      Map<String, dynamic>? entry = pendingBlobs.remove(blobUrl);

      if (entry == null) {
        for (int i = 0; i < 20; i++) {
          await Future.delayed(const Duration(milliseconds: 100));
          entry = pendingBlobs.remove(blobUrl);
          if (entry != null) break;
        }
      }

      if (entry == null) {
        print('[DM] blob: no captured data for $blobUrl');
        Fluttertoast.showToast(msg: 'Download failed');
        return;
      }

      final String base64Data = entry['data'] as String;
      final int blobSize = (entry['size'] as num?)?.toInt() ?? 0;
      final String blobType = (entry['type'] as String?)?.isNotEmpty == true
          ? entry['type'] as String
          : mimeType;

      final commaIndex = base64Data.indexOf(',');
      final Uint8List bytes = base64Decode(
          commaIndex != -1 ? base64Data.substring(commaIndex + 1) : base64Data);

      String finalName = sanitizeFilename(suggestedFileName);
      if (await _db.isDownloadingModelExists(finalName)) {
        int counter = 1;
        final dot = finalName.lastIndexOf('.');
        final base = dot != -1 ? finalName.substring(0, dot) : finalName;
        final ext = dot != -1 ? finalName.substring(dot) : '';
        while (await _db.isDownloadingModelExists(finalName)) {
          finalName = '$base ($counter)$ext';
          counter++;
        }
      }

      final taskId =
          'blob_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
      final int modelId = await _getNewId();
      final displayPath = '/storage/emulated/0/Download/$finalName';
      final sizeLabel = formatSize(blobSize > 0 ? blobSize : bytes.length);

      final model = DownloadingModel(
        id: modelId,
        fileName: finalName,
        progress: 0.0,
        url: blobUrl,
        fileSize: sizeLabel,
        filePath: displayPath,
        downloadedSize: sizeLabel,
        pause: 0,
        resume: 0,
        cancle: 0,
        retry: 0,
        leftTime: 'Saving...',
        taskId: taskId,
        finalUri: '',
      );

      await _db.insertEmpWithModel(model);
      pestabs.add(model);
      update();

      final finalUri = await _downloader.saveBytes(
        bytes: bytes,
        fileName: finalName,
        mimeType: blobType,
      );

      if (finalUri != null) {
        showTopBanner(displayPath);
        _patch(
          id: modelId,
          progress: 1.0,
          leftTime: 'Completed',
          finalUri: finalUri,
        );
      } else {
        _patch(id: modelId, progress: -1, leftTime: 'Failed to save');
      }
    } catch (e, st) {
      print('[DM] downloadBlob CRASHED: $e\n$st');
      Fluttertoast.showToast(msg: 'Download failed');
    }
  }

  // ═══════════════ ALL-ROUNDER: data: URL downloads ═══════════════
  Future<void> downloadDataUri(String dataUrl) async {
    try {
      if (!_initComplete) await _initCompleter.future;

      final hasPermission = await _checkStoragePermission();
      if (!hasPermission) return;

      final parsed = _parseDataUri(dataUrl.trim());
      if (parsed == null || parsed.bytes.isEmpty) {
        Fluttertoast.showToast(
            msg: 'Download failed\nThe file data is empty or damaged');
        return;
      }

      final mime = parsed.mimeType;
      final bytes = parsed.bytes;
      final top = mime.split('/').first;
      final prefix = const {'image', 'video', 'audio', 'text'}.contains(top)
          ? top
          : 'file';
      String finalName = sanitizeFilename(
          '${prefix}_${getFormattedTimestamp()}.${_extForMime(mime)}');
      finalName = await _uniqueDownloadName(finalName);

      final taskId =
          'data_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
      final int modelId = await _getNewId();
      final displayPath = '/storage/emulated/0/Download/$finalName';
      final sizeLabel = formatSize(bytes.length);

      showTopBanner(finalName);

      final model = DownloadingModel(
        id: modelId,
        fileName: finalName,
        progress: 0.0,
        url:
            'pesums-data:$mime', // short on purpose; a valid link so Uri.parse never throws
        fileSize: sizeLabel,
        filePath: displayPath,
        downloadedSize: sizeLabel,
        pause: 0,
        resume: 0,
        cancle: 0,
        retry: 0,
        leftTime: 'Saving...',
        taskId: taskId,
        finalUri: '',
      );

      await _db.insertEmpWithModel(model);
      pestabs.add(model);
      update();

      String? finalUri;
      try {
        finalUri = await _downloader.saveBytes(
          bytes: bytes,
          fileName: finalName,
          mimeType: mime,
        );
      } catch (e) {
        print('[DM] data: saveBytes threw: $e');
      }

      if (finalUri != null) {
        showTopBanner(displayPath);
        _patch(
            id: modelId,
            progress: 1.0,
            leftTime: 'Completed',
            finalUri: finalUri);
      } else {
        _patch(id: modelId, progress: -1, leftTime: 'Failed to save');
      }
    } catch (e, st) {
      print('[DM] downloadDataUri CRASHED: $e\n$st');
      Fluttertoast.showToast(msg: 'Download failed');
    }
  }

  ({String mimeType, Uint8List bytes})? _parseDataUri(String raw) {
    try {
      if (!raw.toLowerCase().startsWith('data:')) return null;
      final comma = raw.indexOf(',');
      if (comma == -1) return null;

      final header = raw.substring(5, comma);
      final payload = raw.substring(comma + 1);
      final parts =
          header.split(';').map((p) => p.trim().toLowerCase()).toList();

      final isBase64 = parts.contains('base64');
      var mime = parts.first;
      if (!mime.contains('/')) mime = 'text/plain'; // spec default
      if (!RegExp(r'^[a-z0-9.+-]+/[a-z0-9.+-]+$').hasMatch(mime))
        mime = 'application/octet-stream';
      Uint8List bytes;
      if (isBase64) {
        var b64 =
            payload.contains('%') ? Uri.decodeComponent(payload) : payload;
        b64 = b64
            .replaceAll(RegExp(r'\s'), '')
            .replaceAll('-', '+')
            .replaceAll('_', '/')
            .replaceAll('=', '');
        while (b64.length % 4 != 0) {
          b64 += '=';
        }
        bytes = base64Decode(b64);
      } else {
        bytes = _percentDecodeToBytes(
            payload); // e.g. data:image/svg+xml;utf8,<svg ...>
      }
      return (mimeType: mime, bytes: bytes);
    } catch (e) {
      print('[DM] _parseDataUri failed: $e');
      return null;
    }
  }

  Uint8List _percentDecodeToBytes(String s) {
    final out = BytesBuilder(copy: false);
    final text = StringBuffer();
    void flush() {
      if (text.isEmpty) return;
      out.add(utf8.encode(text.toString()));
      text.clear();
    }

    final hex = RegExp(r'^[0-9a-fA-F]{2}$');
    var i = 0;
    while (i < s.length) {
      if (s[i] == '%' &&
          i + 2 < s.length &&
          hex.hasMatch(s.substring(i + 1, i + 3))) {
        flush();
        out.addByte(int.parse(s.substring(i + 1, i + 3), radix: 16));
        i += 3;
      } else {
        text.writeCharCode(s.codeUnitAt(i));
        i++;
      }
    }
    flush();
    return out.takeBytes();
  }

  String _extForMime(String mime) {
    final known = _mimeToExt[mime];
    if (known != null && known.isNotEmpty) return known;
    final sub = mime.contains('/') ? mime.split('/').last : '';
    final tail = sub.contains('+') ? sub.split('+').last : sub;
    return RegExp(r'^[a-z0-9]{1,5}$').hasMatch(tail) ? tail : 'bin';
  }

  Future<String> _uniqueDownloadName(String name) async {
    var finalName = name;
    if (await _db.isDownloadingModelExists(finalName)) {
      final dot = name.lastIndexOf('.');
      final base = dot > 0 ? name.substring(0, dot) : name;
      final ext = dot > 0 ? name.substring(dot) : '';
      var counter = 1;
      while (await _db.isDownloadingModelExists(finalName)) {
        finalName = '$base ($counter)$ext';
        counter++;
      }
    }
    return finalName;
  }

  Future<bool> _checkStoragePermission() async {
    if (Platform.isAndroid) {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;

      if (androidInfo.version.sdkInt >= 33) {
        // Notification permission only gates the progress notification,
        // never the download itself.
        final notifStatus = await Permission.notification.status;
        if (!notifStatus.isGranted) {
          await Permission.notification.request();
          // Deliberately not checking the result here — download proceeds
          // either way, just silently if denied.
        }
        return true; // MediaStore write needs no storage permission on 33+
      }

      if (androidInfo.version.sdkInt >= 29) {
        return true; // Same — scoped storage, MediaStore write only
      }
    }

    // Android 9 (API 28) and below only
    var status = await Permission.storage.status;
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      openAppSettings();
      return false;
    }
    status = await Permission.storage.request();
    return status.isGranted;
  }

  bool _isApkFile(String fileName, String mimeType) {
    final name = fileName.toLowerCase();
    final mime = mimeType.toLowerCase().split(';').first.trim();
    return name.endsWith('.apk') ||
        name.endsWith('.xapk') ||
        name.endsWith('.apks') ||
        name.endsWith('.apkm') ||
        mime == 'application/vnd.android.package-archive' ||
        mime == 'application/x-apk';
  }

  Future<bool> confirmApkDownload({
    required String fileName,
    required String url,
  }) async {
    final ctx = Get.overlayContext ?? Get.context;
    if (ctx == null) return false;

    String host = '';
    try {
      host = Uri.parse(url).host;
    } catch (_) {}

    final result = await showDialog<bool>(
      context: ctx,
      barrierColor: const Color.fromARGB(47, 123, 123, 123),
      builder: (dctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: const Color.fromARGB(255, 253, 253, 253).pt,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 167, 167, 167).pt,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        width: 0.4,
                        color: const Color.fromARGB(255, 255, 255, 255).pt,
                      ),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Color.fromARGB(255, 255, 255, 255).pt,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Download APK?',
                    style: TextStyle(
                      color: Color.fromARGB(255, 60, 60, 60).pt,
                      fontSize: 15,
                      fontFamily: 'OCRF',
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SelectableText(
                fileName,
                minLines: 1,
                maxLines: 3,
                style: const TextStyle(
                  color: Color.fromARGB(255, 255, 26, 26),
                  fontSize: 13,
                  height: 1.5,
                  letterSpacing: -2,
                  fontFamily: 'BBQ',
                ),
              ),
              if (host.isNotEmpty)
                Text(
                  '$host',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Color.fromARGB(255, 9, 9, 9).pt,
                    fontSize: 13,
                    height: 1.5,
                    letterSpacing: -2,
                    fontFamily: 'BBQ',
                  ),
                ),
              Text(
                'This file can be harmful to your device. Install it only if you trust the source.',
                style: TextStyle(
                  color: Color.fromARGB(255, 79, 79, 79).pt,
                  fontSize: 13,
                  height: 1.5,
                  fontFamily: 'OCRF',
                ),
              ),
              const SizedBox(height: 20),
              Container(
                height: 1,
                color: const Color.fromARGB(255, 191, 191, 191).pt,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dctx, false),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 255, 255, 255).pt,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            width: 1,
                            color: const Color.fromARGB(255, 39, 39, 39).pt,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Color.fromARGB(255, 57, 133, 255),
                            fontSize: 13,
                            fontFamily: 'OCRF',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dctx, true),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 255, 51, 15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: const Color(0xFF3A3A3A).pt,
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Download',
                          style: TextStyle(
                            color: Color.fromARGB(255, 255, 255, 255).pt,
                            fontSize: 13,
                            fontFamily: 'OCRF',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return result ?? false;
  }

  // ── Start new download ────────────────────────────────────────────────
  Future<void> downloadFile({required String url, String? serverMimeType}) async {
    if (!pas.downloading) {
      Fluttertoast.showToast(
          msg:
              'Downloading is disabled\nTo dnabled it\nGo to Settings > Privacy Controls');

      return;
    }

    final cleanUrl = url.trim();
    final lowerUrl = cleanUrl.toLowerCase();

    if (lowerUrl.startsWith('data:')) {
      await downloadDataUri(cleanUrl);
      return;
    }
    if (!lowerUrl.startsWith('http://') && !lowerUrl.startsWith('https://')) {
      // blob:, ftp:, file:, content:, relative links... the native engine only speaks HTTP(S)
      Fluttertoast.showToast(msg: 'Download failed\nThis link type is not supported');
      return;
    }

    try {
      print('[DM] downloadFile called: $url');
      if (!_initComplete) await _initCompleter.future;

      final hasPermission = await _checkStoragePermission();
      if (!hasPermission) {
        print('[DM] permission not granted, aborting download');
        return;
      }

      showTopBanner('${Uri.parse(url).host}');
      final rawName = await getFileName(url);

      String finalName = rawName;
      if (await _db.isDownloadingModelExists(finalName)) {
        int counter = 1;
        final dot = rawName.lastIndexOf('.');
        final base = dot != -1 ? rawName.substring(0, dot) : rawName;
        final ext = dot != -1 ? rawName.substring(dot) : '';
        while (await _db.isDownloadingModelExists(finalName)) {
          finalName = '$base ($counter)$ext';
          counter++;
        }
      }
      finalName = sanitizeFilename(finalName);

      final mimeType = await _guessMimeType(finalName, url);

      if (_isApkFile(finalName, mimeType) ||
          _isApkFile(finalName, serverMimeType ?? '')) {
        final proceed = await confirmApkDownload(fileName: finalName, url: url);
        if (!proceed) {
          print('[DM] APK download cancelled by user: $finalName');
          return;
        }
      }

      final taskId =
          'dl_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
      final int modelId = await _getNewId();

      // Display-only path — not a real filesystem location, the native
      // engine publishes to MediaStore internally and returns the real
      // content:// URI in finalUri on completion.
      final displayPath = '/storage/emulated/0/Download/$finalName';

      final model = DownloadingModel(
        id: modelId,
        fileName: finalName,
        progress: 0.0,
        url: url,
        fileSize: 'Calculating...',
        filePath: displayPath,
        downloadedSize: '0 bytes',
        pause: 0,
        resume: 0,
        cancle: 0,
        retry: 0,
        leftTime: 'Estimating...',
        taskId: taskId,
        finalUri: '',
      );

      await _db.insertEmpWithModel(model);
      _taskIdToModelId[taskId] = modelId;
      pestabs.add(model);
      update();

      await _downloader.start(
        taskId: taskId,
        url: url,
        filePath: finalName, // native side treats this as display filename only
        mimeType: mimeType,
      );
      print('[DM] native start invoked for $taskId');
    } catch (e, st) {
      print('[DM] downloadFile CRASHED: $e\n$st');
    }
  }



  
  Future<String> _guessMimeType(String filename, String url) async {
    final ext =
        filename.contains('.') ? filename.split('.').last.toLowerCase() : '';
    final match = _mimeToExt.entries.firstWhere(
      (e) => e.value == ext,
      orElse: () => const MapEntry('application/octet-stream', ''),
    );
    return match.key;
  }

  // void onNotificationTapped(int modelId) {
  //   print('NOTIFICATION IS TAPPPPPPPEEEEEEED$modelId');
  //   nav.goTo(4);
  // }

  // ── Native status stream handler — replaces taskStatusCallback + taskProgressCallback ──
  void _onNativeStatus(NativeDownloadStatus s) {
    // Handle taps BEFORE the modelId lookup — a tap can arrive for a taskId
    // whose mapping was already removed (e.g. tapping a completed/cancelled
    // notification after its entry was cleared below), so it must not be
    // gated behind the modelId == null guard.
    if (s.state == 'tapped') {
      print('NOTIFICATION IS TAPPPPPPPEEEEEEED ${s.taskId}');
     
      return;
    }

    final modelId = _taskIdToModelId[s.taskId];
    if (modelId == null) {
      print('[DM] Unknown taskId in native status: ${s.taskId}');
      return;
    }

    final idx = pestabs.indexWhere((m) => m.id == modelId);
    if (idx == -1) return;

    switch (s.state) {
      case 'running':
        final fileSize =
            s.totalBytes > 0 ? formatSize(s.totalBytes) : 'Calculating...';
        final downloadedSize = formatSize(s.bytesWritten);
        _patch(
          id: modelId,
          progress: s.totalBytes > 0
              ? (s.bytesWritten / s.totalBytes).clamp(0.0, 1.0)
              : 0.0,
          fileSize: fileSize,
          downloadedSize: downloadedSize,
          leftTime: _computeLeftTime(s.taskId, s.bytesWritten, s.totalBytes),
          pause: 0,
          resume: 0,
          cancle: 0,
        );
        break;

      case 'paused':
        _patch(id: modelId, leftTime: 'Paused', pause: 1, resume: 0, cancle: 0);
        break;

      case 'waitingToRetry':
      case 'restarting':
        _patch(id: modelId, leftTime: 'Retrying...');
        break;

      case 'waitingForNetwork':
        _patch(id: modelId, leftTime: 'Waiting for connection...');
        break;

      case 'completed':
        final finalUri = s.finalUri ?? '';
        final knownSize =
            formatSize(s.totalBytes > 0 ? s.totalBytes : s.bytesWritten);
        final displayPath = pestabs[idx].filePath;
        showTopBanner(displayPath);
        _patch(
          id: modelId,
          progress: 1.0,
          fileSize: knownSize,
          downloadedSize: knownSize,
          leftTime: 'Completed',
          finalUri: finalUri,
          pause: 0,
          resume: 0,
          cancle: 0,
        );
        _taskIdToModelId.remove(s.taskId);
        _lastSampleByTask.remove(s.taskId);
        break;

      case 'cancelled':
        _patch(
          id: modelId,
          progress: 0.0,
          downloadedSize: '0 bytes',
          leftTime: 'Cancelled',
          pause: 0,
          resume: 0,
          cancle: 1,
        );
        _taskIdToModelId.remove(s.taskId);
        _lastSampleByTask.remove(s.taskId);
        break;

      case 'failed':
        _patch(
            id: modelId,
            progress: -1,
            leftTime: _friendlyDownloadError(s.error));
        _lastSampleByTask.remove(s.taskId);
        break;

      default:
        print('[DM] unhandled native state: ${s.state}');
        break;
    }
  }

  // Turns raw engine errors into plain words a normal user understands.
  // The raw text still goes to the log for you.
  String _friendlyDownloadError(String? raw) {
    print('[DM] download error (raw): $raw');
    final e = (raw ?? '').toLowerCase();

    if (e.contains('certpath') ||
        e.contains('sslhandshake') ||
        e.contains('trust anchor') ||
        e.contains('certificate')) {
      return 'Security error. Check date & time';
    }
    final http = RegExp(r'http (\d{3})').firstMatch(e);
    if (http != null) {
      final c = int.parse(http.group(1)!);
      if (c == 401 || c == 403) return 'The site refused the download ($c)';
      if (c == 404 || c == 410) return 'File not found on the server';
      if (c == 429) return 'Too many requests, try again later';
      if (c >= 500) return 'The site had a server problem ($c)';
      return 'The server refused the download ($c)';
    }
    if (e.contains('no space') || e.contains('enospc'))
      return 'Not enough storage space';
    if (e.contains('unknownhost') ||
        e.contains('unable to resolve') ||
        e.contains('failed to connect') ||
        e.contains('connectexception') ||
        e.contains('unreachable')) {
      return "Can't reach the site, check your connection";
    }
    if (e.contains('timed out') ||
        e.contains('timeout') ||
        e.contains('stalled')) {
      return 'The connection was too slow or timed out';
    }
    if (e.contains('closed before')) return 'The connection was interrupted';
    if (e.contains('too many redirects')) return 'This link keeps redirecting';
    if (e.contains('unsupported link'))
      return 'This link type is not supported';
    if (e.contains('failed to save'))
      return "Couldn't save the file to Downloads";
    return 'Download failed';
  }

  // ── Pause ────────────────────────────────────────────────────────────
  Future<void> pauseDownload({required int id}) async {
    if (!_initComplete) await _initCompleter.future;
    final taskId = _taskIdForModelId(id);
    if (taskId == null) {
      print('[DM] pauseDownload: no taskId for id=$id');
      return;
    }
    await _downloader.pause(taskId);
  }

  // ── Resume ───────────────────────────────────────────────────────────
  Future<void> resumeDownload({required int id}) async {
    if (!_initComplete) await _initCompleter.future;
    final taskId = _taskIdForModelId(id);
    if (taskId == null) {
      print('[DM] resumeDownload: no taskId for id=$id');
      return;
    }
    _patch(id: id, pause: 0, resume: 1, cancle: 0, leftTime: 'Resuming...');
    await _downloader.resume(taskId);
  }

  // ── Cancel ───────────────────────────────────────────────────────────
  Future<void> cancelDownload({required int id}) async {
    if (!_initComplete) await _initCompleter.future;
    final taskId = _taskIdForModelId(id);
    if (taskId == null) {
      print('[DM] cancelDownload: no taskId for id=$id');
      return;
    }
    await _downloader.cancel(taskId);
    // status stream fires 'cancelled' and updates UI/DB
  }

  // ── Retry (re-enqueue with a fresh taskId, same DB row) ─────────────
  Future<void> retryDownload({required int id}) async {
    final idx = pestabs.indexWhere((m) => m.id == id);
    if (idx == -1) return;
    final model = pestabs[idx];

    if (model.url.startsWith('data:') ||
        model.url.startsWith('pesums-data:') ||
        model.url.startsWith('blob:')) {
      Fluttertoast.showToast(
          msg:
              'Cannot retry this download\nOpen the page and download it again');
      return;
    }

    final oldTaskId = model.taskId; // capture BEFORE it gets overwritten below

    final newTaskId =
        'dl_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';

    _taskIdToModelId.removeWhere((k, v) => v == id);
    _taskIdToModelId[newTaskId] = id;

    final mimeType = await _guessMimeType(model.fileName, model.url);

    _patch(
      id: id,
      progress: 0.0,
      downloadedSize: '0 bytes',
      leftTime: 'Estimating...',
      fileSize: 'Calculating...',
      pause: 0,
      resume: 0,
      cancle: 0,
      retry: model.retry + 1,
      taskId: newTaskId,
    );

    // Kill the OLD task on the native side — otherwise its notification and
    // its DownloadJobHandle stay alive forever (stuck "paused", dead
    // pause/resume/cancel buttons), since the native service only knows
    // taskIds it was explicitly told to cancel/dismiss. Starting a new
    // taskId does NOT implicitly clean up the previous one.

    if (oldTaskId != null && oldTaskId.isNotEmpty) {
      await _downloader.cancel(oldTaskId);
      await _downloader.dismiss(oldTaskId);
    }

    await _downloader.start(
      taskId: newTaskId,
      url: model.url,
      filePath: model.fileName,
      mimeType: mimeType,
    );
  }

  // ── Delete from list + DB ───────────────────────────────────────────
  Future<void> deleteDownload({required int id}) async {
    final taskId = _taskIdForModelId(id);
    if (taskId != null) {
      // Dismiss handles both active-cancel and terminal-cleanup cases
      // reasonably — if still active this leaves the file; call cancel
      // explicitly first if you want deletion to also stop an active job.
      await _downloader.dismiss(taskId);
    }

    _taskIdToModelId.removeWhere((k, v) => v == id);

    final idx = pestabs.indexWhere((m) => m.id == id);
    if (idx != -1) {
      await _db.deleteEmp(pestabs[idx]);
      pestabs.removeAt(idx);
    }
    update();
  }

  String? _taskIdForModelId(int id) {
    final entry = _taskIdToModelId.entries
        .firstWhere((e) => e.value == id, orElse: () => const MapEntry('', 0));
    return entry.key.isEmpty ? null : entry.key;
  }

  // ── Single source of truth: update in-memory + DB ──────────────────
  void _patch({
    required int id,
    double? progress,
    String? fileSize,
    String? downloadedSize,
    int? pause,
    int? resume,
    int? cancle,
    int? retry,
    String? leftTime,
    String? filePath,
    String? taskId,
    String? finalUri,
  }) {
    final index = pestabs.indexWhere((d) => d.id == id);
    if (index == -1) return;

    final updated = pestabs[index].copyWith(
      progress: progress,
      fileSize: fileSize,
      downloadedSize: downloadedSize,
      pause: pause,
      resume: resume,
      cancle: cancle,
      retry: retry,
      leftTime: leftTime,
      filePath: filePath,
      taskId: taskId,
      finalUri: finalUri,
    );

    pestabs[index] = updated;
    _db.updateEmp(updated);
    update();
  }

  // ── Filename / mime detection (unchanged, engine-agnostic) ──────────

  static const List<String> _knownExts = [
    'jpeg',
    'jpg',
    'png',
    'gif',
    'webp',
    'svg',
    'bmp',
    'ico',
    'avif',
    'heic',
    'mp4',
    'mkv',
    'avi',
    'mov',
    'webm',
    'flv',
    '3gp',
    'm4v',
    'mp3',
    'aac',
    'ogg',
    'wav',
    'flac',
    'm4a',
    'opus',
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'ppt',
    'pptx',
    'txt',
    'epub',
    'apk',
    'zip',
    'rar',
    'tar',
    'gz',
    '7z',
    'xz',
  ];

  static const Map<String, String> _mimeToExt = {
    'image/jpeg': 'jpg',
    'image/jpg': 'jpg',
    'image/png': 'png',
    'image/gif': 'gif',
    'image/webp': 'webp',
    'image/svg+xml': 'svg',
    'image/bmp': 'bmp',
    'image/avif': 'avif',
    'image/heic': 'heic',
    'image/heif': 'heif',
    'image/tiff': 'tiff',
    'image/x-icon': 'ico',
    'image/vnd.microsoft.icon': 'ico',
    'image/x-tga': 'tga',
    'image/vnd.adobe.photoshop': 'psd',
    'image/x-adobe-dng': 'dng',
    'image/x-canon-cr2': 'cr2',
    'image/x-nikon-nef': 'nef',
    'video/mp4': 'mp4',
    'video/webm': 'webm',
    'video/x-matroska': 'mkv',
    'video/quicktime': 'mov',
    'video/x-msvideo': 'avi',
    'video/x-flv': 'flv',
    'video/x-ms-wmv': 'wmv',
    'video/mpeg': 'mpeg',
    'video/3gpp': '3gp',
    'video/3gpp2': '3g2',
    'video/ogg': 'ogv',
    'video/mp2t': 'ts',
    'audio/mpeg': 'mp3',
    'audio/mp3': 'mp3',
    'audio/aac': 'aac',
    'audio/ogg': 'ogg',
    'audio/wav': 'wav',
    'audio/x-wav': 'wav',
    'audio/flac': 'flac',
    'audio/x-flac': 'flac',
    'audio/midi': 'midi',
    'audio/x-midi': 'midi',
    'audio/webm': 'weba',
    'audio/x-ms-wma': 'wma',
    'audio/mp4': 'm4a',
    'audio/x-m4a': 'm4a',
    'audio/3gpp': '3ga',
    'audio/amr': 'amr',
    'audio/opus': 'opus',
    'application/pdf': 'pdf',
    'application/msword': 'doc',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
        'docx',
    'application/vnd.ms-excel': 'xls',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'xlsx',
    'application/vnd.ms-powerpoint': 'ppt',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation':
        'pptx',
    'application/vnd.oasis.opendocument.text': 'odt',
    'application/vnd.oasis.opendocument.spreadsheet': 'ods',
    'application/vnd.oasis.opendocument.presentation': 'odp',
    'application/rtf': 'rtf',
    'text/csv': 'csv',
    'text/calendar': 'ics',
    'application/epub+zip': 'epub',
    'application/x-mobipocket-ebook': 'mobi',
    'text/plain': 'txt',
    'text/html': 'html',
    'text/css': 'css',
    'text/javascript': 'js',
    'application/javascript': 'js',
    'application/x-javascript': 'js',
    'application/json': 'json',
    'application/ld+json': 'jsonld',
    'application/xml': 'xml',
    'text/xml': 'xml',
    'application/x-yaml': 'yaml',
    'text/yaml': 'yaml',
    'text/markdown': 'md',
    'application/x-sh': 'sh',
    'application/x-python-code': 'pyc',
    'text/x-python': 'py',
    'text/x-java-source': 'java',
    'text/x-csrc': 'c',
    'text/x-c++src': 'cpp',
    'application/sql': 'sql',
    'application/x-httpd-php': 'php',
    'application/wasm': 'wasm',
    'application/zip': 'zip',
    'application/x-zip-compressed': 'zip',
    'application/x-rar-compressed': 'rar',
    'application/vnd.rar': 'rar',
    'application/x-7z-compressed': '7z',
    'application/x-tar': 'tar',
    'application/gzip': 'gz',
    'application/x-gzip': 'gz',
    'application/x-bzip2': 'bz2',
    'application/x-xz': 'xz',
    'application/x-iso9660-image': 'iso',
    'model/gltf-binary': 'glb',
    'model/gltf+json': 'gltf',
    'model/obj': 'obj',
    'model/stl': 'stl',
    'model/vnd.collada+xml': 'dae',
    'model/3mf': '3mf',
    'application/x-fbx': 'fbx',
    'application/x-blender': 'blend',
    'application/sla': 'stl',
    'image/vnd.dwg': 'dwg',
    'image/vnd.dxf': 'dxf',
    'application/x-autocad': 'dwg',
    'font/ttf': 'ttf',
    'font/otf': 'otf',
    'font/woff': 'woff',
    'font/woff2': 'woff2',
    'application/font-woff': 'woff',
    'application/vnd.ms-fontobject': 'eot',
    'application/vnd.android.package-archive': 'apk',
    'application/x-msdownload': 'exe',
    'application/x-msi': 'msi',
    'application/vnd.microsoft.portable-executable': 'exe',
    'application/x-apple-diskimage': 'dmg',
    'application/x-debian-package': 'deb',
    'application/x-rpm': 'rpm',
    'application/java-archive': 'jar',
    'application/x-ms-shortcut': 'lnk',
    'application/octet-stream': '',
  };

  bool _hasExtension(String name) =>
      RegExp(r'\.[a-zA-Z0-9]{2,5}$').hasMatch(name);

  String _extFromSegmentSuffix(String segment) {
    final lower = segment.toLowerCase();
    for (final ext in _knownExts) {
      if (lower.endsWith(ext)) return ext;
      if (lower.endsWith('.$ext')) return ext;
    }
    return '';
  }

  Future<String> getFileName(String url) async {
    if (url.isEmpty || Uri.tryParse(url)?.isAbsolute != true) return 'download';

    try {
      final uri = Uri.parse(url);
      final params = uri.queryParameters;

      final imgParam = params['img'] ?? params['url'] ?? params['src'];
      final enfParam =
          params['enf'] ?? params['format'] ?? params['ext'] ?? params['type'];

      if (imgParam != null) {
        final innerName = await _fileNameFromUrl(Uri.parse(imgParam));

        if (enfParam != null && _knownExts.contains(enfParam.toLowerCase())) {
          final ext = enfParam.toLowerCase();
          if (innerName.toLowerCase().endsWith('.$ext')) return innerName;
          final base = _hasExtension(innerName)
              ? innerName.substring(0, innerName.lastIndexOf('.'))
              : innerName;
          return '$base.$ext';
        }

        if (_hasExtension(innerName)) return innerName;

        if (enfParam != null) {
          final ext = _mimeToExt[enfParam.toLowerCase()] ?? '';
          if (ext.isNotEmpty) return '$innerName.$ext';
        }
        return innerName;
      }

      if (enfParam != null && _knownExts.contains(enfParam.toLowerCase())) {
        final baseName = await _fileNameFromUrl(uri);
        final ext = enfParam.toLowerCase();
        if (baseName.toLowerCase().endsWith('.$ext')) return baseName;
        final base = _hasExtension(baseName)
            ? baseName.substring(0, baseName.lastIndexOf('.'))
            : baseName;
        return '$base.$ext';
      }

      return await _fileNameFromUrl(uri);
    } on NotADownloadableFileException {
      rethrow;
    } catch (e) {
      print('[DM] getFileName error: $e');
    }

    return 'download';
  }

  static const Set<String> _nonFileTypes = {
    'text/html',
    'application/json',
    'text/plain',
    'text/xml',
  };

  String getFormattedTimestamp() {
    final now = DateTime.now();
    return '${now.year}-${_pad(now.month)}-${_pad(now.day)}_${_pad(now.hour)}-${_pad(now.minute)}-${_pad(now.second)}';
  }

// Add this helper somewhere in the class
  bool _isScriptOrPageExt(String name) {
    final lower = name.toLowerCase();
    return lower.endsWith('.php') ||
        lower.endsWith('.asp') ||
        lower.endsWith('.aspx') ||
        lower.endsWith('.jsp') ||
        lower.endsWith('.cgi') ||
        lower.endsWith('.html') ||
        lower.endsWith('.htm') ||
        lower.endsWith('.xhtml');
  }

  String _decodeFilenameSafe(String raw) {
    try {
      return Uri.decodeComponent(raw);
    } catch (_) {
      return raw; // fall back to the raw string if it's not valid percent-encoding
    }
  }

  Future<String> _fileNameFromUrl(Uri uri) async {
    // Ask the server first
    _HeadInfo? head;
    try {
      head = await _fetchHeadInfo(uri);
      print(
          '[DM] content-disposition filename: ${head.filename}, content-type: ${head.contentType}');
    } catch (e) {
      print('[DM] HEAD request failed: $e');
    }

    if (head?.filename != null && head!.filename!.isNotEmpty) {
      final name = _decodeFilenameSafe(head.filename!);
      if (_hasExtension(name) && !_isScriptOrPageExt(name)) return name;
      final mimeExt =
          head.contentType != null ? _mimeToExt[head.contentType] : null;
      return mimeExt != null ? '$name.$mimeExt' : name;
    }

    // ── Path segment ──────────────────────────────────────────────
    final rawSegment = uri.pathSegments.lastOrNull ?? '';
    final cleanSegment = rawSegment.split('?').first.split('#').first;
    final decoded = Uri.decodeComponent(cleanSegment);

    // Only accept path filename if it has a REAL media extension
    if (decoded.isNotEmpty &&
        _hasExtension(decoded) &&
        !_isScriptOrPageExt(decoded)) {
      return decoded;
    }

    if (decoded.isNotEmpty) {
      final ext = _extFromSegmentSuffix(decoded);
      if (ext.isNotEmpty) return '$decoded.$ext';
    }

    // ── Query parameters (this is where Wikipedia hides the real name) ──
    for (final value in uri.queryParameters.values) {
      final clean =
          Uri.decodeComponent(value.split('?').first.split('#').first);

      // Special handling for Wikipedia-style: Special:Redirect/file/RealName.png
      if (clean.contains('/file/')) {
        final filePart = clean.split('/file/').last;
        if (filePart.isNotEmpty && _hasExtension(filePart)) {
          return filePart;
        }
      }

      if (clean.isNotEmpty &&
          _hasExtension(clean) &&
          !_isScriptOrPageExt(clean)) {
        return clean;
      }
    }

    // ── Content-Type fallback ─────────────────────────────────────
    String? contentType = head?.contentType;
    if (contentType == null) {
      try {
        contentType = await _fetchContentType(uri);
      } catch (e) {
        print('[DM] content-type fallback failed: $e');
      }
    }

    if (decoded.isNotEmpty &&
        decoded != 'image' &&
        decoded != 'file' &&
        !_isScriptOrPageExt(decoded)) {
      final mimeExt = contentType != null ? _mimeToExt[contentType] : null;
      if (mimeExt != null && !_hasExtension(decoded)) {
        return '$decoded.$mimeExt';
      }
      return decoded;
    }

    // Last resort – use content type
    final mimeExt = contentType != null ? _mimeToExt[contentType] : null;
    return mimeExt != null
        ? '${uri.host}${getFormattedTimestamp()}.$mimeExt'
        : 'download_${getFormattedTimestamp()}';
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
  Future<String?> _fetchContentType(Uri uri) async {
    final client = HttpClient();
    client.connectionTimeout = const Duration(seconds: 8);
    try {
      return await _doFetch(client, uri).timeout(const Duration(seconds: 10));
    } finally {
      client.close();
    }
  }

  Future<String?> _doFetch(HttpClient client, Uri uri) async {
    final req = await client.headUrl(uri);
    req.followRedirects = true;
    final res = await req.close();
    final raw = res.headers.value('content-type');
    return raw?.split(';').first.trim().toLowerCase();
  }
}

const String _probeUserAgent =
    'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/152.0.0.0 Mobile Safari/537.36';

Future<_HeadInfo> _fetchHeadInfo(Uri uri) async {
  final client = HttpClient();
  client.connectionTimeout = const Duration(seconds: 8);
  client.userAgent = _probeUserAgent;
  try {
    return await _doFetchHead(client, uri).timeout(const Duration(seconds: 14));
  } finally {
    client.close(force: true);
  }
}

Future<_HeadInfo> _doFetchHead(HttpClient client, Uri uri) async {
  // 1) Normal way: HEAD (headers only)
  try {
    final req = await client.headUrl(uri);
    req.followRedirects = true;
    final res = await req.close();
    await res.drain<void>();
    final info = _headInfoFrom(res);
    if (res.statusCode < 400 && info.contentType != null) return info;
  } catch (_) {}

  // 2) Fallback: some servers reject HEAD. Ask a GET for only the first byte.
  final req = await client.getUrl(uri);
  req.followRedirects = true;
  req.headers.set(HttpHeaders.rangeHeader, 'bytes=0-0');
  final res = await req.close();
  final info = res.statusCode >= 400 ? _HeadInfo() : _headInfoFrom(res);
  // Never read the body: a server that ignores Range would send the whole file.
  await res.listen((_) {}).cancel();
  return info;
}

_HeadInfo _headInfoFrom(HttpClientResponse res) {
  final rawType = res.headers.value('content-type');
  final disposition = res.headers.value('content-disposition');
  return _HeadInfo(
    contentType: rawType?.split(';').first.trim().toLowerCase(),
    filename: _filenameFromContentDisposition(disposition),
  );
}

class _HeadInfo {
  final String? contentType;
  final String? filename;
  _HeadInfo({this.contentType, this.filename});
}

String? _filenameFromContentDisposition(String? header) {
  if (header == null || header.isEmpty) return null;

  // RFC 5987 form: filename*=UTF-8''The%20Agency.mkv  (preferred, handles unicode/spaces)
  final starMatch =
      RegExp(r"filename\*=(?:UTF-8|utf-8)''([^;]+)").firstMatch(header);
  if (starMatch != null) {
    try {
      final decoded = Uri.decodeComponent(starMatch.group(1)!.trim());
      if (decoded.isNotEmpty) return decoded;
    } catch (_) {}
  }

  // Plain form: filename="The Agency S02E10.mkv" or filename=The_Agency.mkv
  final plainMatch = RegExp(r'filename="?([^";]+)"?').firstMatch(header);
  if (plainMatch != null) {
    final name = plainMatch.group(1)!.trim();
    if (name.isNotEmpty) return name;
  }

  return null;
}

String sanitizeFilename(String name) {
  String safe = name
      .replaceAll('/', '_')
      .replaceAll('\\', '_')
      .replaceAll(RegExp(r'[:*?"<>|]'), '_')
      .trim();

  if (safe.isEmpty) {
    safe = 'file_${DateTime.now().millisecondsSinceEpoch}';
  }
  return safe;
}

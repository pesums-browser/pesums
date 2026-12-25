// ignore_for_file: must_be_immutable, prefer_typing_uninitialized_variables, unnecessary_string_interpolations, sized_box_for_whitespace, deprecated_member_use, unnecessary_brace_in_string_interps, avoid_print, use_build_context_synchronously, curly_braces_in_flow_control_structures, strict_top_level_inference

import 'package:pesums/pesums_color.dart';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:open_file/open_file.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/getX/agxc.dart';
import 'package:pesums/main.dart';
import 'package:pesums/perfectDownloader/perfectdownloader.dart';
import 'package:pesums/settings/settingpagecontroling.dart';

import 'package:share_plus/share_plus.dart';

// ─── Extension lists (unchanged from original) ────────────────────────────────
// const List<String> videosext = ['.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm'];
// const List<String> imgext    = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.ico'];
// const List<String> audioext  = ['.mp3', '.wav', '.ogg', '.aac', '.flac', '.m4a'];
// const List<String> apkext    = ['.apk', '.xapk'];
// const List<String> doc       = ['.pdf', '.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx', '.txt'];

// ─────────────────────────────────────────────────────────────────────────────
// _FilterFlags — pure data, no setState, computed from pestabs on demand
// ─────────────────────────────────────────────────────────────────────────────
class _FilterFlags {
  final bool hasVideos;
  final bool hasImages;
  final bool hasAudio;
  final bool hasApks;
  final bool hasDocs;
  final bool hasOthers;

  const _FilterFlags({
    required this.hasVideos,
    required this.hasImages,
    required this.hasAudio,
    required this.hasApks,
    required this.hasDocs,
    required this.hasOthers,
  });

  // Computed once per build from the live list — no state, no setState
  factory _FilterFlags.from(List<DownloadingModel> items) {
    bool sv = false,
        si = false,
        sa = false,
        sap = false,
        sd = false,
        so = false;
    for (final m in items) {
      if (videosext.any((e) => m.fileName.endsWith(e))) sv = true;
      if (imgext.any((e) => m.fileName.endsWith(e))) si = true;
      if (audioext.any((e) => m.fileName.endsWith(e))) sa = true;
      if (apkext.any((e) => m.fileName.endsWith(e))) sap = true;
      if (doc.any((e) => m.fileName.endsWith(e))) sd = true;
    }
    for (final m in items) {
      final categorized = videosext.any((e) => m.fileName.endsWith(e)) ||
          imgext.any((e) => m.fileName.endsWith(e)) ||
          audioext.any((e) => m.fileName.endsWith(e)) ||
          apkext.any((e) => m.fileName.endsWith(e)) ||
          doc.any((e) => m.fileName.endsWith(e));
      if (!categorized) {
        so = true;
        break;
      }
    }
    return _FilterFlags(
      hasVideos: sv,
      hasImages: si,
      hasAudio: sa,
      hasApks: sap,
      hasDocs: sd,
      hasOthers: so,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FileStuff — root entry point
// ─────────────────────────────────────────────────────────────────────────────
class FileStuff extends StatelessWidget {
  const FileStuff({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Color(0xFFFFFFFF).pt,
        body: Ifaceloader(),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Ifaceloader
//
// Rules:
//   • _filter lives in setState — it's a local UI concern only
//   • _FilterFlags is computed INSIDE GetBuilder builder — never stored
//   • _recomputeFlags() is GONE — replaced by _FilterFlags.from()
//   • No setState ever called inside a builder callback
// ─────────────────────────────────────────────────────────────────────────────
class Ifaceloader extends StatefulWidget {
  const Ifaceloader({super.key});

  @override
  State<Ifaceloader> createState() => _IfaceloaderState();
}

class _IfaceloaderState extends State<Ifaceloader> {
  final nav = Get.find<NavController>();

  String _dateHeader(DownloadingModel model) {
    try {
      final dt = File(model.filePath).lastModifiedSync();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final fileDay = DateTime(dt.year, dt.month, dt.day);

      if (fileDay == today) return 'Today';
      if (fileDay == yesterday) return 'Yesterday';
      return '${_monthName(dt.month)} ${dt.day}, ${dt.year}';
    } catch (_) {
      return '';
    }
  }

  String _monthName(int m) => const [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ][m];
  LanguageManager get languageManager => Get.find<LanguageManager>();
  final PerfectDownloader myDatabasePDR = Get.find();
  final DownloadManager dm = Get.find<DownloadManager>();

  // Only local UI state that needs setState
  String _filter = 'all';

  // ── Filter helpers ─────────────────────────────────────────────────────────
  bool _matches(DownloadingModel m) {
    switch (_filter) {
      case 'images':
        return imgext.any((e) => m.fileName.endsWith(e));
      case 'videos':
        return videosext.any((e) => m.fileName.endsWith(e));
      case 'apks':
        return apkext.any((e) => m.fileName.endsWith(e));
      case 'docs':
        return doc.any((e) => m.fileName.endsWith(e));
      case 'audios':
        return audioext.any((e) => m.fileName.endsWith(e));
      case 'others':
        return !videosext.any((e) => m.fileName.endsWith(e)) &&
            !imgext.any((e) => m.fileName.endsWith(e)) &&
            !doc.any((e) => m.fileName.endsWith(e)) &&
            !apkext.any((e) => m.fileName.endsWith(e)) &&
            !audioext.any((e) => m.fileName.endsWith(e));
      default:
        return true;
    }
  }

  void _setFilter(String f) =>
      setState(() => _filter = (_filter == f) ? 'all' : f);

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // GetBuilder rebuilds this shell when DownloadManager calls update()
    // _FilterFlags computed HERE — pure, no setState, no side effects
    return  GetBuilder<DownloadManager>(
        builder: (_) {
          // Compute flags inline — safe inside builder, no setState called
          final flags = _FilterFlags.from(pestabs);
          final filtered = pestabs.where(_matches).toList();

          return Scaffold(
            resizeToAvoidBottomInset: true,
            backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
            appBar: _buildAppBar(filtered),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(9, 6, 9, 0),
                  child: Text('Storage ${_formatBytes(freeSpace)} available',
                      style: TextStyle(
                        decoration: TextDecoration.none,
                        color: const Color(0xFF464646).pt,
                        fontFamily: 'BBQ',
                        letterSpacing: -2,
                        wordSpacing: 4,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      )),
                ),
                if (pestabs.isNotEmpty) _buildFilterChips(flags),
                Expanded(child: _buildBody(filtered)),
              ],
            ),
          );
        },
    
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(List<DownloadingModel> filtered) {
    return AppBar(
      backgroundColor: const Color(0xEFFFFFFF).pt,
      foregroundColor: const Color(0xEFFFFFFF).pt,
      surfaceTintColor: const Color(0xEFFFFFFF).pt,
      centerTitle: false,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
          child: Container(
            color: pestabs.isEmpty
                ? const Color.fromARGB(87, 252, 252, 252).pt
                : const Color.fromARGB(234, 255, 255, 255).pt,
          ),
        ),
      ),
      title: Text(
        'Downloads',
        style: TextStyle(
          overflow: TextOverflow.ellipsis,
          fontSize: 21,
          fontFamily: 'OCRF',
          color: Color(0xFF252525).pt,
          fontWeight: FontWeight.w600,
        ),
      ),
      leading: IconButton(
        onPressed: () {
         Navigator.of(context).pop();
        },
        icon: SvgPicture.asset(
          'img/arrow-back-basic-svgrepo-com.svg',
          height: 33,
          color: Colors.black.pt,
        ),
      ),
      actions: [
        IconButton(
          color: const Color.fromARGB(46, 229, 229, 229).pt,
          icon: SvgPicture.asset(
            'img/menu-vertical-svgrepo-com.svg',
            height: 24,
            color: const Color(0xFF2C2C2C).pt,
          ),
          onPressed: () => _showMenu(context as BuildContext),
        ),
      ],
    );
  }

  bool isLoading = true;

  int totalSpace = 0;
  int freeSpace = 0;
  static const platform = MethodChannel('com.pesums.browser/storage');

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
  }

  Future<void> _loadStorageInfo() async {
    try {
      final storageInfo = await platform.invokeMethod<Map>('getStorageInfo');
      setState(() {
        totalSpace = storageInfo?['totalSpace'] ?? 0;
        freeSpace = storageInfo?['freeSpace'] ?? 0;
        isLoading = false;
      });
    } on PlatformException catch (e) {
      debugPrint("Failed to get storage info: ${e.message}");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
  }

  // ── Filter chips ───────────────────────────────────────────────────────────
  Widget _buildFilterChips(_FilterFlags flags) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        _chip('All', 'all'),
        if (flags.hasImages) _chip('Images', 'images'),
        if (flags.hasAudio) _chip('Audios', 'audios'),
        if (flags.hasVideos) _chip('Videos', 'videos'),
        if (flags.hasApks) _chip('Apks', 'apks'),
        if (flags.hasDocs) _chip('Documents', 'docs'),
        if (flags.hasOthers) _chip('Others', 'others'),
      ]),
    );
  }

  // ── Body: empty state OR list ──────────────────────────────────────────────
  Widget _buildBody(List<DownloadingModel> filtered) {
    if (pestabs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Transform.rotate(
              angle: 4,
              child: SvgPicture.asset(
                'img/folder-download-svgrepo-com.svg',
                height: 44,
                color: const Color.fromARGB(255, 192, 192, 192).pt,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                'Files you download appear here',
                style: TextStyle(
                  fontSize: 18,
                  color: Color.fromARGB(255, 36, 36, 36).pt,
                  fontFamily: 'OCRF',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final reversedIndex = filtered.length - 1 - index;
        final item = filtered[reversedIndex];

        // show header only when date changes
        final currentHeader = _dateHeader(item);
        final prevHeader = reversedIndex < filtered.length - 1
            ? _dateHeader(filtered[reversedIndex + 1])
            : null;
        final showHeader =
            currentHeader.isNotEmpty && currentHeader != prevHeader;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showHeader)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 0, 4),
                child: Text(
                  currentHeader,
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'OCRF',
                    fontWeight: FontWeight.w600,
                    color: Color.fromARGB(255, 1, 1, 1).pt,
                  ),
                ),
              ),
            _DownloadItem(
              key: ValueKey(item.id),
              modelId: item.id!,
              dm: dm,
              myDatabasePDR: myDatabasePDR,
              onRemove: () {
                setState(() {
                  pestabs.removeWhere((m) => m.id == item.id);
                });
                dm.update();
              },
            ),
          ],
        );
      },
    );
  }

  // ── Chip widget ────────────────────────────────────────────────────────────
  Widget _chip(String label, String key) {
    final active = _filter == key || (key == 'all' && _filter == 'all');
    return GestureDetector(
      onTap: () => _setFilter(key),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          height: 27,
          decoration: BoxDecoration(
            color: active
                ? const Color.fromARGB(255, 101, 101, 101).pt
                : const Color.fromARGB(255, 247, 247, 247).pt,
            boxShadow: [
              BoxShadow(
                color: active
                    ? Color.fromARGB(248, 245, 245, 245).sh
                    : Color.fromARGB(255, 243, 243, 243).sh,
                blurRadius: 4,
              )
            ],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 0.6,
              color: active
                  ? const Color.fromARGB(255, 225, 235, 255).pt
                  : Colors.grey.pt,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: active ? 17 : 16,
                // letterSpacing: active ? -3 : 0,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.w600,
                color: active ? Colors.white.pt : Colors.black.pt,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Menu ───────────────────────────────────────────────────────────────────
  Future<void> _showMenu(BuildContext context) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (ctx, _, __) => GestureDetector(
        onTap: () => Navigator.of(ctx).pop(),
        child: Material(
          color: Colors.transparent,
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(9, 101, 9, 0),
              child: Container(
                width: 188,
                height: 167,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color.fromARGB(255, 113, 113, 113).pt,
                    width: 0.2,
                  ),
                  color: Colors.white.pt,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromARGB(90, 234, 234, 234).sh,
                      offset: Offset(4, 6),
                    )
                  ],
                ),
                child: ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                    if (pestabs.isNotEmpty)
                      ListTile(
                        onTap: () async {
                          final bool? confirm = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext dialogContext) {
                              return Dialog(
                                backgroundColor: Colors.white.pt,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Clear all downloads?',
                                        style: TextStyle(
                                          fontFamily: 'BBQ',
                                          fontSize: 18,
                                          letterSpacing: -4,
                                          wordSpacing: 4,
                                          color: Colors.black.pt,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Text(
                                        'This only removes the download entries, your files stay on your device.',
                                        style: TextStyle(
                                          fontFamily: 'OCRF',
                                          fontSize: 16,
                                          letterSpacing: 1,
                                          wordSpacing: 1,
                                          color: Colors.black.pt,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(dialogContext)
                                                    .pop(false),
                                            child: Text(
                                              'No',
                                              style: TextStyle(
                                                fontFamily: 'BBQ',
                                                letterSpacing: -2,
                                                color: Colors.black.pt,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(dialogContext)
                                                    .pop(true),
                                            child: const Text(
                                              'Yes',
                                              style: TextStyle(
                                                fontFamily: 'BBQ',
                                                letterSpacing: -2,
                                                color: Colors.red,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );

                          if (confirm == true) {
                            Navigator.of(ctx).pop();
                            myDatabasePDR.deleteAll();
                            pestabs.clear();
                            dm.update();
                          }
                        },
                        leading: SvgPicture.asset(
                          'img/delete-svgrepo-com.svg',
                          height: 24,
                          color: const Color.fromARGB(255, 41, 41, 41).pt,
                        ),
                        title: Text(
                          'Clear All',
                          style: TextStyle(
                            fontSize: 17,
                            fontFamily: 'OCRF',
                            color: Color.fromARGB(255, 30, 30, 30).pt,
                          ),
                        ),
                      ),
                    ListTile(
                      onTap: () {
                        Navigator.of(ctx).pop();
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (_, __, ___) => SetPagCont(),
                            transitionDuration: Duration.zero,
                          ),
                        );
                      },
                      leading: SvgPicture.asset(
                        'img/settings-svgrepo-com (2).svg',
                        height: 29,
                        color: const Color(0xFF343434).pt,
                      ),
                      title: Text(
                        languageManager.translations['settings'] ?? 'Settings',
                        style: TextStyle(
                          fontSize: 17,
                          fontFamily: 'OCRF',
                          color: Color(0xFF1B1B1B).pt,
                        ),
                      ),
                    ),
                    ListTile(
                      onTap: () => Navigator.of(ctx).pop(),
                      leading: Transform.rotate(
                        angle: 55,
                        child: SvgPicture.asset(
                          'img/play-svgrepo-com.svg',
                          height: 30,
                          color: const Color(0xFF292929).pt,
                        ),
                      ),
                      title: Text(
                        languageManager.translations['close'] ?? 'Close',
                        style: TextStyle(
                          fontSize: 17,
                          fontFamily: 'OCRF',
                          color: Colors.black.pt,
                        ),
                      ),
                    ),
                    if (pestabs.isEmpty)
                      ListTile(
                        onTap: () {
                          Navigator.of(context).pop();
                                   Navigator.of(context).pop();

                        },
                        leading: Transform.rotate(
                          angle: 3,
                          child: SvgPicture.asset(
                            'img/play-svgrepo-com.svg',
                            height: 30,
                            color: const Color(0xFF292929).pt,
                          ),
                        ),
                        title: Text(
                          'Exit',
                          style: TextStyle(
                            fontSize: 17,
                            fontFamily: 'OCRF',
                            color: Color.fromARGB(255, 30, 30, 30).pt,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _DownloadItem
//
// Rules:
//   • StatelessWidget — no local state
//   • Its own GetBuilder reads model live from pestabs by ID on every build
//   • onRemove is called by parent — parent owns list mutation + setState
// ─────────────────────────────────────────────────────────────────────────────
class _DownloadItem extends StatelessWidget {
  final int modelId;
  final DownloadManager dm;
  final PerfectDownloader myDatabasePDR;
  final VoidCallback onRemove;

  const _DownloadItem({
    super.key,
    required this.modelId,
    required this.dm,
    required this.myDatabasePDR,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DownloadManager>(
      builder: (_) {
        final idx = pestabs.indexWhere((m) => m.id == modelId);
        if (idx == -1) return const SizedBox.shrink();
        final model = pestabs[idx];

        final isVideo = videosext.any((e) => model.fileName.endsWith(e));
        final isImage = imgext
            .any((e) => model.fileName.toLowerCase().endsWith(e)); // ← new

        if (isVideo) return _videoCard(context, model);
        if (isImage) return _imageCard(context, model); // ← new
        return _listRow(context, model);
      },
    );
  }

  // ── Icon ───────────────────────────────────────────────────────────────────

  AssetImage _icon(DownloadingModel model) {
    final name = model.fileName.toLowerCase();

    bool endsWithAny(List<String> exts) => exts.any((e) => name.endsWith(e));

    if (name.endsWith('.apk')) return const AssetImage('img/apk.png');
    if (endsWithAny(archiveext)) return const AssetImage('img/zip.jpg');
    if (endsWithAny(imgext) || endsWithAny(videosext)) {
      return const AssetImage('img/img.png');
    }
    if (endsWithAny(doc)) return const AssetImage('img/doc.png');
    if (endsWithAny(audioext)) return const AssetImage('img/audio.png');

    return const AssetImage('img/file.png');
  }

  String _readSizeFromDisk(DownloadingModel model) {
    try {
      final file = File(model.filePath);
      final bytes = file.lengthSync();
      if (bytes <= 0) return 'Done';
      if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } catch (_) {
      return 'Done';
    }
  }

  // ── Subtitle ───────────────────────────────────────────────────────────────
  String _subtitle(DownloadingModel model) {
    // Only use the "file exists on disk" shortcut for genuinely finished downloads
    final isFinished = model.progress >= 1.0 || model.leftTime == 'Completed';

    if (isFinished && _fileExists(model)) {
      final isValidSize = model.fileSize.isNotEmpty &&
          model.fileSize != 'Calculating...' &&
          model.fileSize != '0 KB' &&
          model.fileSize != '0 bytes';

      final isValidDownloaded =
          model.downloadedSize != '0 bytes' && model.downloadedSize != '0 KB';

      final size = isValidSize
          ? model.fileSize
          : isValidDownloaded
              ? model.downloadedSize
              : _readSizeFromDisk(model);

      return size;
    }

    if (isFinished) {
      final size =
          (model.fileSize.isNotEmpty && model.fileSize != 'Calculating...')
              ? model.fileSize
              : (model.downloadedSize.isNotEmpty &&
                      model.downloadedSize != '0 bytes')
                  ? model.downloadedSize
                  : 'Done';
      return size;
    }

    // Failed / Cancelled
    if (model.progress < 0 || model.cancle == 1) return model.leftTime;

    // Paused
    if (model.pause == 1) {
      final dl = model.downloadedSize;
      final total = model.fileSize;
      final base = (dl != '0 bytes' && total != 'Calculating...')
          ? '$dl / $total'
          : dl != '0 bytes'
              ? dl
              : '';
      return base.isEmpty ? 'Paused' : '$base • Paused';
    }

    // Actively downloading
    final dl = model.downloadedSize;
    final total = model.fileSize;
    final time = model.leftTime;

    if (dl == '0 bytes' && total == 'Calculating...') return time;
    if (total == 'Calculating...') return '$dl • $time';
    return '$dl / $total • $time';
  }

  // ── File on disk ───────────────────────────────────────────────────────────
  bool _fileExists(DownloadingModel model) {
    // 1. Stored filePath (set by moveToSharedStorage or manually resolved)
    if (model.filePath.isNotEmpty) {
      // Skip the temp app-documents path — file was moved away from there
      final isTemp = model.filePath.contains('/data/user/') ||
          model.filePath.contains('/data/data/');
      if (!isTemp && File(model.filePath).existsSync()) return true;
    }
    // 2. Downloads/Pesums subfolder (our target location)
    if (File('/storage/emulated/0/Download/${model.fileName}').existsSync())
      return true;
    // 3. Root Downloads fallback
    if (File('/storage/emulated/0/Download/${model.fileName}').existsSync())
      return true;
    return false;
  }

  String? _resolvedPath(DownloadingModel model) {
    if (model.filePath.isNotEmpty) {
      final isTemp = model.filePath.contains('/data/user/') ||
          model.filePath.contains('/data/data/');
      if (!isTemp && File(model.filePath).existsSync()) return model.filePath;
    }
    final pesums = '/storage/emulated/0/Download/${model.fileName}';
    if (File(pesums).existsSync()) return pesums;
    final root = '/storage/emulated/0/Download/${model.fileName}';
    if (File(root).existsSync()) return root;
    return null;
  }

  // ── Open file ──────────────────────────────────────────────────────────────
  // ── Open file ──────────────────────────────────────────────────────────────
  Future<void> _openFile(BuildContext context, DownloadingModel model) async {
    if (model.progress < 1.0 && model.leftTime != 'Completed') return;

    final path = _resolvedPath(model);
    if (path == null) {
      debugPrint('[UI] File not found anywhere: ${model.fileName}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            backgroundColor: Color.fromARGB(255, 255, 201, 37),
            content: Text(
              'File not found',
              style: TextStyle(
                fontSize: 17,
                fontFamily: 'OCRF',
                color: Color.fromARGB(255, 255, 255, 255).pt,
                overflow: TextOverflow.clip,
              ),
            )),
      );
      return;
    }

    try {
      final isApk = model.fileName.toLowerCase().endsWith('.apk');

      if (isApk) {
        final status = await Permission.requestInstallPackages.request();

        if (status.isDenied) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Install permission denied')),
            );
          }
          return;
        }

        if (status.isPermanentlyDenied) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                    'Install permission permanently denied. Open Settings?'),
                action: SnackBarAction(
                  label: 'Settings',
                  onPressed: () => openAppSettings(),
                ),
              ),
            );
          }
          return;
        }
      }

      final mime = await _mimeTypeFor(model.fileName);
      final result = await OpenFile.open(path, type: mime);
      if (result.type == ResultType.done) {
        debugPrint('[UI] Opened file: ${model.fileName}');
      } else {
        debugPrint('[UI] Error opening file: ${result.message}');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                backgroundColor: Colors.amber,
                content: Text(
                  'Cannot open file: ${result.message}',
                  style: TextStyle(
                    fontSize: 17,
                    fontFamily: 'OCRF',
                    color: Color.fromARGB(255, 30, 30, 30).pt,
                    overflow: TextOverflow.ellipsis,
                  ),
                )),
          );
        }
      }
    } catch (e) {
      debugPrint('[UI] Error opening file: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              backgroundColor: Colors.amber,
              content: Text(
                'Error opening file: $e',
                style: TextStyle(
                  fontSize: 17,
                  fontFamily: 'OCRF',
                  color: Color.fromARGB(255, 30, 30, 30).pt,
                  overflow: TextOverflow.ellipsis,
                ),
              )),
        );
      }
    }
  }

  static const _mimeChannel = MethodChannel('com.pesums.browser/mime');

  Future<String> _mimeTypeFor(String fileName) async {
    final ext = fileName.split('.').last.toLowerCase();

    // Overrides only for cases Android's MimeTypeMap gets wrong or lacks.
    const overrides = {
      'mkv': 'video/x-matroska',
      'mka': 'audio/x-matroska',
    };
    if (overrides.containsKey(ext)) return overrides[ext]!;

    try {
      final result = await _mimeChannel
          .invokeMethod<String>('getMimeType', {'extension': ext});
      if (result != null && result.isNotEmpty) return result;
    } catch (_) {}

    return '*/*'; // truly unknown — let the OS show the full chooser, don't guess
  }

  // ── Share ──────────────────────────────────────────────────────────────────
  Future<void> _share(DownloadingModel model) async {
    final path = '/storage/emulated/0/Download/${model.fileName}';
    if (await File(path).exists()) await Share.shareXFiles([XFile(path)]);
  }

  // ── Popup menu content ─────────────────────────────────────────────────────
  Widget _menuContent(BuildContext context, DownloadingModel model) {
    // Completed
    if (model.progress >= 1.0 || model.leftTime == 'Completed') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _mi('Open', () {
            Navigator.of(context).pop();
            _openFile(context, model);
          }),
          _mi('Share', () {
            Navigator.of(context).pop();
            _share(model);
          }),
          _mi('Remove', () async {
            Navigator.of(context).pop();
            await myDatabasePDR.deleteEmp(model);
            onRemove();
          }),
        ],
      );
    }

    // Paused — can Resume, Restart, or Cancel (but NOT Remove)
    if (model.pause == 1) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _mi('Resume', () {
            Navigator.of(context).pop();
            dm.resumeDownload(id: model.id!);
          }),
          _mi('Restart', () {
            Navigator.of(context).pop();
            dm.retryDownload(id: model.id!);
          }),
          _mi('Cancel', () {
            Navigator.of(context).pop();
            dm.cancelDownload(id: model.id!);
          }),
        ],
      );
    }

    // Cancelled / Failed — can Restart or Remove
    if (model.cancle == 1 || model.progress < 0) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _mi('Restart', () {
            Navigator.of(context).pop();
            dm.retryDownload(id: model.id!);
          }),
          _mi('Remove', () async {
            Navigator.of(context).pop();
            await myDatabasePDR.deleteEmp(model);
            onRemove();
          }),
        ],
      );
    }

    // Actively downloading — can only Pause or Cancel
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _mi('Pause', () {
          Navigator.of(context).pop();
          dm.pauseDownload(id: model.id!);
        }),
        _mi('Cancel', () {
          Navigator.of(context).pop();
          dm.cancelDownload(id: model.id!);
        }),
      ],
    );
  }

  Widget _mi(String label, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 17,
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 30, 30, 30).pt,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );

  PopupMenuButton<void> _popupBtn(BuildContext context, DownloadingModel model,
          {required bool white}) =>
      PopupMenuButton<void>(
        color: Colors.white.pt,
        iconSize: 25,
        tooltip: '',
        icon: SvgPicture.asset(
            color: white ? Colors.white.pt : Colors.black.pt,
            'img/menu-vertical-svgrepo-com.svg',
            height: 24),
        surfaceTintColor: Colors.white.pt,
        elevation: 4,
        shadowColor: const Color.fromARGB(102, 145, 145, 145).sh,
        iconColor: const Color.fromARGB(255, 230, 230, 230).pt,
        offset: const Offset(-46, -11),
        itemBuilder: (ctx) => [
          PopupMenuItem<void>(child: _menuContent(ctx, model)),
        ],
      );

  // ── Progress indicator ─────────────────────────────────────────────────────
  Widget _progressIndicator(BuildContext context, DownloadingModel model,
      {bool forVideo = false}) {
    final progress = model.progress.clamp(0.0, 1.0);

    if (model.progress >= 1.0) {
      if (forVideo) {
        return CircleAvatar(
          backgroundColor: Colors.white.pt,
          child: IconButton(
            color: const Color(0xFFDEDEDE).pt,
            onPressed: () {
              _openFile(context, model);
            },
            icon: SvgPicture.asset(
              'img/play-svgrepo-com (copy).svg',
              color: const Color.fromARGB(255, 162, 162, 162).pt,
              height: 27,
            ),
          ),
        );
      }
      return const SizedBox.shrink(); // completed list row — icon only
    }

    if (forVideo) {
      return CircleAvatar(
        backgroundColor: Colors.white.pt,
        child: Stack(children: [
          CircularProgressIndicator(
            value: progress,
            color: const Color.fromARGB(255, 255, 101, 41),
            backgroundColor: Colors.white.pt,
            strokeWidth: 2.1,
          ),
          Padding(
            padding: const EdgeInsets.all(3),
            child: SvgPicture.asset(
              'img/file-svgrepo-com.svg',
              color: Colors.black.pt,
            ),
          ),
        ]),
      );
    }

    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            color: const Color.fromRGBO(255, 73, 18, 1),
            backgroundColor: const Color.fromARGB(255, 229, 229, 229).pt,
            strokeWidth: 2.1,
          ),
          Container(
            height: 26,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image:
                  DecorationImage(image: _icon(model), fit: BoxFit.fitHeight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageCard(BuildContext context, DownloadingModel model) {
    final file = File(model.filePath);
    final fileExists = file.existsSync();

    // renderable by Flutter's Image.file
    final List<String> renderableExt = [
      '.jpg',
      '.jpeg',
      '.png',
      '.gif',
      '.webp',
      '.bmp',
      '.wbmp',
      '.ico',
      '.apng',
      '.heic',
      '.heif',
    ];
    final isRenderable =
        renderableExt.any((e) => model.fileName.toLowerCase().endsWith(e));

    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 6, 9, 6),
      child: GestureDetector(
        onTap: () {
          _openFile(context, model);
        },
        child: Container(
          decoration: BoxDecoration(
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              // boxShadow: [
              //   BoxShadow(
              //     color: const Color.fromARGB(255, 234, 234, 234),
              //     blurRadius: 4,
              //     offset: const Offset(0, 2),
              //     spreadRadius: 0,
              //   ),
              // ],
              border: Border.all(
                  width: 1, color: const Color.fromARGB(255, 247, 247, 247).pt),
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(4),
                top: Radius.circular(6),
              )),
          clipBehavior: Clip.hardEdge,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Thumbnail ──────────────────────────────────────────
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: (fileExists && isRenderable)
                        ? GestureDetector(
                            onTap: () {
                              _openFile(context, model);
                            },
                            child: Image.file(
                              file,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _imagePlaceholder(),
                            ),
                          )
                        : _imagePlaceholder(),
                  ),

                  // active download overlay
                  if (model.progress >= 0 && model.progress < 1.0)
                    Positioned.fill(
                      // ← fixed: Positioned.fill is now direct Stack child
                      child: Container(
                        color: Colors.black38.pt,
                        child: Center(
                            child: _progressIndicator(context,
                                model)), // ← Center now wraps content correctly
                      ),
                    ),
                ],
              ),

              // ── Info row ───────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 125, 3),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(4),
                    )
                    // border: Border.all(
                    //     width: 0.3, color: const Color.fromARGB(255, 30, 30, 30))
                    ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              model.fileName,
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'OCRF',
                                color: Color.fromARGB(255, 255, 255, 255).pt,
                                letterSpacing: -0.4,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${_subtitle(model)}${_hostSuffix(model.url)}",
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'OCRF',
                                color: Color.fromARGB(255, 255, 255, 255).pt,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _popupBtn(context, model, white: true),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color.fromARGB(255, 240, 240, 240).pt,
      child: Center(
        child: Icon(Icons.broken_image, size: 40, color: Color(0xFFAAAAAA).pt),
      ),
    );
  }

  // ── Video card ─────────────────────────────────────────────────────────────
  Widget _videoCard(BuildContext context, DownloadingModel model) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 10, 9, 10),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color.fromARGB(255, 232, 232, 232).pt),
          color: const Color.fromARGB(88, 81, 81, 81).pt,
          boxShadow: [
            BoxShadow(color: Color.fromARGB(24, 71, 71, 71).sh, blurRadius: 2),
          ],
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(children: [
          const SizedBox(height: 62),
          SizedBox(
            width: 36,
            height: 36,
            child: _progressIndicator(context, model, forVideo: true),
          ),
          const SizedBox(height: 46),
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: Color.fromARGB(231, 240, 240, 240).pt,
              border: Border(
                top: BorderSide(color: Color.fromARGB(255, 232, 232, 232).pt),
                left: BorderSide(color: Color.fromARGB(255, 232, 232, 232).pt),
                right: BorderSide(color: Color.fromARGB(255, 232, 232, 232).pt),
                bottom: BorderSide(color: Color.fromARGB(255, 232, 232, 232).pt),
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(9),
                bottomRight: Radius.circular(9),
              ),
            ),
            child: ListTile(
              onTap: () => _openFile(context, model),
              contentPadding: EdgeInsets.zero,
              minTileHeight: 0,
              title: Padding(
                padding: const EdgeInsets.fromLTRB(11, 0, 0, 0),
                child: Text(
                  model.fileName,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'OCRF',
                    color: Color.fromARGB(255, 30, 30, 30).pt,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.fromLTRB(11, 0, 0, 0),
                child: Text(
                  "${_subtitle(model)} • ${Uri.parse(model.url).host}",
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'OCRF',
                    color: Color.fromARGB(255, 30, 30, 30).pt,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              trailing: _popupBtn(context, model, white: false),
            ),
          ),
        ]),
      ),
    );
  }

  String formatFileNameForDisplay(String fileName, {int maxLength = 24}) {
    if (fileName.length <= maxLength) return fileName;

    // always preserve the last 6 chars — covers .jpg, .jpeg, .mp4, .apk, etc.
    final last6 = fileName.substring(fileName.length - 6);

    const ellipsis = '...';
    final keepFront = maxLength - last6.length - ellipsis.length;

    if (keepFront <= 0) {
      return '$ellipsis$last6';
    }

    final front = fileName.substring(0, keepFront);
    return '$front$ellipsis$last6';
  }

  // ── Standard list row ──────────────────────────────────────────────────────
  Widget _listRow(BuildContext context, DownloadingModel model) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(9, 10, 9, 10),
      child: Container(
        height: 49,
        color: Colors.white.pt,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          minTileHeight: 0,
          onTap: () => _openFile(context, model),
          leading: SizedBox(
            width: 36,
            height: 36,
            child: Stack(children: [
              Center(
                child: Container(
                  height: 26,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: _icon(model),
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ),
              ),
              if (model.progress < 1.0 && model.progress >= 0)
                Center(child: _progressIndicator(context, model)),
            ]),
          ),
          title: Text(
            formatFileNameForDisplay(model.fileName),
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 30, 30, 30).pt,
              letterSpacing: -0.4,
            ),
            maxLines: 1,
            overflow: TextOverflow.clip,
          ),
          subtitle: Text(
            model.progress >= 1.0
                ? "${_subtitle(model)} • ${Uri.parse(model.url).host}"
                : "${_subtitle(model)}\n${Uri.parse(model.url).host}",
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'OCRF',
              letterSpacing: -0.6,
              color: Color.fromARGB(255, 30, 30, 30).pt,
            ),
            maxLines: model.progress >= 1.0 ? 1 : 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: _popupBtn(
            context,
            model,
            white: false,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

// ── Extension lists ───────────────────────────────────────────────────────────
List<String> imgext = [
  ".3fr",
  ".acorn",
  ".ai",
  ".apng",
  ".arw",
  ".avif",
  ".bay",
  ".bpg",
  ".bmp",
  ".bw",
  ".cals",
  ".cdr",
  ".cgm",
  ".cin",
  ".cr2",
  ".cr3",
  ".crw",
  ".cur",
  ".cut",
  ".dcm",
  ".dcr",
  ".dcx",
  ".dds",
  ".dib",
  ".djvu",
  ".dng",
  ".dpx",
  ".ecw",
  ".emf",
  ".eps",
  ".erf",
  ".exr",
  ".fff",
  ".fits",
  ".flif",
  ".fpx",
  ".g3",
  ".gif",
  ".heic",
  ".heif",
  ".ico",
  ".iff",
  ".iiq",
  ".ilbm",
  ".jbig",
  ".jfif",
  ".jif",
  ".jng",
  ".jp2",
  ".jpe",
  ".jpeg",
  ".jpg",
  ".jxl",
  ".k25",
  ".kdc",
  ".ktx",
  ".mef",
  ".miff",
  ".mng",
  ".mos",
  ".mpo",
  ".mrw",
  ".nef",
  ".nitf",
  ".nrw",
  ".orf",
  ".otb",
  ".pam",
  ".pbm",
  ".pcd",
  ".pcx",
  ".pef",
  ".pfm",
  ".pgm",
  ".pic",
  ".pict",
  ".png",
  ".pnm",
  ".ppm",
  ".psd",
  ".pvr",
  ".pxr",
  ".r3d",
  ".raf",
  ".ras",
  ".raw",
  ".rgb",
  ".rgba",
  ".rle",
  ".rw2",
  ".rwl",
  ".rwz",
  ".sgi",
  ".sid",
  ".sr2",
  ".srf",
  ".srw",
  ".svg",
  ".tga",
  ".tif",
  ".tiff",
  ".tpic",
  ".vda",
  ".vff",
  ".vst",
  ".vtf",
  ".wbmp",
  ".wdp",
  ".webp",
  ".wpg",
  ".x3f",
  ".xbm",
  ".xcf",
  ".xpm",
  ".xwd",
  ".yuv"
];

List<String> doc = [
  ".abw",
  ".accdb",
  ".ada",
  ".adb",
  ".ads",
  ".as",
  ".asc",
  ".asm",
  ".asp",
  ".aspx",
  ".bat",
  ".bib",
  ".c",
  ".cc",
  ".cpp",
  ".cs",
  ".css",
  ".csv",
  ".cxx",
  ".dart",
  ".db",
  ".dbf",
  ".dif",
  ".doc",
  ".docx",
  ".dtd",
  ".eml",
  ".f",
  ".f90",
  ".for",
  ".go",
  ".h",
  ".hh",
  ".hpp",
  ".hs",
  ".htm",
  ".html",
  ".ini",
  ".java",
  ".js",
  ".json",
  ".jsp",
  ".kt",
  ".log",
  ".lua",
  ".m",
  ".mdb",
  ".md",
  ".odc",
  ".odf",
  ".odg",
  ".odi",
  ".odm",
  ".odp",
  ".ods",
  ".odt",
  ".otc",
  ".otg",
  ".oth",
  ".otp",
  ".ots",
  ".ott",
  ".oxps",
  ".pas",
  ".pdf",
  ".php",
  ".pl",
  ".pot",
  ".potx",
  ".ppam",
  ".pps",
  ".ppsx",
  ".ppt",
  ".pptx",
  ".ps1",
  ".py",
  ".r",
  ".rb",
  ".rst",
  ".rtf",
  ".scala",
  ".sh",
  ".sldm",
  ".sldx",
  ".sql",
  ".swift",
  ".tex",
  ".ts",
  ".txt",
  ".vb",
  ".vbs",
  ".vsd",
  ".vsdm",
  ".vsdx",
  ".vss",
  ".vssx",
  ".vst",
  ".vstm",
  ".vstx",
  ".wpd",
  ".wps",
  ".wri",
  ".xhtml",
  ".xla",
  ".xlam",
  ".xlb",
  ".xlc",
  ".xld",
  ".xlk",
  ".xll",
  ".xlm",
  ".xls",
  ".xlsb",
  ".xlsm",
  ".xlsx",
  ".xlt",
  ".xltm",
  ".xltx",
  ".xlw",
  ".xml",
  ".xps",
  ".yaml",
  ".yml"
];
List<String> audioext = [".mp3", ".m4a", ".3gp"];

const archiveext = [
  '.zip',
  '.rar',
  '.7z',
  '.tar',
  '.gz',
  '.bz2',
  '.xz',
  '.iso',
];

List<String> apkext = [".apk", ".xapk", ".abb"];
List<String> videosext = [
  ".aaf",
  ".amv",
  ".asf",
  ".avchd",
  ".avi",
  ".avs",
  ".bik",
  ".bix",
  ".box",
  ".cam",
  ".dat",
  ".divx",
  ".dmx",
  ".dvr",
  ".dvx",
  ".flc",
  ".fli",
  ".flv",
  ".gvi",
  ".gvp",
  ".h264",
  ".h265",
  ".ivf",
  ".ivs",
  ".m1v",
  ".m2p",
  ".m2ts",
  ".m2v",
  ".m4b",
  ".m4p",
  ".m4v",
  ".mkv",
  ".moov",
  ".mov",
  ".mp2",
  ".mp2v",
  ".mp4",
  ".mp4v",
  ".mpe",
  ".mpeg",
  ".mpg",
  ".mpv",
  ".mxf",
  ".nsv",
  ".nuv",
  ".ogm",
  ".ogv",
  ".qt",
  ".ram",
  ".rat",
  ".rm",
  ".rmb",
  ".rmvb",
  ".roq",
  ".rp",
  ".smil",
  ".smk",
  ".srt",
  ".swf",
  ".tda",
  ".tivo",
  ".tod",
  ".tp",
  ".ts",
  ".tts",
  ".txd",
  ".vdo",
  ".vob",
  ".vp6",
  ".vp7",
  ".vp8",
  ".vp9",
  ".vro",
  ".webm",
  ".wm",
  ".wmd",
  ".wmv",
  ".wmx",
  ".wtv",
  ".x264",
  ".x265",
  ".xvid",
  ".y4m",
  ".yuv",
  ".3g2",
  ".3gp",
  ".3gpp"
];
// Safe host label for a download card. Never throws: odd links (data:, blob:,
// rows saved earlier) just give no host instead of a red error screen.
String _hostSuffix(String url) {
  final host = Uri.tryParse(url)?.host ?? '';
  return host.isEmpty ? '' : ' • $host';
}

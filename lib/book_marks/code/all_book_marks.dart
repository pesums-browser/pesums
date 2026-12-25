// ignore_for_file: must_be_immutable, avoid_unnecessary_containers
// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:pesums/pesums_color.dart';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';
import 'package:pesums/Tabs/modeloTabs.dart' hide Tabsms;
import 'package:pesums/book_marks/code/db_book_marks.dart';
import 'package:pesums/book_marks/code/model_book_marks.dart';
import 'package:pesums/book_marks/code/update_book_marks.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';
import 'package:pesums/settings/settingpagecontroling.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';

class AllBookMarks extends StatefulWidget {
  final String? url;
  final int? id;
  final InAppWebViewController controller;

  const AllBookMarks({
    super.key,
    required this.url,
    required this.controller,
    required this.id,
  });

  @override
  State<AllBookMarks> createState() => _AllBookMarksState();
}

class _AllBookMarksState extends State<AllBookMarks> {
  ShieldSettings shieldSettings = Get.find();
  LanguageManager get languageManager => Get.find<LanguageManager>();

  final BookmarkDB _myDatabase = BookmarkDB();

  bool isLoading = true;
  List<Bookmark> bookmarks = [];

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    await _myDatabase.initializeDatabase();
    final rows = await _myDatabase.getEmpList();
    final loaded = rows.map((row) => Bookmark.toEmp(row)).toList()
      // Sort once here, not on every rebuild inside itemBuilder.
      ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));

    if (!mounted) return;
    setState(() {
      bookmarks = loaded;
      isLoading = false;
    });
  }

  Future<void> _deleteBookmark(Bookmark bookmark) async {
    await _myDatabase.deleteEmp(bookmark);
    if (!mounted) return;
    setState(() {
      bookmarks = bookmarks.where((b) => b.id != bookmark.id).toList();
    });
  }

  bool isCurrentPage = false;

  void _visitBookmark(Bookmark bookmark, {bool popTwice = false}) async {
    final currentUrl = (await widget.controller.getUrl())?.toString();

    Navigator.of(context).pop();
    if (popTwice) Navigator.of(context).pop();

    if (currentUrl == bookmark.url) {
      setState(() {
        isCurrentPage = true;
      });
      return;
    }

    shieldSettings.loadUrl(
      bookmark.url,
      widget.controller,
    );
  }

  void _copyUrl(Bookmark bookmark) {
    Clipboard.setData(ClipboardData(text: bookmark.url));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: Colors.white.pt,
      content: ListTile(
        leading: SvgPicture.asset(
          'img/unlink-chain-svgrepo-com.svg',
          height: 21,
          colorFilter:
              const ColorFilter.mode(Color(0xFF005EEA), BlendMode.srcIn),
        ),
        title: Text(
          'Copied: ${bookmark.url}',
          style: TextStyle(
            fontWeight: FontWeight.normal,
            overflow: TextOverflow.ellipsis,
            fontSize: 11.6,
            color: Colors.black.pt,
            fontFamily: 'OCRF',
          ),
        ),
      ),
      duration: const Duration(seconds: 2),
    ));
  }

  Future<void> _editBookmark(Bookmark bookmark, controller) async {
    await Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation1, secondaryAnimation) => Editbookmark(
          myDatabase: _myDatabase,
          bookmark: bookmark,
          controller: widget.controller,
        ),
        transitionDuration: Duration.zero,
      ),
    );
    // Reload in case the user changed name/url in the edit screen.
    _loadBookmarks();
  }

  Widget _menuItem({
    required String iconAsset,
    required String label,
    required VoidCallback onTap,
    double iconHeight = 27,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
      onTap: onTap,
      leading: SvgPicture.asset(
        iconAsset,
        height: iconHeight,
        colorFilter: ColorFilter.mode(Color(0xFF232323).pt, BlendMode.srcIn),
      ),
      title: Text(
        label,
        style: TextStyle(
          overflow: TextOverflow.ellipsis,
          fontSize: 17,
          fontFamily: 'OCRF',
          fontWeight: FontWeight.normal,
          color: Color(0xFF1B1B1B).pt,
        ),
      ),
    );
  }

  PopupMenuItem _popupMenuShell(List<Widget> items) {
    return PopupMenuItem(
      padding: EdgeInsets.zero,
      height: 20,
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(children: items),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
        foregroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
        surfaceTintColor: const Color.fromARGB(0, 255, 255, 255).pt,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
            child: Container(color: Colors.transparent),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 30,
            colorFilter: ColorFilter.mode(Colors.black.pt, BlendMode.srcIn),
          ),
        ),
        title: Text(
          languageManager.translations['bookmarks'] ?? 'Bookmarks',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.normal,
            color: Color(0xFF313131).pt,
            fontFamily: 'OCRF',
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 0),
            child: Theme(
              data: Theme.of(context).copyWith(
                splashColor: const Color(0x00000000).pt,
                highlightColor: const Color(0x02000000).pt,
              ),
              child: PopupMenuButton(
                tooltip: '',
                color: const Color.fromARGB(255, 255, 255, 255).pt,
                iconSize: 25,
                icon: SvgPicture.asset(
                  'img/settings-svgrepo-com (2).svg',
                  colorFilter:
                      ColorFilter.mode(Colors.black.pt, BlendMode.srcIn),
                  height: 25,
                ),
                surfaceTintColor: const Color(0xFFFFFFFF).pt,
                offset: const Offset(66, 60),
                itemBuilder: (context) => [
                  _popupMenuShell([
                    _menuItem(
                      iconAsset: 'img/delete-svgrepo-com.svg',
                      label: languageManager.translations['deleteall'] ??
                          'Delete all',
                      onTap: _confirmDeleteAll,
                    ),
                    _menuItem(
                      iconAsset: 'img/arrow-back-basic-svgrepo-com.svg',
                      label: languageManager.translations['exit'] ?? 'Exit',
                      iconHeight: 29,
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      },
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : bookmarks.isEmpty
              ? _emptyState()
              : _bookmarkList(),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            'img/b1.svg',
            height: 69,
            colorFilter: ColorFilter.mode(
              Color.fromARGB(255, 75, 75, 75).pt,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            "You'll find your bookmarks here",
            style: TextStyle(
              overflow: TextOverflow.ellipsis,
              fontSize: 14,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Colors.grey.pt,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              textAlign: TextAlign.center,
              'You can bookmark sites to visit anytime',
              style: TextStyle(
                overflow: TextOverflow.fade,
                fontSize: 11,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Color(0xFFB6B6B6).pt,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookmarkList() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 2, 0, 0),
      child: ListView.builder(
        physics:BouncingScrollPhysics(),
        itemCount: bookmarks.length,
        itemBuilder: (context, index) {
          final bookmark = bookmarks[index];
          return _bookmarkTile(bookmark);
        },
      ),
    );
  }

  Widget _bookmarkTile(Bookmark bookmark) {
    return Container(
      color: const Color(0xFFFFFFFF).pt,
      child: ListTile(
        onTap: () => _visitBookmark(bookmark, popTwice: isCurrentPage),
        leading: GestureDetector(
          onTap: () => _copyUrl(bookmark),
          child: CircleAvatar(
            radius: 12,
            backgroundColor: Colors.white.pt,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 255, 255).pt,
                image: DecorationImage(
                  image: bookmark.favico == null
                      ? const AssetImage('img/gg.png')
                      : MemoryImage(bookmark.favico!) as ImageProvider,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          bookmark.name.replaceAll('- Google Search', ''),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 18,
            fontFamily: 'OCRF',
            color: Color(0xFF0C0C0C).pt,
          ),
        ),
        subtitle: Text(
          bookmark.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 16,
            fontFamily: 'OCRF',
            color: Color(0xFF0C0C0C).pt,
            letterSpacing: -0.6,
          ),
        ),
        trailing: Theme(
          data: Theme.of(context).copyWith(
            splashColor: const Color(0x00000000).pt,
            highlightColor: const Color.fromARGB(4, 0, 0, 0).pt,
          ),
          child: PopupMenuButton(
            tooltip: '',
            color: const Color(0xFFFFFFFF).pt,
            iconSize: 25,
            icon: SvgPicture.asset(
              'img/menu-vertical-svgrepo-com.svg',
              colorFilter:
                  ColorFilter.mode(Colors.black.pt, BlendMode.srcIn),
              height: 25,
            ),
            surfaceTintColor: const Color(0x00FFFFFF).pt,
            offset: const Offset(66, 60),
            itemBuilder: (context) => [
              _popupMenuShell([
                _menuItem(
                  iconAsset: 'img/delete-svgrepo-com.svg',
                  label: languageManager.translations['delete'] ?? 'Delete',
                  onTap: () {
                    Navigator.of(context).pop();
                    _deleteBookmark(bookmark);
                  },
                ),
                _menuItem(
                  iconAsset: 'img/edit-svgrepo-com.svg',
                  label: languageManager.translations['edit'] ?? 'Edit',
                  iconHeight: 29,
                  onTap: () {
                    Navigator.of(context).pop();
                    _editBookmark(bookmark, widget.controller);
                  },
                ),
                _menuItem(
                    iconAsset: 'img/website-click-svgrepo-com.svg',
                    label: languageManager.translations['visit'] ?? 'Visit',
                    iconHeight: 29,
                    onTap: () {
                      _visitBookmark(bookmark, popTwice: isCurrentPage);
                      Navigator.of(context).pop();
                    }),
                _menuItem(
                  iconAsset: 'img/arrow-back-basic-svgrepo-com.svg',
                  label: languageManager.translations['exit'] ?? 'Exit',
                  iconHeight: 29,
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop();
                  },
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteAll() async {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          title: Text(
            languageManager.translations['deleteall'] ?? 'Delete all',
            style: TextStyle(
              fontSize: 17,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Color(0xFF1B1B1B).pt,
            ),
          ),
          content: Text(
            languageManager.translations['daadmfbm'] ??
                'This will permanently remove your bookmarks.\nThis action cannot be undone.',
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'OCRF',
              fontWeight: FontWeight.normal,
              color: Color(0xFF1B1B1B).pt,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                languageManager.translations['cancel'] ?? 'Cancel',
                style: TextStyle(
                  fontSize: 17,
                  fontFamily: 'OCRF',
                  fontWeight: FontWeight.normal,
                  color: Colors.black.pt,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                await _myDatabase.deleteAll();
                if (!mounted) return;
                Navigator.of(context).pop(); // close dialog
                Navigator.of(context).pop(); // close popup menu route context
                Navigator.pushReplacement(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, a1, a2) => Bookmarkview(
                        controller: widget.controller, url: '', id: null),
                    transitionDuration: Duration.zero,
                  ),
                );
              },
              child: Text(
                languageManager.translations['deleteall'] ?? 'Delete all',
                style: const TextStyle(
                  fontSize: 17,
                  fontFamily: 'OCRF',
                  fontWeight: FontWeight.normal,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class Bookmarkview extends StatefulWidget {
  final String? url;
  final int? id;
  final controller;

  const Bookmarkview({
    super.key,
    required this.url,
    required this.controller,
    required this.id,
  });

  @override
  State<Bookmarkview> createState() => _BookmarkviewState();
}

class _BookmarkviewState extends State<Bookmarkview> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.white.pt,
        shadowColor: Colors.transparent,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        centerTitle: true,
      ),
      backgroundColor: Colors.white.pt,
      body: AllBookMarks(
        url: widget.url,
        controller: widget.controller,
        id: widget.id,
      ),
    );
  }
}

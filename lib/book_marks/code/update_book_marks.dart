// ignore_for_file: use_build_context_synchronously

import 'package:pesums/pesums_color.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:pesums/book_marks/code/db_book_marks.dart';
import 'package:pesums/book_marks/code/all_book_marks.dart';
import 'package:pesums/book_marks/code/model_book_marks.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';

class Editbookmark extends StatefulWidget {
  final BookmarkDB myDatabase;
  final Bookmark bookmark;
  final InAppWebViewController controller;

  const Editbookmark({
    super.key,
    required this.myDatabase,
    required this.bookmark,
    required this.controller,
  });

  @override
  State<Editbookmark> createState() => _EditbookmarkState();
}

class _EditbookmarkState extends State<Editbookmark> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  final _focusNode = FocusNode();
  late final TextEditingController _nameController;
  late final TextEditingController _urlController;

  String? _urlError;

  @override
  void initState() {
    super.initState();
    languageManager.loadLanguage();
    _nameController = TextEditingController(text: widget.bookmark.name);
    _urlController = TextEditingController(text: widget.bookmark.url);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  bool _isValidUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _handleUpdate() async {
    final name = _nameController.text.trim();
    final url = _urlController.text.trim();

    if (!_isValidUrl(url)) {
      setState(() =>
          _urlError = 'Please enter a valid URL (e.g. https://example.com)');
      return;
    }
    setState(() => _urlError = null);

    final updated = widget.bookmark.copyWith(
      name: name.isEmpty ? url : name,
      url: url,
      // Keep the existing favicon — this screen doesn't fetch a new one.
      favico: widget.bookmark.favico,
    );

    await widget.myDatabase.updateEmp(updated);

    if (!mounted) return;
    Navigator.of(context).pop();
    Navigator.of(context).pop();
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, _, __) =>
            Bookmarkview(controller: widget.controller, url: '', id: null),
        transitionDuration: Duration.zero,
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, {String? errorText}) {
    return InputDecoration(
      contentPadding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
      filled: true,
      fillColor: const Color(0xFFFFFFFF).pt,
      errorText: errorText,
      enabledBorder: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(
            color: Color.fromARGB(255, 71, 133, 255), width: 1.3),
      ),
      focusedBorder: UnderlineInputBorder(
        borderRadius: BorderRadius.circular(0),
        borderSide: const BorderSide(
            color: Color.fromARGB(255, 71, 133, 255), width: 1.3),
      ),
      hintText: hint,
      hintStyle: TextStyle(
        overflow: TextOverflow.ellipsis,
        fontFamily: 'OCRF',
        wordSpacing: -0.9,
        fontSize: 15,
        color: Color(0xFF404040).pt,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.9,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF).pt,
        shadowColor: Colors.transparent,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 30,
            colorFilter:
                const ColorFilter.mode(Color(0xFF5398FF), BlendMode.srcIn),
          ),
        ),
        title: Text(
          languageManager.translations['updbm'] ?? 'Update Bookmark',
          style: TextStyle(
            fontWeight: FontWeight.normal,
            color: Color.fromARGB(255, 27, 27, 27).pt,
            fontFamily: 'OCRF',
            fontSize: 18,
            letterSpacing: -1,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _nameController,
                    onChanged: (value) {
                      if (value.contains('. ')) {
                        final cleaned = value.replaceAll('. ', '.');
                        _nameController.value = _nameController.value.copyWith(
                          text: cleaned,
                          selection:
                              TextSelection.collapsed(offset: cleaned.length),
                        );
                      }
                    },
                    cursorColor: Colors.blue,
                    style: TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontSize: 14.5,
                      height: 1.3,
                      fontFamily: 'OCRF',
                      color: Color(0xFF000000).pt,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                    minLines: 1,
                    autofocus: true,
                    textInputAction: TextInputAction.next,
                    decoration: _fieldDecoration(
                        languageManager.translations['Name'] ?? 'Name'),
                  ),
                ),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: TextField(
                    controller: _urlController,
                    onChanged: (value) {
                      if (_urlError != null) setState(() => _urlError = null);
                    },
                    cursorColor: Colors.blue,
                    style: TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontSize: 14.5,
                      height: 1.3,
                      fontFamily: 'OCRF',
                      color: Color(0xFF000000).pt,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
                    minLines: 1,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _handleUpdate(),
                    decoration: _fieldDecoration(
                      languageManager.translations['Url'] ?? 'URL',
                      errorText: _urlError,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                TextButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 100, 187),
                  ),
                  onPressed: _handleUpdate,
                  child: Text(
                    languageManager.translations['update'] ?? 'Update',
                    style: TextStyle(
                      overflow: TextOverflow.ellipsis,
                      fontSize: 14.5,
                      height: 1.3,
                      fontFamily: 'OCRF',
                      color: Color(0xFFFFFFFF).pt,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0,
                    ),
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

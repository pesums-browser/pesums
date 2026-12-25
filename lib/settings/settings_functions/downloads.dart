import 'package:pesums/pesums_color.dart';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
// ignore_for_file: deprecated_member_use, prefer_const_constructors, prefer_const_constructors_in_immutables

class DownloadSettings extends StatefulWidget {
  DownloadSettings({super.key});
  @override
  State<DownloadSettings> createState() => _DownloadSettingsState();
}

class _DownloadSettingsState extends State<DownloadSettings> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  bool isSwitch = true;

  int totalSpace = 0;
  int freeSpace = 0;
  bool isLoading = true;

  static const platform = MethodChannel('com.pesums.browser/storage');

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
    languageManager.loadLanguage();
  }

  // Load storage information
  Future<void> _loadStorageInfo() async {
    try {
      final storageInfo = await platform.invokeMethod<Map>('getStorageInfo');
      setState(() {
        totalSpace = storageInfo?['totalSpace'] ?? 0;
        freeSpace = storageInfo?['freeSpace'] ?? 0;
        isLoading = false;
      });
    } on PlatformException catch (e) {
      print("Failed to get storage info: ${e.message}");
      setState(() {
        isLoading = false;
      });
    }
  }

  // Format bytes to a readable format (KB, MB, GB)
  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1073741824) return '${(bytes / 1048576).toStringAsFixed(2)} MB';
    return '${(bytes / 1073741824).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
        foregroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
        surfaceTintColor: const Color.fromARGB(0, 255, 255, 255).pt,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: 46,
              sigmaY: 64,
            ),
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
        title: Text(
          languageManager.translations['downloads activity'] ??
              'Downloads Activity',
          style: TextStyle(
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 42, 42, 42).pt,
              fontSize: 19),
        ),
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: SvgPicture.asset(
            'img/3.svg',
            height: 22,
            color: Colors.black.pt,
          ),
        ),
      ),
      body: ListView(
        physics: BouncingScrollPhysics(),
        children: [
          ListTile(
            title: Text(
              languageManager.translations['ddl'] ?? 'Download path',
              style: TextStyle(
                  fontFamily: 'OCRF', fontSize: 16, color: Color(0xFF252525).pt),
            ),
            subtitle: Text(
              '/storage/emulated/0/Download',
              style: TextStyle(
                  fontFamily: 'OCRF', fontSize: 14, color: Colors.grey.pt),
            ),
            onTap: () {
              downloadLocation();
            },
          ),
          Divider(
            height: 1,
            color: const Color(0xFFF7F7F7).pt,
          ),
        ],
      ),
    );
  }

  void downloadLocation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3),
            side: BorderSide(
              color: Color.fromARGB(255, 200, 200, 200).pt,
              width: 0.2,
            ),
          ),
          backgroundColor: Colors.white.pt,
          shadowColor: Colors.transparent,
          contentPadding: EdgeInsets.all(0),
          surfaceTintColor: Colors.transparent,
          title: Text(
              languageManager.translations['downloadlocation'] ??
                  "Device free space",
              style: TextStyle(
                decoration: TextDecoration.none,
                color: const Color(0xFF111111).pt,
                fontFamily: 'BBQ',
                fontSize: 17,
                letterSpacing: -3,
                wordSpacing: 2,
                fontWeight: FontWeight.w600,
              )),

          content: SizedBox(
            height: 66,
            child: Center(
                child: ListTile(
              contentPadding: EdgeInsets.fromLTRB(22, 0, 12, 44),
              // title: Text(languageManager.translations['downloads'] ?? 'Device',
              //     style: TextStyle(
              //       decoration: TextDecoration.none,
              //       color: const Color(0xFF0C0C0C),
              //       fontFamily: 'BBQ',
              //       fontSize: 14,
              //       letterSpacing: -1,
              //       fontWeight: FontWeight.w600,
              //     )),
              subtitle: Text('${_formatBytes(freeSpace)}  Left',
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: const Color(0xFF464646).pt,
                    fontFamily: 'BBQ',
                    letterSpacing: -2,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
            )),
          ),
          // Display the value
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: Text('Got it',
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: const Color.fromARGB(255, 16, 16, 16).pt,
                    fontFamily: 'BBQ',
                    fontSize: 17,
                    letterSpacing: -4,
                    wordSpacing: 4,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        );
      },
    );
  }
}

class Jctc2 extends StatelessWidget {
  Jctc2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        toolbarHeight: 1,
        shadowColor: Colors.transparent,
        backgroundColor: Color(0xFFFFFFFF).pt,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
        bottomOpacity: 0,
        toolbarOpacity: 0,
      ),
      body: DownloadSettings(),
    );
  }
}

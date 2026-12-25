import 'package:pesums/pesums_color.dart';
import 'dart:convert';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:app_settings/app_settings.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore_for_file: non_constant_identifier_names

// ignore_for_file: prefer__ructors, deprecated_member_use, non_ant_identifier_names, prefer_const_constructors

class NotificationSettings extends StatefulWidget {
  const NotificationSettings({super.key});
  @override
  State<NotificationSettings> createState() => _NotificationSettingsState();
}

class _NotificationSettingsState extends State<NotificationSettings> {
  late bool isSwitch = true;
  late bool isSwitch2 = true;
  bool _isVisible = false;
  late bool tabs = true;
  late Map<String, Object> data = {};
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  void initState() {
    super.initState();
    loadData();

    Future.delayed(Duration(microseconds: 0), () {
      setState(() {
        _isVisible = true;
      });
    });
  }

  void loadData() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      isSwitch = prefs.getBool('isSwitch') ?? false;
      isSwitch2 = prefs.getBool('isSwitch2') ?? false;
    });
    var dataString = prefs.getString('data');
    data = dataString != null
        ? Map<String, Object>.from(jsonDecode(dataString))
        : {};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white.pt,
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
          languageManager.translations['notifications'] ?? '',
          style: TextStyle(
              color: Color(0xFF353535).pt, fontSize: 19, fontFamily: 'OCRF'),
        ), // Navigator.of(context).pop();
        automaticallyImplyLeading: false,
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
      body: _isVisible
          ? ListView(
              physics: NeverScrollableScrollPhysics(),
              children: [
                ListTile(
                  title: Text(
                    languageManager.translations['dlpg'] ?? '',
                    style: TextStyle(
                        fontFamily: 'OCRF',
                        fontSize: 14,
                        color: Color(0xFF252525).pt),
                  ),
                  subtitle: Text(
                    languageManager.translations['dlpgnf'] ?? '',
                    style: TextStyle(
                        fontFamily: 'OCRF', fontSize: 11, color: Colors.grey.pt),
                  ),
                  trailing: Switch.adaptive(
                    hoverColor: Colors.white.pt,
                    inactiveTrackColor: Color.fromRGBO(217, 217, 217, 1).pt,
                    activeTrackColor: Color(0xFF8DB7FF),
                    focusColor: Color(0xFFFFFFFF).pt,
                    activeColor: Colors.black.pt,
                    inactiveThumbColor: Color(0xFFEBEBEB).pt,
                    trackOutlineWidth: MaterialStatePropertyAll(13),
                    trackOutlineColor:
                        MaterialStateProperty.all(Color(0xFFFFFFFF).pt),
                    value: isSwitch,
                    onChanged: (bool isSwitch) async {
                      final status = await Permission.notification.request();
                      if (status.isGranted) {
                        setState(
                          () {
                            // c1 = true;
                            u_Switch();
                            u_Data();
                          },
                        );
                      } else if (status.isDenied) {
                        setState(
                          () {
                            AppSettings.openAppSettings(
                                type: AppSettingsType.notification);
                            isSwitch = false;
                          },
                        );
                      }
                    },
                  ),
                ),
                Divider(
                  height: 1,
                  color: const Color(0xFFF7F7F7).pt,
                ),
                ListTile(
                  title: Text(
                    languageManager.translations['dlcd'] ?? '',
                    style: TextStyle(
                        fontFamily: 'OCRF',
                        fontSize: 14,
                        color: Color(0xFF252525).pt),
                  ),
                  subtitle: Text(
                    languageManager.translations['dlcdnf'] ?? '',
                    style: TextStyle(
                        fontFamily: 'OCRF', fontSize: 11, color: Colors.grey.pt),
                  ),
                  trailing: Switch.adaptive(
                    hoverColor: Colors.white.pt,
                    inactiveTrackColor: Color.fromRGBO(217, 217, 217, 1).pt,
                    activeTrackColor: Color(0xFF8DB7FF),
                    focusColor: Color(0xFFFFFFFF).pt,
                    activeColor: Colors.black.pt,
                    inactiveThumbColor: Color(0xFFEBEBEB).pt,
                    trackOutlineWidth: MaterialStatePropertyAll(13),
                    trackOutlineColor:
                        MaterialStateProperty.all(Color(0xFFFFFFFF).pt),
                    value: isSwitch2,
                    onChanged: (bool isSwitch2) async {
                      final status = await Permission.notification.request();

                      if (status.isGranted) {
                        setState(
                          () {
                            u_Switch2();
                            u_Data();
                          },
                        );
                      } else if (status.isDenied) {
                        AppSettings.openAppSettings(
                            type: AppSettingsType.notification);
                        setState(
                          () {
                            isSwitch2 = false;
                          },
                        );
                      }
                    },
                  ),
                ),
                Divider(
                  height: 1,
                  color: const Color(0xFFF7F7F7).pt,
                ),
                ListTile(
                  onTap: () {
                    AppSettings.openAppSettings(
                        type: AppSettingsType.notification);
                  },
                  title: Text(
                    languageManager.translations['an'] ?? '',
                    style: TextStyle(
                        fontFamily: 'OCRF',
                        fontSize: 14,
                        color: Color(0xFF252525).pt),
                  ),
                  subtitle: Text(
                    languageManager.translations['dlpg'] ?? '',
                    style: TextStyle(
                        fontFamily: 'OCRF', fontSize: 11, color: Colors.grey.pt),
                  ),
                )
              ],
            )
          : Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFFFFFF).pt,
              ),
            ),
    );
  }

  void u_Switch() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    setState(() {
      isSwitch = !isSwitch;
      prefs.setBool('isSwitch', isSwitch);
    });
  }

  void u_Switch2() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isSwitch2 = !isSwitch2;
      prefs.setBool('isSwitch2', isSwitch2);
    });
  }

  void u_Data() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final updateData = {
      'isSwitch': isSwitch,
      'isSwitch2': isSwitch2,
    };

    if (!mapEquals(data, updateData)) {
      setState(() {
        data = updateData;
      });
    }

    prefs.setString('data', jsonEncode(data));
  }
}

class Jctc3 extends StatelessWidget {
  const Jctc3({super.key});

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
      body: NotificationSettings(),
    );
  }
}

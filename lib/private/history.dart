import 'package:pesums/pesums_color.dart';
import 'dart:ui';
import 'package:get/get.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import '../AppLangChangFung/applangchangfund.dart';

// ignore_for_file: non_constant_identifier_names

// ignore_for_file: prefer_contains

// ignore_for_file: unused_element

// ignore_for_file: file_names

// ignore_for_file: unused_local_variable

// ignore_for_file: avoid_unnecessary_containers

// ignore_for_file: sized_box_for_whitespace

// ignore_for_file: prefer_const_literals_to_create_immutables

// ignore_for_file: deprecated_member_use

// ignore_for_file: prefer_const_constructors, unnecessary_string_interpolations, use_build_context_synchronously

class PrivateHistory extends StatefulWidget {
  const PrivateHistory({super.key});

  @override
  State<PrivateHistory> createState() => PrivateHistoryState();
}

class PrivateHistoryState extends State<PrivateHistory> {
  LanguageManager get languageManager => Get.find<LanguageManager>();

  @override
  Widget build(BuildContext context) {
    SystemChannels.textInput.invokeMethod('TextInput.hide');
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFFFFFFF).pt,
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF).pt,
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
        leadingWidth: 0,
        title: Text(
          languageManager.translations['history'] ?? 'History',
          style: TextStyle(
            fontWeight: FontWeight.normal,
            color: const Color.fromARGB(255, 65, 65, 65).pt,
            fontFamily: 'OCRF',
            fontSize: 24,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              icon: SvgPicture.asset(
                'img/3.svg',
                height: 22,
                color: const Color(0xFF202020).pt,
              )),
        ],
      ),
      body: Center(
        child: ListView(
          padding: EdgeInsets.all(22),
          physics: NeverScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 22,
            ),
            SvgPicture.asset(
              'img/website-history-web-svgrepo-com.svg',
              height: 96,
              color: const Color.fromARGB(255, 87, 87, 87).pt,
            ),
            Text(
              textAlign: TextAlign.center,
              languageManager.translations['syvasip'] ??
                  "Sites you visite aren't saved in Private",
              style: TextStyle(
                fontWeight: FontWeight.normal,
                color: const Color.fromARGB(255, 65, 65, 65).pt,
                fontFamily: 'OCRF',
                fontSize: 22,
              ),
            ),
            SizedBox(
              height: 22,
            ),
            Text(
              textAlign: TextAlign.center,
              languageManager.translations['pbhnes'] ??
                  "History of Private browsing not even store anywhere, after close all Private tabs cookies sites data sessions cache, all clear.",
              style: TextStyle(
                fontWeight: FontWeight.normal,
                color: const Color.fromARGB(255, 65, 65, 65).pt,
                fontFamily: 'OCRF',
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// history redricting exit controller

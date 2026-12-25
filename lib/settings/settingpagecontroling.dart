// ignore_for_file: deprecated_member_use

import 'package:pesums/pesums_color.dart';
import 'dart:ui';
// Thread.sleep(3000) // 3 seconds = 3000 milliseconds

import 'package:pesums/Tabs/support.dart';
import 'package:pesums/main.dart';

import 'settings.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:get/instance_manager.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';

// ignore_for_file: prefer_const_constructors

class SetPagCont extends StatefulWidget {
  const SetPagCont({super.key});
  @override
  State<SetPagCont> createState() => _SetPagContState();
}

LanguageManager get languageManager => Get.find<LanguageManager>();

class _SetPagContState extends State<SetPagCont> {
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
            filter: ImageFilter.blur(
              sigmaX: 30,
              sigmaY: 30,
            ),
            child: Container(
              color: Colors.transparent,
            ),
          ),
        ),
        // shadowColor: Colors.white,
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: SupportService.instance.canShowButton,
            builder: (context, canShow, _) {
              if (!canShow) return const SizedBox.shrink();
              return ValueListenableBuilder<bool>(
                valueListenable: SupportService.instance.isSupporter,
                builder: (context, supporter, _) {
                  return IconButton(
                    tooltip: supporter ? 'Thank you!' : 'Support Pesums',
                    icon: Icon(
                      supporter ? Icons.favorite : Icons.favorite_border,
                      color: supporter ? const Color(0xFFFF1408) : Colors.black.pt,
                    ),
                    onPressed: supporter ? null : SupportService.instance.buy,
                  );
                },
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        title: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
          child: Text(
            languageManager.translations['Settings'] ?? 'Settings',
            style: TextStyle(
                fontSize: 24,
                letterSpacing: -2.1,
                fontFamily: 'OCRF',
                fontWeight: FontWeight.normal,
                color: Color(0xFF444444).pt),
          ),
        ),
        // leadingWidth: 133,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          color: const Color(0xFFF3F3F3).pt,
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 33,
            // ignore: deprecated_member_use
            color: Colors.black.pt,
            // ignore: deprecated_member_use
            // color: Color.fromARGB(33, 68, 137, 255),
          ),
        ),
      ),
      // body: Settings(),
      body: Settings(),
    );
  }
}

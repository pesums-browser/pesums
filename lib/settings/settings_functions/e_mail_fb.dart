// ignore_for_file: prefer_const_constructors, use_build_context_synchronously

import 'package:pesums/pesums_color.dart';
import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:pesums/main.dart';
import 'package:url_launcher/url_launcher.dart';

/// -----------------------------------------------------------------------
/// WHY mailto: (and not a mail-sending package/plugin):
///
/// `mailto:` is a URI scheme handled entirely by the OS, not by any
/// particular email provider. When launched, Android/iOS shows the
/// chooser of every mail app installed on the device (Gmail, Outlook,
/// ProtonMail, K-9, Fastmail, stock Mail, etc.) — or opens whichever one
/// the user has set as their system default. It has no bias toward Gmail.
///
/// This deliberately avoids any backend: no server to host, no admin
/// credentials exposed anywhere in the app, no database to secure. The
/// user composes and sends the email from their own already-authenticated
/// mail app, using their own account.
/// -----------------------------------------------------------------------

const String kSupportEmail = 'contact@pesums.com';

class FeedbackMailer {
  static Uri buildMailtoUri({
    required String subject,
    required String body,
  }) {
    // Uri.encodeComponent handles all necessary escaping for the query
    // string — no manual string concatenation into the URI.
    final query =
        'subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
    return Uri.parse('mailto:$kSupportEmail?$query');
  }

  static Future<bool> launchMail({
    required String subject,
    required String body,
  }) async {
    final uri = buildMailtoUri(subject: subject, body: body);
    // externalApplication ensures the OS mail chooser/app opens, rather
    // than trying to render mailto: in an in-app webview.
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class UserFeedbackScreen extends StatefulWidget {
  const UserFeedbackScreen({super.key});

  @override
  State<UserFeedbackScreen> createState() => _UserFeedbackScreenState();
}

class _UserFeedbackScreenState extends State<UserFeedbackScreen> {
  static const int _maxFeedbackLength = 5000;
  final nav = Get.find<NavController>();

  final _formKey = GlobalKey<FormState>();
  final _feedbackController = TextEditingController();

  bool _hasConnection = true;
  bool _isLaunching = false;

  // Timer? _connectionTimer;

  // void _startConnectionPolling() {
  //   _connectionTimer?.cancel(); // avoid duplicate timers if called twice
  //   _connectionTimer =
  //       Timer.periodic(const Duration(seconds: 2), (timer) async {
  //     await _checkConnection();
  //     if (_hasConnection) {
  //       timer.cancel();
  //       _connectionTimer = null;
  //     }
  //   });
  // }

  // Future<void> _checkConnection() async {
  //   try {
  //     final result = await InternetAddress.lookup('duckduckgo.com');
  //     final connected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
  //     if (mounted) setState(() => _hasConnection = connected);
  //   } on SocketException catch (_) {
  //     if (mounted) setState(() => _hasConnection = false);
  //   }
  // }

  String? _validateFeedback(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please describe your issue or suggestion.';
    }
    if (value.length > _maxFeedbackLength) {
      return 'Feedback is too long (max $_maxFeedbackLength characters).';
    }
    return null;
  }

  Future<void> _handleSend() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLaunching = true);

    try {
      final launched = await FeedbackMailer.launchMail(
        subject: 'Pesums Browser Feedback',
        body: _feedbackController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isLaunching = false);

      if (!launched) {
        _showError('No mail app found on this device.');
      } else {
        _feedbackController.clear();
      }
      // If launched, we don't pop or clear — the user is now in their mail
      // app and may come back without having sent yet (e.g. backed out).
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLaunching = false);
      _showError('Could not open a mail app.');
    }
  }

  void _showError(String text) {
    Fluttertoast.showToast(msg: text);
    Fluttertoast.showToast(
        msg:
            'You can also contact us directly at\ncontact@pesums.com\nthrough your mail service');
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _feedbackController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white.pt,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
        foregroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
        surfaceTintColor: const Color.fromARGB(255, 255, 255, 255).pt,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 46, sigmaY: 64),
            child: Container(color: Colors.transparent),
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: SvgPicture.asset(
            'img/3.svg',
            height: 22,
            colorFilter: const ColorFilter.mode(
              Color.fromARGB(255, 20, 129, 255),
              BlendMode.srcIn,
            ),
          ),
        ),
        title: Text(
          'Feedback',
          style:
              TextStyle(fontSize: 18, color: Colors.black.pt, fontFamily: 'OCRF'),
        ),
      ),
      body: !_hasConnection
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No internet connection.',
                  style: TextStyle(fontFamily: 'OCRF', fontSize: 15),
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
                children: [
                  Text(
                    'Your feedback',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: 'OCRF',
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3F3F3F).pt,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _feedbackController,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black.pt,
                      fontFamily: 'OCRF',
                    ),
                    minLines: 5,
                    maxLines: 14,
                    maxLength: _maxFeedbackLength,
                    autofocus: true,
                    cursorColor: const Color(0xFF61A3FF),
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(
                            color: Color(0xFF909090).pt, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(
                            color: Color(0xFF2F82FF), width: 1),
                      ),
                      hintText:
                          'Describe your problem or suggestion. If reporting a bug, '
                          'include when it happened and any error message you saw.',
                      hintStyle: TextStyle(
                        fontFamily: 'OCRF',
                        fontSize: 14,
                        height: 1.3,
                        color: Color(0xFF7A7A7A).pt,
                      ),
                      errorStyle: const TextStyle(
                        color: Color(0xFFFF452C),
                        fontFamily: 'OCRF',
                        fontSize: 12,
                      ),
                    ),
                    validator: _validateFeedback,
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: _isLaunching ? null : _handleSend,
                    child: Container(
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(33),
                        color: _isLaunching
                            ? const Color.fromARGB(120, 121, 172, 255)
                            : const Color.fromARGB(255, 79, 145, 255),
                      ),
                      child: Center(
                        child: _isLaunching
                            ? SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white.pt),
                                ),
                              )
                            : Text(
                                'Send feedback',
                                style: TextStyle(
                                  color: Colors.white.pt,
                                  fontFamily: 'OCRF',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
                    child: RichText(
                      text: TextSpan(children: [
                        TextSpan(
                          text: 'You can also contact us directly at ',
                          style: TextStyle(
                            color: Color.fromARGB(255, 56, 56, 56).pt,
                            fontSize: 14,
                            fontFamily: 'OCRF',
                            height: 1.4,
                          ),
                        ),
                        TextSpan(
                          text: kSupportEmail,
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            fontSize: 14,
                            fontFamily: 'OCRF',
                            height: 1.4,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' through your device\'s mail app tapping "Send feedback" above '
                              'opens it for you automatically.',
                          style: TextStyle(
                            color: Color.fromARGB(255, 56, 56, 56).pt,
                            fontSize: 13,
                            fontFamily: 'OCRF',
                            height: 1.4,
                          ),
                        ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

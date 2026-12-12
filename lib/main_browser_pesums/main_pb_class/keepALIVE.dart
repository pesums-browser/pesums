import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class PesumsTab {
  final InAppWebViewKeepAlive keepAlive = InAppWebViewKeepAlive();
  final String id;
  String url;
  bool isFirstLoad = true;

  PesumsTab({required this.id, required this.url});
}
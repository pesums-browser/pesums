import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';

/// Light: every color stays exactly as written. Dark/AMOLED: greys are flipped.
class PesumsPaint {
  static bool dark = false;
  static bool black = false;

  static void sync(BuildContext context) {
    final t = Theme.of(context);
    final d = t.brightness == Brightness.dark;
    final b = d && t.scaffoldBackgroundColor == const Color(0xFF000000);
    if (d == dark && b == black) return;
    dark = d;
    black = b;
    // redraw every screen, keeping its state
   WidgetsBinding.instance.addPostFrameCallback((_) {
  Get.forceAppUpdate();
  PesumsWeb.refreshAll();
});
  }
}

extension PesumsAdapt on Color {
  Color get pt {
    if (!PesumsPaint.dark) return this;
    final hi = [r, g, b].reduce((x, y) => x > y ? x : y);
    final lo = [r, g, b].reduce((x, y) => x < y ? x : y);
    if (hi - lo > 0.095 && lo < 0.86) return this; // real color, keep
    final v = (r + g + b) / 3;
    if (v < 0.5 && a < 0.3) return this; // shadow, keep
    final floor = PesumsPaint.black ? 0.0 : 18 / 255;
    var n = floor + (1 - v) * (237 / 255 - floor);
    if (v > 0.35 && v < 0.7 && n < 0.52) n = 0.52; // keep grey text readable
    return Color.from(alpha: a, red: n, green: n, blue: n);
  }
}

/// Shadows. Light: as written. Dark: soft black. AMOLED: none.
extension PesumsShadow on Color {
  Color get sh {
    if (!PesumsPaint.dark) return this;
    if (PesumsPaint.black) return const Color(0x00000000);
    return Color.from(alpha: a * 0.6, red: 0, green: 0, blue: 0);
  }
}







// ───── websites follow the app theme ─────
class PesumsWeb {
  static final _tabs = <WeakReference<InAppWebViewController>>[];

  static void attach(InAppWebViewController c) => _tabs.add(WeakReference(c));

  static Future<void> apply(InAppWebViewController c) async {
    final mode = !PesumsPaint.dark
        ? 'light'
        : PesumsPaint.black ? 'amoled' : 'dark';
    try {
      await c.evaluateJavascript(source: '($_js)("$mode");');
    } catch (e) {
      debugPrint('web theme failed: $e');
    }
  }

  static void refreshAll() {
    _tabs.removeWhere((t) => t.target == null);
    for (final t in _tabs) {
      final c = t.target;
      if (c != null) apply(c);
    }
  }

  static const _js = r'''
function (mode) {
  var root = document.documentElement;
  if (!root || !document.body || !window.CSSStyleSheet) return;
  if (window.__pesumsSheet) {
    document.adoptedStyleSheets = Array.from(document.adoptedStyleSheets)
      .filter(function (s) { return s !== window.__pesumsSheet; });
    window.__pesumsSheet = null;
  }
  if (mode === 'light') return;
  function solid(el) {
    var c = getComputedStyle(el).backgroundColor;
    var n = c.match(/[\d.]+/g);
    if (!n || c.indexOf('rgb') !== 0 || (n.length > 3 && +n[3] < 0.5)) return null;
    return { css: c, light: (0.299 * n[0] + 0.587 * n[1] + 0.114 * n[2]) / 255 };
  }
  var bg = solid(document.body) || solid(root);
  if (bg && bg.light < 0.4) return; // already dark
  var amount = mode === 'amoled' ? 1 : 0.93;
  var css = 'html{filter:invert(' + amount + ') hue-rotate(180deg) !important;}' +
    (solid(root) ? '' : 'html{background-color:' + (bg ? bg.css : '#fff') + ' !important;}') +
    'img,video,canvas,iframe{filter:invert(1) hue-rotate(180deg) !important;}' +
    ':fullscreen,:fullscreen *{filter:none !important;}';
  var sheet = new CSSStyleSheet();
  sheet.replaceSync(css);
  document.adoptedStyleSheets = Array.from(document.adoptedStyleSheets).concat([sheet]);
  window.__pesumsSheet = sheet;
}
''';
}
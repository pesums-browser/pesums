// ── put this at the top of your file, outside everything ─────────────────

// ignore_for_file: non_constant_identifier_names

import 'package:flutter_inappwebview/flutter_inappwebview.dart';

String vopawet_chromeVersion = '149';
String vopawet_chromeFullVersion = '149.0.0.0';

List<String> vopawet_androidPool = [];
List<String> vopawet_desktopPool = [];
String vopawet_secHSpoof = '';

// ── call this once in main() before runApp() ──────────────────────────────
Future<void> initUserAgents() async {
  final realUA = await InAppWebViewController.getDefaultUserAgent();

  final fullMatch = RegExp(r'Chrome/([\d.]+)').firstMatch(realUA);
  vopawet_chromeFullVersion = fullMatch?.group(1) ?? '138.0.0.0';
  vopawet_chromeVersion = vopawet_chromeFullVersion.split('.').first;

  vopawet_androidPool = [
    "Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; SM-S931B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; SM-S931U) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; SM-S9310) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; SM-S931B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; SM-S921B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; SM-S921U) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; SM-S921B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 12; SM-S921B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; SM-A556B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; SM-A346E) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; Pixel 9 Pro) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; Pixel 9 Pro XL) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; Pixel 7a) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; A063) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; A063) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; 23127PN0CG) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; 24031PN0DC) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; 22101316G) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; CPH2581) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; CPH2451) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 12; ALN-AL00) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 12; JNY-LX1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; CPH2609) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; CPH2449) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; V2309A) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; V2245A) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; motorola edge 50 pro) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; moto g84) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; XQ-DQ54) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; ASUS_AI2401_F) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; RMX3851) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; RMX3461) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; TECNO LH8n) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; Infinix X6739) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; SM-G991B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; SM-S918B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; SM-A546E) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; SM-S928B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; ANA-AN00) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; VOG-L29) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; PGX110) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; PHB110) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 15; CPH2591) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; M2012K11AG) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; 23117RK66C) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; V2246) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; V2307) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; TECNO LH7n) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; TECNO KI5k) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; Infinix X670) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; Infinix X6833B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; CPH2481) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 14; SM-S928B) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 16; TECNO LH8n) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Mobile Safari/537.36",
  
  ];

  vopawet_desktopPool = [
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 11.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Safari/537.36",
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Safari/537.36 Edg/$vopawet_chromeVersion.0.0.0",
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Safari/537.36",
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Safari/537.36",
    "Mozilla/5.0 (X11; Linux aarch64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$vopawet_chromeVersion.0.0.0 Safari/537.36",
  ];

  vopawet_secHSpoof = '''
(function() {
 'use strict';
  try {
    if (navigator.userAgentData) {
      const vopawet_s = {
        brands: [
          { brand: "Not/A)Brand", version: "99" },
          { brand: "Chromium", version: "$vopawet_chromeVersion" },
          { brand: "Pesums", version: "2.0.2" }
        ],
        mobile: navigator.userAgentData.mobile,
        platform: navigator.userAgentData.platform,
        getHighEntropyValues: (hints) => Promise.resolve({
          brands: [
            { brand: "Not/A)Brand", version: "99" },
            { brand: "Chromium", version: "$vopawet_chromeVersion" },
            { brand: "Pesums", version: "2.0.2" }
          ],
          fullVersionList: [
            { brand: "Not/A)Brand", version: "99.0.0.0" },
            { brand: "Chromium", version: "$vopawet_chromeFullVersion" },
            { brand: "Pesums", version: "2.0.2" }
          ],
          uaFullVersion: "$vopawet_chromeFullVersion",
          mobile: navigator.userAgentData.mobile,
          platform: navigator.userAgentData.platform,
        }),
        toJSON: () => ({
          brands: [
            { brand: "Not/A)Brand", version: "99" },
            { brand: "Chromium", version: "$vopawet_chromeVersion" },
            { brand: "Pesums", version: "2.0.2" }
          ],
          mobile: navigator.userAgentData.mobile,
          platform: navigator.userAgentData.platform,
        }),
      };
      Object.defineProperty(navigator, 'userAgentData', {
        value: vopawet_s,
        writable: false,
        configurable: false
      });
    }
  } catch(e) {}
})();
''';
}

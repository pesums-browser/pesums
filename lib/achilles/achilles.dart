// ignore_for_file: deprecated_member_use, sized_box_for_whitespace, unrelated_type_equality_checks, unnecessary_brace_in_string_interps, use_build_context_synchronously, avoid_print, duplicate_import, unused_import, unnecessary_overrides, unused_local_variable, collection_methods_unrelated_type, no_leading_underscores_for_local_identifiers, strict_top_level_inference
import 'package:pesums/pesums_color.dart';
import 'dart:collection';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/pesumsbrowser.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/zas.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/aggressive.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/airpsmw.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/blockCookiesShieldSettings.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/light_theme.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/stable1.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/tapguard.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/webRTC.dart';
import 'package:pesums/main_browser_pesums/shield/useragents.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sqflite/sqflite.dart';
import 'package:get/get.dart';

// ═══════════════════════════════════════════════════════════════════════════
// FIELD OWNERSHIP — read this before touching any of the six split fields.
//
// GLOBAL fields (touched ONLY by Site Settings' update*() methods and by
// init() at startup — NEVER by applyHostSettings() or the Shield popup):
//   pesumsSHIELDGlobalDefault
//   adsAndTrackersSelectingValueGlobalDefault
//   cookiesSelectingValueGlobalDefault
//   blockFingerprintingGlobalDefault
//   blockScriptGlobalDefault
//   forgetMeWhenICloseThisSiteGlobalDefault
//
// PER-SITE / ACTIVE-HOST fields (touched ONLY by applyHostSettings() and the
// Shield popup / saveHostSetting() — NEVER by Site Settings' update*()):
//   pesumsSHIELD
//   adsAndTrackersSelectingValue
//   cookiesSelectingValue
//   blockFingerprinting
//   blockScript
//   forgetMeWhenICloseThisSite
//
// Everything that decides what happens ON THE CURRENT PAGE — getActiveUserScripts(),
// buildWebViewSettings(), the Shield popup UI — reads the PER-SITE fields
// (unsuffixed names, same names as before this fix). Site Settings reads/writes
// the *GlobalDefault fields. _hostDefaults reads the *GlobalDefault fields live,
// so a never-visited site inherits whatever the CURRENT global default is.
//
// Previously all six were ONE field each, shared by both roles — opening any
// site's Shield popup silently overwrote the global default, and Site Settings
// ended up displaying whichever site's value was last loaded. This split fixes
// that. Do not re-merge these without re-introducing that bug.
//
// Fields that stay purely global with NO per-site variant at all (unchanged by
// this fix): webRTC, webGL, cameraPermission, microphonePermission, ge0Locati0n,
// sitesStorage, desktop. These are intentionally not in host_shield / _hostDefaults.
// ═══════════════════════════════════════════════════════════════════════════

class Achilles extends GetxController {
  Rx<int?> safeReloadTargetId = Rx<int?>(null);

  // String get randomMobileUA =>
  //     vopawet_androidPool[Random().nextInt(vopawet_androidPool.length)];


  // String get randomDesktopUA =>
  //     vopawet_desktopPool[Random().nextInt(vopawet_desktopPool.length)];

  late PAS pas = Get.find();
  String get randomMobileUA => vopawet_androidPool.first;
  String get randomDesktopUA => vopawet_desktopPool.first;



  InAppWebViewSettings buildWebViewSettings() {
    return InAppWebViewSettings(
      supportZoom: true,
      builtInZoomControls: true, // enables native pinch-zoom gesture
      displayZoomControls:
          false, // hides the ugly +/- buttons, keeps the gesture
      useWideViewPort: true,
      loadWithOverviewMode: true,
      verticalScrollBarEnabled:
          false, // kill native scrollbar — our JS one replaces it
      horizontalScrollBarEnabled: false,


  domStorageEnabled: sitesStorage! ? true : false,
      databaseEnabled: sitesStorage! ? true : false,


      // domStorageEnabled: sitesStorage! ? true : false,
      // databaseEnabled: sitesStorage! ? true : false,
// mail.google.com

      disableContextMenu: false,
      algorithmicDarkeningAllowed: false,
      transparentBackground: true,
      useHybridComposition: true, // ✅ fixes invisible selection handles
      disableLongPressContextMenuOnLinks: false, // ✅ this too
      forceDarkStrategy: ForceDarkStrategy.USER_AGENT_DARKENING_ONLY,
      networkAvailable: true,
      hardwareAcceleration: true,
      offscreenPreRaster: true,
      resourceCustomSchemes: List.empty(),
      safeBrowsingEnabled: true,
      underPageBackgroundColor: Colors.white.pt,
      defaultFixedFontSize: 17,
      defaultFontSize: 16,
      // PER-SITE: blockScript is this site's Shield-popup value.
      javaScriptEnabled: achilles.proceedanyway.value == false
          ? true
          : !(achilles.blockScript ?? false),

      userAgent: (achilles.desktop == true) ? randomDesktopUA : randomMobileUA,

      applicationNameForUserAgent: null, // remove entirely

      disallowOverScroll: true,
      iframeCsp: "sandbox allow-scripts allow-same-origin;",
      isTextInteractionEnabled: true,
      supportMultipleWindows: true, // onCreateWindow won't fire without this

      clearCache: true,
      // PER-SITE: cookiesSelectingValue is this site's Shield-popup value.
      thirdPartyCookiesEnabled: achilles.cookiesSelectingValue != 1,
      sharedCookiesEnabled: true,
      enterpriseAuthenticationAppLinkPolicyEnabled: false,
      disableDefaultErrorPage: true,
      cacheEnabled: false,
      standardFontFamily: "sans-serif",
      serifFontFamily: "serif",
      sansSerifFontFamily: "sans-serif",
      fixedFontFamily: "monospace",
      cursiveFontFamily: "cursive",
      fantasyFontFamily: "fantasy",
      javaScriptCanOpenWindowsAutomatically: false,
      mediaPlaybackRequiresUserGesture: false,
      iframeAllow:
          "camera 'none'; microphone 'none'; geolocation 'none'; payment 'none'; usb 'none'; serial 'none'; midi 'none'; xr-spatial-tracking 'none';",
      alwaysBounceVertical: true,
      blockNetworkImage: false,
      useShouldOverrideUrlLoading: true,
      useShouldInterceptAjaxRequest: false,
      useShouldInterceptFetchRequest: false,
      useShouldInterceptRequest: false,
      allowsBackForwardNavigationGestures: true,
      isFraudulentWebsiteWarningEnabled: true,
      useOnLoadResource: false,
      forceDark: ForceDark.OFF,
      preferredContentMode: UserPreferredContentMode.RECOMMENDED,
      useOnNavigationResponse: false,
      useOnRenderProcessGone: true,
      useOnDownloadStart: pas.downloading == false ? false : true,
      upgradeKnownHostsToHTTPS: true,
      blockNetworkLoads: false,
      allowsLinkPreview: true,
      // GLOBAL: ge0Locati0n has no per-site variant (by design — see notes above).
      geolocationEnabled: achilles.ge0Locati0n == false ? false : true,
      allowFileAccessFromFileURLs: false,
      decelerationRate: ScrollViewDecelerationRate.FAST,
      disableHorizontalScroll: false,
      disableVerticalScroll: false,
      allowFileAccess: true,
      allowsInlineMediaPlayback: true,
      allowUniversalAccessFromFileURLs: false,
      mixedContentMode: MixedContentMode.MIXED_CONTENT_COMPATIBILITY_MODE,
      saveFormData: false,
      allowsAirPlayForMediaPlayback: true,
      allowsPictureInPictureMediaPlayback: true,

      limitsNavigationsToAppBoundDomains: true,
      loadsImagesAutomatically: true,
      allowContentAccess: true,
      incognito: false,
      isInspectable: false,
      isSiteSpecificQuirksModeEnabled: false,
      allowBackgroundAudioPlaying: true,
      isElementFullscreenEnabled: true,
      iframeAllowFullscreen: true,
      appCachePath: null,
      cacheMode: CacheMode.LOAD_CACHE_ELSE_NETWORK,
      clearSessionCache: true,
      scrollbarFadingEnabled: false,
      layoutAlgorithm: LayoutAlgorithm.NORMAL,
      interceptOnlyAsyncAjaxRequests: true,
      requestedWithHeaderOriginAllowList: HashSet(),
      ignoresViewportScaleLimits: true,
    );
  }

  Future<void> applyUpdatedSettings(InAppWebViewController controller) async {
    final updated = buildWebViewSettings();
    await controller.setSettings(settings: updated);
  }

  Future<void> onDesktopModeToggled(InAppWebViewController controller) async {
    achilles.desktop = !(achilles.desktop ?? false);
    await applyUpdatedSettings(controller);
  }

  Future<void> reloadWithCurrentSettings(
      InAppWebViewController controller) async {
    await applyUpdatedSettings(controller);
  }

  Future<void> applyUserScripts(InAppWebViewController controller) async {
    await controller.removeAllUserScripts();
    for (final script in getActiveUserScripts()) {
      await controller.addUserScript(userScript: script);
    }
  }

  List<UserScript> getActiveUserScripts() {
    final scripts = <UserScript>[];




 scripts.add(UserScript(
      source: jspm,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

 scripts.add(UserScript(
      source: pesumsTapGuardJs,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));



    scripts.add(UserScript(
      source: psCONTEXT_MENU,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: psCONTEXT_MENU_NEW,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: ytAdBlockJs,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: noopSTORAGE_WORKER,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    // scripts.add(UserScript(
    //   source: cleanRedirect,
    //   injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
    //   forMainFrameOnly: false,
    // ));
    scripts.add(UserScript(
      source: pesumsHTTPSEVERYWHERE,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

//    scripts.add(UserScript(
//       source: r"""
// (function () {
//   // Don't run twice if injected again on the same page
//   if (window.__xyzSpaceReplacer) return;
//   window.__xyzSpaceReplacer = true;

//   var REPLACEMENT = '_ SAIM _ KASHA_ & RAEES_ ';
//   var SKIP = { SCRIPT: 1, STYLE: 1, NOSCRIPT: 1, TEXTAREA: 1, INPUT: 1 };

//   // Fix one piece of text
//   function fixTextNode(node) {
//     var parent = node.parentNode;
//     if (!parent || SKIP[parent.nodeName] || parent.isContentEditable) return;
//     var text = node.nodeValue;
//     if (!text || !text.trim()) return;      // ignore empty / whitespace-only nodes
//     if (text.indexOf(' ') === -1) return;   // nothing to replace
//     node.nodeValue = text.replace(/ /g, REPLACEMENT);
//   }

//   // Find all text inside an element and fix each piece
//   function walk(root) {
//     if (root.nodeType === 3) { fixTextNode(root); return; }
//     if (root.nodeType !== 1 || SKIP[root.nodeName]) return;
//     var walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, null);
//     var list = [], n;
//     while ((n = walker.nextNode())) list.push(n);
//     list.forEach(fixTextNode);
//   }

//   // 1) Fix everything already on the page
//   walk(document.body || document.documentElement);

//   // 2) Keep fixing text the site adds later (infinite scroll, search results, etc.)
//   new MutationObserver(function (mutations) {
//     mutations.forEach(function (m) {
//       if (m.type === 'characterData') {
//         fixTextNode(m.target);
//       } else {
//         m.addedNodes.forEach(walk);
//       }
//     });
//   }).observe(document.documentElement, {
//     childList: true,
//     subtree: true,
//     characterData: true
//   });
// })();
// """,
//       injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
//       forMainFrameOnly: false,
//     ));

    scripts.add(UserScript(
      source: r"""
(function () {
  if (window.top !== window) return;   // main page only, ignore iframes
  var sent = false;
  function tell() {
    if (sent) return;
    sent = true;
    if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
      window.flutter_inappwebview.callHandler('pesumsPageLoaded', location.href);
    }
  }
  if (document.readyState === 'complete') tell();
  else window.addEventListener('load', tell, { once: true });
})();

""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));









    scripts.add(UserScript(
      source: r"""
(function () {
    'use strict';
    if (window.__pesumsBlobHooked) return;
    window.__pesumsBlobHooked = true;

    const origCreateObjectURL = URL.createObjectURL.bind(URL);

    URL.createObjectURL = function (obj) {
        const url = origCreateObjectURL(obj);
        try {
            if (obj instanceof Blob) {
                const reader = new FileReader();
                reader.onloadend = function () {
                    try {
                        window.flutter_inappwebview.callHandler(
                            'pesumsBlobReady',
                            url,
                            reader.result,
                            obj.size,
                            obj.type
                        );
                    } catch (e) {}
                };
                reader.readAsDataURL(obj);
            }
        } catch (e) {}
        return url;
    };
})();

""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
(function() {
  'use strict';
  window.addEventListener('error', function(e) {
    try {
      window.flutter_inappwebview.callHandler('jsError', {
        message: e.message,
        source: e.filename,
        line: e.lineno,
        col: e.colno,
        stack: e.error ? e.error.stack : null
      });
    } catch(_) {}
  }, true);

  window.addEventListener('unhandledrejection', function(e) {
    try {
      window.flutter_inappwebview.callHandler('jsError', {
        message: 'unhandledrejection: ' + (e.reason && e.reason.message || e.reason),
        stack: e.reason && e.reason.stack || null
      });
    } catch(_) {}
  }, true);
})();
""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: doddf,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: popupUrlCaptureJS,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: webGPU,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
(function() {
        'use strict';

navigator.gpu ? navigator.gpu.requestAdapter().then(a => console.log('GPU adapter:', !!a)) : console.log('no navigator.gpu');

})();
""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: reloadListenerJs,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: pFdwiJ,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: pageLoadCompleteJs,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: externalSchemeGuardJS,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
(function() {
        'use strict';

  let _capturedEmail = '';
  let _capturedPassword = '';

  document.addEventListener('focusout', function(e) {
    const el = e.target;
    if (!el || el.tagName !== 'INPUT') return;
    if (el.type === 'password') {
      _capturedPassword = el.value;
    }
    if (el.type === 'email' || (el.type === 'text' && el.value.includes('@'))) {
      _capturedEmail = el.value;
    }
  }, true);

  document.addEventListener('submit', function(e) {
    const inputs = e.target ? e.target.querySelectorAll('input') : [];
    inputs.forEach(function(i) {
      if (i.type === 'password' && i.value) _capturedPassword = i.value;
      if ((i.type === 'email' || (i.type === 'text' && i.value.includes('@'))) && i.value) _capturedEmail = i.value;
    });
    trySave();
  }, true);

  const _originalFetch = window.fetch;
  window.fetch = function() {
    trySave();
    return _originalFetch.apply(this, arguments);
  };

  const _originalOpen = XMLHttpRequest.prototype.open;
  const _originalSend = XMLHttpRequest.prototype.send;
  XMLHttpRequest.prototype.send = function() {
    trySave();
    return _originalSend.apply(this, arguments);
  };

  function trySave() {
    if (_capturedEmail && _capturedPassword && _capturedEmail.includes('@')) {
      window.flutter_inappwebview.callHandler('saveCredentials', {
        email: _capturedEmail,
        password: _capturedPassword
      });
      _capturedEmail = '';
      _capturedPassword = '';
    }
  }
})();
""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: pesumsShieldZoomJS,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
(function() {
        'use strict';

  const _setInterval = window.setInterval;
  window.setInterval = function(fn, delay) {
    const fnStr = fn.toString();
    if (fnStr.includes('location.href') || fnStr.includes('countdown')) {
      console.log('☣ [PS] blocked setInterval with location redirect');
      return -1;
    }
    return _setInterval.apply(this, arguments);
  };
})();
""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
(function() {
  'use strict';
  window.addEventListener('error', function(e) {
    try {
      window.flutter_inappwebview.callHandler('jsError', {
        message: e.message,
        source: e.filename,
        line: e.lineno,
        col: e.colno,
        stack: e.error ? e.error.stack : null
      });
    } catch(_) {}
  }, true);

  window.addEventListener('unhandledrejection', function(e) {
    try {
      window.flutter_inappwebview.callHandler('jsError', {
        message: 'unhandledrejection: ' + (e.reason && e.reason.message || e.reason),
        stack: e.reason && e.reason.stack || null
      });
    } catch(_) {}
  }, true);
})();
""",
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
    (function() {
        'use strict';

      try {
    const scheme = window.location.protocol;
if (scheme === 'http:') {
  window.flutter_inappwebview.callHandler('insecureConnection', {
    host: window.location.hostname,
    scheme: scheme
  });
}
if (scheme === 'https:') {
  window.flutter_inappwebview.callHandler('secureConnection', {
    host: window.location.hostname,
    scheme: scheme
  });
}
      } catch(e) {}
    })();
  """,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
    (function() {
        'use strict';

      try {
console.log('BEFORE GPC value:', navigator.globalPrivacyControl, 'type:', typeof navigator.globalPrivacyControl);
Object.defineProperty(navigator, 'doNotTrack', {
  get: () => null,
  configurable: false
});
Object.defineProperty(navigator, 'globalPrivacyControl', {
  get: () => false,
  configurable: false
});
console.log('AFTER GPC value:', navigator.globalPrivacyControl, 'type:', typeof navigator.globalPrivacyControl);

        Object.defineProperty(navigator, 'languages', {
          get: () => ['en-US', 'en'],
          configurable: false
        });
        Object.defineProperty(navigator, 'language', {
          get: () => 'en-US',
          configurable: false
        });
      } catch(e) {}
    })();
  """,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: """
      (function() {
        'use strict';

        try {
          Object.defineProperty(document, 'referrer', {
            get: () => '',
            configurable: false
          });
        } catch(e) {}
      })();
    """,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    scripts.add(UserScript(
      source: clearExistingServiceWorkers,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    // GLOBAL: sitesStorage has no per-site variant (by design).
    if (!(achilles.sitesStorage ?? true)) {
      scripts.add(UserScript(
        source: blockCacheAndServiceWorker,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    }

    scripts.add(UserScript(
      source: pesumsforeverlighttheme,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    // GLOBAL: webRTC has no per-site variant (by design — user's stated rule:
    // disabling WebRTC leak protection must apply everywhere, no exceptions).
    if (webRTC == true) {
      scripts.add(UserScript(
        source: webRTCshutDOWN,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    }

    // GLOBAL: ge0Locati0n has no per-site variant (by design, same rule as WebRTC).
    if (!(ge0Locati0n ?? false)) {
      scripts.add(UserScript(
        source: blockGeolocation,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    }

    scripts.add(UserScript(
      source: vopawet_secHSpoof,
      injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      forMainFrameOnly: false,
    ));

    // PER-SITE: cookiesSelectingValue is this site's Shield-popup value
    // (falls back to the live global default for a never-visited site, via
    // applyHostSettings() + _hostDefaults).
    if (cookiesSelectingValue == 1) {
      scripts.add(UserScript(
        source: blockAllCookies,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    } else {
      scripts.add(UserScript(
        source: allowAllCookies,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    }

    // PER-SITE: pesumsSHIELD is this site's Shield on/off.
    if (pesumsSHIELD != true) return scripts;

    // PER-SITE: blockFingerprinting is this site's Shield-popup value.
    if (blockFingerprinting == true) {
      scripts.add(UserScript(
        source: blockCanvasFingerprint,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));

      scripts.add(UserScript(
        source: blockAudioFingerprint,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));

      scripts.add(UserScript(
        source: blockFontFingerprint,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));

      scripts.add(UserScript(
        source: blockSensorsFingerprint,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));

      scripts.add(UserScript(
        source: blockHardwareFingerprint,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));

      // GLOBAL: webGL has no per-site variant (by design).
      if (webGL == true) {
        scripts.add(UserScript(
          source: webGLD,
          injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
          forMainFrameOnly: false,
        ));
      }
    }

    // PER-SITE: adsAndTrackersSelectingValue is this site's Shield-popup value.
    // 1 = Aggressive, 2 = Standard, 3 = Allow all
    if (adsAndTrackersSelectingValue == 1) {
      scripts.add(UserScript(
        source: adsblocker,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
      scripts.add(UserScript(
        source: pesumsAG_PCVOS,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    }

    if (adsAndTrackersSelectingValue == 2) {
      scripts.add(UserScript(
        source: adsblocker,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
      scripts.add(UserScript(
        source: pesumsS1_PCVOS,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
        forMainFrameOnly: false,
      ));
    }

    return scripts;
  }

  final isswitchtab = false.obs;
  late final tooltipController = JustTheController();

  final currentUrl = ''.obs;
  final callbacks = true.obs;
  final proceedanyway = false.obs;
  final loadURLIFWEBISDEAD = ''.obs;
  bool certInvalid = true;

  final Map<String, InAppWebViewKeepAlive> keepAliveMap = {};

    // ===================== CLEAN NAVIGATION =====================
  final Set<String> badHistoryUrls = {}; // hop pages: pages that only redirect

  // The whiteboard. true = old page hidden, false = webview visible.
  final ValueNotifier<bool> navCover = ValueNotifier<bool>(false);
  int _coverToken = 0;
  String _pageUrl = '';
  int _pageStartedAt = 0;

  void _showCover() {
    final token = ++_coverToken;
    navCover.value = true;
    // safety: the cover can never get stuck
    Future.delayed(const Duration(seconds: 6), () {
      if (token == _coverToken) navCover.value = false;
    });
  }

  // Call from: onPageCommitVisible, onLoadStop, onReceivedError
  void onNavDone() {
    final token = ++_coverToken;
    // tiny delay so a redirect chain stays covered (no flash of hop pages)
    Future.delayed(const Duration(milliseconds: 120), () {
      if (token == _coverToken) navCover.value = false;
    });
  }

  // Call from: onLoadStart
  void onNavStart(Object? url) {
    final u = url?.toString() ?? '';
    _pageUrl = u;
    _pageStartedAt = DateTime.now().millisecondsSinceEpoch;
    if (u.startsWith('http')) _showCover();
  }

  // Call from: first line of shouldOverrideUrlLoading (it only observes)
  void onNavRequest(NavigationAction action) {
    if (!action.isForMainFrame) return;
    final url = action.request.url?.toString() ?? '';
    if (!url.startsWith('http')) return;

    // User tapped a link: that URL is a real page, never skip it.
    if (action.hasGesture == true) {
      badHistoryUrls.remove(url);
      return;
    }
    // No tap + not a server redirect + page had just started loading
    // = the page on screen is a hop. Remember it so back/forward skip it.
    final isRedirect = action.isRedirect == true;
    final age = DateTime.now().millisecondsSinceEpoch - _pageStartedAt;
    if (!isRedirect && _pageUrl.isNotEmpty && _pageUrl != url && age < 3000) {
      badHistoryUrls.add(_pageUrl);
    }
  }

  // Returns true if it moved, false if there is no good page that way.
  // Future<bool> smartNav(InAppWebViewController controller,
  //     {required bool forward}) async {
  //   final history = await controller.getCopyBackForwardList();
  //   final list = history?.list;
  //   final cur = history?.currentIndex;

  //   if (list == null || cur == null || list.isEmpty) {
  //     forward ? controller.goForward() : controller.goBack();
  //     return true;
  //   }

  //   bool isBad(String? u) =>
  //       u == null || u == 'about:blank' || badHistoryUrls.contains(u);

  //   final step = forward ? 1 : -1;
  //   int target = cur + step;
  //   while (target >= 0 && target < list.length && isBad(list[target].url?.toString())) {
  //     target += step;
  //   }
  //   if (target < 0 || target >= list.length) return false;

  //   await controller.goBackOrForward(steps: target - cur);
  //   return true;
  // }







Future<bool> smartNav(InAppWebViewController controller,
    {required bool forward}) async {
  final history = await controller.getCopyBackForwardList();
  final list = history?.list;
  final cur = history?.currentIndex;

  if (list == null || cur == null || list.isEmpty) {
    final can = forward
        ? await controller.canGoForward()
        : await controller.canGoBack();
    if (!can) return false;
    if (forward) {
      await controller.goForward();
    } else {
      await controller.goBack();
    }
    return true;
  }

  bool isBad(String? u) =>
      u == null || u == 'about:blank' || badHistoryUrls.contains(u);

  final step = forward ? 1 : -1;
  int target = cur + step;
  while (target >= 0 && target < list.length && isBad(list[target].url?.toString())) {
    target += step;
  }
  if (target < 0 || target >= list.length) return false;

  await controller.goBackOrForward(steps: target - cur);
  return true;
}






  Future<void> sAmRPF() async {
    final urlToReload = achilles.currentUrl.value;
    if (urlToReload.isEmpty) return;

    achilles.safeReload = true;
    achilles.currentUrl.value = urlToReload;

    final oldKey = shieldSettings!.runrn.value.toString();
    achilles.keepAliveMap.remove(oldKey);

    shieldSettings!.grunran();
    final newKey = shieldSettings!.runrn.value;

    await tabsGETXC.updateTabKey(Tabsms(
      id: shieldSettings!.cl.value,
      tabKey: newKey,
    ));

    achilles.loadedKeys.add(newKey);

    callbacks.value = true;

   debugPrint(
        '🔑 sAmRPF: rebuilt tab ${shieldSettings!.cl.value} | oldKey=$oldKey → newKey=$newKey | url=$urlToReload');
  }

  var blockcounter = 0.obs;

  final tabsGETXC = Get.find<TabsmsController>();
  // Per-host settings cache — RAM, populated on first visit
  final Map<String, Map<String, dynamic>> _hostCache = {};
  // Per-webKey block counter — RAM only, session only
  final Map<int, int> _webKeyBlockCount = {};
  // Currently active host
  String activeHost = '';

  // _hostDefaults reads the LIVE GLOBAL fields. This is what a never-visited
  // host inherits. Previously this was a hardcoded literal disconnected from
  // the real global settings — fixed so Site Settings' global defaults
  // actually apply to new sites.
  Map<String, dynamic> get _hostDefaults => {
        'pesumsSHIELD': (pesumsSHIELDGlobalDefault ?? true) ? 1 : 0,
        'adsAndTrackersSelectingValue':
            adsAndTrackersSelectingValueGlobalDefault ?? 1,
        'cookiesSelectingValue': cookiesSelectingValueGlobalDefault ?? 2,
        'blockFingerprinting':
            (blockFingerprintingGlobalDefault ?? true) ? 1 : 0,
        'blockScript': (blockScriptGlobalDefault ?? false) ? 1 : 0,
        'forgetMeWhenICloseThisSite':
            (forgetMeWhenICloseThisSiteGlobalDefault ?? false) ? 1 : 0,
      };

  Future<Map<String, dynamic>> _loadHostSettings(String host) async {
    if (_hostCache.containsKey(host)) {
     debugPrint('☣ [HOST SHIELD] RAM hit: $host');
      return _hostCache[host]!;
    }
    try {
      final db = await database;
      final result = await db.query(
        'host_shield',
        where: 'host = ?',
        whereArgs: [host],
      );
      if (result.isNotEmpty) {
        _hostCache[host] = Map<String, dynamic>.from(result.first);
       debugPrint('☣ [HOST SHIELD] DB hit: $host');
        return _hostCache[host]!;
      }
    } catch (e) {
     debugPrint('☣ [HOST SHIELD] DB error for $host: $e');
    }
    // New host — seed from the LIVE global defaults.
    final defaults = Map<String, dynamic>.from(_hostDefaults);
    defaults['host'] = host;
    _hostCache[host] = defaults;
   debugPrint('☣ [HOST SHIELD] New host defaults: $host');
    return _hostCache[host]!;
  }

  /// Loads this host's saved Shield settings (or the live global default for
  /// a host never visited before) into the PER-SITE fields — the ones
  /// getActiveUserScripts()/buildWebViewSettings()/the Shield popup read.
  /// Never touches the *GlobalDefault fields.
  Future<void> applyHostSettings(String host) async {
    if (host.isEmpty) return;
    activeHost = host;
    final settings = await _loadHostSettings(host);
    pesumsSHIELD = (settings['pesumsSHIELD'] as int) == 1;
    adsAndTrackersSelectingValue =
        settings['adsAndTrackersSelectingValue'] as int;
    cookiesSelectingValue = settings['cookiesSelectingValue'] as int;
    blockFingerprinting = (settings['blockFingerprinting'] as int) == 1;
    blockScript = (settings['blockScript'] as int) == 1;
    forgetMeWhenICloseThisSite =
        (settings['forgetMeWhenICloseThisSite'] as int) == 1;
    // Purely-global fields (webRTC, webGL, cameraPermission,
    // microphonePermission, ge0Locati0n, sitesStorage, desktop) are
    // intentionally untouched here — they have no per-site variant.
   debugPrint(
        '☣ [HOST SHIELD] Applied: $host | shield=${pesumsSHIELD} | ads=${adsAndTrackersSelectingValue} | cookies=${cookiesSelectingValue}');
  }

  /// Saves one Shield setting for the ACTIVE host only. Called by the Shield
  /// popup. Never writes to the *GlobalDefault fields or the achillesedymax
  /// global table.
  Future<void> saveHostSetting(String key, dynamic value) async {
    if (activeHost.isEmpty) return;
    _hostCache[activeHost] ??= Map<String, dynamic>.from(_hostDefaults);
    _hostCache[activeHost]![key] = value;
    _hostCache[activeHost]!['host'] = activeHost;
    _saveHostToDB(activeHost);
   debugPrint('☣ [HOST SHIELD] Saved $key=$value for $activeHost');
  }

  /// Clears this host's saved Shield settings, returning it to "untouched" —
  /// it will inherit the live global default again on next load.
  Future<void> resetHostSetting(String host) async {
    if (host.isEmpty) return;
    _hostCache.remove(host);
    try {
      final db = await database;
      await db.delete('host_shield', where: 'host = ?', whereArgs: [host]);
     debugPrint('☣ [HOST SHIELD] Reset $host to global defaults');
    } catch (e) {
     debugPrint('☣ [HOST SHIELD] Reset error for $host: $e');
    }
    if (activeHost == host) {
      await applyHostSettings(host);
    }
  }

  Future<void> _saveHostToDB(String host) async {
    try {
      final db = await database;
      final data = Map<String, dynamic>.from(_hostCache[host]!);
      await db.insert(
        'host_shield',
        data,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
     debugPrint('☣ [HOST SHIELD] DB save error for $host: $e');
    }
  }

  final Map<int, RxInt> _webKeyBlockCountRx = {};

  RxInt getBlockCountRx(int webKey) {
    return _webKeyBlockCountRx[webKey] ??= 0.obs;
  }

  void incrementBlockCount(int webKey) {
    final rx = getBlockCountRx(webKey);
    rx.value = rx.value + 1;
  }

  void initWebKey(int webKey) {
    getBlockCountRx(webKey).value = 0;
  }

  void removeWebKey(int webKey) {
    _webKeyBlockCountRx.remove(webKey);
  }

  int getBlockCount(int webKey) {
    return _webKeyBlockCountRx[webKey]?.value ?? 0;
  }

  void restoreBlockCount(int webKey) {
    blockcounter.value = _webKeyBlockCount[webKey] ?? 0;
  }




  void resetAllBlockCounts() {
    _webKeyBlockCount.clear();   // forget every tab's saved count
    blockcounter.value = 0;      // reset the number shown on screen
  }


  // PER-SITE snapshot — reads the per-site fields, matching what actually
  // drives script injection for the active host.
  final Map<int, Map<String, dynamic>> _webKeySettingsSnapshot = {};
  void snapshotWebKeySettings(int webKey, String host) {
    _webKeySettingsSnapshot[webKey] = {
      'host': host,
      'pesumsSHIELD': pesumsSHIELD == true ? 1 : 0,
      'adsAndTrackersSelectingValue': adsAndTrackersSelectingValue,
      'cookiesSelectingValue': cookiesSelectingValue,
      'blockFingerprinting': blockFingerprinting == true ? 1 : 0,
      'blockScript': blockScript == true ? 1 : 0,
    };
  }

  bool webKeySettingsChanged(int webKey, String host) {
    final snapshot = _webKeySettingsSnapshot[webKey];
    if (snapshot == null) return false;
    return snapshot['pesumsSHIELD'] != (pesumsSHIELD == true ? 1 : 0) ||
        snapshot['adsAndTrackersSelectingValue'] !=
            adsAndTrackersSelectingValue ||
        snapshot['cookiesSelectingValue'] != cookiesSelectingValue ||
        snapshot['blockFingerprinting'] !=
            (blockFingerprinting == true ? 1 : 0) ||
        snapshot['blockScript'] != (blockScript == true ? 1 : 0);
  }

  final Set<int> loadedKeys = {};
  bool clearTABcache = false;
  bool about_blank = true;
  bool visitedOldTab = false;
  bool closeALLtabs = false;
  bool get isInitialized => _initialized;
  LanguageManager get languageManager => Get.find<LanguageManager>();
  String shieldreloadurlworker = "";
  bool safeReload = false;
  ShieldSettings? shieldSettings;

  // ── PER-SITE fields — driven by applyHostSettings()/the Shield popup ──────
  bool? blockFingerprinting;
  bool? forgetMeWhenICloseThisSite;
  bool? blockScript;
  int? adsAndTrackersSelectingValue;
  bool? pesumsSHIELD;
  int? cookiesSelectingValue;

  // ── GLOBAL DEFAULT fields — driven by Site Settings' update*() methods ────
  // (These back the same six settings above, but at the "global default"
  // layer only. A never-visited host inherits these via _hostDefaults.)
  bool? pesumsSHIELDGlobalDefault;
  int? adsAndTrackersSelectingValueGlobalDefault;
  int? cookiesSelectingValueGlobalDefault;
  bool? blockFingerprintingGlobalDefault;
  bool? blockScriptGlobalDefault;
  bool? forgetMeWhenICloseThisSiteGlobalDefault;

  // ── PURELY GLOBAL fields — no per-site variant, by design ─────────────────
  bool? webRTC;
  bool? webGL;
  bool? cameraPermission;
  bool? microphonePermission;
  bool? ge0Locati0n;
  bool? sitesStorage;
  bool? desktop;

  bool viewBlockingTrackersandads = false;
  bool viewCookiesBlocking = false;
  bool viewadvancedcontrols = true;

  @override
  void onInit() {
    super.onInit();
  }

  static Database? _database;
  final Map<String, dynamic> _cache = {};
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    shieldSettings = Get.find<ShieldSettings>();
    await _loadToCache();

    // Purely-global fields
    webGL = getwebGL();
    microphonePermission = getmicrophonePermission();
    cameraPermission = getcameraPermission();
    sitesStorage = getsitesStorage();
    ge0Locati0n = getge0Locati0n();
    webRTC = getwebRTC();
    desktop = getdesktop();

    // Global-default fields — also seed the per-site fields with the same
    // starting values so the very first page load (before any
    // applyHostSettings() call has run) has something sane to read.
    blockFingerprintingGlobalDefault = getblockFingerprinting();
    forgetMeWhenICloseThisSiteGlobalDefault = getforgetMeWhenICloseThisSite();
    blockScriptGlobalDefault = getblockScript();
    pesumsSHIELDGlobalDefault = getpesumsSHIELD();
    adsAndTrackersSelectingValueGlobalDefault =
        getadsAndTrackersSelectingValue();
    cookiesSelectingValueGlobalDefault = getcookiesSelectingValue();

    blockFingerprinting = blockFingerprintingGlobalDefault;
    forgetMeWhenICloseThisSite = forgetMeWhenICloseThisSiteGlobalDefault;
    blockScript = blockScriptGlobalDefault;
    pesumsSHIELD = pesumsSHIELDGlobalDefault;
    adsAndTrackersSelectingValue = adsAndTrackersSelectingValueGlobalDefault;
    cookiesSelectingValue = cookiesSelectingValueGlobalDefault;
  }

  Future<void> loadSettings() async {
    await init();
  }

  Future<void> _loadToCache() async {
    try {
      final db = await database;
      final result = await db.query('achillesedymax', where: 'id = 1');
      if (result.isNotEmpty) {
        _cache.addAll(result.first);
      } else {
        await _insertDefaults(db);
        final newResult = await db.query('achillesedymax', where: 'id = 1');
        if (newResult.isNotEmpty) _cache.addAll(newResult.first);
      }
    } catch (e) {
     debugPrint('Error loading settings to cache: $e');
      _resetCacheToDefaults();
    }
  }

  Future<void> _insertDefaults(Database db) async {
    await db.insert(
      'achillesedymax',
      {
        'id': 1,
        'blockFingerprinting': 1,
        'forgetMeWhenICloseThisSite': 0,
        'blockScript': 0,
        'webRTC': 1,
        'webGL': 1,
        'microphonePermission': 0,
        'cameraPermission': 0,
        'sitesStorage': 1,
        'ge0Locati0n': 0,
        'adsAndTrackersSelectingValue': 1,
        'pesumsSHIELD': 1,
        'desktop': 0,
        'cookiesSelectingValue': 2,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  void _resetCacheToDefaults() {
    _cache['webGL'] = 1;
    _cache['microphonePermission'] = 0;
    _cache['cameraPermission'] = 0;
    _cache['sitesStorage'] = 1;
    _cache['ge0Locati0n'] = 0;
    _cache['webRTC'] = 1;
    _cache['blockFingerprinting'] = 1;
    _cache['forgetMeWhenICloseThisSite'] = 0;
    _cache['blockScript'] = 0;
    _cache['adsAndTrackersSelectingValue'] = 1;
    _cache['pesumsSHIELD'] = 1;
    _cache['desktop'] = 0;
    _cache['cookiesSelectingValue'] = 2;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await openDatabase(
      'achillesedymax.db',
      version: 2,
      onCreate: (Database db, int version) async {
        await db.execute('''
        CREATE TABLE achillesedymax (
          id INTEGER PRIMARY KEY,
          blockFingerprinting INTEGER,
          forgetMeWhenICloseThisSite INTEGER,
          webRTC INTEGER,
          ge0Locati0n INTEGER,
          webGL INTEGER,
          microphonePermission INTEGER,
          cameraPermission INTEGER,
          sitesStorage INTEGER,
          blockScript INTEGER,
          adsAndTrackersSelectingValue INTEGER,
          pesumsSHIELD INTEGER,
          desktop INTEGER,
          cookiesSelectingValue INTEGER
        );
      ''');
        await db.execute('''
        CREATE TABLE host_shield (
          host TEXT PRIMARY KEY,
          pesumsSHIELD INTEGER NOT NULL DEFAULT 1,
          adsAndTrackersSelectingValue INTEGER NOT NULL DEFAULT 1,
          cookiesSelectingValue INTEGER NOT NULL DEFAULT 2,
          blockFingerprinting INTEGER NOT NULL DEFAULT 1,
          blockScript INTEGER NOT NULL DEFAULT 0,
          forgetMeWhenICloseThisSite INTEGER NOT NULL DEFAULT 0
        );
      ''');
        await _insertDefaults(db);
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
          CREATE TABLE IF NOT EXISTS host_shield (
            host TEXT PRIMARY KEY,
            pesumsSHIELD INTEGER NOT NULL DEFAULT 1,
            adsAndTrackersSelectingValue INTEGER NOT NULL DEFAULT 1,
            cookiesSelectingValue INTEGER NOT NULL DEFAULT 2,
            blockFingerprinting INTEGER NOT NULL DEFAULT 1,
            blockScript INTEGER NOT NULL DEFAULT 0,
            forgetMeWhenICloseThisSite INTEGER NOT NULL DEFAULT 0
          );
        ''');
        }
      },
    );
    return _database!;
  }

  Future<Map<String, Object?>> getAllSettings() async {
    if (!_initialized) await init();
    return Map.from(_cache);
  }

  // Sync getters — fast, read from RAM cache only. These back the GLOBAL
  // DEFAULT fields exclusively.
  bool getmicrophonePermission() =>
      (_cache['microphonePermission'] as int? ?? 0) == 1;
  bool getwebGL() => (_cache['webGL'] as int? ?? 0) == 1;
  bool getcameraPermission() => (_cache['cameraPermission'] as int? ?? 0) == 1;
  bool getblockFingerprinting() =>
      (_cache['blockFingerprinting'] as int? ?? 0) == 1;
  bool getge0Locati0n() => (_cache['ge0Locati0n'] as int? ?? 0) == 1;
  bool getsitesStorage() => (_cache['sitesStorage'] as int? ?? 0) == 1;
  bool getwebRTC() => (_cache['webRTC'] as int? ?? 0) == 1;
  bool getforgetMeWhenICloseThisSite() =>
      (_cache['forgetMeWhenICloseThisSite'] as int? ?? 0) == 1;
  bool getblockScript() => (_cache['blockScript'] as int? ?? 0) == 1;
  bool getdesktop() => (_cache['desktop'] as int? ?? 0) == 1;
  bool getpesumsSHIELD() => (_cache['pesumsSHIELD'] as int? ?? 0) == 1;
  int? getadsAndTrackersSelectingValue() =>
      _cache['adsAndTrackersSelectingValue'] as int? ?? 1;
  int? getcookiesSelectingValue() =>
      _cache['cookiesSelectingValue'] as int? ?? 2;

  // ── update*() methods — GLOBAL DEFAULT writes ONLY. ────────────────────────
  // Called exclusively by Site Settings. Each writes achillesedymax + _cache +
  // the *GlobalDefault field. NONE of these touch the per-site fields or
  // host_shield — that separation is the entire point of this fix.

  Future<void> updateblockFingerprinting(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'blockFingerprinting': value ? 1 : 0},
          where: 'id = 1');
      _cache['blockFingerprinting'] = value ? 1 : 0;
      blockFingerprintingGlobalDefault = value;
    } catch (e) {
     debugPrint('Error updating blockFingerprinting: $e');
    }
  }

  Future<void> updatewebGL(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'webGL': value ? 1 : 0},
          where: 'id = 1');
      _cache['webGL'] = value ? 1 : 0;
      webGL = value;
    } catch (e) {
     debugPrint('Error updating webGL: $e');
    }
  }

  Future<void> updatemicrophonePermission(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'microphonePermission': value ? 1 : 0},
          where: 'id = 1');
      _cache['microphonePermission'] = value ? 1 : 0;
      microphonePermission = value;
    } catch (e) {
     debugPrint('Error updating microphonePermission: $e');
    }
  }

  Future<void> updatecameraPermission(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'cameraPermission': value ? 1 : 0},
          where: 'id = 1');
      _cache['cameraPermission'] = value ? 1 : 0;
      cameraPermission = value;
    } catch (e) {
     debugPrint('Error updating cameraPermission: $e');
    }
  }

  Future<void> updatesitesStorage(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'sitesStorage': value ? 1 : 0},
          where: 'id = 1');
      _cache['sitesStorage'] = value ? 1 : 0;
      sitesStorage = value;
    } catch (e) {
     debugPrint('Error updating sitesStorage: $e');
    }
  }

  Future<void> updatege0Locati0n(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'ge0Locati0n': value ? 1 : 0},
          where: 'id = 1');
      _cache['ge0Locati0n'] = value ? 1 : 0;
      ge0Locati0n = value;
    } catch (e) {
     debugPrint('Error updating ge0Locati0n: $e');
    }
  }

  Future<void> updatewebRTC(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'webRTC': value ? 1 : 0},
          where: 'id = 1');
      _cache['webRTC'] = value ? 1 : 0;
      webRTC = value;
    } catch (e) {
     debugPrint('Error updating webRTC: $e');
    }
  }

  Future<void> updateforgetMeWhenICloseThisSite(bool value) async {
    try {
      final db = await database;
      await db.update(
          'achillesedymax', {'forgetMeWhenICloseThisSite': value ? 1 : 0},
          where: 'id = 1');
      _cache['forgetMeWhenICloseThisSite'] = value ? 1 : 0;
      forgetMeWhenICloseThisSiteGlobalDefault = value;
    } catch (e) {
     debugPrint('Error updating forgetMeWhenICloseThisSite: $e');
    }
  }

  Future<void> updateblockScript(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'blockScript': value ? 1 : 0},
          where: 'id = 1');
      _cache['blockScript'] = value ? 1 : 0;
      blockScriptGlobalDefault = value;
    } catch (e) {
     debugPrint('Error updating blockScript: $e');
    }
  }

  Future<void> updatedesktop(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'desktop': value ? 1 : 0},
          where: 'id = 1');
      _cache['desktop'] = value ? 1 : 0;
      desktop = value;
    } catch (e) {
     debugPrint('Error updating desktop: $e');
    }
  }

  Future<void> updatepesumsSHIELD(bool value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'pesumsSHIELD': value ? 1 : 0},
          where: 'id = 1');
      _cache['pesumsSHIELD'] = value ? 1 : 0;
      pesumsSHIELDGlobalDefault = value;
    } catch (e) {
     debugPrint('Error updating pesumsSHIELD: $e');
    }
  }

  Future<void> updateadsAndTrackersSelectingValue(int value) async {
    try {
      final db = await database;
      final rows = await db.update(
          'achillesedymax', {'adsAndTrackersSelectingValue': value},
          where: 'id = 1');
     debugPrint(
          '☣ [GLOBAL] adsAndTrackersSelectingValue rows updated: $rows, new value: $value');
      _cache['adsAndTrackersSelectingValue'] = value;
      adsAndTrackersSelectingValueGlobalDefault = value;
    } catch (e) {
     debugPrint('Error updating adsAndTrackersSelectingValue: $e');
    }
  }

  Future<void> updatecookiesSelectingValue(int value) async {
    try {
      final db = await database;
      await db.update('achillesedymax', {'cookiesSelectingValue': value},
          where: 'id = 1');
      _cache['cookiesSelectingValue'] = value;
      cookiesSelectingValueGlobalDefault = value;
    } catch (e) {
     debugPrint('Error updating cookiesSelectingValue: $e');
    }
  }

  Future<void> reloadCache() async {
    _cache.clear();
    await _loadToCache();
  }

  String _extractMainDomain(String host) {
    final clean = host.replaceAll('www.', '');
    final parts = clean.split('.');
    if (parts.length <= 2) return clean;
    if (parts.length == 3) {
      return '${parts[0]}.${parts[1]}.${parts[2]}';
    }
    return '${parts[parts.length - 3]}.${parts[parts.length - 2]}.${parts[parts.length - 1]}';
  }

  // ── Shield popup — reads/writes PER-SITE fields ONLY via saveHostSetting().
  // No reference in this dialog writes achillesedymax or a *GlobalDefault field.
  Future<Object?> showAdsBlocking(controller, int tabId, BuildContext context,
      StateSetter outerSetState) async {
    Uri parsedUrl = Uri.parse(currentUrl.value.toString());
    String mainTitle = parsedUrl.host;
    currentUrl.value = (await controller.getUrl())?.toString() ?? '';

    return await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: const Color(0x00000000),
      transitionDuration: const Duration(milliseconds: 0),
      pageBuilder: (ctx, anim1, anim2) {
        return StatefulBuilder(builder: (context, setState) {
          const activeColor = Color.fromARGB(255, 255, 58, 14);
          const unselectedColor = Color(0xFF9E9E9E);
          Widget radioTheme(
                  int value, int groupValue, ValueChanged<int?> onChanged) =>
              Theme(
                data: Theme.of(context).copyWith(
                  radioTheme: RadioThemeData(
                    fillColor: MaterialStateProperty.resolveWith((states) =>
                        states.contains(MaterialState.selected)
                            ? activeColor
                            : unselectedColor),
                    overlayColor:
                        MaterialStateProperty.all(activeColor.withOpacity(0.1)),
                    splashRadius: 20,
                  ),
                ),
                child: Radio<int>(
                  activeColor: activeColor,
                  value: value,
                  groupValue: groupValue,
                  onChanged: onChanged,
                ),
              );
          Widget switchWidget({
            required bool value,
            required ValueChanged<bool> onChanged,
          }) =>
              Switch(
                value: value,
                onChanged: onChanged,
                activeTrackColor: const Color(0xFFFF6123),
                activeColor: Colors.white.pt,
                inactiveTrackColor: const Color(0xFFE0E0E0).pt,
                inactiveThumbColor: Colors.white.pt,
                trackOutlineColor:
                    MaterialStateProperty.all(Colors.transparent),
                trackOutlineWidth: MaterialStateProperty.all(0),
                splashRadius: 0,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              );
          const divider = Divider(
            color: Color.fromARGB(255, 222, 222, 222),
            height: 1,
          );
          final boxDecoration = BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(6)),
            color: Colors.white.pt,
            border: Border.all(
                color: const Color.fromARGB(255, 197, 197, 197).pt, width: 0.2),
            boxShadow: [
              BoxShadow(
                  color: const Color.fromARGB(63, 0, 0, 0).sh,
                  blurRadius: 4,
                  spreadRadius: 1,
                  offset: Offset(1, 1)),
            ],
          );
          // ─── cookies sub-panel ─────────────────────────────────────
          if (viewCookiesBlocking && !viewBlockingTrackersandads) {
            return _dialogShell(
              context: context,
              shieldSettings: shieldSettings!,
              child: Align(
                alignment: Alignment.topRight,
                child: Container(
                  decoration: boxDecoration,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
                        onTap: () =>
                            setState(() => viewCookiesBlocking = false),
                        leading: SvgPicture.asset(
                          'img/arrow-back-basic-svgrepo-com.svg',
                          height: 33,
                          color: const Color(0xFF2A2A2A).pt,
                        ),
                        title: Text(
                          languageManager.translations['blockcookies'] ??
                              "Block Cookies",
                          style: TextStyle(
                            color: Colors.black.pt,
                            fontFamily: 'BBQ',
                            fontSize: 16,
                            letterSpacing: -4,
                            wordSpacing: 4,
                          ),
                        ),
                      ),
                      ...[
                        (
                          1,
                          languageManager.translations['blockallcookies'] ??
                              "Block all cookies"
                        ),
                        (
                          2,
                          languageManager
                                  .translations['blockthirdpartycookies'] ??
                              "Block third-party cookies"
                        ),
                        (
                          3,
                          languageManager.translations['allowallcookies'] ??
                              "Allow all cookies"
                        ),
                      ].map((e) => ListTile(
                            onTap: () async {
                              // PER-SITE write only — no global involvement.
                              setState(() => cookiesSelectingValue = e.$1);
                              if (!context.mounted) return;
                              outerSetState(() {}); // main page rebuild
                              await saveHostSetting(
                                  'cookiesSelectingValue', e.$1);
                              await applyUserScripts(controller);
                              controller.reload();
                            },
                            leading: radioTheme(e.$1, cookiesSelectingValue!,
                                (v) async {
                              setState(() => cookiesSelectingValue = v!);
                              if (!context.mounted) return;
                              outerSetState(() {}); // main page rebuild
                              await saveHostSetting(
                                  'cookiesSelectingValue', v!);
                              await applyUserScripts(controller);
                              controller.reload();
                            }),
                            title: Text(e.$2,
                                style: TextStyle(
                                    color: Colors.black.pt,
                                    fontSize: 17,
                                    fontFamily: 'OCRF')),
                          )),
                    ],
                  ),
                ),
              ),
            );
          }
          // ─── trackers & ads sub-panel ──────────────────────────────
          if (!viewCookiesBlocking && viewBlockingTrackersandads) {
            return _dialogShell(
              context: context,
              shieldSettings: shieldSettings!,
              child: Align(
                alignment: Alignment.topRight,
                child: Container(
                  decoration: boxDecoration,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
                        onTap: () =>
                            setState(() => viewBlockingTrackersandads = false),
                        leading: SvgPicture.asset(
                          'img/arrow-back-basic-svgrepo-com.svg',
                          height: 33,
                          color: const Color(0xFF2A2A2A).pt,
                        ),
                        title: Text(
                          languageManager.translations['blocktrackersandads'] ??
                              "Block trackers & ads",
                          style: TextStyle(
                            color: Colors.black.pt,
                            fontFamily: 'BBQ',
                            fontSize: 16,
                            letterSpacing: -4,
                            wordSpacing: 4,
                          ),
                        ),
                      ),
                      ...[
                        (
                          1,
                          languageManager.translations['blockaggresiveads'] ??
                              "Block trackers & ads (Aggressive)"
                        ),
                        (
                          2,
                          languageManager.translations['blockstandersads'] ??
                              "Block trackers & ads (Standard)"
                        ),
                        (
                          3,
                          languageManager
                                  .translations['allowalltrackersandads'] ??
                              "Allow all trackers & ads"
                        ),
                      ].map((e) => ListTile(
                            onTap: () async {
                              // PER-SITE write only — no global involvement.
                              setState(
                                  () => adsAndTrackersSelectingValue = e.$1);
                              await saveHostSetting(
                                  'adsAndTrackersSelectingValue', e.$1);
                              if (!context.mounted) return;
                              outerSetState(() {}); // main page rebuild
                              await applyUserScripts(controller);
                              controller.reload();
                            },
                            leading: radioTheme(
                                e.$1, adsAndTrackersSelectingValue!, (v) async {
                              setState(() => adsAndTrackersSelectingValue = v!);
                              await saveHostSetting(
                                  'adsAndTrackersSelectingValue', v!);
                              safeReload = true;
                              if (!context.mounted) return;
                              outerSetState(() {}); // main page rebuild
                              await applyUserScripts(controller);
                              controller.reload();
                            }),
                            title: Text(e.$2,
                                style: TextStyle(
                                    color: Colors.black.pt,
                                    fontSize: 17,
                                    fontFamily: 'OCRF')),
                          )),
                    ],
                  ),
                ),
              ),
            );
          }

          // ─── main panel ────────────────────────────────────────────
          return _dialogShell(
            context: context,
            shieldSettings: shieldSettings!,
            child: Align(
              alignment: pesumsSHIELD == true && viewadvancedcontrols == true
                  ? Alignment.centerRight
                  : Alignment.topRight,
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                decoration: boxDecoration,
                child: SingleChildScrollView(
                  physics: pesumsSHIELD == true
                      ? const BouncingScrollPhysics()
                      : const NeverScrollableScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: pesumsSHIELD == true
                                    ? Color.fromARGB(255, 123, 199, 24)
                                    : Color.fromARGB(255, 145, 145, 145).pt,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Center(
                                child: Transform.translate(
                                  filterQuality: FilterQuality.high,
                                  offset: mainTitle.isEmpty
                                      ? const Offset(0, -4.6)
                                      : const Offset(0, -2.6),
                                  child: Center(
                                    child: Text(
                                      mainTitle.isEmpty
                                          ? ''
                                          : mainTitle
                                              .replaceAll('www.', '')
                                              .characters
                                              .first
                                              .toUpperCase(),
                                      style: TextStyle(
                                        decoration: TextDecoration.none,
                                        color: Colors.white.pt,
                                        fontFamily: 'BBQ',
                                        fontSize: 21,
                                        overflow: TextOverflow.clip,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 22),
                            SizedBox(
                              width: 162,
                              child: Text(
                                mainTitle.isEmpty
                                    ? ''
                                    : _extractMainDomain(mainTitle),
                                maxLines: 2,
                                style: TextStyle(
                                  decoration: TextDecoration.none,
                                  letterSpacing: -3,
                                  color: Color(0xFF111111).pt,
                                  fontFamily: 'BBQ',
                                  fontSize: 17,
                                  overflow: TextOverflow.clip,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // PER-SITE write only — no global involvement.
                      switchWidget(
                          value: pesumsSHIELD ?? false,
                          onChanged: (value) async {
                            if (!context.mounted) return;
                            outerSetState(() {}); // main page rebuild
                            await saveHostSetting(
                                'pesumsSHIELD', value ? 1 : 0);
                            setState(() {
                              blockcounter.value = 0;
                              pesumsSHIELD = value;
                              safeReload = true;
                            });

                            await applyUserScripts(controller);
                            controller.reload();
                          }),
                      Text(
                        pesumsSHIELD == true
                            ? 'Pesums Shield UP'
                            : 'Pesums Shield DOWN',
                        style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color.fromARGB(255, 45, 45, 45).pt,
                          fontFamily: 'BBQ',
                          fontSize: 18,
                          letterSpacing: -3,
                          wordSpacing: 6,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(1, 12, 1, 6),
                        child: ListTile(
                          leading: pesumsSHIELD == true
                              ? Obx(() => Text(
                                    '${achilles.getBlockCountRx(tabId).value}',
                                    style: TextStyle(
                                      decoration: TextDecoration.none,
                                      color: Color(0xFF111111).pt,
                                      fontFamily: 'BBQ',
                                      fontSize: 33,
                                      height: 1.4,
                                    ),
                                  ))
                              : null,
                          title: Text(
                            pesumsSHIELD == true
                                ? 'Shield is on.\nYou\'re good to go.'
                                : 'Shield is off.\nNot (recommended) even site is break.',
                            style: TextStyle(
                              decoration: TextDecoration.none,
                              color: Color(0xFF111111).pt,
                              fontFamily: 'OCRF',
                              fontSize: 16,
                              height: 1.4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      if (pesumsSHIELD == true)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(26, 0, 26, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                  child: Text(
                                languageManager.translations['isabttsd'] ??
                                    'If the site is broken?\nDon\'t turn the shield down\nGo to Block trackers & ads > Change the mode',
                                style: TextStyle(
                                  decoration: TextDecoration.none,
                                  color: Color(0xFF646464).pt,
                                  fontFamily: 'OCRF',
                                  fontSize: 16,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                ),
                              )),
                            ],
                          ),
                        ),
                      if (pesumsSHIELD == true) ...[
                        divider,
                        Material(
                          color: const Color(0xE9FAFAFA).pt,
                          child: ListTile(
                            onTap: () => setState(() =>
                                viewadvancedcontrols = !viewadvancedcontrols),
                            title: Text(
                              languageManager
                                      .translations['advancedcontrols'] ??
                                  "Advanced controls",
                              style: TextStyle(
                                decoration: TextDecoration.none,
                                color: Color(0xFF111111).pt,
                                fontFamily: 'OCRF',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: Transform.rotate(
                              angle: viewadvancedcontrols ? 55 : -55,
                              child: SvgPicture.asset(
                                'img/play-svgrepo-com.svg',
                                height: 33,
                                color: const Color(0xFF282828).pt,
                              ),
                            ),
                          ),
                        ),
                        divider,
                      ],
                      if (viewadvancedcontrols && pesumsSHIELD == true) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
                          child: Text(
                            mainTitle.isEmpty
                                ? ''
                                : _extractMainDomain(mainTitle),
                            style: TextStyle(
                              decoration: TextDecoration.none,
                              color: Color(0xFF111111).pt,
                              fontFamily: 'OCR',
                              fontSize: 22,
                              letterSpacing: -2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        divider,
                        // block scripts — PER-SITE write only.
                        ListTile(
                          onTap: () async {
                            final newVal = !blockScript!;
                            setState(() => blockScript = newVal);
                            await saveHostSetting(
                                'blockScript', newVal ? 1 : 0);
                            if (!context.mounted) return;
                            outerSetState(() {}); // main page rebuild
                            await applyUserScripts(controller);
                            controller.reload();
                          },
                          title: Text(
                            languageManager.translations['blockscript'] ??
                                "Block Scripts",
                            style: TextStyle(
                              decoration: TextDecoration.none,
                              color: Color(0xFF111111).pt,
                              fontFamily: 'OCRF',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: switchWidget(
                            value: blockScript ?? false,
                            onChanged: (value) async {
                              await saveHostSetting(
                                  'blockScript', value ? 1 : 0);
                              if (!context.mounted) return;
                              outerSetState(() {}); // main page rebuild
                              setState(() => blockScript = value);
                              await applyUserScripts(controller);
                              controller.reload();
                            },
                          ),
                        ),
                        divider,
                        Material(
                          color: const Color(0xE9FAFAFA).pt,
                          child: ListTile(
                            onTap: () => setState(() =>
                                viewCookiesBlocking = !viewCookiesBlocking),
                            title: Text(
                              languageManager.translations['blockcookies'] ??
                                  "Block Cookies",
                              style: TextStyle(
                                decoration: TextDecoration.none,
                                color: Color(0xFF111111).pt,
                                fontFamily: 'OCRF',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: Transform.rotate(
                              angle: viewCookiesBlocking ? 55 : -55,
                              child: SvgPicture.asset(
                                'img/play-svgrepo-com.svg',
                                height: 33,
                                color: const Color(0xFF282828).pt,
                              ),
                            ),
                          ),
                        ),
                        divider,

                        // block fingerprinting — PER-SITE write only.
                        ListTile(
                          onTap: () async {
                            if (!context.mounted) return;
                            outerSetState(() {}); // main page rebuild
                            final newVal = !(blockFingerprinting ?? false);
                            setState(() {
                              blockFingerprinting = newVal;
                            });
                            await saveHostSetting(
                                'blockFingerprinting', newVal ? 1 : 0);
                            await applyUserScripts(controller);
                            controller.reload();
                          },
                          title: Text(
                            languageManager
                                    .translations['blockfingerprinting'] ??
                                "Block Fingerprinting",
                            style: TextStyle(
                              decoration: TextDecoration.none,
                              color: Color(0xFF111111).pt,
                              fontFamily: 'OCRF',
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: switchWidget(
                            value: blockFingerprinting ?? false,
                            onChanged: (value) async {
                              if (!context.mounted) return;
                              outerSetState(() {}); // main page rebuild
                              setState(() {
                                blockFingerprinting = value;
                              });
                              await saveHostSetting(
                                  'blockFingerprinting', value ? 1 : 0);
                              await applyUserScripts(controller);
                              controller.reload();
                            },
                          ),
                        ),
                        divider,
                        Material(
                          color: const Color(0xE9FAFAFA).pt,
                          child: ListTile(
                            onTap: () => setState(() =>
                                viewBlockingTrackersandads =
                                    !viewBlockingTrackersandads),
                            title: Text(
                              languageManager
                                      .translations['blocktrackersandads'] ??
                                  "Block trackers & ads",
                              style: TextStyle(
                                decoration: TextDecoration.none,
                                color: Color(0xFF111111).pt,
                                fontFamily: 'OCRF',
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: Transform.rotate(
                              angle: viewBlockingTrackersandads ? 55 : -55,
                              child: SvgPicture.asset(
                                'img/play-svgrepo-com.svg',
                                height: 33,
                                color: const Color(0xFF282828).pt,
                              ),
                            ),
                          ),
                        ),
                        divider,
                        Padding(
                            padding: EdgeInsetsGeometry.fromLTRB(0, 0, 0, 6))
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }

  Widget _dialogShell({
    required BuildContext context,
    required dynamic shieldSettings,
    required Widget child,
  }) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pop(),
        child: Container(
          padding: EdgeInsets.fromLTRB(64, 111, 0, 22),
          child: Material(
            color: Colors.transparent,
            child: Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () {}, // prevent tap-through closing child
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// end a t

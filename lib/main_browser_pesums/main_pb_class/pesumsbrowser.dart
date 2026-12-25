// ignore_for_file: deprecated_member_use, avoid_print, unnecessary_brace_in_string_interps, use_build_context_synchronously, unused_import, unused_element, non_constant_identifier_names, unrelated_type_equality_checks, no_wildcard_variable_uses, unused_local_variable, body_might_complete_normally_catch_error, curly_braces_in_flow_control_structures, unused_element_parameter, prefer_interpolation_to_compose_strings, no_leading_underscores_for_local_identifiers, prefer_final_fields

// Camera
// https://webcamtests.com
// Has a clear "Test my webcam" button — fires camera permission immediately on tap.
// Microphone
// https://mictests.com
// Single button — fires microphone permission request immediately.
// Geolocation
// https://browserleaks.com/geo
// Has a "Get Current Position" button — fires location permission request. Also shows exactly what coordinates get exposed if granted — useful for verifying your JS kill injection works too.

import 'package:pesums/pesums_color.dart';
import 'dart:collection';
import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'dart:io' as io;
import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;
import 'package:app_links/app_links.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:just_the_tooltip/just_the_tooltip.dart';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:pesums/Private_Tabs/privatedatabaseoTabs.dart';
import 'package:pesums/Private_Tabs/privatemodeloTabs.dart';
import 'package:pesums/achilles/achilles.dart';
import 'package:pesums/book_marks/code/model_book_marks.dart';
import 'package:pesums/databaseimported.dart';
import 'package:pesums/downloadfile/downloadingdatabase.dart';
import 'package:pesums/downloadfile/downloadingmodel.dart';

import 'package:pesums/getX/agxc.dart';
import 'package:pesums/Tabs/allTabs.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/dns_suggestions.dart';

import 'package:pesums/main_browser_pesums/main_pb_class/keepALIVE.dart';

import 'package:pesums/main_browser_pesums/main_pb_class/text_selection_toolbar.dart';
import 'package:pesums/main_browser_pesums/main_pb_class/zas.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:pesums/Tabs/modeloTabs.dart' hide Tabsms;
import 'package:flutter/foundation.dart';
import 'package:pesums/Tabs/databaseoTabs.dart';

import 'package:pesums/main.dart';
import 'package:pesums/main_browser_pesums/logics/logicscodesdb.dart';
import 'package:pesums/main_browser_pesums/logics/shield_settings.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/airpsmw.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/blockCookiesShieldSettings.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/light_theme.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/aggressive.dart';

import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/stable1.dart';
import 'package:pesums/main_browser_pesums/shield/new_Version_CODE/webRTC.dart';
import 'package:pesums/main_browser_pesums/shield/loght_mode.dart';
import 'package:pesums/main_browser_pesums/shield/other.dart';

import 'package:pesums/main_browser_pesums/shield/scrollbar.dart';

import 'package:pesums/main_browser_pesums/shield/useragents.dart';
import 'package:pesums/main_browser_pesums/widgets/allfunWidgets.dart';
import 'package:pesums/password_manager/pm_db_md.dart';
import 'package:pesums/password_manager/pm_db_sc.dart';
import 'package:pesums/perfectDownloader/iface.dart';
import 'package:pesums/perfectDownloader/perfectdownloader.dart';
import 'package:pesums/perfectDownloader/updatefile.dart';
import 'package:pesums/recent_searching_shortcut/databaserecentsearch.dart';
import 'package:pesums/recent_searching_shortcut/modelofrecentsearch.dart';
import 'package:pesums/settings/settings.dart';
import 'package:pesums/settings/settings_db/settings_db.dart';
import 'package:pesums/settings/settings_functions/searxcontrols.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:android_id/android_id.dart';
import '../../sqfLite_History/historyView.dart';
import '../../sqfLite_History/historyDatabase.dart';
import 'package:app_settings/app_settings.dart';
import 'package:pesums/book_marks/code/db_book_marks.dart';
import 'package:pesums/book_marks/code/all_book_marks.dart';
import '../../settings/settingpagecontroling.dart';

import '../../sqfLite_History/historyModel.dart';
import 'package:pesums/password_manager/password_manager.dart';
import 'package:pesums/AppLangChangFung/applangchangfund.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:pesums/settings/settings_functions/sitesettings.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path/path.dart' as path;
import 'package:android_intent_plus/android_intent.dart';

bool cfbs = false;

bool should_change_c = true;

class PopupTabStack {
  static final Map<int, int> previousTabOf = {};

  // tab key -> windowId, only for tabs that are login popups
  static final Map<String, int> windowIdOfTab = {};
  static final Set<String> _seenTabs = {};
  static int? pendingWindowId;
  static int _authExpectedAt = 0;

  // JS tells us "I just allowed a login popup"
  static void markAuthPopupExpected() =>
      _authExpectedAt = DateTime.now().millisecondsSinceEpoch;
  static bool get authPopupExpected =>
      DateTime.now().millisecondsSinceEpoch - _authExpectedAt < 4000;
  static void consumeAuthExpected() => _authExpectedAt = 0;

  // Called when a tab builds its webview. Safe to call many times.
  static int? windowIdFor(String tabKey) {
    final existing = windowIdOfTab[tabKey];
    if (existing != null) return existing;
    if (_seenTabs.add(tabKey) && pendingWindowId != null) {
      windowIdOfTab[tabKey] = pendingWindowId!;
      pendingWindowId = null;
      return windowIdOfTab[tabKey];
    }
    return null;
  }
}

final List<String> riskyRedirectTlds = [
  // ── Free-registration TLDs (Freenom) — heaviest phishing/malware/C2 abuse ──
  '.tk',
  '.ga',
  '.cf',
  '.ml',
  '.gq',

  // ── Cheap bulk-registration gTLDs — high malware/phishing volume ──

  '.top',
  '.click',
  '.club',
  '.life',
  '.icu',
  '.sbs',
  '.cyou',
  '.rest',
  '.qpon',
  '.bond',
  '.date',
  '.download',
  '.faith',
  '.men',
  '.loan',
  '.win',
  '.stream',
  '.mom',
  '.lol',
  '.cfd',
  '.shop',

  // ── ccTLDs with disproportionate abuse/fraud reports ──
  '.ws', // Samoa — phishing/fraud
  '.su', // Soviet-era — legacy abuse, low legitimate use today
];
// Tracks how many times a given destination host has been redirect-blocked.
// Key: destination host, Value: block count for that host.

final List<String> blockedUrlPatterns = [
  'link2?var=',
  '/?scontext_r=',
  // ── High confidence: redirect/popunder mechanics ──
  '/popunder',
  '/pop.php',
  '/click.php',
  '/redirect.php',
  '/go.php?',
  '/out.php?',
  '/away.php?',
  '/adserv',
  '/ads.php',
  '/vast.xml',
  '/vast?',

  // ── High confidence: obfuscated redirect-chain params ──
  '?url=http',
  '&url=http',
  '?u=http',
  '&u=http',
  '?r=http',
  '&r=http',
  '?redirect=http',
  '&redirect=http',
  'afu.php',
  'click_id=',
  // ── Medium confidence: ad-network tracking params ──
  'zoneid=',
  'utm_source=popads',
  'utm_source=propellerads',
  'manifestbeardlozenge.com',
  'workdeadlinededicate.com',
  's.bollywoodmenswear.com',
  'bollywoodmenswear.com',
  'miuizbvveo.com',
  '/pixel/ase',
  '/tml?pid',
  '/api/users',
  '/tml/l',
  '/tml/openEnvelope',
  '/tk?type',
  '/tml/ecMoneyComingPAK',
  '/tml/',
  'affiliate_tracking',
  'affid=',
  'clickid=',
  'link2?var=',
];
// https://mynahsterfez.shop/iFysOAhcGIVeMSqsoHXL/78325/?scontext_r=SGrXrNHIK_LboHRSuvUoFw&nrb=1&param_3=nortb_fallback&md=eyJ1YWgiOnsiYSI6Ing4NiIsImIiOiI2NCIsInB2IjoiIiwidXYiOiIxNTIuMC4wLjAiLCJ1bCI6W3siYiI6IkNocm9taXVtIiwidiI6IjE1Mi4wLjAuMCJ9LHsiYiI6Ik5vdD9BX0JyYW5kIiwidiI6IjI0LjAuMC4wIn0seyJiIjoiQnJhdmUiLCJ2IjoiMTUyLjAuMC4wIn1dfSwibiI6MCwidHZjIjoxLCJ0dmNkIjoxLCJucGwiOjUsInRuIjoiQSIsInB0IjoidGFidXAiLCJjIjo1MjE4NjksImQiOjEwNTM0LCJzIjoiMTQ0MHg5MDAiLCJiIjoiMTQyM3g3ODMiLCJyIjoiIiwicSI6Imh0dHBzOi8vbGlua3MubW9kcHJvLmJsb2cvYXJjaGl2ZXMvODk4NCNjbGlja2ltYWdlIiwiaCI6MzY5NywidCI6LTMwMCwieiI6NDI0MCwiayI6MSwidSI6IiIsImYiOmZhbHNlLCJ3aCI6Im5vdCBpbiBpZnJhbWUiLCJpaCI6IjE0MjR4Nzg1IiwiZSI6ImQ1M3JxeGJ3Y3BmNDJtYSIsIm8iOnRydWUsIm0iOjE3ODg5NTIxMjQ0OTAsInciOiIlN0IlMjJ0aXRsZSUyMiUzQSUyMk1vZHByby5ibG9nJTIyJTJDJTIya2V5d29yZHMlMjIlM0ElNUIlNUQlMkMlMjJ0b3B3b3JkcyUyMiUzQSU1QiUyMmFkdmVydGlzZXIlM0EyJTIyJTVEJTdEIiwidHMiOjAsInByIjoxLjA5Mzc1LCJkbSI6NCwiaGMiOjIsImJsIjoxLCJiYyI6MiwidnYiOiJHb29nbGUgSW5jLiAoSW50ZWwpIiwidnIiOiJBTkdMRSAoSW50ZWwsIE1lc2EgSW50ZWwoUikgSEQgR3JhcGhpY3MgMzAwMCAoU05CIEdUMiksIE9wZW5HTCAzLjMpIiwiYWMiOjAsImN0IjoidW5rbm93biIsImNldCI6InVua25vd24iLCJjZGxtIjotMSwiY2RsIjotMSwiY3J0dCI6LTEsInRtcyI6MSwiY2UiOnRydWUsImNkIjoyNCwib3IiOiJsYW5kc2NhcGUtcHJpbWFyeSIsImR0Ijp0cnVlLCJjbSI6eyJmYyI6MTEsImhsIjoyLCJtZGMiOjMsIm1pIjoiNDgwODM3OCw0MTk0MzA0MDAwLDY2MDQ3NzQiLCJwbWkiOiIwV1N0M2hxRDhXcWpQdFpuVl9MVHZJb2p2WXFFeVlOMnpOMkUiLCJwdCI6Im1vdXNlIiwic2QiOjAsInN2YyI6MCwic3h5IjoiMiw2In19&ec=snI0JiOxwiI0RmI6EDLiInI6ADLiUmI6sXfsISaioze9xiIvVkI6snI2gjI6ETfsIybJJiO71Xf&fc=YNDyDwXYtQqUoUY8cnnGmw&pr=KLtIvqNiDuSSch5zkIWibQ&pmf=gyqi9BQlB66l1M2upuD44A
// https://2osb.com/afu.php?zoneid=10295814&var=10295814&rid=ksX-wKK1z8yLZCaWKyzJyw%
// https://eo9viqvtjnmst.com/kdIU/0/1/ws141?utm_source=ws141&utm_medium=%5BBANR%5D&utm_campaign=%5BMB%5D_%5BBRAND%5D_%5BWEBS%5D
// https://nkilxamb.com/casino?registration=1&cid=8366775273&pid=488377&sip=0
// https://worncalmy.cfd/iFbEsZqHloYLMoANoD/78325/?scontext_r=I_WxDXGUEWaLOAXDS7hCU6WRMebAQFWCbGOykBHBaoo&nrb=1&param_3=nortb_fallback&md=eyJ1YWgiOnsiYSI6Ing4NiIsImIiOiI2NCIsInB2IjoiIiwidXYiOiIxNTIuMC4wLjAiLCJ1bCI6W3siYiI6IkNocm9taXVtIiwidiI6IjE1Mi4wLjAuMCJ9LHsiYiI6Ik5vdD9BX0JyYW5kIiwidiI6IjI0LjAuMC4wIn0seyJiIjoiQnJhdmUiLCJ2IjoiMTUyLjAuMC4wIn1dfSwibiI6MCwidHZjIjowLCJ0dmNkIjowLCJucGwiOjIsInRuIjoiQSIsInB0IjoidGFidXAiLCJjIjoxOTkyMzIsImQiOjE2Njk1MywicyI6IjE0NDB4OTAwIiwiYiI6IjE0MjN4NzgzIiwiciI6IiIsInEiOiJodHRwczovL21vdmllc21vZC51ay5jb20vIiwiaCI6MTEwOCwidCI6LTMwMCwieiI6NzY2MiwiayI6MSwidSI6IiIsImYiOmZhbHNlLCJ3aCI6Im5vdCBpbiBpZnJhbWUiLCJpaCI6IjE0MzB4Nzg5IiwiZSI6IjB2bm8xeXN6N3Fsd2RqMyIsIm8iOnRydWUsIm0iOjE3OTI3NDk4NjIwMzcsInciOiIlN0IlMjJ0aXRsZSUyMiUzQSUyMk1vdmllc01vZCUyMCU3QyUyME1vdmllcyUyME1vZCUyMDIwMjUlMkMlMjBNb3ZpZXNNb2QlMjBPZmZpY2lhbCUyQyUyME0lMjIlMkMlMjJrZXl3b3JkcyUyMiUzQSU1QiUyMm1vdmllcyUyMG1vZCUyMiUyQyUyMm1vdmllc21vZCUyMiUyQyUyMk1vdmllc21vZC5ob3clMjIlMkMlMjJNbW92aWVzbW9kJTIwMjAyNSUyMiU1RCUyQyUyMnRvcHdvcmRzJTIyJTNBJTVCJTIyYXVkaW8lM0EyNiUyMiUyQyUyMmRvd25sb2FkJTNBMjYlMjIlMkMlMjIxMDgwcCUzQTI1JTIyJTVEJTdEIiwidHMiOjAsInByIjoxLjA5Mzc1LCJkbSI6OCwiaGMiOjIsImJsIjoxLCJiYyI6MiwidnYiOiJHb29nbGUgSW5jLiAoSW50ZWwpIiwidnIiOiJBTkdMRSAoSW50ZWwsIE1lc2EgSW50ZWwoUikgSEQgR3JhcGhpY3MgMzAwMCAoU05CIEdUMiksIE9wZW5HTCAzLjMpIiwiYWMiOjAsImN0IjoidW5rbm93biIsImNldCI6InVua25vd24iLCJjZGxtIjotMSwiY2RsIjotMSwiY3J0dCI6LTEsInRtcyI6MSwiY2UiOnRydWUsImNkIjoyNCwib3IiOiJsYW5kc2NhcGUtcHJpbWFyeSIsImR0Ijp0cnVlLCJjbSI6eyJmYyI6MTEsImhsIjoyLCJtZGMiOjMsIm1pIjoiMjc3ODEwMiw0MTk0MzA0MDAwLDMzNzQ2NjIiLCJwbWkiOiIwV1N0MThleDhXcWpWX0xUYVZMdnVYbjl2SW9qdllxRXpOMkUiLCJwdCI6Im1vdXNlIiwic2QiOjI0NDYsInN2YyI6MCwic3h5IjoiMCwxIn19&ec=snI0JiOwwiI0RmI6ADLiInI6ADLiUmI6sXfsISaioze9xiIvVkI6sXfsIybJJiO71Xf&fc=YNDyDwXYtQqUoUY8cnnGmw&pr=KLtIvqNiDuSSch5zkIWibQ&pmf=Jafk21P9wUt7cES1oN8dMQ&pmr=Jafk21P9wUt7cES1oN8dMQ

final List<String> blockedDomains = [
  'interlinecustomroofingllc.com',
  "interlinecustomroofingllc.com",
  "mon-sg.tiktokv.com",
  "mcs-sg.tiktokv.com",
  "mssdk-sg.tiktok.com/web/report",
  "webmssdk_ex.js",
  "inhouseclick.net",
  "douxpatrix.click",
  "tagivi.com",
  "ls.anotuscottony.com",
  "rehangtinny.com",
  "cursive.whorishcropped.rest",
  "via.placeholder.com",
  "hexoic.ribsiuds.qpon",
  'worncalmy.cfd',
  'nkilxamb.com',
  'eo9viqvtjnmst.com',
  'afu.php',
  '2osb.com',
  'mynahsterfez.shop',
  'frs2c.com',
  'casino?registration=',
  '073m.com',
  'cloudpiko.com',
  'grxrx.org',
  'static.nresystems.com',
  'cdn.show-sb.com',
  'cdn.cloudpiko.com',
  'static.nresystems.com',
  'wocnb.org',
  'grxrx.org',
  'aaomf.org',
  'creativecommons.org',
  'cdn.show-sb.com',
  'cdn.cloudpiko.com',
  'viieuvkf.com',
  'luckykraaled.cyou',
  'eo9viqvtjnmst.com',
  'nkilxamb.com',
  'v2006.com',
  'werefilledwit.org',
  'frs2c.com',
  'adsboosters.xyz',
  'ukankingwithea.com',
  'worncalmy.cfd',
  '/click?i=',
  '/click?e=',
  'hookstoaiutend.qpon',
  'recrampwiped.com',
  'gmpg.org',
  'rtmark.net',
  'luugy.com',
  'bunny.net',
  'traffmovie.com',
  'googletagmanager.com',
  'llvpn.com',
  'cloudflareinsights.com',
  'calledmetheapp.org',
  'werefilledwit.org',
  'tukrd.com',
  'boffoadsfeeds.com',
  'torzor.com',
  'hirugdil.com',
  'vapa.co.in',
  'bmadss.com',
  'daleelerah.info',
  'pomxd.com',
  'puwapp.com',
  'pkr92.vip',
  'rm358.com',
  'nennne.cc',
  'doubleclick.net',
  'viinyzfu.com',
  'rndbtop.com',
  'runative-syndicate.com',
  'cloudfront',
  'mynahsterfez.shop',
  'offer.alibaba.com',
  'v2006.com',
  'andthoughmy.org',
  'manifestbeardlozenge.com',
  'workdeadlinededicate.com',
  's.bollywoodmenswear.com',
  'bollywoodmenswear.com',
  'miuizbvveo.com',
  '/pixel/ase',
  '/tml?pid',
  '/api/users',
  '/tml/l',
  '/tml/openEnvelope',
  '/tk?type',
  'moonlighthathel.org',
  'bubinga.vairagineretaoyin.cyou',
  'kr5b6te.79cvq6q9htl2j8k9ok3eu56.cfd',
  'ljline.com',
  'u-414.daleelerah.info',
  'xml-v4.srvqk1.com',
  'refpa67696.com',
  '1xlite-581707.top',
  'moonlighthathel',
  'vairagineretaoyin.cyou',
  '7rwreyuwv5et3j.cfd',
  'moonlighthathel.org',
  'smart.php',
  'my.rtmark.net',
  'andthoughmy.org',
  '2osb.com',
  'rtmark.net',
  'luugy.com',
  'webls.net',
  'tukrd.com',
  'vairagineretaoyin.cyou',
  '7rwreyuwv5et3j.cfd',
  'andthoughmy.org',
  'moonlighthathel.org',
  'webls.net',
  '2osb.com',
  'rtmark.net',
  's.click.aliexpress.com',
  'pagead2.googlesyndication.com',
  'ad.doubleclick.net',
  'analytics.google.com',
  'googleads.g.doubleclick.net',
  'gum.criteo.com',
  'bat.bing.com',
  'ct.pinterest.com',
  'zmaticoo.com',
  'dsp-track-global',
  'cdn.taboola.com',
  'trc.taboola.com',
  'connect.facebook.net',
  'dynamic.criteo.com',
  'pips.taboola.com',
  'pips.taboola.com',
  'pips.taboola.com',
  'taboola.com',
  'googletagmanager.com',
  'sslwidget.criteo.com',
  'tukrd.com',
  'wuytl.com',
  'jup9.com',
  'pixel.rubiconproject.com',
  'cdn.traffmovie.com',
  'traffmovie.com',
  'traffmovie.',
  'z.cdn.traffmovie.com',
  'refpa89554.com',
  '.traffmovie.',
  'adf.ly',
  'adfly.com',
  'popads.net',
  'propellerads.com',
  'propeller-ads.com',
  'adcash.com',
  'exoclick.com',
  'exosrv.com',
  'juicyads.com',
  'trafficjunky.com',
  'trafficjunky.net',
  'popcash.net',
  'adsterra.com',
  'a-ads.com',
  'onclickmax.com',
  'clickadu.com',
  'hilltopads.net',
  'revcontent.com',
  'mgid.com',
  'adnium.com',
  'bitmedia.io',
  '.short.gy',
  'adbilty.me',
  'adk2.com',
  'adcolony.com',
  '2mdn.net',
  '2o7.net',
  '30ads.com',
  '33across.com',
  '360yield.com',
  '3lift.com',
  'ad-balancer.net',
  'ad-delivery.net',
  'adroll.com',
  'adjug.com',
  'adjuggler.com',
  'adform.com',
  'adform.net',
  'admeld.com',
  'admob.com',
  'adnxs.com',
  'adition.com',
  'adition.net',
  'adrta.com',
  'aaxads.com',
  'aaddzz.com',
  '.doubleclick.',
  'googlesyndication.com',
  'googleadservices.com',
  'taboola.com',
  'outbrain.com',
  'linkbucks.com',
  'adworkmedia.com',
  'shorte.st',
  'ouo.io',
  'linkvertise.com',
  '247media.com',
  '3337723.com',
  '50websads.com',
  '518ad.com',
  'cdn.aucey.com',
  'advertising.com',
  'ads.yahoo.com',
  'moatads.com',
  'amazon-adsystem.com',
  'criteo.com',
  'pubmatic.com',
  'rubiconproject.com',
  'appnexus.com',
  'smartadserver.com',
];

class _ToolbarItem {
  final String label;
  final VoidCallback onTap;
  const _ToolbarItem(this.label, this.onTap);
}

// ── Toolbar widget ────────────────────────────────────────────────────────────

class _PesumsToolbar extends StatefulWidget {
  final TextSelectionDelegate delegate;
  const _PesumsToolbar({required this.delegate});

  @override
  State<_PesumsToolbar> createState() => _PesumsToolbarState();
}

class _PesumsToolbarState extends State<_PesumsToolbar> {
  late TextEditingValue _value;

  @override
  void initState() {
    super.initState();
    _value = widget.delegate.textEditingValue;
  }

  void _refresh() {
    if (!mounted) return;
    setState(() {
      _value = widget.delegate.textEditingValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sel = _value.selection;
    final hasSelection = sel.isValid && !sel.isCollapsed;

    final text = _value.text;
    final allSelected =
        hasSelection && sel.start == 0 && sel.end == text.length;

    final items = <_ToolbarItem>[
      if (hasSelection)
        _ToolbarItem('Cut', () {
          widget.delegate.cutSelection(SelectionChangedCause.toolbar);
          widget.delegate.hideToolbar();
        }),
      if (hasSelection)
        _ToolbarItem('Copy', () {
          widget.delegate.copySelection(SelectionChangedCause.toolbar);
          widget.delegate.hideToolbar();
        }),
      _ToolbarItem('Paste', () {
        widget.delegate.pasteText(SelectionChangedCause.toolbar);
      }),
      if (!allSelected && text.isNotEmpty)
        _ToolbarItem('Select All', () {
          widget.delegate.selectAll(SelectionChangedCause.toolbar);
          if (mounted)
            setState(() {
              _value = widget.delegate.textEditingValue;
            });
        }),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.pt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0).pt, width: 0.4),
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(255, 31, 31, 31).sh.withOpacity(0.10),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: items.asMap().entries.map((e) {
            final isLast = e.key == items.length - 1;
            return GestureDetector(
              onTap: () {
                e.value.onTap();
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  border: !isLast
                      ? Border(
                          right: BorderSide(
                            color: Color.fromARGB(255, 235, 235, 235).pt,
                            width: 0.6,
                          ),
                        )
                      : null,
                ),
                child: Text(
                  e.value.label,
                  style: TextStyle(
                    color: Color.fromARGB(255, 9, 9, 9).pt,
                    fontSize: 13,
                    fontFamily: 'OCRF',
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── Selection controls ────────────────────────────────────────────────────────

class _PesumsSelectionControls extends MaterialTextSelectionControls {
  @override
  Widget buildToolbar(
    BuildContext context,
    Rect globalEditableRegion,
    double textLineHeight,
    Offset selectionMidpoint,
    List<TextSelectionPoint> endpoints,
    TextSelectionDelegate delegate,
    ValueListenable<ClipboardStatus>? clipboardStatus,
    Offset? lastSecondaryTapDownPosition,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;

    final anchorX = (selectionMidpoint.dx + globalEditableRegion.left - 70)
        .clamp(8.0, screenWidth - 200.0);
    final anchorY =
        (globalEditableRegion.top + selectionMidpoint.dy - textLineHeight - -60)
            .clamp(8.0, double.infinity);

    return Stack(
      children: [
        Positioned(
          left: anchorX,
          top: anchorY,
          child: _PesumsToolbar(delegate: delegate),
        ),
      ],
    );
  }
}

// class TestField extends StatefulWidget {
//   const TestField({super.key});

//   @override
//   State<TestField> createState() => TestFieldState();
// }

// class TestFieldState extends State<TestField> {
//   final _controller = TextEditingController();

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 24),
//           child: TextFormField(
//             controller: _controller,
//             selectionControls: _PesumsSelectionControls(),
//           ),
//         ),
//       ),
//     );
//   }
// }
class PesumsBrowser extends StatefulWidget {
  final String? url;
  final int? id;
  final String permanentTabKey;
  const PesumsBrowser({
    super.key,
    required this.url,
    required this.id,
    required this.permanentTabKey,
  });

  @override
  State<PesumsBrowser> createState() => PesumsBrowserState();
}

class PesumsBrowserState extends State<PesumsBrowser>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin<PesumsBrowser> {
  final Achilles achilles = Get.find();
  bool _pullToRefreshDisposed = false;
  InAppWebViewKeepAlive _getKeepAlive(String tabKey) {
    achilles.keepAliveMap[tabKey] ??= InAppWebViewKeepAlive();
    return achilles.keepAliveMap[tabKey]!;
  }

  bool isInsecureConnection = true;

  bool pageCommitted = false;

  final Map<String, int> tldRedirectAttempts = {};

  InAppWebViewController? get myController =>
      shieldSettings.getController(int.parse(widget.permanentTabKey));

  TextEditingController get textEditingController {
    final c =
        shieldSettings.getTextController(int.parse(widget.permanentTabKey));

    return c;
  }

  final FocusNode focusNode = FocusNode();

// // inside PesumsBrowserState — NOT shieldSettings
//   late final TextEditingController textEditingController =
//       TextEditingController();
//   late final FocusNode focusNode = FocusNode();

  late final TabLogger logger = TabLogger(widget.permanentTabKey);
  late final tooltipController = JustTheController();

  bool _buildComplete = false;

  bool changetextval = true;

  final Map<String, String> _siteInfoCache = {};
  Timer? cfClearTimer;

  bool ismainframeloading = true;

  final List<PesumsTab> _tabs = [];
  int _activeIndex = 0;

//   void _startLoadWatchdog(
//       int tabId, String url, InAppWebViewController controller) {
//     if (downlaodstart) return;
//     _loadWatchdogs[tabId]?.cancel();
//     _loadWatchdogs[tabId] = Timer(const Duration(seconds: 20), () async {
//       _loadWatchdogs.remove(tabId);
// // after skip its good but something else call it so skip not work and its again reload it which start new downloading
//       try {
//         final int progress = await controller.getProgress() ?? 0;
//         final current = await controller.getUrl();
//         final String currentUrl = current?.toString() ?? '';
//         final bool hasRealPage =
//             currentUrl.isNotEmpty && currentUrl != 'about:blank';
//         if (progress >= 100 && hasRealPage) {
//           _cancelAllLoadWatchdogs();
//           debugPrint('[Pesums Watchdog] Tab $tabId already loaded — skip reload');
//           return;
//         }else{
//             await shieldSettings.loadUrl(url, controller);
//         }
//         // if (downlaodstart) return; // download may start while awaiting above
//         // if(url.contains('googleusercontent.com'))return;
//         // debugPrint('[Pesums Watchdog] Tab $tabId never committed — reloading $url');

//       } catch (e) {
//         debugPrint('[Pesums Watchdog] Reload failed for tab $tabId: $e');
//       }
//     });
//   }

//   void _cancelAllLoadWatchdogs() {
//     for (final t in _loadWatchdogs.values) {
//       t.cancel();
//     }
//     _loadWatchdogs.clear();
//   }

//   void _cancelLoadWatchdog(int tabId) {
//     _loadWatchdogs[tabId]?.cancel();
//     _loadWatchdogs.remove(tabId);
//   }

  static const _serviceChannel =
      MethodChannel('com.pesums.browser/download_service');

  Future<void> _startDownloadForegroundService() async {
    try {
      await _serviceChannel.invokeMethod('start');
    } catch (e) {
// debugPrint('Service start failed: $e');
    }
  }

  Future<void> _stopDownloadForegroundService() async {
    try {
      await _serviceChannel.invokeMethod('stop');
    } catch (e) {
      debugPrint('Service stop failed: $e');
    }
  }

  Future<void> _injectMediaSession(String fileName) async {
    await myController?.evaluateJavascript(source: '''
    (function() {
      const media = document.querySelector('video, audio');
      if (!media || !('mediaSession' in navigator)) return;

      navigator.mediaSession.metadata = new MediaMetadata({
        itle: ${jsonEncode(fileName)}
        artist: 'Pesums',
      });

      navigator.mediaSession.setActionHandler('play', () => {
        media.play();
      });

      navigator.mediaSession.setActionHandler('pause', () => {
        media.pause();
      });

      navigator.mediaSession.setActionHandler('seekto', (d) => {
        if (d.seekTime != null) media.currentTime = d.seekTime;
      });

      navigator.mediaSession.setActionHandler('seekforward', (d) => {
        media.currentTime += d.seekOffset || 10;
      });

      navigator.mediaSession.setActionHandler('seekbackward', (d) => {
        media.currentTime -= d.seekOffset || 10;
      });

      navigator.mediaSession.setActionHandler('stop', () => {
        media.pause();
        media.currentTime = 0;
      });
    })();
  ''');
  }

  final tabsGETXC = Get.find<TabsmsController>();

  final nav = Get.find<NavController>();
  // from anywhere, even deep inside PesumsBrowser

  final ScrollController _sc = ScrollController();
  bool _isAnimating = false;

  String _tRexCss = '';
  String _tRexHtml = '';

  // ── Dependencies — all Get.find(), single instances ─────────────────
  late PAS pas = Get.find();

  Future<void> _init() async {
    await DatabaseManager().init; // wait for full init
    if (mounted) {
      setState(() {
        pas = Get.find<PAS>(); // now it's guaranteed registered
      });
    }
  }

  final SitesSettings siteSettings = Get.find();
  final CredentialDb passgerdb = Get.find();
  final RecentSearchingShortcutsdatabase srxdb = Get.find();
  final ShieldSettings shieldSettings = Get.find();
  final PesumsBrowserDailogs pesumsBrowserDailogs = Get.find();
  final LanguageManager languageManager = Get.find(); // ← was Get.put
  final DownloadManager downloadManager = Get.find<DownloadManager>();
  final ShieldSettingsx shieldSettingsx = ShieldSettingsx();
  final appLinks = AppLinks();

  // ── WebView settings — computed once, not on every build ────────────
  // late final InAppWebViewSettings _cachedSettings;

// TextFormField(

// )

  // ── State ────────────────────────────────────────────────────────────
  int privacyLevel = 1;
  bool got_error = false;
  int wvdfs = 17;
  int wvfs = 17;

  bool newtabopenornotqm = false;
  bool newtaboauipt = false;
  int opentabscounter = 0;
  int goforwardcounter = 0;
  int gobackcounter = 0;

  bool whichmenuicon = true;
  bool searchbar = true;
  bool searchbarfocus = true;

  late FindInteractionController findInteractionController;
  final searchController = TextEditingController();
  var textFound = "";

  List<Tabsms> pestabs = [];

  List<Historymodel> historys = List.empty(growable: true);
  final Historydatabase myDatabase = Historydatabase();

  getDataFromDb() async {
    await myDatabase.initializeDatabase();
    List<Map<String, Object?>> map = await myDatabase.getHistoryList();
    for (int i = 0; i < map.length; i++) {
      historys.add(Historymodel.toEmp(map[i]));
    }
  }

  String normalizeUrl(String url) {
    try {
      final uri = Uri.parse(url);
      // rebuild — Dart re-encodes everything correctly
      return uri.toString();
    } catch (_) {
      return url;
    }
  }

  bool isPersistableTabUrl(String? rawUrl) {
    if (rawUrl == null) return false;

    final url = rawUrl.trim();
    if (url.isEmpty) return false;

    final lower = url.toLowerCase();

    if (lower == 'null') return false;
    if (lower.startsWith('file:///')) return true;

    if (lower.startsWith('data:')) return false;
    if (lower.startsWith('javascript:')) return false;
    if (lower.startsWith('blob:')) return false;
    if (lower == 'about:blank') return false;
    if (lower.startsWith('about:blank#')) return false;
    if (lower.startsWith('about:blank?')) return false;

    if (url.startsWith('New Tab/')) return true;

    final parsed = Uri.tryParse(url);
    if (parsed == null) return false;
    if (!(parsed.isScheme('HTTP') || parsed.isScheme('HTTPS'))) return false;
    if (parsed.host.isEmpty) return false;

    return true;
  }

  Future<void> updateTabsAndHistory({
    required String url,
    required controller,
    bool updateTab = true,
    bool insertHistory = true,
  }) async {
    if (!isPersistableTabUrl(url)) return;

    final normalizedUrl = normalizeUrl(url);

    final int tabId = int.parse(
        widget.permanentTabKey); // this tab's own permanent id — never changes
    final InAppWebViewController? ctrlSnapshot =
        controller; // the controller passed in IS this tab's own controller — no lookup needed

    if (!updateTab && !insertHistory) return;
    if (normalizedUrl.isEmpty) return;
    if (normalizedUrl.contains('about:blank')) return;
    if (normalizedUrl.contains('data:text')) return;

    debugPrint(
        '🟡 updateTabsAndHistory | tab=$tabId | url=$normalizedUrl | updateTab=$updateTab | insertHistory=$insertHistory');

    try {
      final effiBytes =
          (await rootBundle.load('img/gg.png')).buffer.asUint8List();

      if (ctrlSnapshot == null)
        return; // controller already gone — tab was closed

      final results = await Future.wait([
        saveScreenshot(controller),
        ctrlSnapshot.getTitle(),
      ]);

      final screenshot = results[0] as Uint8List?;
      final rawTitle = results[1] as String?;

      // no "abort if runrn changed" check needed — this tab's identity (tabId,
      // controller) never changes underneath us, since it's fixed at construction

      final resolvedTitle = (rawTitle ?? '').trim().isNotEmpty
          ? rawTitle!.trim()
          : Uri.tryParse(normalizedUrl)?.host ?? normalizedUrl;

      if (resolvedTitle.contains('about:blank')) return;

      final faviconBytes = await _fetchFaviconBytes(url, controller);

      if (updateTab) {
        final tabsms = Tabsms(
          id: tabId,
          tabKey: tabId, // permanent key == tab id now — single identity space
          tabsName: resolvedTitle,
          tabsUrl: normalizedUrl,
          tabsLoadedpage: screenshot ?? effiBytes,
          favico: faviconBytes ?? effiBytes,
        );
        await tabsGETXC.updateTab(tabsms);
      }

      if (insertHistory) {
        final history = Historymodel(
          hstryName: resolvedTitle,
          hstryUrl: normalizedUrl,
          favico: faviconBytes,
          timestamp: DateTime.now().millisecondsSinceEpoch,
        );
        await myDatabase.insertHistory(history);
      }
    } catch (e, st) {
// debugPrint('❌ updateTabsAndHistory failed: $e\n$st');
    }
  }

  Future<Uint8List?> _fetchFaviconBytes(String pageUrl, controller) async {
    final uri = Uri.tryParse(pageUrl);
    if (uri == null || uri.host.isEmpty) return null;
    final host = uri.host;
    final scheme = uri.scheme.isEmpty ? 'https' : uri.scheme;
    final origin = '$scheme://$host';

    final candidates = <String>[];

    // 1. WebView-discovered favicons — reads what the page actually declared
    try {
      final favicons =
          await controller.getFavicons().timeout(const Duration(seconds: 2));
      favicons.sort((a, b) {
        final aSize = (a.width ?? 0) * (a.height ?? 0);
        final bSize = (b.width ?? 0) * (b.height ?? 0);
        return bSize.compareTo(aSize); // descending
      });
      for (final fav in favicons) {
        if (fav.url != null) candidates.add(fav.url.toString());
      }
    } catch (_) {
      // ignore — fall through
    }

    // 2. High-quality generic resolvers FIRST — best chance at proper multi-res icons
    candidates.add('https://www.google.com/s2/favicons?sz=128&domain=$host');
    candidates.add('https://icons.duckduckgo.com/ip3/$host.ico');

    // 3. A couple of common high-res direct conventions, still before raw favicon.ico
    candidates.add('$origin/apple-touch-icon.png');
    candidates.add('$origin/icon.png');

    // 4. Conventional favicon.ico — LAST, since it's often the lowest-res option
    candidates.add('$origin/favicon.ico');

    const int minAcceptableBytes = 500;
    Uint8List? bestSoFar;

    for (final candidateUrl in candidates) {
      try {
        final response = await http.get(Uri.parse(candidateUrl), headers: {
          'User-Agent': 'Mozilla/5.0'
        }).timeout(const Duration(seconds: 3));
        if (response.statusCode == 200 && response.bodyBytes.length > 50) {
          if (response.bodyBytes.length >= minAcceptableBytes) {
            return response.bodyBytes;
          }
          bestSoFar ??= response.bodyBytes;
        }
      } catch (_) {
        continue;
      }
    }
    return bestSoFar;
  }

  // Future<Uint8List?> _resolveFavicon(
  //   String pageUrl,
  //   List<Favicon>? favicons,
  //   Uint8List fallback,
  // ) async {
  //   final uri = Uri.tryParse(pageUrl);
  //   if (uri == null) return fallback;

  //   final host = '${uri.scheme}://${uri.host}';

  //   // build candidate urls — ordered best to worst
  //   final candidates = <String>[];

  //   // 1. from getFavicons() — filter and sort by size descending
  //   if (favicons != null && favicons.isNotEmpty) {
  //     final sorted = [...favicons]..sort((a, b) {
  //         final aSize = a.width ?? 0;
  //         final bSize = b.width ?? 0;
  //         return bSize.compareTo(aSize);
  //       });
  //     for (final f in sorted) {
  //       final u = f.url.toString();
  //       if (u.isNotEmpty) candidates.add(u);
  //     }
  //   }

  //   // 2. well-known direct paths as fallback
  //   candidates.addAll([
  //     '$host/favicon.ico',
  //     '$host/favicon.png',
  //     '$host/favicon.jpg',
  //     '$host/favicon.jpeg',
  //     '$host/favicon.svg',
  //     '$host/favicon.webp',
  //     '$host/favicon.gif',
  //     '$host/apple-touch-icon.png',
  //     '$host/apple-touch-icon.jpg',
  //     '$host/apple-touch-icon-precomposed.png',
  //     '$host/icon.png',
  //     '$host/icon.jpg',
  //     '$host/logo.png',
  //     '$host/logo.jpg',
  //   ]);

  //   // 3. google favicon service as last resort
  //   candidates.add('https://www.google.com/s2/favicons?domain=$host&sz=64');

  //   // try each candidate
  //   for (final url in candidates) {
  //     try {
  //       final response = await http.get(
  //         Uri.parse(url),
  //         headers: {'User-Agent': 'Mozilla/5.0'},
  //       ).timeout(const Duration(seconds: 4));

  //       if (response.statusCode == 200 && response.bodyBytes.length > 100) {
  //         return response.bodyBytes;
  //       }
  //     } catch (_) {
  //       continue;
  //     }
  //   }

  //   return fallback;
  // }

  Future<Uint8List?> saveScreenshot(InAppWebViewController controller) async {
    try {
      return await controller.takeScreenshot();
    } catch (e) {
// debugPrint('⚠️ Screenshot failed: $e');

      return null;
    }
  }

// ===== STEP 1: State class, next to your other variables =====
  bool mainLoading = false; // true only while the MAIN page is loading

  // // ── Progress — single system ─────────────────────────────────────────
  // double _targetProgress = 0.0;
  // String? _lastCommittedProgressUrl = '';

  // Timer? _progressTimer;
  // DateTime? _lastProgressIncreaseAt;
  // double _lastKnownProgress = 0.0;

  // void _updateProgress(double newTarget) {
  //   _targetProgress = newTarget;

  //   // Track stall based on whether progress is actually moving, not wall clock alone
  //   if (newTarget > _lastKnownProgress) {
  //     _lastKnownProgress = newTarget;
  //     _lastProgressIncreaseAt = DateTime.now();
  //   }

  //   // Only START the ticker if it isn't already running
  //   if (_progressTimer == null || !_progressTimer!.isActive) {
  //     _startProgressTicker();
  //   }
  // }

  // void _startProgressTicker() {
  //   if (achilles.currentUrl.value == '') return;

  //   _lastProgressIncreaseAt ??= DateTime.now();

  //   _progressTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
  //     if (!mounted) {
  //       timer.cancel();
  //       return;
  //     }

  //     final sinceLastIncrease = _lastProgressIncreaseAt == null
  //         ? Duration.zero
  //         : DateTime.now().difference(_lastProgressIncreaseAt!);
  //     final stalledTooLong = sinceLastIncrease > const Duration(seconds: 3);

  //     // On stall, force target to complete instead of freezing mid-way
  //     if (stalledTooLong && _targetProgress < 1.0) {
  //       _targetProgress = 1.0;
  //     }

  //     if (_displayProgress < _targetProgress) {
  //       final diff = _targetProgress - _displayProgress;
  //       final step = diff > 0.2 ? 0.018 : 0.006;
  //       setState(() {
  //         _displayProgress =
  //             (_displayProgress + step).clamp(0.0, _targetProgress);
  //       });
  //     }

  //     if (_displayProgress >= 1.0) {
  //       timer.cancel();
  //       Future.delayed(const Duration(milliseconds: 300), () {
  //         if (mounted) {
  //           setState(() {
  //             _displayProgress = 0.0;
  //             _targetProgress = 0.0;
  //             _lastKnownProgress = 0.0;
  //             _lastProgressIncreaseAt = null;
  //           });
  //         }
  //       });
  //     }
  //   });
  // }

  PullToRefreshController? pullToRefreshController;
  final TextEditingController nameController = TextEditingController();
  bool focusforbrowserfield = true;

  bool emptyloadworkfast = false;
  bool rtl = false;
  bool uicokmdn = false;
  String websiteInfo = "Website details will appear here";

// Replace websiteInfo string with this structured model
  Timer? _scrollDebounce;
  String? initialDomain;
  bool showdeleteall = false;
  bool idson = false;
  bool aboutblank = true;
  bool ess = false;
  bool connectionsecure = false;
  bool sitessl = false;
  bool isSavePassword = false;
  var delcount = 1;

  // ── Init ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    Timer? _scrollDebounce; // Add to class variables
    shieldSettings.addListener(_onShieldChanged);
    _init();
    WidgetsBinding.instance.addObserver(this);

    findInteractionController = FindInteractionController(
      onFindResultReceived:
          (controller, activeMatchOrdinal, numberOfMatches, isDoneCounting) {
        if (isDoneCounting) {
          if (mounted)
            setState(() {
              textFound = numberOfMatches > 0
                  ? '${activeMatchOrdinal + 1} of $numberOfMatches'
                  : '';
            });
        }
      },
    );

    pullToRefreshController = PullToRefreshController(
      settings: PullToRefreshSettings(
        color: const Color.fromARGB(255, 255, 83, 26),
      ),
      onRefresh: () async {
        shieldSettings.trace('PullToRefresh');

        changetextval = true;
        final c0 = myController;
        if (c0 != null) await achilles.applyUserScripts(c0);

        if (_pullToRefreshDisposed) return;
        // _startProgressTicker();
        if (mounted) setState(() => ismainframeloading = true);

        final controller =
            shieldSettings.getController(int.parse(widget.permanentTabKey));
        if (controller != null) {
          await controller.reload();
        }

        if (_pullToRefreshDisposed) return;
        pullToRefreshController?.endRefreshing();
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeEverything();
    });

    // tabs
    _tabs.add(PesumsTab(id: UniqueKey().toString(), url: ''));
    _lastGoodBar = textEditingController.text;
    textEditingController.addListener(_guardBar);
  }

  void _onShieldChanged() {
    shieldSettings.getMaxLength();
    if (achilles.isswitchtab.value == false) {
      // shieldSettings.getId();
    }
  }
// in achilles or shieldSettings

// ── state fields ──────────────────────────────────────────────
  double _lastScrollY = 0;
  bool? _pendingShow;
  Timer? _commitTimer;
  DateTime _lastFlipTime = DateTime.fromMillisecondsSinceEpoch(0);

  static const double _topEscapeY = 60; // always show near top
  static const double _directionEpsilon = 4; // true noise only, not real intent
  static const Duration _commitDelay = Duration(seconds: 1);
  static const Duration _minFlipGap = Duration(milliseconds: 1);

// ── scroll handler ────────────────────────────────────────────

  DateTime? _ignoreScrollUntil;

  void _onWebViewScroll(InAppWebViewController controller, int x, int y) {
    shieldSettings.search = true;
    focusNode.unfocus();
    if (y <= 200) {
// debugPrint('y6666666666666666 $y');

      if (mounted)
        setState(() {
          searchbar = true;
        });
    }
    if (!mounted) return;

    if (_ignoreScrollUntil != null &&
        DateTime.now().isBefore(_ignoreScrollUntil!)) {
      _lastScrollY = y.toDouble();
      return;
    }

    final currentY = y.toDouble();
    final delta = currentY - _lastScrollY;
    _lastScrollY = currentY;

    if (currentY <= _topEscapeY) {
      _commitTimer?.cancel();
      _pendingShow = true;
      _ignoreScrollUntil =
          DateTime.now().add(const Duration(milliseconds: 350));
      _applySearchbarState(true);
      return;
    }

    if (delta.abs() < _directionEpsilon) return;

    final desiredShow = delta < 0;

    if (_pendingShow != desiredShow) {
      _pendingShow = desiredShow;
      _commitTimer?.cancel();
      _commitTimer = Timer(_commitDelay, () {
        if (!mounted || _pendingShow == null) return;
        _ignoreScrollUntil =
            DateTime.now().add(const Duration(milliseconds: 350));
        _applySearchbarState(_pendingShow!);
      });
    }
  }

// ── shared redirect-guard state ──────────────────────────────────────
  bool _externalRedirectGateClosed = false;
  String? _lastExternalUrl;
  DateTime? _lastExternalTime;
  final List<DateTime> _autoRedirectHits = [];

  static const int _maxAutoHitsInWindow = 2;
  static const Duration _autoWindow = Duration(seconds: 6);

  /// Call this from wherever a genuinely fresh navigation begins
  /// (e.g. loadUrl() when the user types a URL, or addTab()).
  void _resetRedirectGuard() {
    _externalRedirectGateClosed = false;
    _autoRedirectHits.clear();
    _lastExternalUrl = null;
    _lastExternalTime = null;
  }

  bool _isDuplicate(String url) {
    final now = DateTime.now();
    final dup = _lastExternalUrl == url &&
        _lastExternalTime != null &&
        now.difference(_lastExternalTime!) < const Duration(seconds: 2);
    _lastExternalUrl = url;
    _lastExternalTime = now;
    return dup;
  }

  /// fromClick=true → real human tap, ALWAYS show the dialog, never freezes.
  /// fromClick=false → script/programmatic redirect, subject to the breaker.
  void _handleExternalScheme(String url, bool fromClick) {
    if (!mounted) return;

    if (fromClick) {
      final t = DateTime.now();
      if (_lastExternalTime != null &&
          t.difference(_lastExternalTime!) < const Duration(seconds: 1)) {
        return; // a page can't stack dialogs
      }
      _lastExternalTime = t;
      openLINK(url);
      return;
    }

    if (_externalRedirectGateClosed) return; // frozen — swallow silently
    if (_isDuplicate(url)) return;

    final now = DateTime.now();
    _autoRedirectHits.removeWhere((t) => now.difference(t) > _autoWindow);
    _autoRedirectHits.add(now);

    if (_autoRedirectHits.length > _maxAutoHitsInWindow) {
      _externalRedirectGateClosed = true; // frozen until _resetRedirectGuard()
      return; // no dialog on the trip itself — it already showed once below threshold
    }

    openLINK(url); // first/second auto-detected redirect — show the dialog
  }

// ── apply state, with reschedule instead of drop ─────────────
  void _applySearchbarState(bool show) {
    if (!mounted || searchbar == show) return;

    final now = DateTime.now();
    final sinceLastFlip = now.difference(_lastFlipTime);

    if (sinceLastFlip < _minFlipGap) {
      // Too soon after the last flip — don't drop the request, reschedule it.
      // This is what guarantees we can never get permanently stuck: every
      // pending intent eventually gets applied once the cooldown clears.
      _commitTimer?.cancel();
      _commitTimer = Timer(_minFlipGap - sinceLastFlip, () {
        if (mounted && _pendingShow != null)
          _applySearchbarState(_pendingShow!);
      });
      return;
    }

    _lastFlipTime = now;
    if (mounted) setState(() => searchbar = show);
  }

  List<String> userTldsFromDb = [".org"];

  Future<void> _openNewTab(String url) async {
    if (url == "") return;
    focusNode.unfocus();

    final int fromTabId = shieldSettings.cl.value; // capture BEFORE switching

    if (mounted)
      setState(() {
        shieldSettings.userissearching = false;
        achilles.callbacks.value = true;
        searchbar = true;
        opentabscounter++;
        newtabopenornotqm = true;
        newtaboauipt = false;
      });

    await achilles.loadSettings();

    if (url.isNotEmpty &&
        !url.startsWith('data:') &&
        !url.startsWith('blob:')) {
      final newId = await tabsGETXC.openTAB(url);
      if (!mounted) return;

      PopupTabStack.previousTabOf[newId] = fromTabId; // 🔑 record link

      textEditingController.text = url;

      shieldSettings.search = true;
      achilles.about_blank = false;

      final newCtrl = await _waitForNewTabController(newId);
      if (newCtrl != null) {
        await shieldSettings.loadUrl(url, newCtrl);
      }
    }
  }

  Future<void> _openPopupTab(int? windowId) async {
    if (windowId == null) return;
    focusNode.unfocus();

    final int fromTabId = shieldSettings.cl.value;

    if (mounted)
      setState(() {
        shieldSettings.userissearching = false;
        achilles.callbacks.value = true;
        searchbar = true;
        opentabscounter++;
        newtabopenornotqm = true;
        newtaboauipt = false;
      });

    await achilles.loadSettings();

    PopupTabStack.pendingWindowId =
        windowId; // must be set BEFORE the tab builds
    final newId = await tabsGETXC.openTAB('about:blank');
    if (!mounted) return;

    PopupTabStack.windowIdOfTab[newId.toString()] = windowId;
    PopupTabStack.pendingWindowId = null;
    PopupTabStack.previousTabOf[newId] = fromTabId;

    shieldSettings.search = true;
    achilles.about_blank = false;
  }

  void _switchToTab(int tabId) {
    shieldSettings.cl.value = tabId;
  }

  Future<InAppWebViewController?> _waitForNewTabController(int tabId,
      {int retries = 100}) async {
    for (int i = 0; i < retries; i++) {
      final ctrl = shieldSettings.getController(tabId);
      if (ctrl != null) return ctrl;
      await Future.delayed(const Duration(milliseconds: 50));
    }
    return null;
  }

  Future<void> _initializeEverything() async {
    try {
      _tRexCss = await InAppWebViewController.tRexRunnerCss;
      _tRexHtml = await InAppWebViewController.tRexRunnerHtml;

      await Future.wait<void>([
        siteSettings.loadSitesSettings(),
        shieldSettings.getRecentSearchData(),
        shieldSettings.languageManager.loadLanguage(),
      ]);

      achilles.loadedKeys.add(int.parse(widget.permanentTabKey));

      shieldSettings.freshstart = false;
      shieldSettings.loadpagenow = true;

      if (mounted) {
        setState(() {
          _buildComplete = true;
        });
      }
    } catch (e, st) {
      debugPrint("_initializeEverything failed: $e\n$st");
    }
  }

  Future<void> ispagenotaboutblankoritis(
      InAppWebViewController controller) async {
    final currentUrl = (await controller.getUrl())?.toString();
    if (mounted) {
      setState(() {
        aboutblank = currentUrl == "about:blank";
        FocusScope.of(context).unfocus();
      });
    }
  }

  String _extractHost(String url) {
    try {
      return Uri.parse(url).host;
    } catch (_) {
      return url;
    }
  }

  bool recentSEARCH_TAP = false;

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (achilles.currentUrl.value.isEmpty ||
        achilles.currentUrl.value == null) {
      return;
    }
    if (!mounted) return;
    final view = View.of(context);

    if (kDebugMode) {
// debugPrint('didChangeMetrics ${view.viewInsets.bottom}');
    }

    final double bottomInset = view.viewInsets.bottom;
    final bool isVisible = bottomInset > 100.0;

    if (!isVisible) {
      setState(() {
        shieldSettings.userissearching = false;
      });
      return;
    }
  }

  // void didChangeMetrics() {
  //   super.didChangeMetrics();
  //   if (!mounted) return;
  //   final view = View.of(context);

  //
// debugPrint('didChangeMetrics ${view.viewInsets.bottom}');

  //   final double bottomInset = view.viewInsets.bottom;
  //   final bool isVisible = bottomInset > 100.0;

  //   if (isVisible) {

  //     return;
  //   } else {
  //     if (achilles.currentUrl.value != '') {
  //       focusNode.unfocus();

  //       setState(() {
  //         changetextval = true;
  //         shieldSettings.search = true;
  //         shieldSettings.userissearching = false;
  //       });
  //       return;
  //     } else {
  //       if (textEditingController.text.isEmpty) {

  //         focusNode.requestFocus();
  //       }
  //     }
  //   }

  //   // if (!_hasEverShownKeyboard) return;

  //   // if (!isVisible && _previousKeyboardVisible) {
  //   //   _previousKeyboardVisible = false;
  //   //   _keyboardDismissDebounce?.cancel();
  //   //   _keyboardDismissDebounce = Timer(const Duration(milliseconds: 250), () {
  //   //     if (!mounted) return;
  //   //     // Re-check TWICE with a small gap — require the low reading to be
  //   //     // consistent, not just a one-off snapshot 250ms later.
  //   //     final firstCheck = View.of(context).viewInsets.bottom;
  //   //     if (firstCheck > 100.0) return; // keyboard came back — false alarm
  //   //     Future.delayed(const Duration(milliseconds: 80), () {
  //   //       if (!mounted) return;
  //   //       final secondCheck = View.of(context).viewInsets.bottom;
  //   //       if (secondCheck <= 100.0) {
  //   //           setState(() {
  //   //   changetextval = true;
  //   //   shieldSettings.search = true;
  //   //   shieldSettings.userissearching = false;
  //   // });
  //   //       }
  //   //     });
  //   //   });
  //   // }
  // }

  void _onFocusChange() {
    if (!focusNode.hasFocus) {
// debugPrint('NOO FOCXUS');

      _handleKeyboardDismissed();
    }
  }

  void _handleKeyboardDismissed() {
    if (achilles.currentUrl.value != '') {
      setState(() {
        changetextval = true;
        shieldSettings.search = true;
        shieldSettings.userissearching = false;
      });
    }
  }

  @override
  bool get wantKeepAlive => true;

  bool containsJewishLanguage(String text) {
    if (text.isEmpty) return false;

// debugPrint('CHECK: ${text.runes.map((r) => r.toRadixString(16)).toList()}');

    return RegExp(r'[\u0590-\u05FF\uFB1D-\uFB4F]').hasMatch(text);
  }

  bool isRTL(String text) {
    if (text.isEmpty) return false;
    final trimmed = text.trimLeft();
    if (trimmed.isEmpty) return false;
    final firstChar = trimmed.characters.first;
    if (RegExp(r'^[0-9\u0660-\u0669\u06F0-\u06F9]$').hasMatch(firstChar))
      return false;
    return RegExp(r'['
            r'\u0600-\u06FF\u0700-\u074F\u0750-\u077F\u0780-\u07BF'
            r'\u07C0-\u07FF\u0840-\u085F\u08A0-\u08FF\uFB1D-\uFB4F'
            r'\uFB50-\uFDFF\uFE70-\uFEFF\u0590-\u05FF'
            r']')
        .hasMatch(firstChar);
  }

  void checkRTL() {
    final newRtl = isRTL(textEditingController.text);
    if (newRtl == rtl) return;

    if (!mounted) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => rtl = newRtl);
      }
    });
  }

  Future<String> getIpAddress(String host) async {
    try {
      final addresses = await io.InternetAddress.lookup(host);
      return addresses.isNotEmpty ? addresses.first.address : "IP not resolved";
    } catch (e) {
      return "Error resolving IP: $e";
    }
  }

  Future<String> getCertificateDetails(
      String host, String requestedDomain) async {
    try {
      final result = await compute(
        (args) => _fetchCertificateDetails(args[0], args[1]),
        [host, requestedDomain],
      );

      // ✅ handle state on main thread after compute returns
      if (result == 'NO_CERT' || result.startsWith('Error')) {
        if (mounted)
          setState(() {
            sitessl = false;
            achilles.certInvalid = true;
          });
      }

      return result;
    } catch (e) {
      if (mounted)
        setState(() {
          achilles.certInvalid = true;
        });
      return "Error fetching certificate: $e";
    }
  }

// ✅ pure function — no setState, no Flutter, just returns data
  static Future<String> _fetchCertificateDetails(
      String host, String requestedDomain) async {
    try {
      final socket = await io.SecureSocket.connect(host, 443,
          timeout: const Duration(seconds: 4));
      io.X509Certificate? certificate = socket.peerCertificate;
      await socket.close();

      if (certificate == null) {
        return 'NO_CERT'; // ✅ signal via return value not setState
      }

      final certDer = certificate.der;
      final sans = _extractSANs(certDer);
      final sanString =
          sans.isNotEmpty ? '\n\nSAN Domains:\n${sans.join('\n')}' : '';

      return "\nSubject: ${certificate.subject}\n\nIssuer: ${certificate.issuer}\n\nSerial Number: ${_extractSerialNumber(certDer)}\n\nValid From: ${certificate.startValidity}\nValid Until: ${certificate.endValidity}\n\nPublic Key SHA-256:\n${_getSha256FingerdebugPrint(certDer)}\n\nSHA-1 Fingerprint:\n${_getSha1FingerdebugPrint(certDer)}$sanString";
    } catch (e) {
      return "Error processing certificate: $e";
    }
  }

  static List<String> _extractSANs(List<int> der) {
    try {
      final sanOid = [0x55, 0x1d, 0x11];
      final bytes = der;

      for (int i = 0; i < bytes.length - 4; i++) {
        // Find SAN OID
        if (bytes[i] == sanOid[0] &&
            bytes[i + 1] == sanOid[1] &&
            bytes[i + 2] == sanOid[2]) {
          final sans = <String>[];
          int j = i + 3;

          // Skip past: possible boolean (critical flag), then OCTET STRING wrapper
          // Skip boolean if present: 01 01 xx
          if (j < bytes.length && bytes[j] == 0x01) j += 3;

          // Expect OCTET STRING: 04 len
          if (j < bytes.length && bytes[j] == 0x04) {
            j++; // skip 0x04 tag
            // Read length (may be multi-byte)
            j += _skipLength(bytes, j);
          }

          // Now expect SEQUENCE: 30 len
          if (j < bytes.length && bytes[j] == 0x30) {
            j++; // skip SEQUENCE tag
            j += _skipLength(bytes, j);
          }

          // Now parse DNS entries: tag 0x82 = dNSName
          while (j < bytes.length - 1) {
            if (bytes[j] == 0x82) {
              j++; // skip tag
              int nameLen = bytes[j];
              j++; // skip length byte
              if (j + nameLen <= bytes.length) {
                final name =
                    String.fromCharCodes(bytes.sublist(j, j + nameLen));
                if (name.contains('.')) sans.add(name);
                j += nameLen;
              } else {
                break;
              }
            } else if (bytes[j] == 0x87) {
              // IP address entry — skip it
              j++;
              int len = bytes[j];
              j += 1 + len;
            } else {
              // Unknown tag — stop parsing this extension
              break;
            }
          }

          return sans;
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

// Returns how many bytes the length field occupied, AND advances past it
  static int _skipLength(List<int> bytes, int pos) {
    if (bytes[pos] < 0x80) return 1; // short form
    int numBytes = bytes[pos] & 0x7F;
    return 1 + numBytes; // skip the length bytes themselves
  }

  static String _extractSerialNumber(Uint8List derBytes) =>
      base64Encode(derBytes.sublist(10, 20));

  static String _getSha256FingerdebugPrint(Uint8List derBytes) => sha256
      .convert(derBytes)
      .bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join(':')
      .toUpperCase();

  static String _getSha1FingerdebugPrint(Uint8List derBytes) => sha1
      .convert(derBytes)
      .bytes
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join(':')
      .toUpperCase();

  bool isEnglishOrSymbols(String input) =>
      RegExp(r'^[\x20-\x7E]+$').hasMatch(input);

  Future<void> fullWebViewReset(InAppWebViewController controller) async {
    await controller.clearCache();
    await controller.evaluateJavascript(source: '''
      try {
        localStorage.clear();
        sessionStorage.clear();
        if (window.caches && caches.keys) {
          caches.keys().then(function(names) {
            for (let name of names) caches.delete(name);
          });
        }
      } catch (e) {}
    ''');
    await CookieManager.instance().deleteAllCookies();
  }

  // ── Build ─────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Center(
      child: PopScope(
        canPop: false,
        onPopInvoked: (didPop) async {
          if (didPop) return;
          await _handlePop();
        },
        child: GestureDetector(
          child: Container(
            color: Colors.transparent,
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              backgroundColor: Colors.white.pt,
              appBar: searchbar
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(56),
                      child: UnconstrainedBox(
                        alignment: Alignment.topCenter,
                        clipBehavior: Clip.none,
                        constrainedAxis: Axis.horizontal,
                        child: _buildSearchAppBar(),
                      ),
                    )
                  : AppBar(toolbarHeight: 0),
              body: Center(
                child: Stack(children: [
                  Visibility(
                    visible: false,
                    child: Row(
                      children: [
                        TextField(
                          controller: shieldSettings.passwordController,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        TextField(
                          controller: shieldSettings.emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                    ),
                  ),
                  pesumsWebView(),

// recent searches: exists only when there is something to show
                  if (pas.recentsearch &&
                      shieldSettings.userissearching == true)
                    Container(
                      color: Colors.transparent,
                      child: _buildRecentSearches(),
                    ),

// find bar: last, so it sits on top
                  Obx(() => shieldSettings.findinpage.value
                      ? Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: _buildFindInPage(),
                        )
                      : const SizedBox.shrink()),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _fixUrlSpacing(String value) {
    final collapsed = value
        .replaceAll(' . ', '.')
        .replaceAll('. ', '.')
        .replaceAll(' .', '.');

    if (collapsed != value) {
      final ctrl = textEditingController;
      ctrl.value = ctrl.value.copyWith(
        text: collapsed,
        selection: TextSelection.collapsed(offset: collapsed.length),
        composing: TextRange.empty,
      );
    }
  }

  final Map<String, String> _urlTrackerMap = {
    'last': '',
    'current': '',
  };

  void _updateUrlTracker(String newUrl) {
    _urlTrackerMap['last'] = _urlTrackerMap['current'] ?? '';
    _urlTrackerMap['current'] = newUrl;
    if (_urlTrackerMap.length > 2) {
      final extraKeys = _urlTrackerMap.keys
          .where((k) => k != 'last' && k != 'current')
          .toList();
      for (final k in extraKeys) {
        _urlTrackerMap.remove(k);
      }
    }
  }

  Future<void> openIntentUrl(String url) async {
    if (!url.startsWith('intent://')) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      return;
    }

    final int hashIndex = url.indexOf('#Intent;');
    if (hashIndex < 0) throw 'bad intent link';
    final String body = url.substring('intent://'.length, hashIndex);
    final String extras = url.substring(hashIndex + '#Intent;'.length);

    String? scheme;
    String? package;
    String? action;
    String? fallback;

    for (final String part in extras.split(';')) {
      final int eq = part.indexOf('=');
      if (eq == -1) continue;
      final String key = part.substring(0, eq);
      final String value = part.substring(eq + 1);
      if (key == 'scheme') scheme = value;
      if (key == 'package') package = value;
      if (key == 'action') action = value;
      if (key == 'S.browser_fallback_url') {
        try {
          fallback = Uri.decodeFull(value);
        } catch (_) {}
      }
    }

    // A web page may only ask to VIEW something.
    if (action != null && action != 'android.intent.action.VIEW') {
      throw 'blocked intent action';
    }
    if (package != null && !RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(package)) {
      throw 'bad package name';
    }
    final sc = (scheme ?? 'https').toLowerCase();
    if (!RegExp(r'^[a-z][a-z0-9+.\-]*$').hasMatch(sc) ||
        const {'javascript', 'file', 'content', 'data'}.contains(sc)) {
      throw 'bad scheme';
    }
    if (fallback != null && !fallback.startsWith('https://')) fallback = null;

    try {
      await AndroidIntent(
        action: 'action_view',
        data: '$sc://$body',
        package: package,
      ).launch();
    } catch (_) {
      if (fallback != null) {
        await launchUrl(Uri.parse(fallback),
            mode: LaunchMode.externalApplication);
      } else {
        rethrow;
      }
    }
  }

  void openLINK(String url) {
    if (url.startsWith('intent://') ||
        url.startsWith('wtai://') ||
        url.startsWith('market://') ||
        url.startsWith('sms://') ||
        url.startsWith('sms:') ||
        url.startsWith('tel://') ||
        url.startsWith('tel:') ||
        url.startsWith('mailto:') ||
        url.startsWith('whatsapp://') ||
        url.startsWith('tg://') || // Telegram
        url.startsWith('fb://') || // Facebook
        url.startsWith('fbmessenger://') || // Facebook Messenger
        url.startsWith('instagram://') || // Instagram
        url.startsWith('twitter://') || // Twitter/X
        url.startsWith('x://') || // X app
        url.startsWith('snapchat://') || // Snapchat
        url.startsWith('youtube://') || // YouTube
        url.startsWith('vnd.youtube://') || // YouTube alternate
        url.startsWith('spotify://') || // Spotify
        url.startsWith('maps://') || // Apple Maps (iOS)
        url.startsWith('geo:') || // Android Maps geo intent
        url.startsWith('comgooglemaps://') || // Google Maps
        url.startsWith('market:') || // Play Store alternate
        url.startsWith('play:') || // Play Store
        url.startsWith('googlechrome://') || // Chrome
        url.startsWith('firefox://') || // Firefox
        url.startsWith('facetime://') || // FaceTime
        url.startsWith('facetime-audio://') || // FaceTime Audio
        url.startsWith('skype:') || // Skype
        url.startsWith('viber://') || // Viber
        url.startsWith('line://') || // LINE
        url.startsWith('wechat://') || // WeChat
        url.startsWith('kakaolink://') || // KakaoTalk
        url.startsWith('bitcoincash:') || // Bitcoin Cash
        url.startsWith('bitcoin:') || // Bitcoin
        url.startsWith('ethereum:') || // Ethereum
        url.startsWith('upi://') || // UPI payments (India/Pakistan)
        url.startsWith('paytm://') || // Paytm
        url.startsWith('phonepe://') || // PhonePe
        url.startsWith('gpay://') || // Google Pay
        url.startsWith('zoommtg://') || // Zoom
        url.startsWith('zoomus://') || // Zoom alternate
        url.startsWith('msteams://') || // Microsoft Teams
        url.startsWith('slack://')) {
      showDialog(
        context: context,
        barrierColor: const Color.fromARGB(47, 123, 123, 123),
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: const Color.fromARGB(255, 253, 253, 253).pt,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon + Title row
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 255, 205, 24),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            width: 0.4,
                            color: Color.fromARGB(255, 255, 255, 255).pt,
                          )),
                      child: Icon(
                        Icons.question_mark_rounded,
                        color: Color.fromARGB(255, 255, 255, 255).pt,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Open in App?',
                      style: TextStyle(
                        color: Color.fromARGB(255, 60, 60, 60).pt,
                        fontSize: 15,
                        fontFamily: 'OCRF',
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Message
                SelectableText(
                  url,
                  minLines: 1,
                  maxLines: 3,
                  style: TextStyle(
                    color: Color.fromARGB(255, 255, 26, 26),
                    fontSize: 13,
                    overflow: TextOverflow.ellipsis,
                    height: 1.5,
                    fontFamily: 'OCRF',
                  ),
                ),
                Text(
                  'This link wants to open an external app on your device.',
                  style: TextStyle(
                    color: Color.fromARGB(255, 79, 79, 79).pt,
                    fontSize: 13,
                    height: 1.5,
                    fontFamily: 'OCRF',
                  ),
                ),
                const SizedBox(height: 20),
                // Divider
                Container(
                  height: 1,
                  color: const Color.fromARGB(255, 191, 191, 191).pt,
                ),
                const SizedBox(height: 12),
                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                              color:
                                  const Color.fromARGB(255, 255, 255, 255).pt,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                width: 1,
                                color: Color.fromARGB(255, 39, 39, 39).pt,
                              )),
                          alignment: Alignment.center,
                          child: const Text(
                            'Stay',
                            style: TextStyle(
                              color: Color.fromARGB(255, 57, 133, 255),
                              fontSize: 13,
                              fontFamily: 'OCRF',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          Navigator.pop(ctx);
                          try {
                            await openIntentUrl(url);
                          } catch (_) {
                            Fluttertoast.showToast(
                                msg:
                                    'Something Is Wrong\nCan\'t Open That App');
                          }
                        },
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 37, 124, 255),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF3A3A3A).pt,
                              width: 1,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Open App',
                            style: TextStyle(
                              color: Color.fromARGB(255, 255, 255, 255).pt,
                              fontSize: 13,
                              fontFamily: 'OCRF',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  bool textwaschanged = true;

  // ── Block milestone toasts ──
  // int? _lastMilestone; // null until the first call

  // static const Map<int, String> _milestones = {
  //   100: '100 blocked! The trackers are crying',
  //   200: '200 blocked! They never saw you coming',
  //   300: '300 blocked! This is Sparta... for ads',
  //   400: '400 blocked! Even your data is smiling',
  //   500: '500 blocked! Half a thousand ads said goodbye',
  //   600: '600 blocked! The ad guys are updating their resumes',
  //   700: '700 blocked! Lucky number 7... unlucky for trackers',
  //   800: '800 blocked! Your browser is on a diet: zero junk',
  //   900: '900 blocked! One more and it gets serious',
  //   1000: '1000 blocked! LEGEND status unlocked',
  //   2000: '2000 blocked! Advertisers have filed a complaint',
  //   3000: '3000 blocked! At this point it is personal',
  //   4000: '4000 blocked! Even the trackers respect you now',
  //   5000: '5000 blocked! You are a privacy ninja',
  //   6000: '6000 blocked! The internet is a cleaner place thanks to you',
  //   7000: '7000 blocked! They are sending ads by pigeon now',
  //   8000: '8000 blocked! Your browser is basically a bodyguard',
  //   9000: '9000 blocked! It is over 9000!',
  // };

  // // ── Milestone cards: show current, re-check, show again if it rose ──
  // int _latestCount = 0;
  // bool _milestoneBusy =
  //     false; // true while the loop is waiting or a card is showing

  // // Highest milestone reached. Above 9000 it steps every 1000.
  // int _milestoneFor(int count) {
  //   if (count >= 10000) return (count ~/ 1000) * 1000;
  //   int best = 0;
  //   for (final m in _milestones.keys) {
  //     if (m <= count && m > best) best = m;
  //   }
  //   return best;
  // }

  // void showBlockMilestone(int count) {
  //   _latestCount = count; // always keep the newest number (cheap)

  //   // Guard 1: the loop is already running, it will read _latestCount itself.
  //   if (_milestoneBusy) return;

  //   // Guard 2: fast exit. Next milestone is plain arithmetic, no loop, no map.
  //   // 0 -> 100, 100 -> 200 ... 900 -> 1000, 1000 -> 2000 ... 9000 -> 10000 ...
  //   final last = _lastMilestone;
  //   if (last != null) {
  //     final next = last < 1000 ? last + 100 : last + 1000;
  //     if (count >= last && count < next) return; // nothing new, stop here
  //   }

  //   // Only reached when a milestone was crossed, or on first call / reset.
  //   final current = _milestoneFor(count);

  //   // First call, or the count went down (reset): just remember, no card.
  //   if (last == null || current < last) {
  //     _lastMilestone = current;
  //     return;
  //   }

  //   if (current == last) return;

  //   _milestoneBusy = true;
  //   _runMilestoneLoop();
  // }

  // Future<void> _runMilestoneLoop() async {
  //   try {
  //     while (mounted) {
  //       // 1 second before every card (this is also the gap between cards)
  //       await Future.delayed(const Duration(seconds: 1));
  //       if (!mounted) return;

  //       final latest = _latestCount;
  //       final target = _milestoneFor(latest);
  //       final shown = _lastMilestone ?? 0;

  //       if (target < shown) {
  //         _lastMilestone = target; // count was reset
  //         return;
  //       }
  //       if (target == shown) return; // nothing new, loop ends

  //       _lastMilestone = target;
  //       await _showMilestoneCard(
  //           target, latest); // waits until the card is gone
  //     }
  //   } finally {
  //     _milestoneBusy = false;
  //   }
  // }

  // Future<void> _showMilestoneCard(int milestone, int count) async {
  //   final overlay = Overlay.maybeOf(context);
  //   if (overlay == null) return;

  //   // Use the real count in the text, so you see the true number
  //   final base = _milestones[milestone] ?? '$milestone blocked! Unstoppable 🚀';
  //   final msg = base.replaceFirst(RegExp(r'^\d+'), '$count');

  //   final visible = ValueNotifier<bool>(true);

  //   final entry = OverlayEntry(
  //     builder: (ctx) => Positioned.fill(
  //       child: IgnorePointer(
  //         child: Align(
  //           alignment: Alignment.bottomCenter,
  //           child: Padding(
  //             padding: const EdgeInsets.only(bottom: 90),
  //             child: ValueListenableBuilder<bool>(
  //               valueListenable: visible,
  //               builder: (ctx, show, _) {
  //                 return TweenAnimationBuilder<double>(
  //                   tween: Tween<double>(begin: 0.0, end: show ? 1.0 : 0.0),
  //                   duration: const Duration(milliseconds: 350),
  //                   curve: Curves.easeOutBack,
  //                   builder: (ctx, v, child) {
  //                     return Opacity(
  //                       opacity: v.clamp(0.0, 1.0),
  //                       child: Transform.scale(
  //                         scale: 0.85 + 0.15 * v,
  //                         child: child,
  //                       ),
  //                     );
  //                   },
  //                   child: TweenAnimationBuilder<double>(
  //                     tween: Tween<double>(begin: 0.0, end: 1.0),
  //                     duration: const Duration(milliseconds: 1200),
  //                     curve: Curves.easeOut,
  //                     builder: (ctx, t, _) {
  //                       return Material(
  //                         color: Colors.transparent,
  //                         child: Container(
  //                           constraints: const BoxConstraints(maxWidth: 320),
  //                           padding: const EdgeInsets.symmetric(
  //                               horizontal: 18, vertical: 12),
  //                           decoration: BoxDecoration(
  //                             color: Colors.white,
  //                             borderRadius: BorderRadius.circular(14),
  //                             border: Border.all(
  //                               width: 0.8,
  //                               color: Color.lerp(
  //                                   const Color(0xFFFFC107),
  //                                   const Color.fromARGB(255, 219, 219, 219),
  //                                   t)!,
  //                             ),
  //                             boxShadow: [
  //                               BoxShadow(
  //                                 color: const Color(0xFFFFC107)
  //                                     .withOpacity(0.45 * (1 - t)),
  //                                 blurRadius: 18,
  //                                 spreadRadius: 1,
  //                               ),
  //                               const BoxShadow(
  //                                 color: Color.fromARGB(40, 0, 0, 0),
  //                                 offset: Offset(0, 3),
  //                                 blurRadius: 8,
  //                               ),
  //                             ],
  //                           ),
  //                           child: Text(
  //                             msg,
  //                             textAlign: TextAlign.center,
  //                             style: const TextStyle(
  //                               fontFamily: 'BBQ',
  //                               fontSize: 14,
  //                               letterSpacing: -2,
  //                               wordSpacing: 4,
  //                               color: Color.fromARGB(255, 30, 30, 30),
  //                               fontWeight: FontWeight.w600,
  //                             ),
  //                           ),
  //                         ),
  //                       );
  //                     },
  //                   ),
  //                 );
  //               },
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );

  //   overlay.insert(
  //       entry); // 1. Put the card on screen. It starts popping in right now.
  //   try {
  //     // 2. STAY TIME: how long the card stays before fading out.
  //     //    Bigger number = stays longer. (The pop-in animation happens inside
  //     //    this time, so 3000 means about 2.6 s fully visible.)
  //     await Future.delayed(const Duration(milliseconds: 3696));

  //     // 3. Tell the card to start fading out.
  //     visible.value = false;

  //     // 4. Wait for the fade-out to finish before removing the card.
  //     //    Keep this a bit bigger than the 350 ms fade animation.
  //     await Future.delayed(const Duration(milliseconds: 400));
  //   } finally {
  //     // 5. Always remove the card, even if something went wrong while waiting.
  //     try {
  //       entry.remove();
  //     } catch (_) {}
  //   }
  // }

  String rCLsresetTAB() {
    return """
""";
  }

  String rCLs(String host) {
    final safeHost = const HtmlEscape().convert(host);
    textEditingController.text = safeHost;

    return """<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
  html,body{height:100%;margin:0;background:#fff;color:#757575;}
  body{display:flex;align-items:center;justify-content:center;
       font-family:monospace;
       }
  .wrap{max-width:420px;padding:24px;box-sizing:border-box;width:100%;}
  .icon{display:block;width:72px;height:72px;margin:0 0 16px;}
  h2{margin:0 0 12px;font-size:20px;font-weight:600;color:#616161;}
  p{margin:0;font-size:15px;line-height:1.6;word-break:break-word;}
  .host{color:#FF6D00;font-weight:600;font-family:'Courier New',Courier,monospace;}
</style>
</head>
<body>
  <div class="wrap">
    <svg class="icon" viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg" fill="none" stroke="#9E9E9E" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">
      <path d="M14 6h24l12 12v36a4 4 0 0 1-4 4H14a4 4 0 0 1-4-4V10a4 4 0 0 1 4-4z"/>
      <path d="M38 6v12h12"/>
      <path d="M18 28h20M18 36h12"/>
      <circle cx="46" cy="46" r="11" fill="#FF6D00" stroke="#fff" stroke-width="3"/>
      <path d="M46 40v7" stroke="#fff"/>
      <circle cx="46" cy="52" r="0.5" fill="#fff" stroke="#fff" stroke-width="2.5"/>
    </svg>
    <h2>Can't load page</h2>
    <p>Really can't load <span class="host">$safeHost</span> right now.</p>
  </div>
</body>
</html>""";
  }

  // ── AppBar ────────────────────────────────────────────────────────────
  AppBar _buildSearchAppBar() {
    return AppBar(
      clipBehavior: Clip.none,
      shadowColor: Colors.transparent,
      backgroundColor: Colors.white.pt,
      foregroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
      surfaceTintColor: const Color.fromRGBO(255, 255, 255, 0).pt,
      toolbarHeight: 56,
      toolbarOpacity: 0,
      automaticallyImplyLeading: true,
      actions: [
        Transform.translate(
          filterQuality: FilterQuality.high,
          offset: pas.tabs == true ? const Offset(33, 0) : const Offset(93, 0),
          child: Container(
            color: const Color(0x00FF3434),
            width: textEditingController.text.isEmpty || shieldSettings.search
                ? 47
                : 96,
            child: Transform.translate(
              filterQuality: FilterQuality.high,
              offset: const Offset(15, 0),
              child: Row(
                children: [
                  textEditingController.text.isEmpty || shieldSettings.search
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                          child: Container(
                            color: const Color.from(
                                alpha: 0, red: 1, green: 1, blue: 1),
                            child: IconButton(
                              color: const Color.fromARGB(0, 250, 250, 250).pt,
                              onPressed: () {
                                textEditingController.clear();
                                textEditingController.text = '';
                                setState(() {
                                  changetextval = true;
                                  textwaschanged = true;
                                  pesumsBrowserDailogs.changiNGsearCHenginES =
                                      false;
                                });
                              },
                              icon: SvgPicture.asset('img/3.svg',
                                  height: 20,
                                  color: const Color(0xFF6F6F6F).pt),
                            ),
                          ),
                        ),
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Transform.translate(
                      filterQuality: FilterQuality.high,
                      offset: const Offset(-11, 0),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                        child: achilles.pesumsSHIELD == true
                            ? GestureDetector(
                                onTap: achilles.currentUrl.value.isEmpty ||
                                        achilles.currentUrl.value
                                            .startsWith('file:///') ||
                                        achilles.currentUrl.value
                                            .startsWith('content://') ||
                                        achilles.currentUrl.value == ''
                                    ? null
                                    : () async {
                                        final currentUrl =
                                            (await myController?.getUrl())
                                                ?.toString();

                                        if (currentUrl.toString().isNotEmpty ||
                                            currentUrl != null) {
                                          achilles.showAdsBlocking(
                                            myController,
                                            int.parse(widget.permanentTabKey),
                                            context,
                                            setState,
                                          );
                                        }
                                      },
                                child: Obx(() {
                                  final count = achilles
                                      .getBlockCountRx(
                                          int.parse(widget.permanentTabKey))
                                      .value;
                                  // showBlockMilestone(count);
                                  return CircleAvatar(
                                    backgroundColor: Colors.transparent,
                                    foregroundColor: Colors.transparent,
                                    backgroundImage:
                                        AssetImage('img/pfi_dark.png'),
                                    radius: 16,
                                    child: count <= 0
                                        ? null
                                        : achilles.currentUrl.value.isEmpty
                                            ? null
                                            : Transform.translate(
                                                filterQuality:
                                                    FilterQuality.high,
                                                offset: const Offset(4, 9),
                                                child: Container(
                                                  height:
                                                      count >= 100 ? 11 : 12,
                                                  width: count >= 100 ? 13 : 12,
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        width: 0.4,
                                                        color: Colors.black.pt),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2),
                                                    color: const Color.fromARGB(
                                                        255, 255, 209, 59),
                                                  ),
                                                  child: Center(
                                                    child: Text(
                                                      count >= 1000
                                                          ? '${'$count'[0]}k' // 1000 and up: first digit + k
                                                          : count >= 100
                                                              ? '${'$count'[0]}..' // 100 to 999: first digit + 2 dots (same as before)
                                                              : '$count', // below 100: the number
                                                      style: TextStyle(
                                                        color: const Color
                                                            .fromARGB(
                                                            255, 25, 25, 25),
                                                        fontFamily: 'BBQ',
                                                        letterSpacing: count >=
                                                                1000
                                                            ? -1 // k is wider than a dot, so less squeezing
                                                            : count >= 100
                                                                ? -3
                                                                : -1,
                                                        fontSize: 7,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                  );
                                }),
                              )
                            : GestureDetector(
                                onTap: achilles.currentUrl.value.isEmpty ||
                                        achilles.currentUrl.value
                                            .startsWith('file:///') ||
                                        achilles.currentUrl.value
                                            .startsWith('content://')
                                    ? null
                                    : () async {
                                        final currentUrl =
                                            (await myController?.getUrl())
                                                ?.toString();

                                        if (currentUrl.toString().isNotEmpty ||
                                            currentUrl != null) {
                                          achilles.showAdsBlocking(
                                            myController,
                                            int.parse(widget.permanentTabKey),
                                            context,
                                            setState,
                                          );
                                        }
                                      },
                                child: Container(
                                  width: 27,
                                  height: 27,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Transform.scale(
                                    scale:
                                        1.25, // zooms the image in, pushing the border outside the visible crop
                                    child: Image.asset(
                                      'img/IMG_20260730_123734.jpg',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Transform.translate(
          filterQuality: FilterQuality.high,
          offset: pas.tabs == true ? const Offset(31, 0) : const Offset(64, 0),
          child: GestureDetector(
            child: Center(
              child: IconButton(
                onPressed: () async {
                  String currentUrl = '';
                  if (textEditingController.text.isNotEmpty) {
                    currentUrl =
                        (await myController?.getUrl())?.toString() ?? '';
                  }
                  tabsGETXC.loadFromDb();
                  // nav.goTo(1);
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Tabs(
                        url: '',
                      ),
                    ),
                  );
                },
                color: const Color.fromARGB(32, 163, 163, 163).pt,
                icon: pas.tabs == true
                    ? CircleAvatar(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.transparent,
                        radius: 12,
                        child: Center(
                          child: Container(
                            width: 27,
                            height: 27,
                            decoration: BoxDecoration(
                              color: const Color.fromARGB(0, 255, 28, 28),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: Color.fromARGB(255, 0, 0, 0).pt,
                                  width: 2.2),
                            ),
                            child: Center(
                              child: ValueListenableBuilder<int>(
                                valueListenable: shieldSettings.maxLength,
                                builder: (context, id, child) {
                                  int iOM = id;
                                  String display;
                                  if (id == 0) {
                                    display = 'E';
                                  } else if (id > 99) {
                                    display = '${id.toString()[0]}..';
                                  } else {
                                    display = id.toString();
                                  }
                                  return Center(
                                    child: Transform.translate(
                                      filterQuality: FilterQuality.high,
                                      offset: Offset(0, -1),
                                      child: Text(
                                        maxLines: 1,
                                        display,
                                        style: TextStyle(
                                          overflow: TextOverflow.visible,
                                          color: const Color.fromARGB(
                                                  255, 22, 22, 22)
                                              .pt,
                                          fontFamily: 'OCRF',
                                          letterSpacing: iOM > 99 ? -3 : -1,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      )
                    : IconButton(
                        color: const Color.fromARGB(0, 250, 250, 250).pt,
                        onPressed: () {
                          shieldSettings.userissearching = true;
                          myController?.reload();
                          if (shieldSettings.loadpagenow == false) {
                            shieldSettings.search = false;
                            shieldSettings.aofs = true;
                          }
                        },
                        icon: Transform.rotate(
                          angle: 55,
                          child: SvgPicture.asset('img/4.svg', height: 77),
                        ),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 0, 0),
          child: Transform.translate(
            filterQuality: FilterQuality.high,
            offset: const Offset(12, 0),
            child: IconButton(
              color: const Color(0xFFDEDEDE).pt,
              onPressed: () async {
                final c1 = myController;
                if (c1 != null) await pesumsBrowserDailogs.loadNavState(c1);
                pesumsBrowserDailogs.mENUMoRVERT(context, myController);
              },
              icon: SvgPicture.asset(
                'img/menu-vertical-svgrepo-com.svg',
                color: PesumsPaint.dark ? Colors.white : Colors.black,
                height: 27,
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
      centerTitle: true,
      leadingWidth: double.infinity,
      leading: GestureDetector(
        behavior: HitTestBehavior.deferToChild,
        onTap: () {
          shieldSettings.userissearching = true;
        },
        child: Container(
          height: 57,
          padding: const EdgeInsets.fromLTRB(6, 7, 78, 7),
          color: const Color(0xFFFFFFFF).pt,
          child: Container(
            decoration: BoxDecoration(boxShadow: [
              BoxShadow(
                color: Color.fromARGB(169, 243, 243, 243).sh,
                offset: Offset(0, 0),
                blurRadius: 6,
              ),
            ]),
            child: Center(
              child: TextFormField(
                focusNode: focusNode,

                selectionHeightStyle: BoxHeightStyle.strut,
                selectionWidthStyle: BoxWidthStyle.tight,
                spellCheckConfiguration: SpellCheckConfiguration(),

                onTapOutside: (event) {
                  if (mounted)
                    setState(() {
                      textwaschanged = false;

                      changetextval = true;
                    });
                  if (shieldSettings.userissearching == false) {
                    focusNode.unfocus();
                  }
                },
                // ── onTap ────────────Y──────────────────────────────────────────────────
                onTap: () {
                  if (!mounted) return;
                  setState(() {
                    shieldSettings.userissearching = true;
                    shieldSettings.search = false;
                    changetextval = false;
                    pesumsBrowserDailogs.changiNGsearCHenginES = false;
                  });

                  // wait one frame so the TextField exists, then focus it
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    if (!focusNode.hasFocus) {
                      focusNode.requestFocus();
                    }
                  });
                },

                // ── onChanged ──────────────────────────────────────────────────────────
                onChanged: (value) {
                  changetextval = false;
                  achilles.about_blank = true;

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!mounted) return;
                    checkRTL();
                    _fixUrlSpacing(value);
                    setState(() {
                      textwaschanged = true;
                      shieldSettings.userissearching = true;
                      achilles.about_blank = true;
                      shieldSettings.search = false;
                      pesumsBrowserDailogs.changiNGsearCHenginES = false;
                    });
                  });
                },

                // ── onFieldSubmitted ───────────────────────────────────────────────────
                onFieldSubmitted: (value) async {
                  focusNode.unfocus();

                  if (value.contains('mail.google.com')) {
                    debugPrint('GMAIL SITE IS LOADING $value');
                    myController?.loadData(
                      data: rCLs(value),
                      historyUrl: WebUri(value),
                    );
                    textEditingController.text = value;
                    value = '';
                    return;
                  }

                  if (mounted)
                    setState(() {
                      textwaschanged = false;
                      changetextval = true;
                      achilles.callbacks.value = true;
                      achilles.certInvalid = false;
                    });
                  if (value.startsWith('intent://') ||
                      value.startsWith('wtai://') ||
                      value.startsWith('market://') ||
                      value.startsWith('sms://') ||
                      value.startsWith('sms:') ||
                      value.startsWith('tel://') ||
                      value.startsWith('tel:') ||
                      value.startsWith('mailto:') ||
                      value.startsWith('whatsapp://') ||
                      value.startsWith('tg://') || // Telegram
                      value.startsWith('fb://') || // Facebook
                      value
                          .startsWith('fbmessenger://') || // Facebook Messenger
                      value.startsWith('instagram://') || // Instagram
                      value.startsWith('twitter://') || // Twitter/X
                      value.startsWith('x://') || // X app
                      value.startsWith('snapchat://') || // Snapchat
                      value.startsWith('youtube://') || // YouTube
                      value.startsWith('vnd.youtube://') || // YouTube alternate
                      value.startsWith('spotify://') || // Spotify
                      value.startsWith('maps://') || // Apple Maps (iOS)
                      value.startsWith('geo:') || // Android Maps geo intent
                      value.startsWith('comgooglemaps://') || // Google Maps
                      value.startsWith('market:') || // Play Store alternate
                      value.startsWith('play:') || // Play Store
                      value.startsWith('googlechrome://') || // Chrome
                      value.startsWith('firefox://') || // Firefox
                      value.startsWith('facetime://') || // FaceTime
                      value.startsWith('facetime-audio://') || // FaceTime Audio
                      value.startsWith('skype:') || // Skype
                      value.startsWith('viber://') || // Viber
                      value.startsWith('line://') || // LINE
                      value.startsWith('wechat://') || // WeChat
                      value.startsWith('kakaolink://') || // KakaoTalk
                      value.startsWith('bitcoincash:') || // Bitcoin Cash
                      value.startsWith('bitcoin:') || // Bitcoin
                      value.startsWith('ethereum:') || // Ethereum
                      value.startsWith(
                          'upi://') || // UPI payments (India/Pakistan)
                      value.startsWith('paytm://') || // Paytm
                      value.startsWith('phonepe://') || // PhonePe
                      value.startsWith('gpay://') || // Google Pay
                      value.startsWith('zoommtg://') || // Zoom
                      value.startsWith('zoomus://') || // Zoom alternate
                      value.startsWith('msteams://') || // Microsoft Teams
                      value.startsWith('slack://')) {
                    focusNode.unfocus();
                    showDialog(
                      context: context,
                      barrierColor: const Color.fromARGB(47, 123, 123, 123),
                      builder: (ctx) => Dialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor:
                            const Color.fromARGB(255, 244, 244, 244).pt,
                        child: Container(
                          padding: EdgeInsets.all(24),
                          height: 233,
                          child: ListView(
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.all(2),
                            children: [
                              // Icon + Title row
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                        color: const Color.fromARGB(
                                            255, 255, 189, 6),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                            width: 0.6,
                                            color: Colors.black.pt)),
                                    child: Icon(
                                      Icons.question_mark_rounded,
                                      color:
                                          Color.fromARGB(255, 255, 255, 255).pt,
                                      size: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Open in App?',
                                    style: TextStyle(
                                      color: Color.fromARGB(255, 60, 60, 60).pt,
                                      fontSize: 15,
                                      fontFamily: 'OCRF',
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              // Message

                              GestureDetector(
                                onLongPress: () {
                                  Clipboard.setData(ClipboardData(text: value));
                                  Fluttertoast.showToast(msg: 'Copied');
                                },
                                child: Text(
                                  value,
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 26, 95, 255),
                                    fontSize: 13,
                                    overflow: TextOverflow.ellipsis,
                                    height: 1.5,
                                    fontFamily: 'OCRF',
                                  ),
                                ),
                              ),

                              Text(
                                'This link wants to open an external app on your device.',
                                style: TextStyle(
                                  color: Color.fromARGB(255, 79, 79, 79).pt,
                                  fontSize: 13,
                                  height: 1.5,
                                  fontFamily: 'OCRF',
                                ),
                              ),
                              const SizedBox(height: 20),
                              // Divider
                              Container(
                                height: 1,
                                color:
                                    const Color.fromARGB(255, 191, 191, 191).pt,
                              ),
                              const SizedBox(height: 12),
                              // Buttons
                              Row(
                                children: [
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.pop(ctx);
                                        final input = value.trim();
                                        if (input.isEmpty) return;

                                        final se = pesumsBrowserDailogs
                                            .selectthisvalue;
                                        final String base;
                                        switch (se) {
                                          case 1:
                                            base = shieldSettings.bravese;
                                            break;
                                          case 2:
                                            base = shieldSettings.duckduckgose;
                                            break;
                                          case 3:
                                            base = shieldSettings.mojeekse;
                                            break;
                                          case 6:
                                            base = shieldSettings.startpagese;
                                            break;
                                          case 7:
                                            final custom =
                                                shieldSettings.customse.trim();
                                            base = custom.isNotEmpty
                                                ? custom
                                                : shieldSettings.duckduckgose;
                                            break;
                                          default:
                                            base = shieldSettings.duckduckgose;
                                        }
                                        achilles.callbacks.value = true;

                                        shieldSettings.loadUrl(
                                            '$base${Uri.encodeComponent(input)}',
                                            myController);
                                      },
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: const Color.fromARGB(
                                              255, 255, 92, 10),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              width: 0.6,
                                              color: Colors.black.pt),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Search it',
                                          style: TextStyle(
                                            color: Color.fromARGB(
                                                    255, 255, 255, 255)
                                                .pt,
                                            fontSize: 13,
                                            fontFamily: 'OCRF',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () async {
                                        Navigator.pop(ctx);
                                        try {
                                          await launchUrl(
                                            Uri.parse(value),
                                            mode:
                                                LaunchMode.externalApplication,
                                          );

                                          if (shieldSettings.userissearching ==
                                              false) {
                                            textEditingController.text = '';
                                          }
                                        } catch (_) {
                                          Fluttertoast.showToast(
                                              msg:
                                                  'Something Is Wrong\nCan\'t Open That App');
                                        }
                                      },
                                      child: Container(
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: const Color.fromARGB(
                                              255, 37, 124, 255),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: const Color(0xFF3A3A3A).pt,
                                            width: 1,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          'Open App',
                                          style: TextStyle(
                                            color: Color.fromARGB(
                                                    255, 255, 255, 255)
                                                .pt,
                                            fontSize: 13,
                                            fontFamily: 'OCRF',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  } else {
                    if (mounted)
                      setState(() {
                        achilles.callbacks.value = true;
                        shieldSettings.userissearching = false;
                      });
                    final input = value.trim();
                    if (input.isEmpty) return;

                    Future<void> applyAndLoad(String url) async {
                      final host = Uri.tryParse(url)?.host ?? '';
                      if (host.isNotEmpty) {
                        await achilles.applyHostSettings(host);
                        achilles.snapshotWebKeySettings(
                            int.parse(widget.permanentTabKey), host);
                        final key = int.parse(widget.permanentTabKey);

                        achilles.initWebKey(key);
                      }
                      achilles.callbacks.value = true;
                      shieldSettings.loadUrl(url, myController);
                    }

                    if (input.startsWith('file:///') ||
                        input.startsWith('content://')) {
                      shieldSettings.loadUrl(input, myController);
                      achilles.callbacks.value = true;
                      return;
                    }

                    bool looksLikeUrl(String s) {
                      if (s.contains(' ')) return false;

                      // strip a scheme if present, so "https://something" still validates
                      String rest = s;
                      final schemeMatch =
                          RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').firstMatch(s);
                      final hasScheme = schemeMatch != null;
                      if (schemeMatch != null) {
                        rest = s.substring(schemeMatch.end);
                      }

                      // keep just the host[:port] part
                      final slashIdx = rest.indexOf('/');
                      final hostPart =
                          slashIdx == -1 ? rest : rest.substring(0, slashIdx);
                      final host = hostPart.contains(':')
                          ? hostPart.substring(0, hostPart.indexOf(':'))
                          : hostPart;

                      if (host.isEmpty) return false;
                      if (host.startsWith('.') || host.endsWith('.'))
                        return false;
                      if (host.contains('..')) return false;

                      // localhost is valid with no dot
                      if (host == 'localhost') return true;

                      final labels = host.split('.');
                      if (labels.length < 2) return false;
                      if (labels.any((l) => l.isEmpty)) return false;

                      final tld = labels.last;
                      final isIpv4 =
                          RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host);
                      final goodTld =
                          RegExp(r'^(xn--[a-zA-Z0-9-]+|[a-zA-Z]{2,})$')
                              .hasMatch(tld);
                      if (!goodTld && !isIpv4) return false;

                      // Words like node.js, index.html, notes.txt, app.dart are file or code
                      // names, not websites. Only applies when no https:// was typed.
                      const notWebEndings = <String>{
                        'js',
                        'mjs',
                        'cjs',
                        'ts',
                        'jsx',
                        'tsx',
                        'json',
                        'css',
                        'scss',
                        'sass',
                        'less',
                        'html',
                        'htm',
                        'xhtml',
                        'txt',
                        'pdf',
                        'doc',
                        'docx',
                        'xls',
                        'xlsx',
                        'ppt',
                        'pptx',
                        'odt',
                        'rtf',
                        'csv',
                        'png',
                        'jpg',
                        'jpeg',
                        'gif',
                        'svg',
                        'webp',
                        'bmp',
                        'ico',
                        'mp3',
                        'mp4',
                        'wav',
                        'flac',
                        'ogg',
                        'avi',
                        'mkv',
                        'exe',
                        'msi',
                        'apk',
                        'aab',
                        'dll',
                        'bin',
                        'iso',
                        'img',
                        'jar',
                        'dart',
                        'java',
                        'kt',
                        'kts',
                        'rb',
                        'go',
                        'cpp',
                        'hpp',
                        'php',
                        'asp',
                        'aspx',
                        'jsp',
                        'yml',
                        'yaml',
                        'xml',
                        'toml',
                        'ini',
                        'cfg',
                        'conf',
                        'log',
                        'bak',
                        'tmp',
                        'bat',
                        'cmd',
                        'lock',
                        'gradle',
                        'swift',
                        'lua',
                        'sql',
                        'db',
                        'vue',
                        'env',
                        'rar',
                        'tar',
                        'gz',
                        'bz2',
                        '7z',
                      };
                      if (!hasScheme &&
                          !isIpv4 &&
                          notWebEndings.contains(tld.toLowerCase())) {
                        return false;
                      }

                      return true;
                    }

                    if (looksLikeUrl(input)) {
                      achilles.callbacks.value = true;

                      final url =
                          RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(input)
                              ? input
                              : 'https://$input';

                      await applyAndLoad(url);
                      return;
                    }

                    final se = pesumsBrowserDailogs.selectthisvalue;
                    final String base;
                    switch (se) {
                      case 1:
                        base = shieldSettings.bravese;
                        break;
                      case 2:
                        base = shieldSettings.duckduckgose;
                        break;
                      case 3:
                        base = shieldSettings.mojeekse;
                        break;
                      case 6:
                        base = shieldSettings.startpagese;
                        break;
                      case 7:
                        final custom = shieldSettings.customse.trim();
                        base = custom.isNotEmpty
                            ? custom
                            : shieldSettings.duckduckgose;
                        break;
                      default:
                        base = shieldSettings.duckduckgose;
                    }

                    final searchUrl = '$base${Uri.encodeComponent(input)}';

                    achilles.callbacks.value = true;
                    achilles.currentUrl.value = searchUrl;
                    if (shieldSettings.userissearching == false) {
                      textEditingController.text = searchUrl;
                    }
                    if (pas.recentsearch == true) {
                      await shieldSettings.addSearch(
                          nedURL: searchUrl.toString(),
                          controller: myController,
                          nonDEcded: searchUrl.toString());
                    }
                    // apply Shield settings against the search engine's own host,
                    // but load the real search URL (base + query) — once.
                    final seHost = Uri.tryParse(base)?.host ?? '';
                    if (seHost.isNotEmpty) {
                      await achilles.applyHostSettings(seHost);
                      achilles.snapshotWebKeySettings(
                          int.parse(widget.permanentTabKey), seHost);
                    }
                    shieldSettings.loadUrl(searchUrl, myController);
                  }
                },
                // ── Style ──────────────────────────────────────────────────────────────
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                style: shieldSettings.search &&
                        textEditingController.text.isNotEmpty
                    ? TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontSize: 13,
                        fontFamily: 'OCRF',
                        color: Color(0xFF212121).pt,
                        letterSpacing: 0.4,
                        decorationColor: Color.fromARGB(9, 255, 255, 255).pt,
                        decoration: TextDecoration.none,
                        shadows: [
                          Shadow(
                            blurRadius: 0,
                            offset: Offset(0.1, 0),
                            color: Color(0xFF8F8F8F).pt,
                          )
                        ],
                        fontWeight: FontWeight.w600,
                      )
                    : TextStyle(
                        overflow: TextOverflow.ellipsis,
                        fontSize: 17,
                        height: 1.3,
                        fontFamily: 'OCRF',
                        color: Color(0xFF000000).pt,
                        decorationColor: Color.fromARGB(9, 255, 255, 255).pt,
                        decoration: TextDecoration.none,
                        fontWeight: FontWeight.w500,
                        wordSpacing: -1,
                        letterSpacing: -1,
                      ),

                // ── Config ─────────────────────────────────────────────────────────────
                minLines: 1,
                maxLines: 1,
                autofocus: false,
                autocorrect: false,
                enableSuggestions: true,
                enabled: true,
                cursorWidth: 1.8,
                cursorHeight: 26.1,
                cursorColor: const Color.fromARGB(255, 35, 35, 35).pt,
                controller: textEditingController,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.go,

                // ── Decoration ─────────────────────────────────────────────────────────
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.zero,
                  filled: true,
                  fillColor: const Color(0xFFFFFFFF).pt,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide(
                      color: Color.fromARGB(255, 171, 171, 171).pt,
                      width: 0.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(11),
                    borderSide: BorderSide(
                      color: Color.fromARGB(255, 205, 205, 205).pt,
                      width: 0.2,
                    ),
                  ),
                  hintText: languageManager
                          .translations['Search anything or go for any DNS'] ??
                      'Search anything or go for any DNS',
                  hintStyle: TextStyle(
                    overflow: TextOverflow.ellipsis,
                    fontFamily: 'OCRF',
                    wordSpacing: -1,
                    decoration: TextDecoration.none,
                    letterSpacing: -1,
                    fontSize: 18,
                    color: Color.fromARGB(255, 109, 109, 109).pt,
                    fontWeight: FontWeight.w600,
                  ),
                  prefixStyle: const TextStyle(),
                  prefixIconConstraints: BoxConstraints(maxWidth: 36),
                  prefixIcon: _buildPrefixIcon(),
                  suffixIconConstraints: BoxConstraints(
                    maxWidth: textEditingController.text.isEmpty ||
                            shieldSettings.search
                        ? 39
                        : 69,
                  ),
                  suffixIcon: Container(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

// String _labelFor(ContextMenuButtonType type) {
//     switch (type) {
//       case ContextMenuButtonType.cut:
//         return 'Cut';
//       case ContextMenuButtonType.copy:
//         return 'Copy';
//       case ContextMenuButtonType.paste:
//         return 'Paste';
//       default:
//         return '';
//     }
// }

  // ── Prefix icon — extracted to keep build readable ───────────────────

  Widget _buildPrefixIcon() {
    final currentUrl = shieldSettings.getCurrentUrl(widget.permanentTabKey);
    if (currentUrl.isEmpty ||
        currentUrl.contains('about:blank') ||
        textwaschanged == true) {
      // Don't call setState during build — schedule it for after this frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            pesumsBrowserDailogs.changiNGsearCHenginES = false;
          });
        }
      });

      return JustTheTooltip(
        controller: tooltipController,
        isModal: true,
        preferredDirection: AxisDirection.down,
        tailBaseWidth: 64,
        barrierDismissible: true,
        tailLength: 94,
        borderRadius: BorderRadius.circular(11),
        elevation: 1,
        backgroundColor: const Color.fromARGB(255, 255, 255, 255).pt,
        content: Padding(
          padding: EdgeInsets.zero,
          child: Container(
            width: 446,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 255, 255, 255).pt,
              borderRadius: BorderRadius.circular(11),
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [buildSEarchENginES(context)],
              ),
            ),
          ),
        ),
        child: CircleAvatar(
          backgroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
          foregroundColor: const Color.fromARGB(0, 255, 255, 255).pt,
          radius: 18,
          child: IconButton(
            color: const Color.fromARGB(0, 214, 214, 214).pt,
            onPressed: () {
              focusNode.unfocus();
              setState(() {
                shieldSettings.userissearching = true;
                pesumsBrowserDailogs.changiNGsearCHenginES = true;
              });
              tooltipController.showTooltip(immediately: true);
            },
            icon: _buildSearchEngineIcon(),
          ),
        ),
      );
    }

    final isLocalScheme = currentUrl.startsWith('file:///') ||
        currentUrl.startsWith('content://');

    return IconButton(
      color: const Color(0xFFF9F9F9).pt,
      onPressed: isLocalScheme
          ? null
          : () async {
              if (currentUrl.startsWith('http://')) {
                setState(() {
                  isInsecureConnection = true;
                });
              } else {
                setState(() {
                  isInsecureConnection = false;
                });
              }
              final fetchedUrl = (await myController?.getUrl())?.toString();
              final host = Uri.tryParse(fetchedUrl.toString())?.host ?? '';

              await shieldSettings.netErr(host);
              showSiteInfoDialog(context);
            },

      // Fixed: show the warning/info icon ONLY when actually insecure AND not a local scheme.
      icon: (isInsecureConnection == true && !isLocalScheme)
          ? SvgPicture.asset('img/info-svgrepo-com.svg',
              height: 33, color: const Color.fromARGB(255, 87, 87, 87).pt)
          : SvgPicture.asset('img/options-svgrepo-com (3).svg',
              height: 33, color: const Color(0xFF6F6F6F).pt),
    );
  }

  Widget _buildSearchEngineIcon() {
    switch (pesumsBrowserDailogs.selectthisvalue) {
      case 1:
        return _engineImage(
          'img/bs.webp',
        );
      case 2:
        return SvgPicture.asset('img/ddg.svg', height: 33);
      case 3:
        return _engineImage('img/mojeek.png', radius: 99);
      // case 4:
      //   return _engineImage('img/kagi.png', radius: 0);
      // case 5:
      //   return _engineImage('img/Presearch.png', radius: 0);
      case 6:
        return _engineImage('img/Startpage.webp', radius: 99);
      case 7:
        return SvgPicture.asset(
          'img/search-svgrepo-com (1).svg',
        );
      default:
        return _engineImage('img/bs.webp', radius: 0);
    }
  }

  StatefulBuilder buildSEarchENginES(BuildContext context) {
    const activeColor = Color.fromARGB(255, 255, 58, 14);
    const unselectedColor = Color(0xFF9E9E9E); // grey
    final titleStyle = TextStyle(
      fontSize: 19,
      letterSpacing: -1,
      color: Colors.black.pt,
      fontFamily: 'OCRF',
    );

    Widget radioTheme(int value) => Theme(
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
            unselectedWidgetColor: unselectedColor,
          ),
          child: Radio<int>(
            activeColor: activeColor,
            value: value,
            groupValue: pesumsBrowserDailogs.selectthisvalue,
            onChanged: (v) {
              tooltipController.hideTooltip(immediately: true);

              setState(() {
                pesumsBrowserDailogs.updateSearchEngine(v!);
                shieldSettings.userissearching = true;
                focusNode.requestFocus();

                pesumsBrowserDailogs.selectthisvalue = value;
                pesumsBrowserDailogs.changiNGsearCHenginES = false;
              });
              pesumsBrowserDailogs.update();
            },
          ),
        );

    Widget divider({bool full = false}) => Padding(
          padding: EdgeInsets.fromLTRB(full ? 0 : 12, 0, full ? 0 : 12, 0),
          child: Divider(
              color: const Color.fromARGB(255, 220, 220, 220).pt, height: 1),
        );

    Widget engineTile({
      required int value,
      required String title,
      required Widget icon,
    }) =>
        Material(
          color: Colors.transparent,
          child: ListTile(
            onTap: () {
              tooltipController.hideTooltip(immediately: true);
              setState(() {
                pesumsBrowserDailogs.updateSearchEngine(value);
                shieldSettings.userissearching = true;
                focusNode.requestFocus();
                pesumsBrowserDailogs.selectthisvalue = value;
                pesumsBrowserDailogs.changiNGsearCHenginES = false;
              });
              pesumsBrowserDailogs.update();
            },
            leading: CircleAvatar(
              backgroundColor: Color.fromARGB(255, 251, 251, 251).pt,
              radius: 14,
              child: icon,
            ),
            trailing: radioTheme(value),
            title: Text(title, style: titleStyle),
          ),
        );

    Widget imgIcon(String path, {double size = 24, double radius = 99}) =>
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            image: DecorationImage(
              image: AssetImage(path),
              fit: BoxFit.contain,
            ),
          ),
        );

    return StatefulBuilder(builder: (context, setState) {
      return Column(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 11, 0, 6),
              child: Transform.translate(
                filterQuality: FilterQuality.high,
                offset: const Offset(0, -6),
                child: Text(
                  languageManager.translations['chosesearchengine'] ??
                      'Chose Search Engine',
                  style: TextStyle(
                    decoration: TextDecoration.none,
                    color: Color.fromARGB(255, 54, 54, 54).pt,
                    fontWeight: FontWeight.normal,
                    fontSize: 18,
                    letterSpacing: -4,
                    wordSpacing: 4,
                    fontFamily: 'BBQ',
                  ),
                ),
              ),
            ),
          ),
          divider(full: true),
          engineTile(
            value: 1,
            title: "Brave Search",
            icon: imgIcon('img/bs.webp', radius: 0),
          ),
          divider(),
          engineTile(
            value: 2,
            title: "DuckDuckGo",
            icon: SvgPicture.asset('img/ddg.svg', height: 28),
          ),
          divider(),
          engineTile(
            value: 3,
            title: "Mojeek",
            icon: imgIcon('img/mojeek.png'),
          ),
          divider(),
          // engineTile(
          //
          //   value: 4,
          //   title: "Kagi",
          //   icon: imgIcon('img/kagi.png', radius: 0),
          // ),
          // divider(),
          // engineTile(
          //   setState: setState,
          //   value: 5,
          //   title: "Presearch",
          //   icon: imgIcon('img/Presearch.png', radius: 4),
          // ),
          // divider(),
          engineTile(
            value: 6,
            title: "Startpage",
            icon: imgIcon('img/Startpage.webp', size: 22),
          ),
          // divider(),
          // engineTile(
          //   setState: setState,
          //   value: 7,
          //   title: "Custom",
          //   icon: SvgPicture.asset(
          //     'img/search-svgrepo-com (1).svg',
          //   ),
          // ),
        ],
      );
    });
  }

  Widget _engineImage(String asset, {double radius = 0, double size = 27}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0x00FFFFFF).pt,
        borderRadius: BorderRadius.circular(radius),
        image: DecorationImage(image: AssetImage(asset), fit: BoxFit.contain),
      ),
    );
  }

  Future<void> _renderInterstitial(
      InAppWebViewController controller, String html) async {
    final encoded = base64Encode(utf8.encode(html));
    await controller.evaluateJavascript(source: '''
    (function(){
      try {
        window.stop();
        var html = decodeURIComponent(escape(window.atob("$encoded")));
        document.documentElement.innerHTML = html;
      } catch(e) {}
    })();
  ''');
  }

  // ── Find in page ──────────────────────────────────────────────────────
  Widget _buildFindInPage() {
    final grey = const Color.fromARGB(255, 66, 66, 66).pt;

    void close() {
      findInteractionController.clearMatches();
      shieldSettings.findinpage.value = false;
      if (mounted) setState(() => textFound = '');
    }

    void find(String value) {
      if (value.isEmpty) {
        findInteractionController.clearMatches();
        if (mounted) setState(() => textFound = '');
      } else {
        findInteractionController.findAll(find: value);
        findInteractionController.findNext();
      }
    }

    Widget button(String asset, double size, VoidCallback onTap) =>
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Transform.rotate(
                angle: 58.1,
                child: SvgPicture.asset(asset, height: size, color: grey),
              ),
            ),
          ),
        );

    return Container(
      height: 64,
      padding: const EdgeInsets.all(8),
      // taps on the buttons count as "inside" the text field
      child: TextFieldTapRegion(
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(253, 255, 255, 255).pt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: const Color.fromARGB(255, 151, 151, 151).pt, width: 0.5),
          ),
          child: Row(children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SvgPicture.asset('img/search-svgrepo-com (1).svg',
                  height: 20, color: grey),
            ),
            Expanded(
              child: TextField(
                controller: searchController,
                autofocus: true,
                autocorrect: false,
                textInputAction: TextInputAction.search,
                cursorColor: const Color.fromARGB(255, 74, 74, 74).pt,
                decoration: const InputDecoration(
                    border: InputBorder.none, isCollapsed: true),
                style: TextStyle(
                  fontSize: 17,
                  fontFamily: 'OCRF',
                  color: const Color.fromARGB(255, 39, 39, 39).pt,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -1,
                ),
                onChanged: find,
                onSubmitted: find,
                // onTapOutside: (_) => close(),
              ),
            ),
            Text(textFound, style: TextStyle(fontSize: 13, color: grey)),
            button('img/arrow-back-basic-svgrepo-com.svg', 27,
                () => findInteractionController.findNext(forward: false)),
            button('img/arrow-basic-forward-svgrepo-com.svg', 27,
                () => findInteractionController.findNext()),
            button('img/3.svg', 21, close),
          ]),
        ),
      ),
    );
  }

// ---------- Offline domain suggestions (pure Dart, no network) ----------
  static const List<String> suggestDomains = [
    ...dTop,
    ...dLogin,
    ...dAi,
    ...dPakistan,
    ...dBanks,
    ...dMovies,
    ...dPayments,
    ...dSocial,
    ...dBigTech,
    ...dShopping,
    ...dEntertainment,
    ...dTech,
    ...dSecurity,
    ...dSupport,
    ...dNews,
    ...dTravel,
    ...dWork,
    ...dRussia,
    ...dChina,
    ...dJapan,
    ...dKorea,
    ...dTaiwanHk,
    ...dArabic,
    ...dIran,
    ...dTurkey,
    ...dItaly,
    ...dDutch,
    ...dGerman,
    ...dFrench,
    ...dSpanish,
    ...dPortuguese,
    ...dPolish,
    ...dCentralEast,
    ...dNordicBaltic,
    ...dIndia,
    ...dSouthAsia,
    ...dSoutheastAsia,
    ...dAfrica,
    ...dEnglishRegions,
    ...dRegionalVariants
  ];
  static final List<String> suggestUnique = suggestDomains.toSet().toList();

  List<String> _domainMatches(String raw) {
    var q = raw.trim().toLowerCase();
    if (q.contains(' ')) return const []; // a phrase is a search, not a domain
    q = q
        .replaceFirst(RegExp(r'^https?://'), '')
        .replaceFirst(RegExp(r'^www\.'), '');
    if (q.length < 2 || q.contains('/')) return const [];

    final best = <String>[]; // domain STARTS with what you typed
    final other =
        <String>[]; // a part of it starts with it (mail.google.com <- "google")
    for (final d in suggestDomains) {
      if (d.startsWith(q)) {
        best.add(d);
      } else {
        final parts = d.split('.');
        parts
            .removeLast(); // ignore ".com" / ".pk" so "com" doesn't match everything
        if (parts.any((p) => p.startsWith(q))) other.add(d);
      }
    }
    return [...best, ...other].take(3).toList();
  }

  Widget _buildDomainSuggestions(String query) {
    final matches = _domainMatches(query);
    if (matches.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: [
        Container(
          height: double.infinity,
          decoration:
              BoxDecoration(color: Color.fromARGB(220, 255, 255, 255).pt),
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final domain = matches[index];
              final value = 'https://$domain';
              return Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                        width: 0.6,
                        color: const Color.fromARGB(255, 219, 219, 219).pt),
                    borderRadius: BorderRadius.circular(9),
                    boxShadow: [
                      BoxShadow(
                          color: Color.fromARGB(217, 241, 241, 241).sh,
                          offset: Offset(1, 4),
                          blurRadius: 3),
                    ],
                  ),
                  height: 46,
                  child: Material(
                    color: const Color.fromARGB(255, 255, 255, 255).pt,
                    borderRadius: BorderRadius.circular(9),
                    clipBehavior: Clip.antiAlias,
                    child: Transform.translate(
                      filterQuality: FilterQuality.high,
                      offset: const Offset(0, -6),
                      child: Row(
                        children: [
                          Expanded(
                            child: ListTile(
                              minTileHeight: 0,
                              contentPadding: EdgeInsets.zero,
                              leading: Padding(
                                padding: const EdgeInsets.all(6),
                                child: SvgPicture.asset('img/emptyb.svg',
                                    height: 24,
                                    color:
                                        const Color.fromARGB(255, 137, 137, 137)
                                            .pt),
                              ),
                              title: Text(
                                domain,
                                style: TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                  fontFamily: 'OCRF',
                                  fontSize: 16,
                                  color: Color.fromARGB(255, 64, 64, 64).pt,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              horizontalTitleGap: 0,
                              subtitle: Transform.translate(
                                filterQuality: FilterQuality.high,
                                offset: const Offset(0, -1),
                                child: Text(
                                  '$value/',
                                  style: TextStyle(
                                    overflow: TextOverflow.ellipsis,
                                    fontFamily: 'OCRF',
                                    fontSize: 12,
                                    color: Color.fromARGB(255, 43, 43, 43).pt,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              trailing: IconButton(
                                color:
                                    const Color.fromARGB(46, 229, 229, 229).pt,
                                icon: SvgPicture.asset(
                                    'img/copy-svgrepo-com (copy).svg',
                                    height: 24,
                                    color: const Color(0xFF2C2C2C).pt),
                                onPressed: () {
                                  focusNode.requestFocus();
                                  Clipboard.setData(ClipboardData(text: value));
                                  Fluttertoast.showToast(msg: 'Copied $value');
                                },
                              ),
                              onTap: () async {
                                textEditingController.text = value;
                                setState(() {
                                  recentSEARCH_TAP = true;
                                  shieldSettings.userissearching = false;
                                  shieldSettings.search = true;
                                });

                                await shieldSettings.loadUrl(
                                    value, myController);
                                focusNode.unfocus();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool recsearchrshow = true;
  // ── Recent searches ───────────────────────────────────────────────────
  Widget _buildRecentSearches() {
    final query = textEditingController.text.toLowerCase();
    final allSearches = shieldSettings.recentSearches; // already DESC by id

    List<dynamic> filteredSearches;
    if (query.isEmpty) {
      filteredSearches = allSearches.take(3).toList();
    } else {
      filteredSearches = allSearches
          .where((e) => e.rsscWebUrl.toLowerCase().contains(query))
          .toList();
    }

    // Nothing to show: render nothing, take no space, no background box.
    if (filteredSearches.isEmpty) {
      return _buildDomainSuggestions(query);
    }

    final bool showHeader = filteredSearches.length > 1 && uicokmdn == false;

    return Stack(
      children: [
        Container(
          height: double.infinity,
          decoration: BoxDecoration(
              color: recsearchrshow
                  ? const Color.fromARGB(220, 255, 255, 255).pt
                  : Colors.transparent),
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // ── Header: "Clear All" (left) + "Hide/Show" (right) ──
              if (showHeader)
                SizedBox(
                  height: 30,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (recsearchrshow)
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () async {
                              final bool? confirm = await showDialog<bool>(
                                context: context,
                                builder: (BuildContext dialogContext) {
                                  return Dialog(
                                    backgroundColor: Colors.white.pt,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Clear all recent searches?',
                                            style: TextStyle(
                                              fontFamily: 'BBQ',
                                              fontSize: 18,
                                              letterSpacing: -4,
                                              wordSpacing: 4,
                                              color: Colors.black.pt,
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            children: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.of(dialogContext)
                                                        .pop(false),
                                                child: Text('No',
                                                    style: TextStyle(
                                                        fontFamily: 'BBQ',
                                                        letterSpacing: -2,
                                                        color:
                                                            Colors.black.pt)),
                                              ),
                                              const SizedBox(width: 8),
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.of(dialogContext)
                                                        .pop(true),
                                                child: const Text('Yes',
                                                    style: TextStyle(
                                                        fontFamily: 'BBQ',
                                                        letterSpacing: -2,
                                                        color: Colors.red)),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );

                              if (confirm == true) {
                                await srxdb.deleteAllSearches();
                                if (mounted) {
                                  setState(() {
                                    shieldSettings.recentSearches = [];
                                  });
                                }
                              } else if (mounted) {
                                setState(() {
                                  shieldSettings.userissearching = true;
                                });
                              }
                            },
                            child: Text(
                              'Clear All',
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.3,
                                decorationColor:
                                    Color.fromARGB(255, 242, 242, 242).pt,
                                decoration: TextDecoration.underline,
                                fontFamily: 'OCRF',
                                color: Color.fromARGB(255, 82, 82, 82).pt,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        else
                          const SizedBox(),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            setState(() {
                              recsearchrshow = !recsearchrshow;
                            });
                          },
                          child: Container(
                            color: Colors.white.pt,
                            child: Text(
                              recsearchrshow ? 'Hide' : 'Show',
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                fontFamily: 'BBQ',
                                fontSize: 12,
                                letterSpacing: -1,
                                wordSpacing: 4,
                                color: Color.fromARGB(255, 19, 19, 19).pt,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── The list of recent searches ──
              Expanded(
                child: recsearchrshow
                    ? ListView.builder(
                        padding: EdgeInsets.zero,
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredSearches.length,
                        itemBuilder: (context, index) {
                          final item = filteredSearches[index];
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                            child: Container(
                              height: 46,
                              decoration: BoxDecoration(
                                border: Border.all(
                                    width: 0.6,
                                    color:
                                        const Color.fromARGB(255, 219, 219, 219)
                                            .pt),
                                borderRadius: BorderRadius.circular(9),
                                boxShadow: [
                                  BoxShadow(
                                      color:
                                          Color.fromARGB(217, 241, 241, 241).sh,
                                      offset: Offset(1, 4),
                                      blurRadius: 3),
                                ],
                              ),
                              child: Material(
                                color: Colors.white.pt,
                                borderRadius: BorderRadius.circular(9),
                                clipBehavior: Clip.antiAlias,
                                child: Row(
                                  children: [
                                    // Icon + texts (tap = open the search)
                                    Expanded(
                                      child: InkWell(
                                        onTap: () async {
                                          final value = item.rsscWebUrl;
                                          textEditingController.text = value;
                                          setState(() {
                                            recentSEARCH_TAP = true;
                                            shieldSettings.userissearching =
                                                false;
                                            shieldSettings.search = true;
                                          });
                                          await shieldSettings.loadUrl(
                                              value, myController);
                                          focusNode.unfocus();
                                        },
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 40,
                                              child: Center(
                                                child: item.rsscWebIco == null
                                                    ? SvgPicture.asset(
                                                        'img/emptyb.svg',
                                                        height: 24,
                                                        color: const Color
                                                            .fromARGB(
                                                            255, 137, 137, 137),
                                                      )
                                                    : Container(
                                                        width: 27,
                                                        height: 27,
                                                        decoration:
                                                            BoxDecoration(
                                                          shape: BoxShape
                                                              .circle, // clips the image to a circle
                                                          image:
                                                              DecorationImage(
                                                            image: MemoryImage(
                                                                item.rsscWebIco!),
                                                            fit: BoxFit
                                                                .cover, // fills the whole circle
                                                          ),
                                                        ),
                                                      ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.rsscSearchText,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'OCRF',
                                                      fontSize: 16,
                                                      height: 1.2,
                                                      color: Color.fromARGB(
                                                              255, 64, 64, 64)
                                                          .pt,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  Text(
                                                    item.rsscWebUrl,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontFamily: 'OCRF',
                                                      fontSize: 12,
                                                      height: 1.2,
                                                      color: Color.fromARGB(
                                                              255, 43, 43, 43)
                                                          .pt,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Copy button
                                    InkWell(
                                      onTap: () {
                                        focusNode.requestFocus();
                                        Clipboard.setData(ClipboardData(
                                            text: item.rsscWebUrl));
                                        Fluttertoast.showToast(
                                            msg: 'Copied ${item.rsscWebUrl}');
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 10),
                                        child: SvgPicture.asset(
                                          'img/copy-svgrepo-com (copy).svg',
                                          height: 24,
                                          color: const Color(0xFF2C2C2C).pt,
                                        ),
                                      ),
                                    ),
                                    // Delete button
                                    InkWell(
                                      onTap: () async {
                                        final deletedId = item.id;
                                        if (deletedId == null) return;
                                        await srxdb.deleteSearch(deletedId);
                                        await shieldSettings
                                            .getRecentSearchData();
                                        if (mounted) {
                                          setState(() {
                                            uicokmdn = false;
                                          });
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 10),
                                        child: SvgPicture.asset(
                                          'img/3.svg',
                                          height: 22,
                                          color: const Color(0xFF2C2C2C).pt,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      )
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<bool> _askUserRedirect(String url) async {
    final completer = Completer<bool>();
    if (!mounted) return false;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color.fromARGB(47, 123, 123, 123),
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: const Color.fromARGB(255, 244, 244, 244).pt,
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 80, 80),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(width: 0.4, color: Colors.red),
                    ),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.white.pt,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Suspicious Redirect',
                    style: TextStyle(
                      color: Color.fromARGB(255, 60, 60, 60).pt,
                      fontSize: 15,
                      fontFamily: 'OCRF',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onLongPress: () {
                  Clipboard.setData(ClipboardData(text: url));
                  Fluttertoast.showToast(msg: 'Copied');
                },
                child: Text(
                  url,
                  maxLines: 2,
                  style: const TextStyle(
                    color: Color.fromARGB(255, 26, 95, 255),
                    fontSize: 12,
                    overflow: TextOverflow.ellipsis,
                    height: 1.5,
                    fontFamily: 'OCRF',
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Pesums flagged this redirect as potentially harmful. You decide.',
                style: TextStyle(
                  color: Color.fromARGB(255, 79, 79, 79).pt,
                  fontSize: 13,
                  height: 1.5,
                  fontFamily: 'OCRF',
                ),
              ),
              const SizedBox(height: 20),
              Container(
                  height: 1,
                  color: const Color.fromARGB(255, 191, 191, 191).pt),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        completer.complete(false);
                      },
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 172, 172, 172).pt,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Block',
                          style: TextStyle(
                            color: Colors.white.pt,
                            fontSize: 13,
                            fontFamily: 'OCRF',
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pop(ctx);
                        completer.complete(true);
                      },
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 37, 124, 255),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Allow',
                          style: TextStyle(
                            color: Colors.white.pt,
                            fontSize: 13,
                            fontFamily: 'OCRF',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return completer.future;
  }

  // Timer? _stuckTimer;
  // double _lastProgress = -1;
  // bool _progressStuck = false;

  // void _onProgressChanged(double progress) {
  //   setState(() => _displayProgress = progress);

  //   if (progress >= 1.0) {
  //     _stuckTimer?.cancel();
  //     _stuckTimer = null;
  //     _progressStuck = false;
  //     return;
  //   }

  //   _stuckTimer ??= Timer.periodic(const Duration(seconds: 12), (_) {
  //     setState(() => _progressStuck = _lastProgress == _displayProgress);
  //     _lastProgress = _displayProgress;
  //   });
  // }

  String? _lastOpenedLink;
  DateTime? _lastOpenedLinkTime;

  Future<void> maybeOpenExternalLink(String url) async {
    if (url.isEmpty) return;

    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final scheme = uri.scheme.toLowerCase();

    // Allow these to load normally in the WebView — never open externally.
    const allowedSchemes = {'http', 'https', 'about', 'file', 'data', 'blob'};

    if (allowedSchemes.contains(scheme)) {
      return; // let it go, nothing to do
    }

    // Anything else (intent, tel, mailto, market, whatsapp, custom app schemes, etc.)
    // is a candidate for openLINK — but only once per URL, not on every repeat call.

    final now = DateTime.now();
    final isSameAsLast = _lastOpenedLink == url;
    final isRecent = _lastOpenedLinkTime != null &&
        now.difference(_lastOpenedLinkTime!) < const Duration(seconds: 2);

    if (isSameAsLast && isRecent) {
      // already opened this exact URL moments ago — ignore the repeat call
      return;
    }

    _lastOpenedLink = url;
    _lastOpenedLinkTime = now;
    myController?.stopLoading();

    openLINK(url.toString());
    // await Future.delayed(const Duration(seconds: 2));
    // myController?.reload();
    // shieldSettings.loadUrl(textEditingController.text);
  }

// Shared gate — returns true if url should be BLOCKED.
// Used by both shouldOverrideUrlLoading and the popup JS handler.
  Future<bool> shouldBlockUrl(
    String urlStr,
    InAppWebViewController? controller,
  ) async {
    // ── 0. Plain HTTP — always blocked, no exceptions ──
    final scheme = Uri.tryParse(urlStr)?.scheme.toLowerCase() ?? '';
    if (scheme == 'http') {
      return true;
    }

    // ── 1. Domain list — highest confidence ──
    if (blockedDomains.any((domain) => urlStr.contains(domain))) {
      return true;
    }

    // ── 2. URL pattern list — second highest confidence ──
    if (blockedUrlPatterns.any((pattern) => urlStr.contains(pattern))) {
      return true;
    }

    // ── 3. Risky TLD + cross-origin — weakest confidence, checked last ──
    final destHost = Uri.tryParse(urlStr)?.host ?? '';
    if (destHost.isEmpty) return false;

    final isRiskyTld = riskyRedirectTlds.any((tld) => destHost.endsWith(tld));
    if (!isRiskyTld) return false;

    final currentUrl = (await controller?.getUrl())?.toString() ?? '';
    final currentHost = currentUrl.isEmpty ? '' : (WebUri(currentUrl).host);
    final isCrossOrigin = currentHost.isNotEmpty && currentHost != destHost;

    if (!isCrossOrigin) return false;

    final attempts = (tldRedirectAttempts[destHost] ?? 0) + 1;
    tldRedirectAttempts[destHost] = attempts;

    if (attempts <= 1) {
      return true; // first hit — block, likely auto-redirect
    } else {
      tldRedirectAttempts.remove(destHost); // second deliberate attempt — allow
      return false;
    }
  }

  bool downlaodstart = false;

  Map<String, String> _e(String t, String m, String a, String b) =>
      {"title": t, "message": m, "tips": "<ul><li>$a</li><li>$b</li></ul>"};

  late final Map<int, Map<String, String>> _httpErrorDetails = {
    400: _e("Bad Request", "The request was invalid or malformed.",
        "Check the URL for errors", "Try a different link or refresh"),
    401: _e("Login Required", "This page needs you to sign in first.",
        "Sign in and retry", "Check your credentials"),
    402: _e("Payment Required", "This content is locked behind a payment.",
        "Check your subscription", "Contact the site owner"),
    403: _e("Access Denied", "You do not have permission to view this page.",
        "Login or request access", "Verify the URL"),
    404: _e("Page Not Found", "The requested page could not be located.",
        "Check for typos", "Go back and try another link"),
    405: _e("Method Not Allowed", "The server rejected this type of request.",
        "Reload the page", "Open the link from the main site"),
    406: _e(
        "Not Acceptable",
        "The server can't return content your browser accepts.",
        "Refresh the page",
        "Clear site data and retry"),
    407: _e("Proxy Login Required", "Your proxy needs authentication.",
        "Check proxy credentials", "Disable the proxy and retry"),
    408: _e("Request Timeout", "The server waited too long for your request.",
        "Check your connection", "Refresh the page"),
    409: _e("Conflict", "The request clashed with the server's current state.",
        "Reload and try again", "Avoid duplicate submissions"),
    410: _e("Page Gone", "This page was removed and is not coming back.",
        "Search for an updated link", "Visit the site's homepage"),
    411: _e(
        "Length Required",
        "The server needs a content length with this request.",
        "Refresh and retry",
        "Contact the site owner"),
    412: _e(
        "Precondition Failed",
        "A condition set by the request was not met.",
        "Reload the page",
        "Clear site data and retry"),
    413: _e("Payload Too Large", "The data you sent is too big for the server.",
        "Use a smaller file", "Compress it and retry"),
    414: _e("URL Too Long", "The address is longer than the server allows.",
        "Shorten the URL", "Remove extra parameters"),
    415: _e(
        "Unsupported Format",
        "The server doesn't accept this type of data.",
        "Use a supported file type",
        "Try another file"),
    416: _e(
        "Range Not Satisfiable",
        "The requested part of the file doesn't exist.",
        "Restart the download",
        "Refresh the page"),
    417: _e(
        "Expectation Failed",
        "The server couldn't meet the request's requirements.",
        "Try again",
        "Use a different network"),
    418: _e("I'm a Teapot", "The server refuses to brew coffee. Really.",
        "Try another page", "Contact the site owner"),
    421: _e(
        "Misdirected Request",
        "The request reached a server that can't answer it.",
        "Refresh the page",
        "Clear cache and retry"),
    422: _e(
        "Unprocessable Request",
        "The server understood the request but rejected the data.",
        "Check the info you entered",
        "Fix errors and resubmit"),
    423: _e("Resource Locked", "This resource is locked and can't be accessed.",
        "Try again later", "Contact the site owner"),
    424: _e(
        "Failed Dependency",
        "The request failed because another request failed first.",
        "Refresh the page",
        "Try again later"),
    425: _e("Too Early", "The server won't risk processing this request yet.",
        "Wait a moment", "Retry the request"),
    426: _e(
        "Upgrade Required",
        "The server needs a newer protocol to continue.",
        "Update the app",
        "Try the secure (https) address"),
    428: _e(
        "Precondition Required",
        "The server requires extra conditions on this request.",
        "Reload the page",
        "Try again"),
    429: _e(
        "Too Many Requests",
        "You're sending requests too fast. The server hit pause.",
        "Wait a minute, then retry",
        "Avoid refreshing repeatedly"),
    431: _e(
        "Headers Too Large",
        "Your request headers are too big for the server.",
        "Clear cookies for this site",
        "Retry the page"),
    451: _e("Blocked by Law", "This content is unavailable for legal reasons.",
        "Content is restricted in your region", "Try a different source"),
    500: _e("Server Error", "The server encountered an error.",
        "Try again later", "Check server status"),
    501: _e("Not Supported", "The server can't do what you asked.",
        "Try another page", "Contact the site owner"),
    502: _e("Bad Gateway", "The server got a bad reply from another server.",
        "Refresh in a moment", "Try again later"),
    503: _e(
        "Service Unavailable",
        "The server is overloaded or under maintenance.",
        "Wait a few minutes",
        "Retry later"),
    504: _e("Gateway Timeout", "The server took too long to respond.",
        "Check your connection", "Try again later"),
    505: _e(
        "HTTP Version Unsupported",
        "The server doesn't support this HTTP version.",
        "Try the secure (https) address",
        "Retry later"),
    506: _e("Configuration Error", "The server is misconfigured.",
        "Not your fault", "Contact the site owner"),
    507: _e("Server Storage Full", "The server has run out of storage.",
        "Try again later", "Contact the site owner"),
    508: _e("Loop Detected", "The server got stuck in an endless loop.",
        "Try again later", "Contact the site owner"),
    510: _e(
        "Not Extended",
        "The server needs more extensions to fulfill this request.",
        "Try another page",
        "Contact the site owner"),
    511: _e("Network Login Required", "You must sign in to this network first.",
        "Open the Wi-Fi login page", "Accept the network terms"),
    520: _e(
        "Unknown Server Error",
        "The site's server returned something unexpected.",
        "Refresh in a moment",
        "Try again later"),
    521: _e("Server Is Down", "The site's server refused the connection.",
        "Try again later", "Check the site's status page"),
    522: _e(
        "Connection Timed Out",
        "The site's server took too long to connect.",
        "Retry in a few minutes",
        "Check your connection"),
    523: _e("Server Unreachable", "The site's server can't be reached.",
        "Try again later", "Contact the site owner"),
    524: _e(
        "Response Timeout",
        "The server connected but never replied in time.",
        "Wait and retry",
        "Try again later"),
    525: _e(
        "Secure Handshake Failed",
        "A secure connection to the server couldn't be made.",
        "Try again later",
        "Contact the site owner"),
    526: _e(
        "Invalid Certificate",
        "The server's security certificate is not valid.",
        "Don't enter sensitive info",
        "Try again later"),
    530: _e(
        "Site Unavailable",
        "The site is frozen or blocked at its network edge.",
        "Try again later",
        "Contact the site owner"),
  };

  late final Map<String, Map<String, String>> _networkErrorDetails = {
    "DNS": _e("Site Not Found", "The address couldn't be resolved.",
        "Check the spelling", "Check your connection"),
    "OFFLINE": _e("No Internet", "You're not connected to the internet.",
        "Turn on Wi-Fi or mobile data", "Disable airplane mode"),
    "NETWORK_CHANGED": _e(
        "Network Changed",
        "Your connection changed while loading.",
        "Refresh the page",
        "Check your connection"),
    "TIMEOUT": _e("Connection Timed Out", "The site took too long to respond.",
        "Check your connection", "Try again later"),
    "CONNECTION_REFUSED": _e(
        "Connection Refused",
        "The server refused your connection.",
        "Try again later",
        "Check the address and port"),
    "CONNECTION_RESET": _e(
        "Connection Interrupted",
        "The connection dropped mid-load.",
        "Refresh the page",
        "Switch networks and retry"),
    "CONNECTION_FAILED": _e(
        "Connection Failed",
        "A connection to the server couldn't be made.",
        "Check your connection",
        "Try again later"),
    "UNREACHABLE": _e("Server Unreachable", "There is no route to this server.",
        "Check your connection", "Try a different network"),
    "EMPTY_RESPONSE": _e(
        "Empty Response",
        "The server closed the connection without sending data.",
        "Refresh the page",
        "Try again later"),
    "INCOMPLETE": _e(
        "Incomplete Response",
        "The page data arrived damaged or cut short.",
        "Refresh the page",
        "Switch networks and retry"),
    "SSL": _e(
        "Not Secure",
        "This site's security certificate can't be trusted.",
        "Don't enter sensitive info",
        "Check your device date and time"),
    "SSL_PROTOCOL": _e(
        "Secure Connection Failed",
        "A secure channel couldn't be established.",
        "Try again later",
        "Check your device date and time"),
    "CLEARTEXT": _e(
        "Insecure Connection Blocked",
        "This site uses plain http, which is blocked.",
        "Try the secure (https) address",
        "Contact the site owner"),
    "REDIRECT_LOOP": _e(
        "Too Many Redirects",
        "The page keeps redirecting in circles.",
        "Clear cookies for this site",
        "Try again later"),
    "BAD_URL": _e("Invalid Address", "This web address is not valid.",
        "Check for typos", "Use a full address like https://example.com"),
    "UNSUPPORTED_SCHEME": _e(
        "Can't Open Link",
        "This type of link isn't supported.",
        "Open it in another app",
        "Use an http or https link"),
    "PROXY": _e("Proxy Error", "The proxy connection failed.",
        "Check proxy settings", "Disable the proxy and retry"),
    "BLOCKED": _e("Blocked", "This request was blocked before it loaded.",
        "Check your shield settings", "Try another page"),
    "FILE_NOT_FOUND": _e("File Not Found", "The local file couldn't be found.",
        "Check the file path", "Pick the file again"),
    "UNKNOWN": _e(
        "Something Went Wrong",
        "The page failed to load for an unknown reason.",
        "Refresh the page",
        "Try again later"),
  };

  final Set<int> _httpSkipStatuses = {401, 403, 407, 503};

  String _networkErrorKey(String d) {
    final s = d.toUpperCase();
    if (s.contains("NAME_NOT_RESOLVED") || s.contains("NAME_RESOLUTION"))
      return "DNS";
    if (s.contains("INTERNET_DISCONNECTED")) return "OFFLINE";
    if (s.contains("NETWORK_CHANGED") || s.contains("NETWORK_ACCESS_DENIED"))
      return "NETWORK_CHANGED";
    if (s.contains("TIMED_OUT") || s.contains("TIMEOUT")) return "TIMEOUT";
    if (s.contains("CONNECTION_REFUSED")) return "CONNECTION_REFUSED";
    if (s.contains("CONNECTION_RESET") ||
        s.contains("CONNECTION_CLOSED") ||
        s.contains("CONNECTION_ABORTED")) return "CONNECTION_RESET";
    if (s.contains("ADDRESS_UNREACHABLE")) return "UNREACHABLE";
    if (s.contains("CONNECTION_FAILED")) return "CONNECTION_FAILED";
    if (s.contains("EMPTY_RESPONSE")) return "EMPTY_RESPONSE";
    if (s.contains("INCOMPLETE_CHUNKED") ||
        s.contains("CONTENT_LENGTH_MISMATCH") ||
        s.contains("CONTENT_DECODING")) return "INCOMPLETE";
    if (s.contains("CERT") ||
        s.contains("SSL_VERSION") ||
        s.contains("BAD_SSL")) return "SSL";
    if (s.contains("SSL")) return "SSL_PROTOCOL";
    if (s.contains("CLEARTEXT")) return "CLEARTEXT";
    if (s.contains("TOO_MANY_REDIRECTS") || s.contains("REDIRECT"))
      return "REDIRECT_LOOP";
    if (s.contains("INVALID_URL") || s.contains("INVALID_REDIRECT"))
      return "BAD_URL";
    if (s.contains("UNKNOWN_URL_SCHEME")) return "UNSUPPORTED_SCHEME";
    if (s.contains("PROXY") || s.contains("TUNNEL")) return "PROXY";
    if (s.contains("BLOCKED")) return "BLOCKED";
    if (s.contains("FILE_NOT_FOUND")) return "FILE_NOT_FOUND";
    return "UNKNOWN";
  }

  String _htmlEscape(String s) => s
      .replaceAll("&", "&amp;")
      .replaceAll("<", "&lt;")
      .replaceAll(">", "&gt;")
      .replaceAll('"', "&quot;");

  String _buildErrorPage(Map<String, String> details, String codeLabel) {
    final tRexCss = _tRexCss;
    final tRexHtml = _tRexHtml;
    return """<!DOCTYPE html><html><head><meta name="viewport" content="width=device-width, initial-scale=1"><style>$tRexCss</style><style>body{padding:12px;margin:12px;}.interstitial-wrapper{font-family:monospace;padding:20px;max-width:600px;margin:auto;}h2{color:#444;}ul{padding:0;list-style:none;}li:before{content:'• ';color:gray;}</style></head><body>$tRexHtml<div class="interstitial-wrapper"><p class="ni">${details["title"]}</p><h2>${details["message"]}</h2>${details["tips"]}<p class="error-details">${_htmlEscape(codeLabel)}</p></div></body></html>""";
  }

  final Set<String> _insecureFlagKeys = {
    "DNS",
    "OFFLINE",
    "NETWORK_CHANGED",
    "TIMEOUT",
    "CONNECTION_REFUSED",
    "CONNECTION_RESET",
    "CONNECTION_FAILED",
    "UNREACHABLE",
    "SSL",
    "SSL_PROTOCOL",
    "PROXY",
  };

  String _lastLoad = '';
  int _lastLoadMs = 0;

  String _lastStartHost = '';

  bool _gotStart = false;
  String _lastStopUrl = '';

  late final isLocalScheme =
      textEditingController.text.startsWith('file:///') ||
          textEditingController.text.startsWith('content://');

  Future<void> getcertnw() async {
    if (isLocalScheme) return;
    final fetchedUrl = (await myController?.getUrl())?.toString();
    final host = Uri.tryParse(fetchedUrl.toString())?.host ?? '';

    await shieldSettings.netErr(host);

    if (shieldSettings.rClr) {
      if (mounted) {
        setState(() {
          websiteInfo = 'Loading info...';
        });
      }

      if (fetchedUrl == null || fetchedUrl.isEmpty) return;

      try {
        final host = Uri.parse(fetchedUrl).host;
        if (host.isEmpty) return;

        initialDomain = host;

        if (_siteInfoCache.containsKey(host)) {
          if (mounted) {
            setState(() {
              websiteInfo = _siteInfoCache[host]!;
            });
          }
        } else {
          final results = await Future.wait([
            getIpAddress(host),
            getCertificateDetails(host, host),
          ]);

          final info = 'Domain: $host\n'
              'IP Address: ${results[0]}\n'
              'Certificate Info:\n${results[1].toString().trim()}';

          _siteInfoCache[host] = info;

          if (mounted) {
            setState(() {
              websiteInfo = info;
            });
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            websiteInfo = 'Failed to load info for this site.';
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          ess = false;
          connectionsecure = false;
          sitessl = false;
        });
      }
    }
  }

  double gwndprogress_function = 0.0;
  int _loadId = 0; // id of the current load; old loops stop when it changes
  bool _loadActive = false; // true only while a page is really loading
  int _loadTicks = 0; // counts time for the 30 second safety

// Call from onLoadStart
  void startLoadProgress() {
    _loadTicks = 0;
    if (_loadActive)
      return; // already running (redirects etc.), keep going, don't restart
    _loadActive = true;
    final myId = ++_loadId;
    setState(() {
      progresscolor_swip = true;

      gwndprogress_function = 0.06;
    });
    _trickleProgress(myId);
  }

  Future<void> _trickleProgress(int myId) async {
    while (mounted && myId == _loadId) {
      await Future.delayed(const Duration(milliseconds: 250));
      if (!mounted || myId != _loadId) return;
      _loadTicks++;
      setState(() {
        gwndprogress_function +=
            (0.9 - gwndprogress_function) * 0.06; // creeps, never reaches 90%
      });
      if (_loadTicks > 120) {
        // safety: 30 seconds with no stop signal
        finishLoadProgress();
        return;
      }
    }
  }

// Call from onLoadStop
  Future<void> finishLoadProgress() async {
    if (!_loadActive) return; // extra stop calls are ignored
    _loadActive = false;
    final myId = ++_loadId; // also stops the creeping loop
    if (!mounted) return;
    setState(() {
      progresscolor_swip = false;
      gwndprogress_function = 1.0;
    });
    await Future.delayed(const Duration(milliseconds: 666));
    if (!mounted || myId != _loadId) return; // new load started, so don't hide
    setState(() => gwndprogress_function = 0.0);
  }

  void run2seclat() {
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return; // screen was closed in the meantime, so do nothing

      finishLoadProgress();
    });
  }

  bool progresscolor_swip = true;
  String _prevUrl =
      ''; // page that was really showing before the last counter reset
  int _prevCount = 0; // that page's block count
  int _prevMs = 0; // when it was saved

  bool _fixingBar = false;
  String _lastGoodBar = '';

// true only for a real http or https URL
// true only for a real http or https URL
  bool _isWebUrl(String s) {
    final u = Uri.tryParse(s.trim());
    if (u == null) return false;
    final sc = u.scheme.toLowerCase();
    return sc == 'http' || sc == 'https';
  }

// true only for a local file URL like file:///data/user/0/.../x.mp4
  bool _isLocalFileUrl(String s) {
    final t = s.trim();
    final u = Uri.tryParse(t);
    if (u == null) return false;
    if (u.scheme.toLowerCase() != 'file') return false;
    // require file:/// form (empty authority) and a real path
    if (u.host.isNotEmpty) return false;
    return u.path.length > 1;
  }

// matches things like intent://, market://, mailto:, javascript:, data:
  final RegExp _badBar = RegExp(
    r'^\s*(?:[a-z][a-z0-9+.\-]*://|(?:intent|market|mailto|tel|sms|geo|javascript|data|blob|file|content):)',
    caseSensitive: false,
  );

// the super guard: runs on EVERY change of the URL bar text
  void _guardBar() {
    if (_fixingBar) return;

    final t = textEditingController.text;
    final bad = _badBar.hasMatch(t) && !_isWebUrl(t) && !_isLocalFileUrl(t);
    if (!bad) {
      _lastGoodBar = t;
      return;
    }
    debugPrint(' ☣ [PS] BAR GUARD blocked "$t"\n${StackTrace.current}');
    _fixingBar = true;
    textEditingController.value = TextEditingValue(
      text: _lastGoodBar,
      selection: TextSelection.collapsed(offset: _lastGoodBar.length),
    );
    _fixingBar = false;
  }

// ================= CUSTOM CONTEXT MENU =================
  bool _ctxBusy = false;

// ---------- WIRE THESE 3 TO YOUR EXISTING FUNCTIONS ----------
  Future<void> _ctxNewTab(String url) async {
    await _openNewTab(url);
  }

  Future<void> _ctxSave(
      {String? url,
      Uint8List? bytes,
      required String name,
      String mime = ''}) async {
    // url   = normal http(s) file -> give it to your download manager
    // bytes = data:/blob:/svg/canvas image already in memory -> give it to your MediaStore saver
    // _ctxToast('Download is not wired yet');
    await downloadManager.downloadFile(url: url.toString());
  }

  Future<void> _ctxShare(String text) async {
    Share.share(text);
  }
// ---------------------------------------------------------------

// the page script: watches the finger, reads the real element, sends it to Dart

// ---------- small helpers ----------
  bool _ctxWeb(String u) => u.startsWith('http://') || u.startsWith('https://');

  void _ctxToast(String m) {
    if (!mounted) return;
    Fluttertoast.showToast(msg: '$m');
  }

  bool _ctxIsTrack(String k, String host) {
    final l = k.toLowerCase();
    if (l.startsWith('utm_') ||
        l.startsWith('pk_') ||
        l.startsWith('mtm_') ||
        l.startsWith('hsa_') ||
        l.startsWith('oly_')) return true;
    const exact = {
      'fbclid',
      'gclid',
      'gclsrc',
      'dclid',
      'gbraid',
      'wbraid',
      'msclkid',
      'yclid',
      'twclid',
      'ttclid',
      'li_fat_id',
      'igshid',
      'igsh',
      'mc_cid',
      'mc_eid',
      '_hsenc',
      '_hsmi',
      '__hssc',
      '__hstc',
      'vero_id',
      'ref_src',
      'ref_url',
      'spm',
      'scid',
      'trk',
      'cmpid',
      's_cid',
      'ocid',
      'soc_src',
      'soc_trk'
    };
    if (exact.contains(l)) return true;
    if ((l == 'si' || l == 'feature') &&
        (host.contains('youtu') || host.contains('spotify'))) return true;
    return false;
  }

// removes tracking params and unwraps redirect links (google.com/url?q=...)
  String _ctxClean(String url) {
    try {
      var u = Uri.parse(url);
      var changed = false;
      final h = u.host.toLowerCase();
      String? inner;
      if (h.contains('google.') && u.path == '/url') {
        inner = u.queryParameters['q'] ?? u.queryParameters['url'];
      } else if (h.endsWith('facebook.com') && u.path.startsWith('/l.php')) {
        inner = u.queryParameters['u'];
      } else if (h.endsWith('youtube.com') && u.path == '/redirect') {
        inner = u.queryParameters['q'];
      } else if (h == 'out.reddit.com') {
        inner = u.queryParameters['url'];
      }
      if (inner != null && _ctxWeb(inner)) {
        u = Uri.parse(inner);
        changed = true;
      }
      final host = u.host.toLowerCase();
      final keep = <String, List<String>>{};
      u.queryParametersAll.forEach((k, v) {
        if (_ctxIsTrack(k, host)) {
          changed = true;
        } else {
          keep[k] = v;
        }
      });
      if (!changed) return url;
      return Uri(
        scheme: u.scheme,
        userInfo: u.userInfo,
        host: u.host,
        port: u.hasPort ? u.port : null,
        path: u.path,
        queryParameters: keep.isEmpty ? null : keep,
        fragment: u.hasFragment ? u.fragment : null,
      ).toString();
    } catch (_) {
      return url;
    }
  }

// file name from the url or mime type
  String _ctxName(String url, String mime, String fallback) {
    var n = '';
    try {
      final segs =
          Uri.parse(url).pathSegments.where((s) => s.isNotEmpty).toList();
      if (segs.isNotEmpty) n = Uri.decodeComponent(segs.last);
    } catch (_) {}
    n = n.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1f]'), '_');
    if (n.isEmpty) n = fallback;
    const ext = {
      'image/png': 'png',
      'image/jpeg': 'jpg',
      'image/jpg': 'jpg',
      'image/webp': 'webp',
      'image/gif': 'gif',
      'image/svg+xml': 'svg',
      'image/avif': 'avif',
      'image/bmp': 'bmp',
      'image/x-icon': 'ico',
      'image/vnd.microsoft.icon': 'ico'
    };
    final e = ext[mime.toLowerCase()];
    if (e != null && !RegExp(r'\.[A-Za-z0-9]{2,5}$').hasMatch(n)) n = '$n.$e';
    return n;
  }

// bytes of data: / blob: / inline svg / canvas images
  Future<Map<String, dynamic>?> _ctxBytes(Map img) async {
    try {
      if ('${img['kind']}' == 'svg') {
        return {
          'bytes': Uint8List.fromList(utf8.encode('${img['svg']}')),
          'mime': 'image/svg+xml'
        };
      }
      final u = '${img['url'] ?? ''}';
      if (u.startsWith('data:')) {
        final i = u.indexOf(',');
        if (i < 0) return null;
        final head = u.substring(5, i);
        final body = Uri.decodeComponent(u.substring(i + 1));
        final bytes = head.contains(';base64')
            ? base64Decode(body.replaceAll(RegExp(r'\s'), ''))
            : utf8.encode(body);
        final mime = head.split(';').first;
        return {
          'bytes': Uint8List.fromList(bytes),
          'mime': mime.isEmpty ? 'text/plain' : mime
        };
      }
      if (u.startsWith('blob:')) {
        final r = await myController?.callAsyncJavaScript(
            functionBody: 'return await window.__psBytes(u);',
            arguments: {'u': u});
        final v = r?.value;
        if (v is String && v.isNotEmpty) {
          final m = jsonDecode(v);
          return {'bytes': base64Decode('${m['b64']}'), 'mime': '${m['mime']}'};
        }
      }
    } catch (e) {
      debugPrint(' ☣ [PS] CTX bytes failed $e');
    }
    return null;
  }

  Future<void> _ctxSaveImage(Map img) async {
    var u = '${img['url'] ?? ''}';
    final kind = '${img['kind'] ?? ''}';
    final svg = '${img['svg'] ?? ''}';

    if (u.isEmpty && kind == 'svg' && svg.isNotEmpty) {
      u = 'data:image/svg+xml;base64,${base64Encode(utf8.encode(svg))}';
    }

    if (u.isEmpty) {
      _ctxToast('Could not read this image');
      return;
    }

    await downloadManager.downloadFile(url: u);
  }

// copies the picture itself; if the browser refuses, copies the link instead
  // Future<void> _ctxCopyImage(String u) async {
  //   var res = '';
  //   try {
  //     final r = await myController?.callAsyncJavaScript(
  //         functionBody: 'return await window.__psCopyImg(u);',
  //         arguments: {'u': u});
  //     res = '${r?.value}';
  //   } catch (_) {}
  //   if (res == 'ok') {
  //     _ctxToast('Image copied');
  //     return;
  //   }
  //   debugPrint(' ☣ [PS] CTX copy image failed: $res');
  //   if (_ctxWeb(u)) {
  //     await Clipboard.setData(ClipboardData(text: u));
  //     _ctxToast('Could not copy the picture, link copied instead');
  //   } else {
  //     _ctxToast('Could not copy this image');
  //   }
  // }

// preview box. http images are checked by Shield first
  Future<Widget> _ctxPreview(Map img) async {
    const icon = Icon(Icons.image_outlined, color: Color(0xFF666666), size: 30);
    Widget box(Widget c) => ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Container(
              width: 76,
              height: 76,
              color: const Color(0xFFF1F1F1).pt,
              alignment: Alignment.center,
              child: c),
        );
    try {
      final u = '${img['url'] ?? ''}';
      if ('${img['kind']}' == 'svg') return box(icon);
      if (_ctxWeb(u)) {
        final blocked = await shouldBlockUrl(u, myController);
        if (blocked == true) return box(icon);
        return box(Image.network(u,
            width: 76,
            height: 76,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => icon));
      }
      final b = await _ctxBytes(img);
      if (b == null) return box(icon);
      return box(Image.memory(b['bytes'] as Uint8List,
          width: 76,
          height: 76,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => icon));
    } catch (_) {
      return box(icon);
    }
  }

  Widget _ctxRow(BuildContext dctx, IconData icon, String label,
      Future<void> Function() run) {
    return InkWell(
      onTap: () async {
        Navigator.of(dctx).pop();
        try {
          await run();
        } catch (e) {
          debugPrint(' ☣ [PS] CTX action failed $e');
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(children: [
          Icon(icon, size: 20, color: const Color(0xFF222222).pt),
          const SizedBox(width: 14),
          Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontFamily: 'BBQ',
                      letterSpacing: -2,
                      wordSpacing: 3,
                      color: Color(0xFF111111).pt,
                      fontSize: 14.5))),
        ]),
      ),
    );
  }

// the page script calls this
  void _ctxOnJs(List args) {
    if (args.isEmpty || _ctxBusy || !mounted) return;
    if (textEditingController.text.contains('file:///')) return;
    try {
      final v = jsonDecode('${args[0]}');
      if (v is Map) {
        debugPrint(' ☣ [PS] CTX payload (pointer cancelled: ${v['c']})');
        _ctxShowMenu(Map<String, dynamic>.from(v));
      }
    } catch (_) {}
  }

  Future<void> _ctxShowMenu(Map<String, dynamic> info) async {
    if (info['edit'] == true) return; // typing field: leave it alone
    _ctxBusy = true;
    try {
      final Map? img = info['img'] is Map ? info['img'] as Map : null;
      final Map? vid = info['vid'] is Map ? info['vid'] as Map : null;
      final String sel = '${info['sel'] ?? ''}';
      String lu = '';
      String ltxt = '';
      if (info['link'] is Map) {
        lu = '${info['link']['url'] ?? ''}';
        ltxt = '${info['link']['text'] ?? ''}'.trim();
        final sc = (Uri.tryParse(lu)?.scheme ?? '').toLowerCase();
        if (sc == 'javascript' || sc == 'data' || sc == 'blob') lu = '';
      }
      final String iu = img == null ? '' : '${img['url'] ?? ''}';
      final String vu = vid == null ? '' : '${vid['url'] ?? ''}';

      final rows = <Map<String, dynamic>>[];
      void add(IconData i, String t, Future<void> Function() f) =>
          rows.add({'i': i, 't': t, 'f': f});
      Future<void> open(String u) async {
        // goes through shouldOverrideUrlLoading, so block check + host settings apply
        await myController?.evaluateJavascript(
            source: 'location.href=${jsonEncode(u)}');
      }

      Future<void> copy(String s, String done) async {
        await Clipboard.setData(ClipboardData(text: s));
        _ctxToast(done);
      }

      // ---- link ----
      if (lu.isNotEmpty) {
        final sc = (Uri.tryParse(lu)?.scheme ?? '').toLowerCase();
        if (_ctxWeb(lu)) {
          add(Icons.open_in_browser, 'Open link', () => open(lu));
          add(Icons.tab, 'Open in new tab', () => _ctxNewTab(lu));
        } else if (['mailto', 'tel', 'sms', 'geo'].contains(sc)) {
          add(Icons.open_in_new, 'Open', () async {
            openLINK(lu);
          });
        }
        add(Icons.link, 'Copy link', () => copy(lu, 'Link copied'));
        final cl = _ctxWeb(lu) ? _ctxClean(lu) : lu;
        if (cl != lu) {
          add(Icons.cleaning_services_outlined, 'Copy clean link',
              () => copy(cl, 'Clean link copied'));
        }
        if (ltxt.isNotEmpty && ltxt != lu) {
          add(Icons.text_fields, 'Copy link text',
              () => copy(ltxt, 'Text copied'));
        }
        if (_ctxWeb(lu)) {
          add(Icons.share_outlined, 'Share link', () => _ctxShare(lu));
        }
      }

      // ---- image / svg / canvas ----
      if (img != null) {
        final isSvg = '${img['kind']}' == 'svg';
        if (_ctxWeb(iu)) {
          add(Icons.image_outlined, 'Open image', () => open(iu));
          add(Icons.tab, 'Open image in new tab', () => _ctxNewTab(iu));
        }
        if (isSvg) {
          add(Icons.code, 'Copy SVG code',
              () => copy('${img['svg']}', 'SVG code copied'));
        } else {
          // add(Icons.copy_all_outlined, 'Copy image', () => _ctxCopyImage(iu));
        }
        if (_ctxWeb(iu)) {
          add(Icons.link, 'Copy image link',
              () => copy(iu, 'Image link copied'));
        }
        add(Icons.download, isSvg ? 'Download SVG' : 'Download image',
            () => _ctxSaveImage(img));
      }

      // ---- video / audio ----
      if (vid != null && _ctxWeb(vu)) {
        final w = '${vid['kind']}' == 'audio' ? 'audio' : 'video';
        add(Icons.open_in_browser, 'Open $w', () => open(vu));
        add(Icons.link, 'Copy $w link', () => copy(vu, 'Link copied'));
        if (!vu.contains('.m3u8') && !vu.contains('.mpd')) {
          add(Icons.download_outlined, 'Download $w',
              () => _ctxSave(url: vu, name: _ctxName(vu, '', w)));
        }
      }

      // ---- selected text ----
      // if (sel.isNotEmpty) {
      //   add(Icons.content_copy_outlined, 'Copy text',
      //       () => copy(sel, 'Text copied'));
      // }

      if (rows.isEmpty || !mounted) return;

      final Widget? preview = img == null
          ? null
          : await _ctxPreview(img).timeout(const Duration(seconds: 2),
              onTimeout: () => const SizedBox());
      if (!mounted) return;

      final String title = lu.isNotEmpty
          ? lu
          : _ctxWeb(iu)
              ? iu
              : _ctxWeb(vu)
                  ? vu
                  : (img != null
                      ? ('${img['kind']}' == 'svg' ? 'SVG image' : 'Image')
                      : '');
      final num iw = img == null ? 0 : (img['w'] is num ? img['w'] as num : 0);
      final num ih = img == null ? 0 : (img['h'] is num ? img['h'] as num : 0);
      final String sub = iw > 0 ? '$iw × $ih' : '';

      searchbar = true;
      await showDialog(
        context: context,
        builder: (dctx) {
          const div =
              Divider(height: 1, thickness: 1, color: Color(0xFFE6E6E6));
          final items = <Widget>[];
          if (title.isNotEmpty || preview != null) {
            items.add(Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (preview != null) ...[preview, const SizedBox(width: 12)],
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(title,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Color(0xFF111111).pt,
                              fontSize: 13.5,
                              fontFamily: 'OCRF',
                              height: 1.3)),
                      if (sub.isNotEmpty)
                        Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(sub,
                                style: TextStyle(
                                    fontFamily: 'OCRF',
                                    color: Color(0xFF666666).pt,
                                    fontSize: 12))),
                    ])),
              ]),
            ));
          }
          for (var i = 0; i < rows.length; i++) {
            if (items.isNotEmpty) items.add(div);
            items.add(_ctxRow(
                dctx,
                rows[i]['i'] as IconData,
                rows[i]['t'] as String,
                rows[i]['f'] as Future<void> Function()));
          }
          return AlertDialog(
            backgroundColor: Colors.white.pt,
            surfaceTintColor: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            contentPadding: EdgeInsets.zero,
            content: SizedBox(
              width: double.maxFinite,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thumbColor: WidgetStateProperty.all(
                        const Color.fromARGB(255, 214, 214, 214).pt),
                    thickness: WidgetStateProperty.all(4),
                    radius: const Radius.circular(4),
                  ),
                  child: Scrollbar(
                    thumbVisibility: true,
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      children: items,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } finally {
      _ctxBusy = false;
    }
  }

  int? _authPopupWindowId; // null = no login popup open
// ===== LOOP GUARD (count loads, show error page) =====
// ===== LOOP GUARD v3 =====
  final Map<String, List<int>> _guardHits = {};
  int _guardMuteUntil = 0;

// true = same page reached 3 times in 60 sec without a user tap
  bool _guardLoop(Uri? url, bool hasGesture, bool isMainFrame) {
    if (url == null || hasGesture || !isMainFrame) return false;
    if (url.scheme != 'http' && url.scheme != 'https') return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_guardHits.length > 200) _guardHits.clear();
    final hits = _guardHits.putIfAbsent('${url.host}${url.path}', () => []);
    hits.removeWhere((t) => now - t > 60000);
    hits.add(now);
    return hits.length >= 6;
  }

  void _guardKill(InAppWebViewController c, String host) {
    _guardHits.clear();
    _guardMuteUntil = DateTime.now().millisecondsSinceEpoch + 3000;
    Future.delayed(const Duration(milliseconds: 50), () async {
      try {
        await c.stopLoading();
        await c.loadData(data: rCLs(host), historyUrl: WebUri(host));
      } catch (e) {
        debugPrint('⚠️ guard kill failed: $e');
      }
    });
  }

// ===== END LOOP GUARD v3 =====

  DateTime _pesumsLastGhostTap = DateTime.fromMillisecondsSinceEpoch(0);

  bool _pesumsSameSite(String a, String b) {
    a = a.toLowerCase();
    b = b.toLowerCase();
    return a == b || a.endsWith('.$b') || b.endsWith('.$a');
  }

// true when a popup or navigation right after a tap on an invisible layer leaves the site
  bool pesumsGhostTapLeavesSite(String? targetUrl, String? pageUrl) {
    if (DateTime.now().difference(_pesumsLastGhostTap).inMilliseconds > 1500)
      return false;
    final t = Uri.tryParse(targetUrl ?? '');
    final p = Uri.tryParse(pageUrl ?? '');
    if (t == null || p == null || t.host.isEmpty || p.host.isEmpty)
      return false;
    return !_pesumsSameSite(t.host, p.host);
  }

  Stack pesumsWebView() {
// debugPrint('BUILDING InAppWebView for tab ${widget.permanentTabKey}');

    return Stack(
      children: [
        Center(
          child: Container(
              child: !achilles.isInitialized
                  ? const SizedBox()
                  : Obx(
                      () {
                        return GestureDetector(
                          child: InAppWebView(
                            initialSettings: achilles.buildWebViewSettings(),
                            keepAlive: _getKeepAlive(widget.permanentTabKey),
                            key: ValueKey(widget.permanentTabKey),

                            findInteractionController:
                                findInteractionController,

                            onEnterFullscreen: (controller) {
                              // if (achilles.callbacks.value == false) return;

                              SystemChrome.setEnabledSystemUIMode(
                                  SystemUiMode.immersiveSticky);
                              SystemChrome.setPreferredOrientations(
                                  [DeviceOrientation.landscapeLeft]);
                            },
                            onExitFullscreen: (controller) {
                              SystemChrome.setEnabledSystemUIMode(
                                  SystemUiMode.manual,
                                  overlays: [
                                    SystemUiOverlay.top,
                                    SystemUiOverlay.bottom
                                  ]);
                              SystemChrome.setPreferredOrientations(
                                  [DeviceOrientation.portraitUp]);
                            },

                            onWebViewCreated: (controller) async {
                              PesumsMedia.attach(controller);
                              PesumsWeb.attach(controller);
                              controller.addJavaScriptHandler(
                                  handlerName: 'psCtx',
                                  callback: (args) {
                                    _ctxOnJs(args);
                                    return null;
                                  });
                              achilles.blockcounter.value = -1;
                              achilles.restoreBlockCount(
                                  int.parse(widget.permanentTabKey));

                              SystemChrome.setSystemUIOverlayStyle(
                                  pesumsBars());

                              shieldSettings.setController(
                                  int.parse(widget.permanentTabKey),
                                  controller);
                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsBlobReady',
                                callback: (args) {
                                  if (args.length < 4) return;
                                  final blobUrl = args[0]?.toString() ?? '';
                                  final base64 = args[1]?.toString() ?? '';
                                  if (blobUrl.isEmpty || base64.isEmpty) return;
                                  if (base64.length > 200 * 1024 * 1024)
                                    return; // memory protection
                                  downloadManager.pendingBlobs[blobUrl] = {
                                    'data': base64,
                                    'size': args[2],
                                    'type': args[3]?.toString() ??
                                        'application/octet-stream',
                                  };
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsTapGuard',
                                callback: (args) {
                                  if (args.isNotEmpty && args[0] is Map) {
                                    final m = Map<String, dynamic>.from(
                                        args[0] as Map);

                                    if (m['reason'] == 'ghost-watch')
                                      _pesumsLastGhostTap = DateTime.now();
                                    debugPrint(
                                      '[TapGuard] ${m['reason']} ${m['tag']} op=${m['opacity']} frac=${m['frac']} -> ${m['href']} @ ${m['page']}',
                                    );
                                  }
                                  return null;
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsPageLoaded',
                                callback: (args) {
                                  final pageUrl =
                                      args.isNotEmpty ? args[0].toString() : '';
                                  debugPrint(
                                      '⏱ ✅ JS says page load complete: $pageUrl');

                                  return null;
                                },
                              );

// inside onWebViewCreated:

//  controller.loadUrl(urlRequest: URLRequest(url: WebUri(url)));
//                               if (!shieldSettings.initialLinkConsumed) {
//                                 shieldSettings.initialLinkConsumed = true;
//                                 final uri = await _appLinks.getInitialLink();
//                                 if (uri.toString().contains('.')) {
//                                   shieldSettings.loadUrl(uri.toString(),controller);
//                                 }
//                               } else {
//                                 shieldSettings.initialLinkConsumed = false;

//                               shieldSettings.handleShortcutAction(controller);
//                               }

                              final url = await controller.getUrl();
                              shieldSettings.webViewController = controller;
                              setState(() {
                                achilles.currentUrl.value = url.toString();
                              });
                              final String thisTabKey = widget.permanentTabKey;

                              final bool isAlive = achilles.keepAliveMap
                                  .containsKey(widget.permanentTabKey);
                              if (!isAlive) {
// debugPrint('🪽 ITS NOT ALIVE AT ALL');

                                achilles.keepAliveMap
                                    .remove(widget.permanentTabKey);
                                achilles.loadedKeys
                                    .remove(int.parse(widget.permanentTabKey));
                                if (url != null &&
                                    url.toString().contains('.')) {
                                  shieldSettings.loadUrl(
                                      url.toString(), controller);
                                }
                              }

                              if (url.toString().isNotEmpty &&
                                  url.toString() != 'null') {
// debugPrint('🪽 IM CHANGING THE TEXT VALUE');

                                if (url.toString().startsWith('http://')) {
                                  setState(() {
                                    isInsecureConnection = true;
                                  });
                                } else {
                                  setState(() {
                                    isInsecureConnection = false;
                                  });
                                }
                                setState(() {
                                  shieldSettings.search = true;
                                  shieldSettings.userissearching = false;
                                  if (shieldSettings.userissearching == false) {
                                    textEditingController.text = url.toString();
                                    debugPrint(
                                        'text editing is getting $url this url from ONWEBVIEWCREATED');
                                  }
                                });
                                await getcertnw();
                              } else {
                                setState(() {
// debugPrint('🪽 EMPTY TAB');

                                  shieldSettings.search = false;
                                  shieldSettings.userissearching = true;
                                  if (shieldSettings.userissearching == false) {
                                    textEditingController.text = '';
                                  }
                                });
                              }

                              logger.log('🔑🔑🔑 onWebViewCreated',
                                  {'url': url.toString()});
                              debugPrint(
                                  '🔑 onWebViewCreated | tabKey=$thisTabKey | url=$url');
                              if (url != null) {
                                setState(() {
                                  textwaschanged = false;
                                });
                              }
                              achilles.callbacks.value = true;
                              if (mounted) {
                                setState(() {
                                  searchbar = true;
                                  gwndprogress_function = 0.0;
                                });
                              }
                              achilles.currentUrl.value = url?.toString() ?? '';

                              final host =
                                  Uri.tryParse(url.toString())?.host ?? '';

                              shieldSettings.netErr(host);

                              // ── JS HANDLERS ──

                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsTestHandler',
                                callback: (args) {
                                  debugPrint("Received from JS: ${args[0]}");
                                  return {"status": "received"};
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsBlocked',
                                callback: (args) {
                                  if (!mounted) return;
                                  setState(() {
                                    achilles.incrementBlockCount(
                                        int.parse(widget.permanentTabKey));
                                  });
                                },
                              );
                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsDownloadUrl',
                                callback: (args) async {
                                  if (!pas.downloading)
                                    return; // respect the Settings switch
                                  if (_jsTooFast('dl', 1500))
                                    return; // pages can't spam downloads
                                  final realUrl =
                                      args.isNotEmpty ? args[0].toString() : '';
                                  if (realUrl.isEmpty) return;
                                  await downloadManager.downloadFile(
                                      url: realUrl);
                                },
                              );
                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsPopupUrl',
                                callback: (args) async {
                                  final realUrl =
                                      args.isNotEmpty ? args[0].toString() : '';
                                  if (_jsTooFast('popup', 1500)) return;
                                  debugPrint('pesumsPopupUrl $realUrl');
                                  if (realUrl.isEmpty ||
                                      !realUrl.contains('.')) {
                                    Fluttertoast.showToast(
                                        msg: 'Nope $realUrl');
                                    return;
                                  }

                                  final blocked =
                                      await shouldBlockUrl(realUrl, controller);
                                  if (blocked) {
                                    setState(() {
                                      achilles.incrementBlockCount(
                                          int.parse(widget.permanentTabKey));
                                    });
                                    return; // popup destination is blocked — never open the new tab
                                  }

                                  achilles.callbacks.value = true;
                                  achilles.currentUrl.value = realUrl;

                                  await _openNewTab(realUrl);

                                  final host =
                                      Uri.tryParse(realUrl)?.host ?? '';
                                  final key = int.parse(widget.permanentTabKey);
                                  await achilles.applyHostSettings(host);
                                  achilles.snapshotWebKeySettings(key, host);
                                },
                              );
                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsAuthPopup',
                                callback: (args) {
                                  PopupTabStack.markAuthPopupExpected();
                                },
                              );
                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsBeforeLoad',
                                callback: (args) {
                                  final incomingUrl = args.isNotEmpty
                                      ? args[0]?.toString() ?? ''
                                      : '';
                                  final incomingHost =
                                      Uri.tryParse(incomingUrl)?.host ?? '';
                                  final currentHost =
                                      Uri.tryParse(achilles.currentUrl.value)
                                              ?.host ??
                                          '';
                                  shieldSettings.trace(
                                      'pesumsBeforeLoad', incomingHost);

                                  debugPrint(
                                      '🔔 pesumsBeforeLoad | incomingHost=$incomingHost | currentHost=$currentHost');

                                  if (currentHost.isNotEmpty &&
                                      currentHost == incomingHost) {
                                    achilles.callbacks.value = true;

                                    debugPrint(
                                        '✅ pesumsBeforeLoad | UNLOCKED — host match: $incomingHost');
                                  }

                                  if (mounted) {
                                    setState(() {
                                      searchbar = true;
                                      shieldSettings.search = true;
                                    });
                                  }
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'pageLoadComplete',
                                callback: (args) {
                                  if (mounted) {
                                    if (!shieldSettings.userissearching) {
                                      setState(() {
                                        searchbar = true;
                                        ismainframeloading = false;
                                        shieldSettings.search = true;
                                      });
                                    }
                                  }
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'pesumsExternalScheme',
                                callback: (args) {
                                  final url = args.isNotEmpty
                                      ? args[0]?.toString()
                                      : null;
                                  final fromClick =
                                      args.length > 1 ? args[1] == true : false;
                                  if (url != null && url.isNotEmpty) {
                                    _handleExternalScheme(url, fromClick);
                                  }
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'getProceedAnyway',
                                callback: (args) {
                                  searchbar = true;
                                  final val = achilles.proceedanyway.value;
                                  achilles.proceedanyway.value = false;
                                  return val;
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'gob1ck',
                                callback: (args) async {
                                  achilles.proceedanyway.value = false;
                                  textwaschanged = true;

                                  // 1) There is a previous page: go back to it.
                                  if (await controller.canGoBack()) {
                                    await controller.goBack();
                                    return;
                                  }

                                  // 2) No previous page: make the tab clean like a new tab.
                                  await controller.loadUrl(
                                    urlRequest:
                                        URLRequest(url: WebUri('about:blank')),
                                  );
                                  await Future.delayed(
                                      const Duration(milliseconds: 300));
                                  await controller
                                      .clearHistory(); // removes the blocked page from history

                                  achilles.about_blank = true;
                                  searchbar = true;
                                  achilles.currentUrl.value = '';
                                  achilles.loadURLIFWEBISDEAD.value = '';
                                  websiteInfo = '';
                                  textwaschanged = true;

                                  if (shieldSettings.userissearching == false) {
                                    textEditingController.text = '';
                                  }
                                  if (mounted)
                                    setState(() {
                                      textwaschanged = true;
                                    });
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'proceedanyway',
                                callback: (args) async {
                                  searchbar = true;
                                  achilles.proceedanyway.value = true;

                                  achilles.loadedKeys
                                      .add(int.parse(widget.permanentTabKey));
                                  shieldSettings.loadUrl(
                                      achilles.currentUrl.value, myController);
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'saveCredentials',
                                callback: (args) async {
                                  searchbar = true;
                                  if (args.isEmpty) return;

                                  final Map<String, dynamic> data =
                                      Map<String, dynamic>.from(args[0]);
                                  final String email =
                                      data['email']?.toString().trim() ?? '';
                                  final String password =
                                      data['password']?.toString().trim() ?? '';

                                  if (email.isEmpty || password.isEmpty) return;
                                  if (!email.contains('@')) return;

                                  final String domain =
                                      (await controller.getUrl())?.host ?? '';
                                  if (domain.isEmpty) return;

                                  await passgerdb.insert(CredentialEntry(
                                    email: email,
                                    password: password,
                                    domain: domain,
                                  ));
                                  debugPrint(
                                      '✅ Credentials saved for: $domain');
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'insecureConnection',
                                callback: (args) {
                                  searchbar = true;
                                  setState(() => isInsecureConnection = true);
                                },
                              );

                              controller.addJavaScriptHandler(
                                handlerName: 'secureConnection',
                                callback: (args) {
                                  searchbar = true;
                                  if (mounted) {
                                    setState(
                                        () => isInsecureConnection = false);
                                  }
                                },
                              );

                              // ── dead WebView recovery (creation-time only — see note below) ──
                              if (url == null) {
                                final deadUrl =
                                    achilles.loadURLIFWEBISDEAD.value;
                                if (deadUrl.isEmpty ||
                                    deadUrl.startsWith('New Tab/') ||
                                    deadUrl.startsWith('file:///') ||
                                    deadUrl.startsWith('content://')) {
                                  achilles.safeReload = false;
                                  return;
                                }
                                debugPrint(
                                    '🔑 dead WebView detected — reloading: $deadUrl');
                                achilles.safeReload = true;
                                achilles.currentUrl.value = deadUrl;
                                achilles.loadURLIFWEBISDEAD.value = '';
                                shieldSettings.loadUrl(deadUrl, controller);
                              } else {
                                achilles.safeReload = false;
                              }
                              setState(() {});
                            },
                            onCreateWindow:
                                (controller, createWindowAction) async {
                              if (!mounted) return true;
                              // wait up to 250ms for the JS signal "this popup is a login popup"
                              for (int i = 0;
                                  i < 5 && !PopupTabStack.authPopupExpected;
                                  i++) {
                                await Future.delayed(
                                    const Duration(milliseconds: 50));
                              }
                              if (!PopupTabStack.authPopupExpected)
                                return true; // not a login popup: ignored, same as before
                              PopupTabStack.consumeAuthExpected();
                              await _openPopupTab(createWindowAction.windowId);
                              return true;
                            },

                            onPermissionRequest: (controller, request) async {
                              final allowed = <PermissionResourceType>[];

                              final host = request.origin.host.isNotEmpty
                                  ? request.origin.host
                                  : request.origin.toString();
                              for (final resource in request.resources) {
                                if (resource ==
                                    PermissionResourceType.PROTECTED_MEDIA_ID) {
                                  // Always grant — needed for DRM audio/video (Spotify, etc.)
                                  allowed.add(resource);
                                } else if (resource ==
                                    PermissionResourceType.CAMERA) {
                                  if (achilles.cameraPermission ?? false) {
                                    final userAllowed = await showDialog<bool>(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (ctx) => AlertDialog(
                                        backgroundColor:
                                            const Color(0xFFFFFFFF).pt,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        title: Text(
                                          'Camera Request',
                                          style: TextStyle(
                                            fontFamily: 'OCRF',
                                            fontSize: 19,
                                            color: Color(0xFF111111).pt,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: Text(
                                          '$host wants to access your camera.',
                                          style: TextStyle(
                                            fontFamily: 'OCRF',
                                            fontSize: 16,
                                            color: Color(0xFF444444).pt,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            child: Text(
                                              'Deny',
                                              style: TextStyle(
                                                fontFamily: 'OCRF',
                                                fontSize: 18,
                                                color: Color.fromARGB(
                                                        255, 25, 25, 25)
                                                    .pt,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            child: const Text(
                                              'Allow',
                                              style: TextStyle(
                                                fontFamily: 'OCRF',
                                                fontSize: 18,
                                                color: Color(0xFFFF6123),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (userAllowed == true) {
                                      final status =
                                          await Permission.camera.request();
                                      if (status.isGranted)
                                        allowed.add(resource);
                                    }
                                  }
                                } else if (resource ==
                                    PermissionResourceType.MICROPHONE) {
                                  if (achilles.microphonePermission ?? false) {
                                    final userAllowed = await showDialog<bool>(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (ctx) => AlertDialog(
                                        backgroundColor:
                                            const Color(0xFFFFFFFF).pt,
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(8)),
                                        title: Text(
                                          'Microphone Request',
                                          style: TextStyle(
                                            fontFamily: 'OCRF',
                                            fontSize: 17,
                                            color: Color(0xFF111111).pt,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        content: Text(
                                          '$host wants to access your microphone.',
                                          style: TextStyle(
                                            fontFamily: 'OCRF',
                                            fontSize: 16,
                                            color: Color(0xFF444444).pt,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            child: Text(
                                              'Deny',
                                              style: TextStyle(
                                                fontFamily: 'OCRF',
                                                fontSize: 18,
                                                color: Color.fromARGB(
                                                        255, 27, 27, 27)
                                                    .pt,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            child: const Text(
                                              'Allow',
                                              style: TextStyle(
                                                fontFamily: 'OCRF',
                                                fontSize: 18,
                                                color: Color(0xFFFF6123),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (userAllowed == true) {
                                      final status =
                                          await Permission.microphone.request();
                                      if (status.isGranted)
                                        allowed.add(resource);
                                    }
                                  }
                                }
                              }

                              return PermissionResponse(
                                resources: allowed,
                                action: allowed.isEmpty
                                    ? PermissionResponseAction.DENY
                                    : PermissionResponseAction.GRANT,
                              );
                            },

                            onGeolocationPermissionsShowPrompt:
                                (controller, origin) async {
                              if (achilles.ge0Locati0n == false) {
                                Fluttertoast.showToast(
                                  msg:
                                      "This site can't ask for your location because it is blocked. To allow it, go to Site settings and enable Location.",
                                );
                              }

                              if (!(achilles.ge0Locati0n ?? false)) {
                                return GeolocationPermissionShowPromptResponse(
                                  origin: origin,
                                  allow: false,
                                  retain: false,
                                );
                              }

                              // Extract clean hostname from origin
                              final host = Uri.tryParse(origin)?.host ?? origin;

                              // Show Pesums alert first
                              final userAllowed = await showDialog<bool>(
                                context: context,
                                barrierDismissible: false,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: const Color(0xFFFFFFFF).pt,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8)),
                                  title: Text(
                                    'Location Request',
                                    style: TextStyle(
                                      fontFamily: 'BBQ',
                                      fontSize: 17,
                                      wordSpacing: 2,
                                      letterSpacing: -2,
                                      color: Color(0xFF111111).pt,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  content: Text(
                                    '$host wants to access your location.',
                                    style: TextStyle(
                                      fontFamily: 'OCRF',
                                      fontSize: 14,
                                      color: Color(0xFF444444).pt,
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(false),
                                      child: const Text(
                                        'Deny',
                                        style: TextStyle(
                                          fontFamily: 'BBQ',
                                          color: Color(0xFFCC3300),
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(true),
                                      child: const Text(
                                        'Allow',
                                        style: TextStyle(
                                          fontFamily: 'BBQ',
                                          color: Color(0xFFFF6123),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );

                              if (userAllowed != true) {
                                return GeolocationPermissionShowPromptResponse(
                                  origin: origin,
                                  allow: false,
                                  retain: false,
                                );
                              }

                              // User allowed in Pesums dialog — now ask Android
                              final status =
                                  await Permission.location.request();
                              if (status.isGranted) {
                                return GeolocationPermissionShowPromptResponse(
                                  origin: origin,
                                  allow: true,
                                  retain: false,
                                );
                              }

                              return GeolocationPermissionShowPromptResponse(
                                origin: origin,
                                allow: false,
                                retain: false,
                              );
                            },

                            initialUserScripts:
                                UnmodifiableListView<UserScript>(
                              achilles.getActiveUserScripts(),
                            ),

                            onReceivedClientCertRequest:
                                (controller, challenge) async {
                              return ClientCertResponse(
                                certificatePath: '',
                                action: ClientCertResponseAction.CANCEL,
                              );
                            },

                            onCameraCaptureStateChanged:
                                (controller, oldState, newState) async {
                              //                                      final resolvedController = shieldSettings.getController(rn);
                              //
// debugPrint('🛡 GUARD CHECK | rn=$rn | resolvedController=${resolvedController.hashCode} | thisController=${controller.hashCode} | match=${identical(resolvedController, controller)}');

                              // if (!identical(resolvedController, controller)) return;
                            },

                            onContentSizeChanged:
                                (controller, oldContentSize, newContentSize) {
                              //                                    final resolvedController = shieldSettings.getController(rn);
                              //
// debugPrint('🛡 GUARD CHECK | rn=$rn | resolvedController=${resolvedController.hashCode} | thisController=${controller.hashCode} | match=${identical(resolvedController, controller)}');

                              // if (!identical(resolvedController, controller)) return;
                            },

                            // onCreateWindow: (controller, createWindowRequest) async => true,

                            onFindResultReceived: (controller,
                                activeMatchOrdinal,
                                numberOfMatches,
                                isDoneCounting) {},
                            onJsAlert: (controller, jsAlertRequest) async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (_) => AlertDialog(
                                  title: const Text("Alert from WebView"),
                                  content:
                                      Text(jsAlertRequest.message.toString()),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(_, true),
                                        child: const Text("OK")),
                                  ],
                                ),
                              );
                              return JsAlertResponse(
                                handledByClient: true,
                                action: confirmed == true
                                    ? JsAlertResponseAction.CONFIRM
                                    : null,
                              );
                            },
                            onJsConfirm: (controller, req) async {
                              if (!mounted) {
                                return JsConfirmResponse(
                                    handledByClient: true,
                                    action: JsConfirmResponseAction.CANCEL);
                              }
                              final ok = await showDialog<bool>(
                                context: context,
                                barrierDismissible: false,
                                builder: (ctx) => AlertDialog(
                                  content: Text(req.message ?? ''),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(false),
                                        child: const Text('Cancel')),
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        child: const Text('OK')),
                                  ],
                                ),
                              );
                              return JsConfirmResponse(
                                handledByClient: true,
                                action: ok == true
                                    ? JsConfirmResponseAction.CONFIRM
                                    : JsConfirmResponseAction.CANCEL,
                              );
                            },
                            onJsPrompt: (controller, req) async {
                              if (!mounted) {
                                return JsPromptResponse(
                                    handledByClient: true,
                                    action: JsPromptResponseAction.CANCEL);
                              }
                              final tc = TextEditingController(
                                  text: req.defaultValue ?? '');
                              final ok = await showDialog<bool>(
                                context: context,
                                barrierDismissible: false,
                                builder: (ctx) => AlertDialog(
                                  title: Text(req.message ?? ''),
                                  content: TextField(
                                      controller: tc, autofocus: true),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(false),
                                        child: const Text('Cancel')),
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        child: const Text('OK')),
                                  ],
                                ),
                              );
                              final value = tc.text;
                              Future.delayed(const Duration(milliseconds: 400),
                                  tc.dispose);
                              return JsPromptResponse(
                                handledByClient: true,
                                action: ok == true
                                    ? JsPromptResponseAction.CONFIRM
                                    : JsPromptResponseAction.CANCEL,
                                value: value,
                              );
                            },
                            onNavigationResponse:
                                (controller, navigationResponse) async =>
                                    NavigationResponseAction.ALLOW,
                            onOverScrolled:
                                (controller, x, y, clampedX, clampedY) {},

                            onMicrophoneCaptureStateChanged:
                                (controller, oldState, newState) async {},

                            onReceivedHttpAuthRequest:
                                (controller, challenge) async =>
                                    HttpAuthResponse(
                                        action: HttpAuthResponseAction.CANCEL),

                            onRenderProcessUnresponsive:
                                (controller, url) async {
                              // Give it one genuine chance to recover before killing
                              return WebViewRenderProcessAction.TERMINATE;
                            },

                            onRenderProcessGone: (controller, detail) async {
                              // if (achilles.callbacks.value == false) return;

                              controller.reload();
                            },

                            onRequestFocus: (controller) {
// debugPrint('FOCUS IS REQUESTED XYZ');
                            },

                            onWebContentProcessDidTerminate: (controller) {
                              // if (achilles.callbacks.value == false) return;

                              controller.reload();
                            },
                            shouldAllowDeprecatedTLS:
                                (controller, challenge) async =>
                                    ShouldAllowDeprecatedTLSAction.CANCEL,

                            onJsBeforeUnload: (controller, req) async {
                              if (!mounted) {
                                return JsBeforeUnloadResponse(
                                    handledByClient: true,
                                    action:
                                        JsBeforeUnloadResponseAction.CONFIRM);
                              }
                              final leave = await showDialog<bool>(
                                context: context,
                                barrierDismissible: false,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Leave this page?'),
                                  content: Text(req.message ??
                                      'Changes you made may not be saved.'),
                                  actions: [
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(false),
                                        child: const Text('Stay')),
                                    TextButton(
                                        onPressed: () =>
                                            Navigator.of(ctx).pop(true),
                                        child: const Text('Leave')),
                                  ],
                                ),
                              );
                              return JsBeforeUnloadResponse(
                                handledByClient: true,
                                action: leave == true
                                    ? JsBeforeUnloadResponseAction.CONFIRM
                                    : JsBeforeUnloadResponseAction.CANCEL,
                              );
                            },

                            onSafeBrowsingHit:
                                (controller, url, threatType) async =>
                                    SafeBrowsingResponse(
                                        action: SafeBrowsingResponseAction
                                            .SHOW_INTERSTITIAL,
                                        report: false),

                            onLoadResourceWithCustomScheme:
                                (controller, request) async => null,

                            onGeolocationPermissionsHidePrompt: (controller) {},

                            onReceivedHttpError:
                                (controller, request, errorResponse) async {
                              if (!(request.isForMainFrame ?? false)) return;
                              final url = request.url.toString();
                              if (url == 'about:blank') return;
                              final status = errorResponse.statusCode ?? 0;

                              achilles.badHistoryUrls.add(url);
                              shieldSettings.userissearching = false;
                              got_error = true;
                              privacyLevel = 0;

                              if (status == 403 && url.contains('__cf_chl')) {
                                debugPrint(
                                    '☣ cloudflare challange going on URL($url)');
                              }

                              debugPrint(
                                  '☣ HTTP ERROR | status=$status | isMain=true | url=$url');

                              if (status < 400) return;
                              if (_httpSkipStatuses.contains(status)) return;

                              // ---- NEW: let the website show its own error / verification page ----
                              final errHdrs = <String, String>{};
                              errorResponse.headers?.forEach(
                                  (k, v) => errHdrs[k.toLowerCase()] = v);
                              final errType =
                                  (errHdrs['content-type'] ?? '').toLowerCase();
                              final errLen =
                                  int.tryParse(errHdrs['content-length'] ?? '');
                              final siteHasOwnPage =
                                  errType.contains('text/html') && errLen != 0;
                              if (siteHasOwnPage) {
                                debugPrint(
                                    '☣ site sent its own error page, status=$status, url=$url');
                                return;
                              }
                              // ---- END NEW ----

                              final details = _httpErrorDetails[status] ??
                                  (status >= 500
                                      ? _e(
                                          "Server Error",
                                          "The server failed to complete the request.",
                                          "Try again later",
                                          "Check server status")
                                      : _e(
                                          "Request Error",
                                          "The server rejected this request.",
                                          "Refresh the page",
                                          "Check the URL"));

                              controller.loadData(
                                data: _buildErrorPage(
                                    details, "Error Code: $status"),
                                historyUrl: request.url,
                              );
                            },
                            onReceivedError:
                                (controller, request, error) async {
                              logger.log('🔑🔑🔑 ERROR', {
                                'url': request.url.toString(),
                                'desc': error.description
                              });

                              final isMain = request.isForMainFrame ?? false;
                              final urlStr = request.url.toString();

                              debugPrint(
                                  '☣ NET ERROR | type=${error.type} | desc=${error.description} | isMain=$isMain | url=$urlStr');

                              if (error.type
                                  .toString()
                                  .contains('UNSUPPORTED_SCHEME')) {
                                setState(() {
                                  isInsecureConnection = true;
                                });
                                return;
                              }

                              if (urlStr == 'about:blank') return;
                              if (!isMain) return;

                              final desc = error.description
                                  .toLowerCase()
                                  .replaceAll('net::', '');

                              if (desc.contains('err_aborted')) return;

                              achilles.badHistoryUrls.add(urlStr);
                              shieldSettings.userissearching = false;
                              got_error = true;
                              privacyLevel = 0;

                              if (desc
                                  .contains('err_cleartext_not_permitted')) {
                                final uri = Uri.tryParse(urlStr);
                                if (uri != null && uri.scheme == 'http') {
                                  shieldSettings.loadUrl(
                                      uri.replace(scheme: 'https').toString(),
                                      controller);
                                  return;
                                }
                              }

                              String key = _networkErrorKey(error.description);
                              if (error.type == WebResourceErrorType.TIMEOUT)
                                key = "TIMEOUT";

                              if (_insecureFlagKeys.contains(key)) {
                                setState(() {
                                  isInsecureConnection = true;
                                });
                              }

                              final details = _networkErrorDetails[key] ??
                                  _networkErrorDetails["UNKNOWN"]!;

                              controller.loadData(
                                data: _buildErrorPage(details, desc),
                                historyUrl: request.url,
                              );
                            },

                            gestureRecognizers: {
                              Factory<EagerGestureRecognizer>(
                                  () => EagerGestureRecognizer())
                            },
                            //                         shouldInterceptRequest: (controller, request) async {

                            //                           final url = request.url.toString();
                            //
// debugPrint('☣X☣ $url');

                            //                             final currentUrl = await controller.getUrl();
                            // final isYouTube = currentUrl?.host.contains('youtube.com') ?? false;
                            //   if (isYouTube && url.contains('googleusercontent.com/proxy/')) {
                            //
// debugPrint('☣X☣ AD_THUMBNAIL BLOCKED $url');

                            //   return WebResourceResponse(data: Uint8List(0), statusCode: 200);
                            // }
                            //                           if (url.contains('googlevideo.com/videoplayback')) {
                            //                             if (url.contains('ctier=L') ||
                            //                                 url.contains('ctier=A')) {
                            //
// debugPrint('☣X☣ BLOCKED $url');

                            //                               return WebResourceResponse(
                            //                                   data: Uint8List(0), statusCode: 200);
                            //                             }
                            //                           }
                            //                           if (url.contains('google') ||
                            //                               url.contains('googleadservices')) {
                            //                             if (url.contains('&oad=') ||
                            //                                 url.contains('ctier=A') ||
                            //                                 url.contains('&ad_type=')) {
                            //
// debugPrint('☣X☣ BLOCKED $url');

                            //                               return WebResourceResponse(
                            //                                   data: Uint8List(0), statusCode: 200);
                            //                             }
                            //                           }
                            //                           return null;
                            //                         },

                            pullToRefreshController: pullToRefreshController,

                            onTitleChanged: (controller, title) async {
                              // if (achilles.callbacks.value == false) return;

                              // if (title == 'Just a moment...') {
                              //   cfClearTimer?.cancel();
                              //   cfClearTimer = null;
                              //   if (!cfbs) {
                              //     setState(() {
                              //       cfbs = true;
                              //     });
                              //     achilles.sAmRPF();
                              //   }
                              // } else {
                              //   if (cfbs) {
                              //     cfClearTimer?.cancel();
                              //     cfClearTimer =
                              //         Timer(const Duration(seconds: 12), () {
                              //       setState(() {
                              //         cfbs = false;
                              //       });
                              //       achilles.sAmRPF();
                              //
// debugPrint('cfbs Timer $cfbs');

                              //     });
                              //   }
                              // }
                              //
// debugPrint('cfbs $cfbs');
                            },
                            onPageCommitVisible: (controller, url) async {
                              setState(() {
                                pageCommitted = true;
                              });

                              // if (achilles.callbacks.value == false) return;
                              await maybeOpenExternalLink(url.toString());

// debugPrint('onPageCommitVisible DEFAULT URL $url');

                              achilles.onNavDone();
                              String mainURL = url.toString();
                              if (mainURL == 'about:blank' || mainURL == null) {
                              } else {
                                mainURL = url.toString();
                                achilles.currentUrl.value = mainURL;
                              }
                              if (mounted) {
                                setState(() {
                                  shieldSettings.userissearching = false;
                                });
                              }

// debugPrint('onPageCommitVisible MAIN URL $mainURL');
                            },

                            // onReceivedIcon: (controller, icon) {

                            //
// debugPrint('here onReceivedIcon $icon   $controller');

                            // },
                            // onReceivedTouchIconUrl:
                            //     (controller, url, precomposed) {

                            // debugPrint(
                            //       'here onReceivedTouchIconUrl URL($url)  precomposed($controller) controller ($controller)');
                            // },

                            onReceivedServerTrustAuthRequest:
                                (controller, challenge) async {
                              achilles.certInvalid = true;
                              final host = challenge.protectionSpace.host;

                              // After CANCEL the WebView is blank, so show the SSL error page.
                              Future.delayed(const Duration(milliseconds: 150),
                                  () async {
                                if (!mounted) return;
                                try {
                                  await controller.loadData(
                                    data: _buildErrorPage(
                                        _networkErrorDetails['SSL']!,
                                        'certificate error'),
                                    historyUrl: WebUri('https://$host'),
                                  );
                                } catch (_) {}
                              });

                              return ServerTrustAuthResponse(
                                  action: ServerTrustAuthResponseAction.CANCEL);
                            },

                            // onReceivedServerTrustAuthRequest:
                            //     (controller, challenge) async {

                            //   final ssl =
                            //       challenge.protectionSpace.sslCertificate;
                            //   if (ssl == null) {
                            //     return ServerTrustAuthResponse(
                            //         action: ServerTrustAuthResponseAction.CANCEL);
                            //   }
                            //   final now = DateTime.now();
                            //   final validFrom = ssl.validNotBeforeDate;
                            //   final validTo = ssl.validNotAfterDate;
                            //   if (validFrom != null && validTo != null) {
                            //     if (now.isBefore(validFrom) ||
                            //         now.isAfter(validTo)) {
                            //       return ServerTrustAuthResponse(
                            //           action:
                            //               ServerTrustAuthResponseAction.CANCEL);
                            //     }
                            //   }
                            //   return ServerTrustAuthResponse(
                            //       action: ServerTrustAuthResponseAction.PROCEED);
                            // },

                            // onLoadHttpError:
                            //     (controller, url, statusCode, description) {},

                            // onLoadError:
                            //     (controller, url, code, message) async {},

                            shouldOverrideUrlLoading:
                                (controller, navigationAction) async {
                              final url = navigationAction.request.url;
                              achilles.onNavRequest(navigationAction);

                              final gesture =
                                  navigationAction.hasGesture ?? false;

// 3 sec after a kill: the dying page can't start anything new
                              if (DateTime.now().millisecondsSinceEpoch <
                                      _guardMuteUntil &&
                                  !gesture) {
                                return NavigationActionPolicy.CANCEL;
                              }
                              if (_guardLoop(url, gesture,
                                  navigationAction.isForMainFrame)) {
                                _guardKill(controller, url?.host ?? '');
                                return NavigationActionPolicy.CANCEL;
                              }
                              if (url.toString().contains('mail.google.com')) {
                                debugPrint('GMAIL SITE IS LOADING $url');
                                controller.loadData(
                                  data: rCLs(url.toString()),
                                  historyUrl: WebUri(url.toString()),
                                );
                                debugPrint(
                                    'text editing is getting $url this url from shouldOverrideUrlLoading');

                                textEditingController.text = url.toString();

                                return NavigationActionPolicy.CANCEL;
                              }

                              debugPrint('navigationAction $url');
                              shieldSettings.trace(
                                  'navigationAction', url.toString());

                              if (url == null) {
                                debugPrint(
                                    ' ☣ [PS] NULL navigationAction $url');
                                return NavigationActionPolicy.ALLOW;
                              }

                              final rawUrl = url.toString();
                              final key = int.parse(widget.permanentTabKey);

                              // HELPER: if the last navigation never really happened (cancelled
                              // external or blocked redirect), put back the page that is really
                              // showing: URL bar, host settings and block count. Does nothing if
                              // the page really changed.

                              // STEP 1: is this the URL I just loaded myself (within 2 seconds)?
                              final now = DateTime.now().millisecondsSinceEpoch;
                              if (rawUrl == _lastLoad &&
                                  now - _lastLoadMs < 2000) {
                                _lastLoad = ''; // use it only once
                                debugPrint(
                                    ' ☣ [PS] OWN LOAD, allow once $rawUrl');
                                return NavigationActionPolicy.ALLOW;
                              }

                              final scheme = url.scheme.toLowerCase();

                              // STEP 2: about: is allowed, no host settings
                              if (scheme == 'about') {
                                return NavigationActionPolicy.ALLOW;
                              }

                              // STEP 3: anything that is not http/https goes external.
                              // No host settings for the external URL itself.
                              if (scheme != 'http' && scheme != 'https') {
                                openLINK(rawUrl);
                                debugPrint(' ☣ [PS] EXTERNAL SCHEME $url');

                                return NavigationActionPolicy.CANCEL;
                              }

                              // if (_isWebUrl(rawUrl)) {
                              //   setState(() {
                              //     debugPrint(
                              //         'text editing is getting $url this url from shouldOverrideUrlLoading');

                              //     textEditingController.text = rawUrl;
                              //   });
                              // }

                              // STEP 4: from here it is http or https only.
                              // http is upgraded to https and continues down the SAME path.
                              final urlStr = scheme == 'http'
                                  ? url.replace(scheme: 'https').toString()
                                  : rawUrl;
                              if (scheme == 'http') {
                                debugPrint(
                                    ' ☣ [PS] UPGRADE http -> https $urlStr');
                              }

                              // STEP 5: block check
                              final blocked =
                                  await shouldBlockUrl(urlStr, controller);
                              if (!mounted)
                                return NavigationActionPolicy
                                    .CANCEL; // tab closed while waiting
                              if (blocked) {
                                // if an earlier hop already reset the counter, put it back first,
                                // then count this block on the page that is really showing

                                if (!mounted)
                                  return NavigationActionPolicy.CANCEL;
                                setState(() {
                                  achilles.incrementBlockCount(key);
                                });
                                debugPrint(' ☣ [PS] BLOCK $urlStr');
                                return NavigationActionPolicy.CANCEL;
                              }

                              // STEP 6: HOST SETTINGS: https only, only with a real host.
                              // First remember the page that is really showing and its count,
                              // so a cancelled redirect can undo the reset below.
                              final shownNow =
                                  (await controller.getUrl())?.toString() ?? '';
                              if (!mounted)
                                return NavigationActionPolicy.CANCEL;
                              final t2 = DateTime.now().millisecondsSinceEpoch;
                              if (_prevUrl.isEmpty ||
                                  _prevUrl != shownNow ||
                                  t2 - _prevMs > 8000) {
                                _prevUrl = shownNow;
                                _prevCount = achilles.getBlockCount(key);
                                _prevMs = t2;
                              }

                              final hnfsp = Uri.tryParse(urlStr)?.host ?? '';
                              if (hnfsp.isNotEmpty) {
                                await achilles.applyHostSettings(hnfsp);

                                if (!mounted)
                                  return NavigationActionPolicy
                                      .CANCEL; // tab closed while waiting
                              }

                              // STEP 7: ONE load only, and write it down first
                              const bool useNativeNav =
                                  true; // set to false to get the old behaviour back
                              if (useNativeNav && scheme == 'https') {
                                return NavigationActionPolicy.ALLOW;
                              }
                              _lastLoad = urlStr;
                              _lastLoadMs =
                                  DateTime.now().millisecondsSinceEpoch;
                              shieldSettings.loadUrl(urlStr, controller);
                              return NavigationActionPolicy.CANCEL;
                            },

//                             shouldOverrideUrlLoading:
//                                 (controller, navigationAction) async {
//                               final url = navigationAction.request.url;
//                               debugPrint('navigationAction $url');
//                               if (url.toString().contains('video-seed.dev')) {
//                                 shieldSettings.loadUrl(
//                                     url.toString(), controller);
//                               }
//                               if (url == null) {
//                                 debugPrint(' ☣ [PS] NULL navigationAction $url');

//                                 return NavigationActionPolicy.ALLOW;
//                               }

//                               final scheme = url.scheme.toLowerCase();

//                               // Handle non-http(s) schemes and the http->https upgrade FIRST,
//                               // before any blocking/host-settings/tab side effects run — a
//                               // request that's about to be cancelled and reloaded shouldn't
//                               // trigger state changes meant for the page that actually loads.
//                               if (scheme == 'http') {
//                                 final httpsUrl = url.replace(scheme: 'https');
//                                 shieldSettings.loadUrl(
//                                     httpsUrl.toString(), controller);
//                                 debugPrint(' ☣ [PS] SCHEME $url');

//                                 return NavigationActionPolicy.CANCEL;
//                               }
//                               if (scheme != 'https' && scheme != 'about') {
//                                 // intent://, tel:, mailto:, whatsapp://, etc.
//                                 openLINK(url.toString());
//                                 debugPrint(' ☣ [PS] SCHEME $url');

//                                 return NavigationActionPolicy.CANCEL;
//                               }
//                               if (scheme == 'about') {
//                                 return NavigationActionPolicy.ALLOW;
//                               }

//                               final blocked = await shouldBlockUrl(
//                                   url.toString(), controller);
//                               if (blocked) {
//                                 setState(() {
//                                   achilles.incrementBlockCount(
//                                       int.parse(widget.permanentTabKey));
//                                 });
//                                 debugPrint(' ☣ [PS] BLOCK $url');

//                                 return NavigationActionPolicy.CANCEL;
//                               }

//                               Future.delayed(Duration(seconds: 2), () {
//                                 if (url.toString().startsWith('data:')) return;

//                                 if (pas.tabs == true || pas.history == true) {
//                                   updateTabsAndHistory(
//                                     controller: controller,
//                                     url: url.toString(),
//                                     updateTab: pas.tabs == true,
//                                     insertHistory: pas.history == true,
//                                   );
//                                 }
//                               });

//                               final hnfsp =
//                                   Uri.tryParse(url.toString())?.host ?? '';
//                               final key = int.parse(widget.permanentTabKey);
//                               await achilles.applyHostSettings(hnfsp);
//                               achilles.snapshotWebKeySettings(key, hnfsp);
//                               achilles.initWebKey(key);
//                               textEditingController.text = url.toString();
//  shieldSettings.loadUrl(
//                                     url.toString(), controller);
//                                     debugPrint('NavigationActionPolicy Load URL : $url');
//                               return NavigationActionPolicy.CANCEL;
//                             },

                            // shouldOverrideUrlLoading:
                            //     (controller, navigationAction) async {
                            //   final url = navigationAction.request.url;
                            //   debugPrint('navigationAction $url');
                            //   if (url == null)
                            //     return NavigationActionPolicy.ALLOW;

                            //   final blocked = await shouldBlockUrl(
                            //       url.toString(), controller);
                            //   if (blocked) {
                            //     setState(() {
                            //       achilles.incrementBlockCount(
                            //           int.parse(widget.permanentTabKey));
                            //     });
                            //     return NavigationActionPolicy.CANCEL;
                            //   }
                            //   Future.delayed(Duration(seconds: 2), () {
                            //     if (pas.tabs == true || pas.history == true) {
                            //       updateTabsAndHistory(
                            //         controller: controller,
                            //         url: url.toString(),
                            //         updateTab: pas.tabs == true,
                            //         insertHistory: pas.history == true,
                            //       );
                            //     }
                            //   });

                            //   final hnfsp =
                            //       Uri.tryParse(url.toString())?.host ?? '';
                            //   final key = int.parse(widget.permanentTabKey);
                            //   await achilles.applyHostSettings(hnfsp);
                            //   achilles.snapshotWebKeySettings(key, hnfsp);
                            //   achilles.initWebKey(key);
                            //   if (url == null) {
                            //     return NavigationActionPolicy.ALLOW;
                            //   }

                            //   final scheme = url.scheme.toLowerCase();

                            //   // Only intercept non-web schemes. Let http/https pass through untouched —
                            //   // this is the entire reason your existing code (Shield, pesumsBeforeLoad,
                            //   // host-lock logic) keeps working exactly as-is.
                            //   if (scheme == 'https' || scheme == 'about') {
                            //     textEditingController.text = url.toString();

                            //     return NavigationActionPolicy.ALLOW;
                            //   }
                            //   if (scheme == 'http') {
                            //     // Try upgrading to https instead of just failing
                            //     final httpsUrl = url.replace(scheme: 'https');
                            //     shieldSettings.loadUrl(
                            //         httpsUrl.toString(), controller);

                            //     return NavigationActionPolicy.CANCEL;
                            //   }

                            //   // Everything else — intent://, tel:, mailto:, whatsapp://, etc.
                            //   // Never let the WebView attempt to load it.
                            //   openLINK(url.toString());
                            //   return NavigationActionPolicy.CANCEL;
                            // },

                            // shouldOverrideUrlLoading:
                            //     (controller, navigationAction) async {
                            //   final resolvedController =
                            //       shieldSettings.getController(rn);
                            // debugPrint(
                            //       '🛡 GUARD CHECK | rn=$rn | resolvedController=${resolvedController.hashCode} | thisController=${controller.hashCode} | match=${identical(resolvedController, controller)}');
                            //   if (!identical(resolvedController, controller))
                            //     return null;
                            //   final url = navigationAction.request.url;
                            //   final scheme = url?.scheme ?? '';
                            //   final isWeb =
                            //       scheme == 'http' || scheme == 'https';
                            //   final isFile = scheme == 'file';

                            //   if (!isWeb && !isFile) {
                            //     _handleExternalScheme(url.toString(), false);
                            //     return NavigationActionPolicy
                            //         .CANCEL; // page is never replaced — no flicker, no error page
                            //   }
                            //   // non-http — handle immediately, no await
                            //   // if (scheme != 'https' && scheme != 'http') {
                            //   //   openLINK(url.toString());
                            //   //   return NavigationActionPolicy.CANCEL;
                            //   // }

                            //   final currentUrl =
                            //       (await controller.getUrl()).toString();

                            //   final isReload =
                            //       navigationAction.isForMainFrame == true &&
                            //           url == currentUrl &&
                            //           navigationAction.navigationType ==
                            //               NavigationType.RELOAD;

                            //   if (isReload) {
                            //     achilles.sAmRPF();
                            // debugPrint(
                            //         'it is reload VSDFAsdkgjaeiothklsdghsdklthlekwht');
                            //     return NavigationActionPolicy.CANCEL;
                            //   }

                            //   final urVal = url.toString().toLowerCase();

                            //   // fire and forget — don't await

                            //   // if (adNetworkDomains
                            //   //     .any((d) => url!.host.contains(d))) {
                            //   //   Fluttertoast.showToast(msg: 'Blocked $urVal');
                            //   //   return NavigationActionPolicy.CANCEL;
                            //   // }

                            //   // if (redirectPattren.any((d) => urVal.contains(d))) {
                            //   //   return NavigationActionPolicy.CANCEL;
                            //   // }

                            //   return NavigationActionPolicy.ALLOW;
                            // },

                            onDownloadStartRequest:
                                (controller, downloadStartRequest) async {
                              if (pageCommitted == false) {
                                final int idToDelete =
                                    int.parse(widget.permanentTabKey);
                                Future.delayed(
                                    const Duration(milliseconds: 500), () {
                                  tabsGETXC.deleteTabById(idToDelete);
                                });
                              }
                              if (!pas.downloading) {
                                Fluttertoast.showToast(
                                    msg:
                                        'Downloading is disabled. To download files, enable it in Settings -> Privacy Controls.');
                                return;
                              }
                              debugPrint('onDownloadStartRequest is called');

                              if (achilles.callbacks.value == false) return;

                              final url = downloadStartRequest.url.toString();

                              if (url.endsWith('.php')) return;

                              debugPrint(
                                  'DOWNLOADING downloadStartRequest (URL) $downloadStartRequest');

                              if (url.startsWith('file:///') ||
                                  url.startsWith('content://')) {
                                achilles.currentUrl.value = '';
                                if (shieldSettings.userissearching == false) {
                                  textEditingController.text = '';
                                }
                                shieldSettings.loadUrl('', myController);
                                isInsecureConnection = true;
                                achilles.safeReload = true;
                                Fluttertoast.showToast(
                                    msg:
                                        'Something Is Wrong\nCan\'t Open This File');
                                return;
                              }

                              if (url.startsWith('blob:')) {
                                final suggestedName = downloadStartRequest
                                            .suggestedFilename?.isNotEmpty ==
                                        true
                                    ? downloadStartRequest.suggestedFilename!
                                    : 'download_${DateTime.now().millisecondsSinceEpoch}';

                                await downloadManager.downloadBlob(
                                  controller: controller,
                                  blobUrl: url,
                                  suggestedFileName: suggestedName,
                                  mimeType: downloadStartRequest
                                              .mimeType?.isNotEmpty ==
                                          true
                                      ? downloadStartRequest.mimeType!
                                      : 'application/octet-stream',
                                );

                                if (mounted) {
                                  setState(() {
                                    searchbar = true;
                                  });
                                }
                                return;
                              }

                              await downloadManager.downloadFile(
                                url: url,
                                serverMimeType: downloadStartRequest.mimeType,
                              );

                              if (mounted) {
                                setState(() {
                                  searchbar = true;
                                });
                              }
                            },
                            onDidReceiveServerRedirectForProvisionalNavigation:
                                (controller) {
                              // if (achilles.callbacks.value == false) return;

                              debugPrint(
                                  'onDidReceiveServerRedirectForProvisionalNavigation');
                            },

                            onLoadStart: (controller, url) async {
                              startLoadProgress();
                              PesumsMedia.release(controller);
                              final urlStr = url.toString();
                              debugPrint(
                                  'text editing is getting $urlStr this url from onLoadStart');
                              achilles.onNavStart(url);
                              if (urlStr.contains('about:blank')) return;
                              textEditingController.text = urlStr;

                              final hnfsp = Uri.tryParse(urlStr)?.host ?? '';
                              final key = int.parse(widget.permanentTabKey);

                              // only apply host settings when the host CHANGED
                              if (hnfsp != _lastStartHost) {
                                _lastStartHost = hnfsp;
                                await achilles.applyHostSettings(hnfsp);
                              }
                              achilles.snapshotWebKeySettings(key, hnfsp);
                              achilles.initWebKey(key);
                              shieldSettings.trace(
                                  'onLoadStart', url.toString());

                              if (!mounted || url == null) return;
                              if (pas.recentsearch == true) {
                                await shieldSettings.addSearch(
                                    nedURL: url.toString(),
                                    controller: myController,
                                    nonDEcded: url.toString());
                              }
                              setState(() {
                                recentSEARCH_TAP = false;
                                textwaschanged = false;
                                shieldSettings.userissearching = false;
                              });
                              changetextval = true;

                              logger.log('🔑🔑🔑 LOAD_START', {'url': urlStr});
                              final host =
                                  Uri.tryParse(url.toString())?.host ?? '';

                              shieldSettings.netErr(host);
                              if (!mounted) return;
                              setState(() => achilles.certInvalid = false);

                              shieldSettings.loadXenu = true;
                              focusforbrowserfield = false;
                              shieldSettings.aboutblank();
                            },
                            windowId: PopupTabStack.windowIdFor(
                                widget.permanentTabKey),

                            onCloseWindow: (controller) async {
                              final key = widget.permanentTabKey;
                              if (!PopupTabStack.windowIdOfTab.containsKey(key))
                                return; // normal tab: ignore
                              final id = int.parse(key);
                              final opener =
                                  PopupTabStack.previousTabOf.remove(id);
                              PopupTabStack.windowIdOfTab.remove(key);
                              if (opener != null) _switchToTab(opener);
                              // MISSING LINE: close tab `id` here, using your own close-tab function
                            },

                            onScrollChanged: _onWebViewScroll,

                            onLoadStop: (controller, url) async {
                              PesumsWeb.apply(controller);

                              finishLoadProgress();

                              shieldSettings.trace(
                                  'onLoadStop', url.toString());

                              logger.log(
                                  '🔑🔑🔑 LOAD_STOP', {'url': url?.toString()});

                              if (achilles.proceedanyway.value == true) {
                                if (mounted) {
                                  setState(() {
                                    textwaschanged = false;

                                    ismainframeloading = false;
                                    achilles.proceedanyway.value = false;
                                  });
                                }
                                achilles.loadedKeys
                                    .add(int.parse(widget.permanentTabKey));
                                shieldSettings.loadUrl(
                                    url.toString(), myController);
                              }

                              _tabs[_activeIndex].isFirstLoad = false;
                              if (url == null) return;
                              if (changetextval &&
                                  shieldSettings.userissearching == false) {
                                if (url.toString().contains('about:blank')) {
                                  setState(() {
                                    isInsecureConnection = true;
                                  });
                                  return;
                                }
                              }

                              final urlStr = url.toString();
                              if (urlStr.contains('/file_picker/') ||
                                  urlStr.endsWith('.mp3') ||
                                  urlStr.endsWith('.mp4')) {
                                final fileName = Uri.decodeFull(urlStr
                                    .split('/')
                                    .last
                                    .split('(')
                                    .first
                                    .trim());
                                await _injectMediaSession(fileName);
                              }

                              await shieldSettings.handleVisit(urlStr);
                              shieldSettings.resetTimer();
                              shieldSettings.startTimer();

                              if (!mounted || url == null) return;
                              final rawUrl = url.toString();
                              final isBlank = rawUrl == 'about:blank';

                              if (mounted)
                                setState(() => achilles.about_blank = false);

                              try {
                                pullToRefreshController?.endRefreshing();
                              } catch (_) {}

                              if (mounted && !shieldSettings.userissearching)
                                shieldSettings.search = true;
                              shieldSettings.loadXenu = false;
                              focusforbrowserfield = false;
                              shieldSettings.aboutblank();
                              if (isBlank) return;

                              setState(() {
                                mainLoading = true;
                              });
                              if (pas.tabs == true || pas.history == true) {
                                if (url.toString().startsWith('data:')) return;

                                await updateTabsAndHistory(
                                  controller: controller,
                                  url: url.toString(),
                                  updateTab: pas.tabs == true,
                                  insertHistory: pas.history == true,
                                );
                              }
                            },
                            contextMenu: ContextMenu(
                              menuItems: [],
                              onCreateContextMenu:
                                  (hitTestResult) {}, // our menu comes from the page script
                              onHideContextMenu: () {},
                            ),

                            onWindowFocus: (controller) {
                              debugPrint('WINDOW IS FOCUSED');
                              focusNode.unfocus();

                              setState(() {
                                shieldSettings.userissearching = false;
                                shieldSettings.search = true;
                              });

                              // if (achilles.callbacks.value == false) return;
                            },
                            onWindowBlur: (controller) {},

                            // ===== STEP 1: add as the FIRST lines inside onLoadStart (above _gotStart = true; if you added it) =====

// ===== STEP 2: replace your whole onProgressChanged with this =====
                            onProgressChanged: (controller, progress) async {
                              shieldSettings.trace('onProgressChanged');
                              if (progress > 50) PesumsWeb.apply(controller);
                              // final newProgress = progress / 100;

                              // FAST DECISION: progress must only move FORWARD during one load.
                              // Frames/embeds that restart the counter (10, 20...) are ignored.
                              // if (newProgress <= _targetProgress) return;

                              final currentUrl =
                                  (await controller.getUrl())?.toString() ?? '';
                              if (currentUrl.contains('#')) return;

                              if (mounted) {
                                setState(() {
                                  textwaschanged = false;
                                  // _targetProgress = newProgress;
                                  // if (currentUrl.isNotEmpty)
                                  //   _lastCommittedProgressUrl = currentUrl;
                                  // _startProgressTicker();
                                });
                              }

                              if (currentUrl.startsWith('data:')) return;
                              if (currentUrl.isEmpty ||
                                  currentUrl == 'about:blank') return;
                              searchbar = true;
                              if (!shieldSettings.userissearching)
                                shieldSettings.search = true;

                              achilles.about_blank = false;
                              achilles.currentUrl.value = currentUrl;
                              shieldSettings.setCurrentUrl(
                                  widget.permanentTabKey, currentUrl);
                              if (currentUrl.startsWith('file:///') ||
                                  currentUrl.startsWith('content://')) {
                                isInsecureConnection = true;
                              }

                              if (progress == 100 &&
                                  currentUrl
                                      .toString()
                                      .startsWith('https://')) {
                                setState(() {
                                  isInsecureConnection = false;
                                });
                              }
                            },

                            // onProgressChanged: (controller, progress) async {
                            //   logger.log('🔑🔑🔑 onProgressChanged',
                            //       {'progress': progress});

                            //   // if (achilles.callbacks.value == false) return;

                            //   if (mounted)
                            //     setState(() {
                            //       _targetProgress = progress / 100;
                            //       _startProgressTicker();
                            //     });

                            //   SystemChrome.setSystemUIOverlayStyle(
                            //       const SystemUiOverlayStyle(
                            //     systemNavigationBarColor: Colors.white,
                            //     systemNavigationBarIconBrightness:
                            //         Brightness.dark,
                            //     statusBarIconBrightness: Brightness.dark,
                            //     statusBarColor: Colors.white,
                            //   ));
                            //   final currentUrl =
                            //       (await controller.getUrl())?.toString() ?? '';

                            //   // Block data: URLs from ever reaching address bar
                            //   if (currentUrl.startsWith('data:')) return;

                            //   if (currentUrl.isEmpty ||
                            //       currentUrl == 'about:blank') return;

                            //   searchbar = true;
                            //   shieldSettings.search = true;
                            //   achilles.about_blank = false;
                            //   achilles.currentUrl.value = currentUrl;
                            //   if (changetextval &&
                            //       shieldSettings.userissearching == false) {
                            //     textEditingController.text = currentUrl;
                            //   }
                            // },

                            //                           onProgressChanged: (controller, progress) async {

                            //                             final currentUrl =
                            //                                 (await controller.getUrl())?.toString() ?? '';

                            //                             // Block data: URLs from ever reaching address bar
                            //                             if (currentUrl.startsWith('data:')) return;

                            //                             // if (_targetProgress >= 1.0 && progress < 50)
                            //                             //   return;

                            //                             if (currentUrl.isEmpty &&
                            //                                 currentUrl.contains('about:blank')) return;

                            //                             //  if (ismainframeloading) {
                            //                             //   setState(() {
                            //                             //     _targetProgress = progress / 100;
                            //                             //     _startProgressTicker();
                            //                             //   });
                            //                             // }

                            //                             searchbar = true;
                            //                               shieldSettings.search = true;
                            //                               achilles.about_blank = false;
                            //  textEditingController.text =currentUrl;

                            //                             SystemChrome.setSystemUIOverlayStyle(
                            //                                 const SystemUiOverlayStyle(
                            //                               systemNavigationBarColor: Colors.white,
                            //                               systemNavigationBarIconBrightness:
                            //                                   Brightness.dark,
                            //                               statusBarIconBrightness: Brightness.dark,
                            //                               statusBarColor: Colors.white,
                            //                             ));
                            //                           },
                            onUpdateVisitedHistory:
                                (controller, url, androidIsReload) async {
                              // if (achilles.callbacks.value == false) return;

                              if (url == null) return;
                              final rawUrl = url.toString();
                              if (rawUrl.startsWith('data:')) return;
                              if (rawUrl
                                  .toLowerCase()
                                  .startsWith('about:blank')) return;

                              final previous = achilles.currentUrl.value;
                              final prevBase = previous.split('#').first;
                              final newBase = rawUrl.split('#').first;

                              // Hash-only change = anchor navigation, not a new page
                              if (prevBase == newBase) return;
                            },

                            // onConsoleMessage:
                            //     (controller, consoleMessage) async {
                            // debugPrint(
                            //       'consoleMessage.messagexys ${consoleMessage.message}');
                            // },

                            //   if (isSavePassword) {
                            //     if (consoleMessage.message.startsWith('password:')) {
                            //       shieldSettings.passwordController.text =
                            //           consoleMessage.message.split(':')[1];
                            //     } else if (consoleMessage.message
                            //         .startsWith('email:')) {
                            //       shieldSettings.emailController.text =
                            //           consoleMessage.message.split(':')[1];
                            //     }
                            //     if (shieldSettings.passwordController.text.isNotEmpty &&
                            //         shieldSettings.emailController.text.isNotEmpty &&
                            //         shieldSettings.emailController.text.contains('@')) {
                            //       final passger = Passgerwordmana(
                            //         pgEmail: shieldSettings.emailController.text,
                            //         pgPassword: shieldSettings.passwordController.text,
                            //       );
                            //       await passgerdb.insertEmp(passger);
                            //       shieldSettings.emailController.clear();
                            //       shieldSettings.passwordController.clear();
                            //     } else {
                            //       shieldSettings.emailController.clear();
                            //       shieldSettings.passwordController.clear();
                            //     }
                            //   }
                            // },
                          ),
                        );
                      },
                    )),
        ),
        gwndprogress_function > 0.0
            ? LinearProgressIndicator(
                value: gwndprogress_function,
                minHeight: 1.6,
                backgroundColor: const Color.fromARGB(255, 237, 237, 237).pt,
                color: progresscolor_swip
                    ? Color.fromARGB(255, 255, 120, 29)
                    : Color(0xFFFF5A23))
            : const SizedBox.shrink(),
        // if (_authPopupWindowId != null)
        //   Positioned.fill(
        //     child: Material(
        //       color: Colors.white,
        //       child: Column(
        //         children: [
        //           Container(
        //             height: 44,
        //             padding: const EdgeInsets.symmetric(horizontal: 12),
        //             decoration: const BoxDecoration(
        //               color: Colors.white,
        //               border:
        //                   Border(bottom: BorderSide(color: Color(0xFFDDDDDD))),
        //             ),
        //             child: Row(
        //               children: [
        //                 const Icon(Icons.lock_outline,
        //                     size: 16, color: Colors.black54),
        //                 const SizedBox(width: 8),
        //                 Expanded(
        //                   child: Text(
        //                     _authPopupHost.isEmpty ? 'Sign in' : _authPopupHost,
        //                     maxLines: 1,
        //                     overflow: TextOverflow.ellipsis,
        //                     style: const TextStyle(
        //                         color: Colors.black87, fontSize: 14),
        //                   ),
        //                 ),
        //                 const Text('Shield off',
        //                     style:
        //                         TextStyle(color: Colors.black45,
        //                         fontFamily: 'OCRF',
        //                         fontSize: 11)),
        //                 const SizedBox(width: 12),
        //                 GestureDetector(
        //                   onTap: () => setState(() {
        //                     _authPopupWindowId = null;
        //                     _authPopupHost = '';
        //                   }),
        //                   child: const Icon(Icons.close,
        //                       size: 22, color: Colors.black87),
        //                 ),
        //               ],
        //             ),
        //           ),
        //           Expanded(
        //             child: InAppWebView(
        //               key: ValueKey('authPopup_$_authPopupWindowId'),
        //               windowId: _authPopupWindowId,
        //               initialSettings: InAppWebViewSettings(
        //                 javaScriptEnabled: true,
        //                 domStorageEnabled: true,
        //                 thirdPartyCookiesEnabled: true,
        //               ),
        //               onLoadStart: (c, url) {
        //                 if (mounted)
        //                   setState(() => _authPopupHost = url?.host ?? '');
        //               },
        //               onCloseWindow: (c) {
        //                 if (mounted) {
        //                   setState(() {
        //                     _authPopupWindowId = null;
        //                     _authPopupHost = '';
        //                   });
        //                 }
        //               },
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
      ],
    );
  }

  /// Strips a full URL down to just its origin: scheme://host/
  /// e.g. https://google.com/claude-is-good-ai?x=1#y -> https://google.com/
  String stripUrlToOrigin(String url) {
    try {
      final uri = Uri.parse(url);
      if (uri.scheme.isEmpty || uri.host.isEmpty)
        return url; // not a valid absolute URL, return as-is
      return '${uri.scheme}://${uri.host}/';
    } catch (e) {
      return url; // fallback: return original if parsing fails
    }
  }

  Future<bool> shredsitedataconf(BuildContext context, String mainTitle) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
              side: BorderSide(
                color: Color.fromARGB(255, 200, 200, 200).pt,
                width: 0.2,
              ),
            ),
            title: ListTile(
              contentPadding: EdgeInsets.all(0),
              title: Text('Shred site data?',
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      color: Color(0xFF111111).pt,
                      fontFamily: 'BBQ',
                      fontSize: 18,
                      wordSpacing: 4,
                      letterSpacing: -4,
                      fontWeight: FontWeight.w600)),
              subtitle: Text(
                  '\nShredding will delete data for ${stripUrlToOrigin(mainTitle)}, including cookies and saved page storage.\nThis cannot be undone.',
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      color: Color.fromARGB(255, 19, 19, 19).pt,
                      fontFamily: 'OCRF',
                      fontSize: 17,
                      fontWeight: FontWeight.w600)),
            ),
            titlePadding: EdgeInsets.fromLTRB(11, 22, 11, 0),
            actions: [
              TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancel',
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color.fromARGB(255, 25, 25, 25).pt,
                          fontFamily: 'OCRF',
                          fontSize: 17,
                          fontWeight: FontWeight.w600))),
              TextButton(
                  onPressed: () async {
                    Navigator.of(context).pop();
                    final uri = Uri.parse(mainTitle);
                    final webhosturi = uri.host;
                    final fullWebUri = WebUri(uri.toString());
                    final cookieManager = CookieManager.instance();

                    // 1) page storage (waits until it is really finished)
                    try {
                      await myController?.callAsyncJavaScript(functionBody: '''
      try { localStorage.clear(); } catch (e) {}
      try { sessionStorage.clear(); } catch (e) {}
      try {
        const dbs = await indexedDB.databases();
        for (const d of dbs) {
          if (!d.name) continue;
          await new Promise((res) => {
            const r = indexedDB.deleteDatabase(d.name);
            r.onsuccess = r.onerror = r.onblocked = () => res();
          });
        }
      } catch (e) {}
      try {
        const ks = await caches.keys();
        for (const k of ks) { await caches.delete(k); }
      } catch (e) {}
      try {
        const rs = await navigator.serviceWorker.getRegistrations();
        for (const r of rs) { await r.unregister(); }
      } catch (e) {}
      return true;
    ''');
                    } catch (_) {}

                    // 2) cookies
                    var cookies =
                        await cookieManager.getCookies(url: fullWebUri);
                    if (cookies.isNotEmpty) {
                      await _expireAndVerify(
                          cookieManager, fullWebUri, cookies, webhosturi);
                      await Future.delayed(const Duration(milliseconds: 500));
                    }
                    var remaining =
                        await cookieManager.getCookies(url: fullWebUri);
                    if (remaining.isNotEmpty) {
                      await _expireAndVerify(
                          cookieManager, fullWebUri, remaining, webhosturi);
                      await Future.delayed(const Duration(milliseconds: 800));
                      remaining =
                          await cookieManager.getCookies(url: fullWebUri);
                    }

                    // 3) reload only AFTER everything is deleted
                    myController?.reload();

                    if (remaining.isNotEmpty) {
                      final names = remaining.map((c) => c.name).join(', ');
                      Fluttertoast.showToast(
                          msg: 'Site data have been shred excluded: $names');
                    } else {
                      Fluttertoast.showToast(
                          msg: 'Site data have been shred $webhosturi');
                    }
                  },
                  child: const Text('Shred data',
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color(0xFFFF4626),
                          fontFamily: 'OCRF',
                          fontSize: 17,
                          fontWeight: FontWeight.w600))),
            ],
          ),
        ) ??
        false;
  }

  Future<bool> _showDownloadConfirmationDialog(
      BuildContext context, String url) async {
    return await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: ListTile(
              leading: SvgPicture.asset('img/warning-solid-svgrepo-com.svg',
                  height: 27, color: const Color(0xFF282828).pt),
              title: Text(url,
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      color: Color(0xFF111111).pt,
                      fontFamily: 'OCRF',
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('Cancel',
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color(0xFF141414).pt,
                          fontFamily: 'OCRF',
                          fontSize: 12,
                          fontWeight: FontWeight.w600))),
              TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Download anyway',
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color(0xFFFF4626),
                          fontFamily: 'OCRF',
                          fontSize: 12,
                          fontWeight: FontWeight.w600))),
            ],
          ),
        ) ??
        false;
  }

  Future<Object?> showSiteInfoDialog(BuildContext context) async {
    await getcertnw().timeout(const Duration(seconds: 3), onTimeout: () {});
    if (!mounted) return null;
    final currentUrl = (await myController?.getUrl())?.toString();
    Uri parsedUrl = Uri.parse(currentUrl.toString());
    String mainTitle = parsedUrl.host;
    if (mainTitle.isEmpty) {
      textwaschanged = true;
      return null;
    }
    ;
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: const Color(0x46000000),
      transitionDuration: const Duration(milliseconds: 0),
      pageBuilder: (ctx, anim1, anim2) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Material(
              color: const Color(0x00000000).pt,
              child: Center(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    drawerScrimColor: Colors.transparent,
                    // appBar: AppBar(
                    //   toolbarHeight: 0,
                    //   backgroundColor: Colors.white,
                    //   shadowColor: Colors.white,
                    //   foregroundColor: Colors.white,
                    //   surfaceTintColor: Colors.white,
                    // ),
                    body: ess == true &&
                            connectionsecure == false &&
                            sitessl == false
                        ? _buildSiteSettingsPanel(mainTitle, setDialogState)
                        : ess == false &&
                                connectionsecure == true &&
                                sitessl == false
                            ? _buildSecurityPanel(mainTitle, setDialogState)
                            : ess == false &&
                                    connectionsecure == false &&
                                    sitessl == true
                                ? _buildCertificatePanel(
                                    mainTitle, setDialogState)
                                : _buildMainInfoPanel(
                                    mainTitle, setDialogState),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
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

  Future<void> _expireAndVerify(
    CookieManager cookieManager,
    WebUri fullWebUri,
    List<Cookie> cookies,
    String webhosturi,
  ) async {
    for (final cookie in cookies) {
      final path = cookie.path ?? '/';
      final domain = cookie.domain ?? webhosturi;
      final isHostPrefixed = cookie.name.startsWith('__Host-');

      try {
        await cookieManager.setCookie(
          url: fullWebUri,
          name: cookie.name,
          value: 'x',
          domain: isHostPrefixed ? null : domain,
          path: path,
          maxAge: -1,
          isSecure: true,
          isHttpOnly: cookie.isHttpOnly,
        );
      } catch (e) {
// debugPrint('XOOXIES setCookie expire failed for "${cookie.name}": $e');
      }
    }

    final distinctDomains = cookies.map((c) => c.domain ?? webhosturi).toSet();
    for (final domain in distinctDomains) {
      await cookieManager.deleteCookies(
          url: fullWebUri, domain: domain, path: '/');
    }
  }

  Widget _buildMainInfoPanel(String mainTitle, StateSetter setDialogState) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      drawerScrimColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 12,
        backgroundColor: Colors.white.pt,
        shadowColor: Colors.white.sh,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
      ),
      body: ListView(
        physics: BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
            decoration: BoxDecoration(
              border: BorderDirectional(
                  bottom: BorderSide(color: Color(0xFFE6E6E6).pt)),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(24)),
              color: Colors.white.pt,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  titleAlignment: ListTileTitleAlignment.center,
                  minVerticalPadding: 0,
                  contentPadding: const EdgeInsets.fromLTRB(12, 0, 0, 0),
                  trailing: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 4, 33, 6),
                      child: SvgPicture.asset('img/3.svg',
                          height: 24, color: const Color(0xFF2A2A2A).pt),
                    ),
                  ),
                  title: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white.pt,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isInsecureConnection == false
                                  ? Color.fromARGB(255, 104, 104, 104).pt
                                  : Color.fromARGB(255, 255, 85, 23),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Center(
                              child: Transform.translate(
                                filterQuality: FilterQuality.high,
                                offset: mainTitle.isEmpty
                                    ? const Offset(0, -4.6)
                                    : const Offset(0, -3.6),
                                child: Center(
                                  child: Text(
                                    mainTitle.isEmpty
                                        ? '∞'
                                        : mainTitle
                                            .replaceAll('www.', '')
                                            .characters
                                            .first
                                            .toUpperCase(),
                                    style: TextStyle(
                                      decoration: TextDecoration.none,
                                      color:
                                          Color.fromARGB(255, 255, 255, 255).pt,
                                      fontFamily: 'BBQ',
                                      overflow: TextOverflow.clip,
                                      fontSize: 21,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 22),
                      SizedBox(
                        width: 169,
                        child: Center(
                          child: Text(
                            mainTitle.isEmpty
                                ? '∞'
                                : _extractMainDomain(mainTitle),
                            maxLines: 2,
                            style: TextStyle(
                              decoration: TextDecoration.none,
                              color: achilles.certInvalid
                                  ? Color.fromARGB(255, 255, 85, 23)
                                  : Color(0xFF111111).pt,
                              overflow: TextOverflow.clip,
                              fontFamily: 'BBQ',
                              fontSize: 16,
                              letterSpacing: -4,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    onTap: () {
                      if (shieldSettings.rClr) {
                        setDialogState(() => connectionsecure = true);
                      }
                    },
                    leading: SvgPicture.asset(
                      isInsecureConnection == false
                          ? 'img/lock-svgrepo-com.svg'
                          : 'img/info-svgrepo-com.svg',
                      height: 22,
                      color: isInsecureConnection == false
                          ? const Color.fromARGB(255, 30, 30, 30).pt
                          : Color.fromARGB(255, 255, 85, 23),
                    ),
                    title: Text(
                      isInsecureConnection == false
                          ? languageManager.translations['connectionisecure'] ??
                              "Connection is secure"
                          : languageManager
                                  .translations['connectionnotsecure'] ??
                              "Connection is not secure",
                      style: TextStyle(
                        decoration: TextDecoration.none,
                        color: Color.fromARGB(255, 0, 0, 0).pt,
                        fontFamily: 'OCRF',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: isInsecureConnection == false
                        ? null
                        : Text(
                            languageManager
                                    .translations['connectionnotsecuredesc'] ??
                                "You should not enter any sensitive information on this site (for example, passwords, personal details, ID card number, or banking details) as it could be stolen by attackers.",
                            style: TextStyle(
                              decoration: TextDecoration.none,
                              color: isInsecureConnection == false
                                  ? const Color.fromARGB(255, 30, 30, 30).pt
                                  : Color.fromARGB(255, 255, 85, 23),
                              fontFamily: 'OCRF',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                Divider(color: Color(0xFFF1F1F1).pt, height: 1),
                // Material(
                //   color: Colors.transparent,
                //   child: ListTile(
                //     trailing: achilles.pesumsSHIELD == true
                //         ? null
                //         : Switch(
                //             value: achilles.pesumsSHIELD ?? false,
                //             onChanged: (value) async {
                //               if (!context.mounted) return;

                //               setState(() {
                //                 achilles.blockcounter.value = 0;
                //                 achilles.pesumsSHIELD = value;
                //                 achilles.saveHostSetting(
                //                     'pesumsSHIELD', value ? 1 : 0);
                //                 achilles.safeReload = true;
                //               });
                //            achilles.sAmRPF();

                //               setDialogState(() {});
                //             },
                //             activeTrackColor: const Color(0xFFFF6123),
                //             activeColor: Colors.white, // thumb when ON
                //             inactiveTrackColor: const Color(0xFFE0E0E0),
                //             inactiveThumbColor: Colors.white, // thumb when OFF
                //             trackOutlineColor:
                //                 MaterialStateProperty.all(Colors.transparent),
                //             trackOutlineWidth: MaterialStateProperty.all(0),
                //             splashRadius: 0,
                //             materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                //           ),
                //     onTap: achilles.pesumsSHIELD == true
                //         ? () {
                //             achilles
                //                 .showCookieStatue(context, setDialogState)
                //                 .then((_) => setDialogState(() {}));
                //           }
                //         : null,
                //     leading: SvgPicture.asset(
                //         height: 27,
                //         'img/cookies-svgrepo-comhis.svg',
                //         color: const Color(0xFF282828)),
                //     title: Text(
                //         languageManager.translations['cookiesandsitedata'] ??
                //             "Cookies and site data",
                //         style: const TextStyle(
                //             decoration: TextDecoration.none,
                //             color: Color.fromARGB(255, 26, 26, 26),
                //             fontFamily: 'OCRF',
                //             fontSize: 18,
                //             fontWeight: FontWeight.w600)),
                //     subtitle: achilles.pesumsSHIELD == true
                //         ? Text(
                //             languageManager.translations[
                //                     achilles.cookiesSelectingValue == 3
                //                         ? 'cookiesallowed'
                //                         : achilles.cookiesSelectingValue == 2
                //                             ? 'cookiesblocked'
                //                             : 'allcookiesblocked'] ??
                //                 (achilles.cookiesSelectingValue == 3
                //                     ? 'Cookies Allowed'
                //                     : achilles.cookiesSelectingValue == 2
                //                         ? 'Third Party Cookies Blocked'
                //                         : 'All Cookies Blocked'),
                //             style: const TextStyle(
                //               decoration: TextDecoration.none,
                //               color: Color(0xFF464646),
                //               fontFamily: 'OCRF',
                //               fontSize: 16,
                //               fontWeight: FontWeight.w600,
                //             ),
                //           )
                //         : Text(
                //             'To apply cookies settings make sure shield is up',
                //             style: const TextStyle(
                //               decoration: TextDecoration.none,
                //               color: Color.fromARGB(255, 255, 62, 14),
                //               fontFamily: 'OCRF',
                //               fontSize: 16,
                //               fontWeight: FontWeight.w600,
                //             ),
                //           ),
                //   ),
                // ),

                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    onTap: () async {
                      shredsitedataconf(context, achilles.currentUrl.value);
                    },
                    leading: SvgPicture.asset('img/gui-shred-svgrepo-com.svg',
                        height: 26,
                        color: const Color.fromARGB(255, 30, 30, 30).pt),
                    title: Text(
                      languageManager.translations['shred'] ??
                          "Shred site data",
                      style: TextStyle(
                        decoration: TextDecoration.none,
                        color: Color.fromARGB(255, 0, 0, 0).pt,
                        fontFamily: 'OCRF',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    // subtitle:Text(
                    //         languageManager
                    //                 .translations['connectionnotsecuredesc'] ??
                    //             "You should not enter any sensitive information on this site (for example, passwords, personal details, ID card number, or banking details) as it could be stolen by attackers.",
                    //         style: TextStyle(
                    //           decoration: TextDecoration.none,
                    //           color: isInsecureConnection == false
                    //               ? const Color.fromARGB(255, 30, 30, 30)
                    //               : Color.fromARGB(255, 255, 85, 23),
                    //           fontFamily: 'OCRF',
                    //           fontSize: 14,
                    //           fontWeight: FontWeight.w600,
                    //         ),
                    //       ),
                  ),
                ),

                Divider(color: Color(0xFFF1F1F1).pt, height: 1),
                Material(
                  color: Colors.transparent,
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.push(
                        context,
                        PageRouteBuilder(
                          pageBuilder: (_, __, ___) => History(),
                          transitionDuration: Duration.zero,
                        ),
                      );
                    },
                    leading: SvgPicture.asset(
                        height: 31,
                        'img/history-svgrepo-comc.svg',
                        color: const Color(0xFF282828).pt),
                    title: Obx(() => Text(
                          shieldSettings.displayText,
                          style: TextStyle(
                              decoration: TextDecoration.none,
                              overflow: TextOverflow.clip,
                              color: Color(0xFF111111).pt,
                              fontFamily: 'OCRF',
                              fontSize: 18,
                              fontWeight: FontWeight.w600),
                        )),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityPanel(String mainTitle, StateSetter setDialogState) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      drawerScrimColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 12,
        backgroundColor: Colors.white.pt,
        shadowColor: Colors.white.sh,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
      ),
      body: ListView(
        physics: BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
            decoration: BoxDecoration(
              border: BorderDirectional(
                  bottom: BorderSide(color: Color(0xFFE6E6E6).pt)),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(24)),
              color: Colors.white.pt,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: GestureDetector(
                    onTap: () => setDialogState(() => connectionsecure = false),
                    child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: SvgPicture.asset(
                            'img/arrow-back-basic-svgrepo-com.svg',
                            height: 36,
                            color: const Color(0xFF2A2A2A).pt)),
                  ),
                  title: Text('Security',
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color.fromARGB(255, 27, 27, 27).pt,
                          fontFamily: 'OCRF',
                          fontSize: 18,
                          overflow: TextOverflow.ellipsis,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      mainTitle.isEmpty ? '' : mainTitle.replaceAll('www.', ''),
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: Color.fromARGB(255, 52, 52, 52).pt,
                          fontFamily: 'BBQ',
                          fontSize: 17,
                          overflow: TextOverflow.ellipsis,
                          letterSpacing: -4,
                          fontWeight: FontWeight.normal)),
                  trailing: GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: SvgPicture.asset('img/3.svg',
                          height: 27, color: const Color(0xFF2A2A2A).pt)),
                ),
                ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color.fromARGB(255, 255, 255, 255)
                          .pt, // amber tint
                    ),
                    child: Icon(
                      isInsecureConnection == false
                          ? Icons.lock_outline
                          : Icons.lock_open_outlined,
                      color: isInsecureConnection == false
                          ? const Color.fromARGB(255, 173, 255, 20) // green
                          : const Color.fromARGB(255, 255, 113, 19), // amber
                      size: 22,
                    ),
                  ),
                  title: Text(
                    isInsecureConnection == false
                        ? languageManager.translations['connectionissecure'] ??
                            'Connection is secure'
                        : languageManager.translations['notsecure'] ??
                            'Connection is not secure',
                    style: TextStyle(
                        height: 1.2,
                        fontSize: 17,
                        fontFamily: 'OCRF',
                        fontWeight: FontWeight.w500,
                        color: Colors.black.pt),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      isInsecureConnection == false
                          ? languageManager.translations['ifsis'] ??
                              'Your information, if you fill forms, is privately sent to this site.'
                          : languageManager.translations['notseuredesc'] ??
                              'Information you send may be visible to others on this network.',
                      style: TextStyle(
                          height: 1.5,
                          fontSize: 14,
                          fontFamily: 'OCRF',
                          color: Color(0xFF444444).pt),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: SvgPicture.asset(
                      color: achilles.certInvalid
                          ? Color.fromARGB(255, 255, 75, 10)
                          : Color(0xFF212121).pt,
                      height: 27,
                      achilles.certInvalid
                          ? 'img/info-svgrepo-com.svg'
                          : 'img/browser-check-svgrepo-com.svg'),
                  onTap: achilles.certInvalid
                      ? null
                      : () => setDialogState(() {
                            sitessl = true;
                            connectionsecure = false;
                          }),
                  title: Text(
                      achilles.certInvalid
                          ? languageManager.translations['cinv'] ??
                              'Certificate is invalid'
                          : languageManager.translations['civ'] ??
                              'Certificate is valid',
                      style: TextStyle(
                          decoration: TextDecoration.none,
                          color: achilles.certInvalid
                              ? Color.fromARGB(255, 255, 75, 10)
                              : Color(0xFF212121).pt,
                          fontFamily: 'OCRF',
                          fontSize: 18,
                          fontWeight: FontWeight.w600)),
                  trailing: SvgPicture.asset('img/right-arrow-svgrepo-com.svg',
                      color: achilles.certInvalid
                          ? Color.fromARGB(255, 255, 75, 10)
                          : Color(0xFF212121).pt,
                      height: 22),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificatePanel(String mainTitle, StateSetter setDialogState) {
    // Parse websiteInfo into sections
    // You'll replace this with real CertificateData object later
    final lines = websiteInfo.split('\n');
    String domain = mainTitle.replaceAll('www.', '');

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawerScrimColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 12,
        backgroundColor: Colors.white.pt,
        shadowColor: Colors.white.sh,
        foregroundColor: Colors.white.pt,
        surfaceTintColor: Colors.white.pt,
      ),
      body: ListView(
        physics: BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
        children: [
          Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.76,
            ),
            padding: EdgeInsets.fromLTRB(0, 10, 0, 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              color: Colors.white.pt,
            ),
            child: Column(
              children: [
                // ── Header ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => setDialogState(() => sitessl = false),
                        child: SvgPicture.asset(
                          'img/arrow-back-basic-svgrepo-com.svg',
                          height: 36,
                          color: const Color(0xFF2A2A2A).pt,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              languageManager.translations['cv'] ??
                                  'Certificate view',
                              style: TextStyle(
                                color: Colors.black.pt,
                                fontSize: 18,
                                fontFamily: 'OCRF',
                              ),
                            ),
                            Text(
                              domain,
                              style: TextStyle(
                                color: Color(0xFF1B1B1B).pt,
                                fontFamily: 'BBQ',
                                fontSize: 17,
                                letterSpacing: -4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 4, 6, 6),
                          child: SvgPicture.asset(
                            'img/3.svg',
                            height: 27,
                            color: const Color(0xFF2A2A2A).pt,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),
                Divider(height: 1, thickness: 0.2, color: Color(0xFFE0E0E0).pt),

                // ── Content ──
                Expanded(
                  child: Scrollbar(
                    controller: _sc,
                    thumbVisibility: false,
                    thickness: 1,
                    child: ListView(
                      controller: _sc,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
                      children: [
                        _certSection('ISSUED TO', [
                          _certRow('Common Name (CN)',
                              _extractField('Subject', 'CN')),
                          _certRow(
                              'Serial Number', _extractField('Serial', '')),
                        ]),
                        _certSection('ISSUED BY', [
                          _certRow('Common Name (CN)',
                              _extractField('Issuer', 'CN')),
                          _certRow(
                              'Organization (O)', _extractField('Issuer', 'O')),
                        ]),
                        _certSection('VALIDITY PERIOD', [
                          _certRow('Valid From', _extractValidFrom()),
                          _certRow('Valid Until', _extractValidUntil()),
                        ]),
                        _certSection('FINGERPRINTS', [
                          _certRow('SHA-256',
                              _extractField('Public Key SHA-256', '')),
                          _certRow(
                              'SHA-1', _extractField('SHA-1 Fingerprint', '')),
                        ]),
                        _certSection(
                            'EXTENSIONS\nCertificate Subject Alternative Name',
                            [
                              _certRow('', _extractSANList()),
                            ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

// ── Section header ──
  Widget _certSection(String title, List<Widget> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 83, 83, 83).pt,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 254, 254, 254).pt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: const Color.fromARGB(255, 244, 244, 244).pt, width: 0.5),
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }

// ── Row inside section ──
  Widget _certRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 74, 74, 74).pt,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 3),
          SelectableText(
            value,
            style: TextStyle(
              fontSize: 13,
              fontFamily: 'OCRF',
              color: Color.fromARGB(255, 5, 5, 5).pt,
              letterSpacing: 0.3,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw.trim());
      const months = [
        '',
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ];
      return '${months[dt.month]} ${dt.day}, ${dt.year}';
    } catch (e) {
      return raw.trim();
    }
  }

// ── Parsers — adapt these to your actual websiteInfo format ──
  String _extractField(String section, String key) {
    try {
      if (key.isEmpty) {
        // Extract everything after the section label
        final idx = websiteInfo.indexOf('$section:');
        if (idx == -1) return '';
        final start = idx + section.length + 1;
        final end = websiteInfo.indexOf('\n\n', start);
        return end == -1
            ? websiteInfo.substring(start).trim()
            : websiteInfo.substring(start, end).trim();
      }
      // Extract specific key from subject/issuer string like /CN=xxx/O=yyy
      final sectionIdx = websiteInfo.indexOf('$section:');
      if (sectionIdx == -1) return '';
      final sectionEnd = websiteInfo.indexOf('\n\n', sectionIdx);
      final sectionStr = sectionEnd == -1
          ? websiteInfo.substring(sectionIdx)
          : websiteInfo.substring(sectionIdx, sectionEnd);
      final keyIdx = sectionStr.indexOf('/$key=');
      if (keyIdx == -1) return '';
      final valStart = keyIdx + key.length + 2;
      final valEnd = sectionStr.indexOf('/', valStart);
      return valEnd == -1
          ? sectionStr.substring(valStart).trim()
          : sectionStr.substring(valStart, valEnd).trim();
    } catch (e) {
      return '';
    }
  }

  String _extractValidFrom() {
    try {
      final idx = websiteInfo.indexOf('Valid From:');
      if (idx == -1) return '';
      final start = idx + 11;
      final end = websiteInfo.indexOf('\n', start);
      final raw = end == -1
          ? websiteInfo.substring(start)
          : websiteInfo.substring(start, end);
      return _formatDate(raw);
    } catch (e) {
      return '';
    }
  }

  String _extractValidUntil() {
    try {
      final idx = websiteInfo.indexOf('Valid Until:');
      if (idx == -1) return '';
      final start = idx + 12;
      final end = websiteInfo.indexOf('\n', start);
      final raw = end == -1
          ? websiteInfo.substring(start)
          : websiteInfo.substring(start, end);
      return _formatDate(raw);
    } catch (e) {
      return '';
    }
  }

  String _extractSANList() {
    try {
      final idx = websiteInfo.indexOf('SAN Domains:');
      if (idx == -1) return '';
      final start = idx + 12;
      return websiteInfo.substring(start).trim();
    } catch (e) {
      return '';
    }
  }

  // Widget _buildCertificatePanel(String mainTitle, StateSetter setDialogState) {
  //   return Container(
  //     width: double.infinity,
  //     constraints: BoxConstraints(
  //       maxHeight: MediaQuery.of(context).size.height * 0.76,
  //     ),
  //     padding: const EdgeInsets.fromLTRB(0, 0, 0, 4),
  //     decoration: const BoxDecoration(
  //       border: BorderDirectional(bottom: BorderSide(color: Color(0xFFE6E6E6))),
  //       borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
  //       color: Colors.white,
  //     ),
  //     child: Scrollbar(
  //       controller: _sc,
  //       thumbVisibility: false,
  //       thickness: 1,
  //       child: ListView(
  //         shrinkWrap: true,
  //         controller: _sc,
  //         physics: const BouncingScrollPhysics(),
  //         children: [
  //           ListTile(
  //             leading: GestureDetector(
  //                 onTap: () => setDialogState(() => sitessl = false),
  //                 child: SvgPicture.asset(
  //                     'img/arrow-back-basic-svgrepo-com.svg',
  //                     height: 36,
  //                     color: const Color(0xFF2A2A2A))),
  //             trailing: GestureDetector(
  //                 onTap: () => Navigator.of(context).pop(),
  //                 child: Padding(
  //                     padding: const EdgeInsets.fromLTRB(0, 4, 22, 6),
  //                     child: SvgPicture.asset('img/3.svg',
  //                         height: 27, color: const Color(0xFF2A2A2A)))),
  //             title: Text(
  //                 languageManager.translations['cv'] ?? "Certificate view",
  //                 style: const TextStyle(
  //                     color: Colors.black, fontSize: 18, fontFamily: 'OCRF')),
  //             subtitle: Text(
  //                 mainTitle.isEmpty ? '' : mainTitle.replaceAll('www.', ''),
  //                 style: const TextStyle(
  //                     decoration: TextDecoration.none,
  //                     color: Color.fromARGB(255, 27, 27, 27),
  //                     fontFamily: 'BBQ',
  //                     fontSize: 17,
  //                     letterSpacing: -4,
  //                     fontWeight: FontWeight.normal)),
  //           ),
  //           Padding(
  //             padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
  //             child: SelectableText(websiteInfo,
  //                 style: const TextStyle(
  //                     height: 1.2,
  //                     letterSpacing: 0.6,
  //                     wordSpacing: 0.6,
  //                     fontSize: 17,
  //                     fontFamily: 'OCRF',
  //                     fontWeight: FontWeight.bold,
  //                     color: Colors.black)),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSiteSettingsPanel(String mainTitle, StateSetter setDialogState) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      drawerScrimColor: Colors.transparent,
      appBar: AppBar(
        toolbarHeight: 40,
        backgroundColor: Colors.red,
        shadowColor: Colors.red,
        foregroundColor: Colors.red,
        surfaceTintColor: Colors.red,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(6, 11, 6, 11),
        decoration: BoxDecoration(
          border: BorderDirectional(
              bottom: BorderSide(color: Color(0xFFE6E6E6).pt)),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
          color: Colors.white.pt,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: GestureDetector(
                  onTap: () => setDialogState(() => ess = false),
                  child: SvgPicture.asset(
                      'img/arrow-back-basic-svgrepo-com.svg',
                      height: 36,
                      color: const Color(0xFF2A2A2A).pt)),
              trailing: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 4, 22, 6),
                      child: SvgPicture.asset('img/3.svg',
                          height: 27, color: const Color(0xFF2A2A2A).pt))),
              title: Text(
                  languageManager.translations['sitesettings'] ??
                      "Site Settings",
                  style: TextStyle(
                      color: Colors.black.pt,
                      fontSize: 21,
                      fontFamily: 'OCRF')),
              subtitle: Text(
                  mainTitle.isEmpty ? '' : mainTitle.replaceAll('www.', ''),
                  style: TextStyle(
                      decoration: TextDecoration.none,
                      color: Color.fromARGB(255, 52, 52, 52).pt,
                      fontFamily: 'OCRF',
                      fontSize: 17,
                      overflow: TextOverflow.ellipsis,
                      fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
              child: Text(
                languageManager.translations['tfsetc'] ??
                    "The following settings can be modified in the main site settings at any time.",
                style: TextStyle(
                    decoration: TextDecoration.none,
                    color: Color.fromARGB(255, 27, 27, 27).pt,
                    fontFamily: 'OCRF',
                    fontSize: 17,
                    fontWeight: FontWeight.w600),
              ),
            ),
            _buildSiteSettingsTile(
              icon: siteSettings.microphone
                  ? 'img/microphone-svgrepo-com (copy).svg'
                  : 'img/microphone-disabled-svgrepo-com.svg',
              label: languageManager.translations['microphone'] ?? 'Microphone',
              value: siteSettings.microphone,
              onChanged: (value) async {
                setDialogState(() {});
                if (mounted) setState(() => siteSettings.microphone = value);
                await siteSettings.updateMicrophone(value);
                myController?.reload();
              },
            ),
            Divider(color: Color(0xFFF1F1F1).pt, height: 1),
            _buildSiteSettingsTile(
              icon: siteSettings.cookies
                  ? 'img/cookies-svgrepo-comhis.svg'
                  : 'img/3.svg',
              label: languageManager.translations['cookies'] ?? 'Cookies',
              value: siteSettings.cookies,
              onChanged: (value) async {
                setDialogState(() {});
                if (mounted) setState(() => siteSettings.cookies = value);
                await siteSettings.updateCookies(value);
                myController?.reload();
              },
            ),
            Divider(color: Color(0xFFF1F1F1).pt, height: 1),
            _buildSiteSettingsTile(
              icon: siteSettings.speaker
                  ? 'img/speaker-2-svgrepo-com.svg'
                  : 'img/speaker-disabled-svgrepo-com.svg',
              label: languageManager.translations['speaker'] ?? 'Speaker',
              value: siteSettings.speaker,
              onChanged: (value) {
                setDialogState(() {});
                if (mounted)
                  setState(() {
                    siteSettings.speaker = value;
                    siteSettings.updateSpeaker(value);
                  });
                myController?.reload();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteSettingsTile({
    required String icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading:
          SvgPicture.asset(height: 27, icon, color: const Color(0xFF282828).pt),
      onTap: () => onChanged(!value),
      title: Text(label,
          style: TextStyle(
              decoration: TextDecoration.none,
              color: Color(0xFF111111).pt,
              fontFamily: 'OCRF',
              fontSize: 18,
              fontWeight: FontWeight.w600)),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        hoverColor: Colors.white.pt,
        inactiveTrackColor: const Color.fromARGB(255, 240, 240, 240).pt,
        activeTrackColor: const Color(0xFF8DB7FF),
        focusColor: const Color(0xFFFFFFFF).pt,
        activeColor: Colors.black.pt,
        inactiveThumbColor: const Color(0xFFDBDBDB).pt,
        trackOutlineWidth: const MaterialStatePropertyAll(13),
        splashRadius: 0,
        trackOutlineColor:
            MaterialStateProperty.all(const Color(0xFFFFFFFF).pt),
      ),
    );
  }

  static const _channel = MethodChannel('android_app_retain');

  Future<void> sendToBackground() async {
    await _channel.invokeMethod('sendToBackground');
  }

  // STATIC — shared across all instances of this widget, not per-instance.
  static bool _isHandlingPopGlobal = false;
  static int _lastPopTime = 0;

  Future<void> _handlePop() async {
    if (_authPopupWindowId != null) {
      setState(() => _authPopupWindowId = null);
      return;
    }
    final now = DateTime.now().millisecondsSinceEpoch;

    // Block re-entrant calls AND calls within 300ms of each other,
    // regardless of which widget instance triggered them.
    if (_isHandlingPopGlobal || (now - _lastPopTime) < 300) {
      return;
    }
    _isHandlingPopGlobal = true;
    _lastPopTime = now;

    try {
      if (pesumsBrowserDailogs.changiNGsearCHenginES) {
        tooltipController.hideTooltip(immediately: true);
        if (mounted)
          setState(() {
            shieldSettings.userissearching = false;

            shieldSettings.search = true;
            searchbar = true;
          });
        return;
      }

      if (searchbar == false) {
        if (mounted) setState(() => searchbar = true);
        return;
      }

      final c2 = myController;
      if (c2 != null && await achilles.smartNav(c2, forward: false)) {
        if (achilles.currentUrl.value != '') {
          setState(() {
            focusNode.unfocus();
            shieldSettings.userissearching = false;
            shieldSettings.search = false;
          });
        }
        return;
      } else {
        final currentTabId = shieldSettings.cl.value;
        final previousTabId = PopupTabStack.previousTabOf.remove(currentTabId);

        if (previousTabId != null) {
          _switchToTab(previousTabId);
          return;
        }

        await tabsGETXC.deleteCACHE();
        sendToBackground();
      }
    } finally {
      _isHandlingPopGlobal = false;
    }
  }

  Future<bool> onWillPop() async {
    await _handlePop();
    return false;
  }

// Makes every setState in this file safe after the tab is closed.
  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    } else {
      fn(); // keep the shared-state changes, skip only the redraw
    }
  }

// Lets a page-callable handler run at most once per minMs.
  final Map<String, int> _jsCallMs = {};
  bool _jsTooFast(String name, int minMs) {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - (_jsCallMs[name] ?? 0) < minMs) return true;
    _jsCallMs[name] = now;
    return false;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    shieldSettings.removeListener(_onShieldChanged);
    try {
      textEditingController.removeListener(_guardBar);
    } catch (_) {}
    focusNode.removeListener(_onFocusChange);
    focusNode.dispose();
    _commitTimer?.cancel();
    _scrollDebounce?.cancel();
    searchController.dispose();
    nameController.dispose();
    _sc.dispose();
    _pullToRefreshDisposed = true;
    super.dispose();
  }
}

// ── SimplerViewOn ─────────────────────────────────────────────────────
// class SimplerViewOn extends StatefulWidget {
//   final String? url;
//   final int? id;
//   const SimplerViewOn({super.key, required this.url, required this.id});

//   @override
//   SimplerViewOnState createState() => SimplerViewOnState();
// }

// class SimplerViewOnState extends State<SimplerViewOn> {
//   late Future<bool> future = Future.value(true);
//   LanguageManager get languageManager => Get.find<LanguageManager>();

//   // bool _dataLoaded = false;
//   late Achilles achilles;
//   late PAS pas;
//   late SitesSettings siteSettings;
//   late PesumsBrowserDailogs pesumsBrowserDailogs;

//   bool hasInternet = false;
//   bool showAppBar = false;
//   final ShieldSettings shieldSettings = Get.find();

//   @override
//   void initState() {
//     super.initState();
//     checkInternetConnection();

//     achilles = Get.find<Achilles>();

//     achilles.loadSettings().then((_) {
//       if (mounted) if (mounted)
//         setState(() {}); // triggers rebuild with real values
//     });

//     pas = Get.find<PAS>();
//     siteSettings = Get.find<SitesSettings>();
//     pesumsBrowserDailogs = Get.find<PesumsBrowserDailogs>();

//     achilles.loadSettings();
//     pesumsBrowserDailogs.loadSettings();
//     pas.loadSafe();
//     siteSettings.loadSitesSettings();
//     languageManager.loadLanguage();
//   }

//   Future<void> checkInternetConnection() async {
//     try {
//       final result = await InternetAddress.lookup('duckduckgo.com');
//       final online = result.isNotEmpty && result[0].rawAddress.isNotEmpty;

//       if (!mounted) return;
//       setState(() {
//         hasInternet = online;
//         shieldSettings.rClr = online;
//         if (!online) showAppBar = true;
//       });

//       if (online && showAppBar) delayedHideAppBar();
//     } on SocketException {
//       if (!mounted) return;
//       setState(() {
//         hasInternet = false;
//         shieldSettings.rClr = false;
//         showAppBar = true;
//       });
//     }
//   }

//   Future<void> delayedHideAppBar() async {
//     await Future.delayed(const Duration(seconds: 1));
//     if (hasInternet && mounted)
//       setState(() {
//         showAppBar = false;
//       });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // ← Removed checkInternetConnection() from build — was firing on every frame
//     return Scaffold(
//       appBar: showAppBar
//           ? (hasInternet
//               ? AppBar(
//                   toolbarHeight: 18,
//                   backgroundColor: const Color(0xFF0773FF),
//                   shadowColor: Colors.transparent,
//                   foregroundColor: Colors.transparent,
//                   surfaceTintColor: Colors.transparent,
//                   centerTitle: true,
//                   leadingWidth: double.infinity,
//                   leading: Center(
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SvgPicture.asset('img/globe-2-svgrepo-com.svg',
//                             height: 13, color: const Color(0xFFFFFFFF)),
//                         const SizedBox(width: 22),
//                         const Text('Back online',
//                             style: TextStyle(
//                                 overflow: TextOverflow.ellipsis,
//                                 fontSize: 15,
//                                 fontFamily: 'OCRF',
//                                 color: Color(0xFFFFFFFF),
//                                 fontWeight: FontWeight.w600)),
//                       ],
//                     ),
//                   ),
//                 )
//               : AppBar(
//                   toolbarHeight: 18,
//                   backgroundColor: const Color(0xFF000000),
//                   shadowColor: Colors.transparent,
//                   foregroundColor: Colors.transparent,
//                   surfaceTintColor: Colors.transparent,
//                   centerTitle: true,
//                   leadingWidth: double.infinity,
//                   leading: Center(
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         SvgPicture.asset('img/wifi-off-svgrepo-com.svg',
//                             height: 16, color: const Color(0xFFFFFFFF)),
//                         const SizedBox(width: 22),
//                         const Text('No internet connection',
//                             style: TextStyle(
//                                 overflow: TextOverflow.ellipsis,
//                                 fontSize: 15,
//                                 fontFamily: 'OCRF',
//                                 color: Color(0xFFFFFFFF),
//                                 fontWeight: FontWeight.w600)),
//                       ],
//                     ),
//                   ),
//                 ))
//           : null,
//       backgroundColor: Colors.transparent,
//       body: PesumsBrowser(url: widget.url.toString(), id: widget.id),
//     );
//   }
// }

// ── SmooWhite ─────────────────────────────────────────────────────────
// class SmooWhite extends StatelessWidget {
//   final String? url;
//   final int? id;
//   const SmooWhite({super.key, required this.url, required this.id});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         toolbarHeight: 0,
//         backgroundColor: Colors.white,
//         shadowColor: Colors.transparent,
//         foregroundColor: Colors.white,
//         surfaceTintColor: Colors.white,
//         centerTitle: true,
//       ),
//       backgroundColor: Colors.white,
//       body: SimplerViewOn(url: url.toString(), id: id),
//     );
//   }
// }

class CertificateData {
  final String domain;
  final String ipAddress;
  final String subject;
  final String issuer;
  final String serialNumber;
  final String validFrom;
  final String validUntil;
  final String publicKeySha256;
  final String sha1Fingerprint;
  final List<String> sanDomains;

  CertificateData({
    required this.domain,
    required this.ipAddress,
    required this.subject,
    required this.issuer,
    required this.serialNumber,
    required this.validFrom,
    required this.validUntil,
    required this.publicKeySha256,
    required this.sha1Fingerprint,
    required this.sanDomains,
  });
}

bool isLocalMediaFile({required String url}) {
  final lower = url.toLowerCase();
  return url.startsWith('file://') &&
      (lower.endsWith('.mp3') ||
          lower.endsWith('.mp4') ||
          lower.endsWith('.m4a') ||
          lower.endsWith('.wav') ||
          lower.endsWith('.ogg') ||
          lower.endsWith('.flac'));
}

class TabLogger {
  final String tabKey;
  TabLogger(this.tabKey);

  void log(String event, [Map<String, dynamic>? data]) {
    final ts = DateTime.now().toIso8601String();

// debugPrint('[$tabKey][$event] $ts ${data ?? ""}');
  }
}

class AuthPopupPage extends StatelessWidget {
  final int windowId;
  const AuthPopupPage({super.key, required this.windowId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: InAppWebView(
          windowId: windowId, // this is what keeps the link to claude.ai
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            domStorageEnabled: true,
            thirdPartyCookiesEnabled: true,
          ),
          onCloseWindow: (c) {
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}

class PesumsMedia {
  static const MethodChannel _ch = MethodChannel('com.pesums.browser/media');
  static InAppWebViewController? _active; // the tab that played last
  static bool _ready = false;

  /// Call once per tab, in onWebViewCreated.
  static void attach(InAppWebViewController c) {
    _setup();
    c.addJavaScriptHandler(
      handlerName: 'pesumsMedia',
      callback: (args) async {
        if (args.isEmpty || args[0] is! Map) return null;
        final m = Map<String, dynamic>.from(args[0] as Map);
        if (m['state'] == 'playing') _active = c;
        if (!identical(_active, c)) return null;
        try {
          await _ch.invokeMethod('update', m);
        } catch (_) {}
        return null;
      },
    );
  }

  /// Call when this tab starts loading a new page or is closed.
  static void release(InAppWebViewController c) {
    if (!identical(_active, c)) return;
    _active = null;
    _stop();
  }

  /// Call on "delete all tabs".
  static void releaseAll() {
    _active = null;
    _stop();
  }

  static Future<void> _stop() async {
    try {
      await _ch.invokeMethod('stop');
    } catch (_) {}
  }

  static void _setup() {
    if (_ready) return;
    _ready = true;
    _ch.setMethodCallHandler((call) async {
      if (call.method != 'onCommand') return null;
      final a = _active;
      final m = Map<String, dynamic>.from(call.arguments as Map);
      final cmd = m['cmd'];
      final pos = (m['pos'] as num?)?.toInt() ?? 0;
      print('PM dart: cmd $cmd $pos active=${a != null}');
      if (a == null) return null;
      if (cmd is! String || !RegExp(r'^[a-z]{2,10}$').hasMatch(cmd))
        return null;
      try {
        await a.evaluateJavascript(
            source:
                "window.__pesumsMediaCmd&&window.__pesumsMediaCmd('$cmd',$pos);");
      } catch (_) {}
      return null;
    });
  }
}

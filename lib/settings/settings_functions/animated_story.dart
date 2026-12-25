import 'package:pesums/pesums_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ShieldAnimationScreen extends StatefulWidget {
  const ShieldAnimationScreen({super.key});
  @override
  State<ShieldAnimationScreen> createState() => _ShieldAnimationScreenState();
}

class _Req {
  final String url;
  final int kind; // 0 page, 1 allowed, 2 blocked
  const _Req(this.url, this.kind);
}

class _ShieldAnimationScreenState extends State<ShieldAnimationScreen> {
  static const int _requestPhaseMs = 36000; // log scrolling
  static const int _endPhaseMs = 9000; // final scene (36 + 10 = 46 s)
  static const int _blockedTarget = 200;
  static const int _rampEvents = 30; // slow start, then speeds up

  static const _red = Color.fromARGB(255, 255, 7, 7);
  static const green = Color.fromARGB(255, 121, 226, 0);

  // requests the page really needs (allowed)
  static const List<String> _ok = [
    'www.nytimes.com/',
    'static01.nyt.com/vi-assets/static-assets/main.css',
    'static01.nyt.com/vi-assets/static-assets/runtime.js',
    'static01.nyt.com/vi-assets/static-assets/vendor.js',
    'static01.nyt.com/vi-assets/static-assets/app.js',
    'a1.nyt.com/fonts/headline.woff2',
    'a1.nyt.com/fonts/headline-bold.woff2',
    'a1.nyt.com/fonts/body.woff2',
    'a1.nyt.com/fonts/body-italic.woff2',
    'a1.nyt.com/fonts/ui.woff2',
    'static01.nyt.com/images/hero-1050.jpg',
    'static01.nyt.com/images/hero-700.webp',
    'static01.nyt.com/images/photo-2.jpg',
    'static01.nyt.com/images/photo-3.jpg',
    'static01.nyt.com/images/photo-4.jpg',
    'static01.nyt.com/images/photo-5.jpg',
    'static01.nyt.com/images/author-thumb.jpg',
    'static01.nyt.com/vi-assets/static-assets/header.js',
    'static01.nyt.com/images/logo.svg',
    'static01.nyt.com/vi-assets/static-assets/footer.js',
    'static01.nyt.com/images/icons/menu.svg',
    'static01.nyt.com/images/icons/search.svg',
    'static01.nyt.com/images/icons/share.svg',
    'samizdat-graphql.nytimes.com/graphql/v2',
    'samizdat-graphql.nytimes.com/graphql/v2?operation=article',
    'samizdat-graphql.nytimes.com/graphql/v2?operation=nav',
    'g1.nytimes.com/assets/article.json',
    'g1.nytimes.com/assets/nav.json',
    'g1.nytimes.com/assets/related.json',
    'int.nyt.com/data/chart-data.json',
    'static01.nyt.com/vi-assets/static-assets/article.js',
    'static01.nyt.com/vi-assets/static-assets/article.css',
    'static01.nyt.com/vi-assets/static-assets/header.js',
    'static01.nyt.com/vi-assets/static-assets/footer.js',
    'static01.nyt.com/images/photo-3.jpg',
    'static01.nyt.com/vi-assets/static-assets/comments.js',
    'static01.nyt.com/vi-assets/static-assets/search.js',
    'static01.nyt.com/vi-assets/static-assets/share.js',
    'static01.nyt.com/vi-assets/static-assets/video-player.js',
    'static01.nyt.com/vi-assets/static-assets/lazyload.js',
    'g1.nytimes.com/assets/article.json',
    'static01.nyt.com/vi-assets/static-assets/footer.js',
    'static01.nyt.com/vi-assets/static-assets/manifest.json',
    'static01.nyt.com/vi-assets/static-assets/favicon.ico',
    'static01.nyt.com/images/photo-4.jpg',
    'www.nytimes.com/favicon.ico',
    'static01.nyt.com/vi-assets/static-assets/footer.js',
  ];

  // ad / tracking / anti-adblock requests (blocked)
  static const List<String> _bad = [
    'www.googletagmanager.com/gtm.js',
    'www.google-analytics.com/g/collect',
    'securepubads.g.doubleclick.net/gampad/ads',
    'browser-intake-datadoghq.com/api/v2/rum',
    'connect.facebook.net/en_US/fbevents.js',
    'pagead2.googlesyndication.com/pagead/js/adsbygoogle.js',
    'c.amazon-adsystem.com/aax2/apstag.js',
    'sb.scorecardresearch.com/beacon.js',
    'static.chartbeat.com/js/chartbeat.js',
    'ping.chartbeat.net/ping',
    'cdn.krxd.net/controltag',
    'stats.g.doubleclick.net/j/collect',
    'googleads.g.doubleclick.net/pagead/viewthroughconversion',
    'cm.g.doubleclick.net/pixel',
    'ib.adnxs.com/ut/v3',
    'dpm.demdex.net/id',
    'widgets.outbrain.com/outbrain.js',
    'cdn.taboola.com/libtrc/loader.js',
    'js.adsrvr.org/up_loader.1.1.0.js',
    'bat.bing.com/bat.js',
    'analytics.twitter.com/i/adsct',
    'px.ads.linkedin.com/collect',
    'static.criteo.net/js/ld/publishertag.js',
    'fastlane.rubiconproject.com/a/api/fastlane.json',
    'htlb.casalemedia.com/cygnus',
    'ads.pubmatic.com/AdServer/js/showad.js',
    'u.openx.net/w/1.0/pd',
    'z.moatads.com/moatheader.js',
    'api-js.mixpanel.com/track',
    'cdn.heapanalytics.com/js/heap.js',
    'static.hotjar.com/c/hotjar.js',
    'bam.nr-data.net/events',
    'pixel.quantserve.com/pixel',
    'sp.analytics.yahoo.com/spp.pl',
    'tr.snapchat.com/p',
    'analytics.tiktok.com/i18n/pixel/events.js',
    'static.chinatimes.com/scripts/2019/ad2019.min.js',
    'm.yhdm.so/bar/yfgg.js',
    'codenong.com/c1.js',
    'fmgmh.com/template/wap/default/js/lunbo.js',
    'cn.ntdtv.com/assets/themes/ntd/js/article_ads.js',
    'cocomanga.com/sw.js',
    'm.9wx.org/statics/js/new.js',
    'jingdianlaoge.com/static/js/q.js',
    'jingdianlaoge.com/static/js/360-displaywindow-advert.js',
    'x23qb.com/skin/themex.js',
    'img.onvista.de/cmp/new_mssgg.js',
    'getemoji.com/scripts/apester.js',
    'pmur.org/scripts/LeParisien_abChoice.js',
    'glav.su/js/libs/abd/abd.js',
    '64.176.85.4/bbs/include/javascript/adblock.js',
    'xchina.co/plugins/sweetAlert2/sweetalert2.all.min.js',
    'aerolla.net/0.js',
    'aerowitter.com/js/0.js',
    'pc-builds.com/arcvr.js',
    'ecomdymedia.com/pre-load.js',
    'smailpro.com/js/chunks/detect_adblock.js',
    'heraldnet.com/wp-content/plugins/incognito_dectector/js/incognito-detector.js',
    'static.themoscowtimes.com/vendor/adblocker/adblocker.js',
    '2game.info/ad/failed_ad_view.js',
    'concertarchives.org/assets/freestar-ad-recovery.js',
    'homebank.free.fr/inc/js-adblocker-old.js',
    'it-actual.ru/wp-content/themes/iconic-one/js/lcr.js',
    'chromeready.com/wp-content/themes/soledad/js/detector.js',
    'allrefs.net/js/cur.js',
    'resources.faireconomy.media/js.min/resources/js/moneyblock_detect.js',
    'cdn.iphoneincanada.ca/wp-content/themes/iphone/js/JDAB.js',
    'radio-online.com.ua/scripts/ads.js',
    'addons.palemoon.org/skin/palemoon/abfunctions.js',
    'adfree-stat.p3g.hu/detect/detect.min.js',
    'amazfitwatchfaces.com/assets/plugins/growl/jquery.growl.js',
    'anivisual.net/mim71xypt82.js',
    'buhgalter.com.ua/assets/templates/base/js/blocker.js',
    'cdn.ogznet.com/js/adBlock.js',
    'channelmyanmar.org/wp-content/themes/grifus/js/adbdetect.packed.js',
    'citynews1130.com/wp-content/themes/samuel/javascripts/grcn.passive_display_adblock.js',
    'd1hnzacu959ev8.cloudfront.net/app.min.js',
    'd1z8dffpbvf0ns.cloudfront.net/app.min.js',
    'eenadu.net/_assets/_js/myjs.js',
    'fenews.co.uk/modules/mod_ijoomla_adagency_zone/tmpl/checkBlocker.js',
    'gameguardian.net/forum/uploads/set_resources_23/6554b6be8c0d829a8bf63ae0c82cf121_zozEabb204.js',
    'getgreenshot.org/js/vendor/blockadblock.js',
    'getpaidstock.com/cookie.js',
    'img.lcpdfr.com/images/js/cust.js',
  ];

  late final List<_Req> _all = _build();
  final ScrollController _scroll = ScrollController();
  int _shown = 0;
  int _allowed = 0;
  int _blocked = 0;
  bool _end = false;

  // First 3 rows are allowed (the article starts loading), then one allowed
  // row after every 4 blocked, until the allowed list is used up. The rest
  // is a pure tracker flood that ends exactly at _blockedTarget.
  List<_Req> _build() {
    final out = <_Req>[const _Req('https://www.nytimes.com', 0)];
    var ok = 0, bad = 0, e = 0;
    while (bad < _blockedTarget) {
      final isOk = ok < _ok.length && (e < 3 || e % 5 == 2);
      if (isOk) {
        out.add(_Req(_ok[ok++], 1));
      } else {
        final i = bad++;
        out.add(_Req(
            '${_bad[i % _bad.length]}?cid=${1000 + (i * 7919) % 9000}', 2));
      }
      e++;
    }
    return out;
  }

  @override
  void initState() {
    super.initState();
    _run();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  Future<void> _run() async {
    double w(int i) => i < _rampEvents ? 3 - 2 * (i / _rampEvents) : 1.0;
    final n = _all.length;
    final totalW = List.generate(n, w).fold<double>(0, (a, b) => a + b);
    final unit = _requestPhaseMs / totalW;

    // Every row has an exact time on one clock, so the whole thing
    // always finishes at 46 s, even if a frame stalls.
    final clock = Stopwatch()..start();
    var due = 0.0;
    for (var i = 0; i < n; i++) {
      final wait = due.round() - clock.elapsedMilliseconds;
      if (wait > 0) await Future.delayed(Duration(milliseconds: wait));
      if (!mounted) return;
      setState(() {
        _shown = i + 1;
        if (_all[i].kind == 1) _allowed++;
        if (_all[i].kind == 2) _blocked++;
      });
      _toBottom();
      due += w(i) * unit;
    }

    var wait = _requestPhaseMs - clock.elapsedMilliseconds;
    if (wait > 0) await Future.delayed(Duration(milliseconds: wait));
    if (!mounted) return;
    setState(() => _end = true);

    wait = _requestPhaseMs + _endPhaseMs - clock.elapsedMilliseconds;
    if (wait > 0) await Future.delayed(Duration(milliseconds: wait));
    if (!mounted) return;
    // pop only if this screen is still the top one (never closes a dialog)
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) Navigator.of(context).pop();
  }

  TextStyle _style(Color c) => TextStyle(
        color: c,
        fontSize: 12,
        height: 1.6,
        letterSpacing: 1,
        wordSpacing: 4,
        fontFamily: 'OCR',
      );

  Widget _counter(IconData icon, Color c, int n) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: c, size: 27),
          const SizedBox(width: 6),
          Text('$n', style: _style(c).copyWith(fontSize: 20, letterSpacing: 0)),
          const SizedBox(width: 6),
        
      
        ],
      );

  Widget _row(_Req r) {
    final c = r.kind == 2
        ? _red
        : r.kind == 1
            ? green
            : const Color.fromARGB(255, 255, 255, 255).pt;
    final icon = r.kind == 1
        ? Icons.check
        : r.kind == 2
            ? Icons.close
            : Icons.language;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 22, color: c),
          const SizedBox(width: 8),
          Expanded(
            child: Text(r.url,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: _style(c)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181818).pt,
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0).pt,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: SvgPicture.asset(
            'img/arrow-back-basic-svgrepo-com.svg',
            height: 33,
            color: const Color.fromARGB(255, 255, 255, 255).pt,
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.transparent,
              backgroundImage: const AssetImage('img/pfi.jpeg'),
              radius: 9,
            ),
            SizedBox(width: 8),
            Text('Pesums Shield UP',
                style: TextStyle(
                    color: Color.fromARGB(255, 255, 255, 255).pt,
                    letterSpacing: -3,
                    wordSpacing: 4,
                    fontSize: 17,
                    fontFamily: 'BBQ')),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Semantics(
          label: 'Pesums Shield demonstration',
          child: ExcludeSemantics(
            // screen readers get one label, not 240 rows
            child: Stack(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                      child: Row(
                        children: [
                          _counter(Icons.check,
                              const Color.fromARGB(255, 121, 226, 0), _allowed),
                          const SizedBox(width: 28),
                          _counter(Icons.close, _red, _blocked),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        physics: BouncingScrollPhysics(),
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        itemCount: _shown,
                        itemBuilder: (_, i) => _row(_all[i]),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

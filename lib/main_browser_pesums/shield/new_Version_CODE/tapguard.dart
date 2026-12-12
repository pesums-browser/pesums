
// Pesums Tap Guard
//
// MAIN JOB: make invisible trap layers not exist. Every 0.7s (and on page changes) the screen
// is checked; a full-screen layer that is invisible (opacity ~0) and is a link / clickable /
// high-z overlay gets hidden with its link stripped. An invisible link to another site that
// covers half the screen is removed at once; other invisible layers after 1.5s. If the page
// keeps un-hiding it, it is deleted. If it turns out to be a real fade-in it is put back.
// The tap blocking below is only the safety net for the first tap.
//
// Blocks taps that would land on something the user cannot see:
//   - html/body with opacity ~0 (page replaced by a screenshot, real page invisible on top)
//   - the element that actually receives the tap is invisible (opacity ~0, or a large
//     empty overlay) and is a link / control / iframe / pointer / high z-index overlay
//   - invisible iframes (they swallow taps before the parent page can see them),
//     so they are switched to pointer-events:none while they are invisible
//   - invisible text fields that get focus without a user tap (autofill harvesting)
//
// Wire it in where your other AT_DOCUMENT_START scripts are added (clear-then-add):
//
//   UserScript(
//     source: pesumsTapGuardJs,
//     injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
//   )
//
// And in onWebViewCreated(controller), next to your other handlers:
//
//   registerPesumsTapGuardHandler(controller);















      const ok = {'play', 'pause', 'next', 'prev', 'seek', 'seekby'};

      const String jspm = r'''
(function () {
  if (window.__pesumsMediaInit) return;
  window.__pesumsMediaInit = true;

  var cur = null, timer = null, lastKey = '', seen = new WeakSet(), handlers = {};
  var artUrl = '', artData = '';
  var EV = ['play','playing','pause','ended','seeked','ratechange','loadedmetadata','durationchange'];

  try {
    var ms = navigator.mediaSession;
    if (ms && ms.setActionHandler) {
      var orig = ms.setActionHandler.bind(ms);
      ms.setActionHandler = function (a, h) { handlers[a] = h; return orig(a, h); };
    }
  } catch (e) {}

  function eligible(el) {
    if (!el || el.muted || el.volume === 0) return false;
    var d = el.duration;
    return !(isFinite(d) && d < 5);
  }

  function pickArtUrl(el) {
    var md = null;
    try { md = navigator.mediaSession.metadata; } catch (e) {}
    var list = md && md.artwork;
    if (list && list.length) {
      var best = null, bs = 0;
      for (var k = 0; k < list.length; k++) {
        var s = parseInt(String(list[k].sizes || '0').split('x')[0], 10) || 0;
        if (!best || (bs < 256 && s > bs) || (s >= 256 && s < bs)) { best = list[k]; bs = s; }
      }
      if (best && best.src) return best.src;
    }
    return el.poster || '';
  }

  function loadArt(url) {
    if (url === artUrl) return;
    artUrl = url; artData = '';
    if (!url) return;
    var img = new Image();
    img.crossOrigin = 'anonymous';
    img.onload = function () {
      if (url !== artUrl) return;
      try {
        var S = 256, c = document.createElement('canvas');
        c.width = S; c.height = S;
        var w = img.naturalWidth, h = img.naturalHeight, m = Math.min(w, h);
        c.getContext('2d').drawImage(img, (w - m) / 2, (h - m) / 2, m, m, 0, 0, S, S);
        artData = c.toDataURL('image/jpeg', 0.75).split(',')[1] || '';
        if (cur) send();
      } catch (e) {}
    };
    img.src = url;
  }

  function snap(el) {
    var md = null;
    try { md = navigator.mediaSession.metadata; } catch (e) {}
    loadArt(pickArtUrl(el));
    var d = el.duration;
    return {
      state: el.paused ? 'paused' : 'playing',
      title: (md && md.title) || document.title || location.hostname,
      artist: (md && (md.artist || md.album)) || location.hostname,
      pos: Math.round((el.currentTime || 0) * 1000),
      dur: (isFinite(d) && d > 0) ? Math.round(d * 1000) : -1,
      rate: el.playbackRate || 1,
      next: !!handlers.nexttrack,
      prev: !!handlers.previoustrack,
      art: artData
    };
  }

  function send() {
    timer = null;
    if (!cur) return;
    var m = snap(cur);
    lastKey = m.state + '|' + m.title + '|' + m.artist + '|' + m.next + '|' + m.prev;
    var f = window.flutter_inappwebview;
    if (f && f.callHandler) f.callHandler('pesumsMedia', m);
  }

  function onEvt(e) {
    var el = e.target;
    if (!(el instanceof HTMLMediaElement)) return;
    if (!seen.has(el)) track(el);
    if (!el.paused && eligible(el)) cur = el;
    if (el !== cur) return;
    if (timer) clearTimeout(timer);
    timer = setTimeout(send, 150);
  }

  function track(el) {
    if (seen.has(el)) return;
    seen.add(el);
    EV.forEach(function (n) { el.addEventListener(n, onEvt); });
  }

  EV.forEach(function (n) { document.addEventListener(n, onEvt, true); });

  try {
    var op = HTMLMediaElement.prototype.play;
    HTMLMediaElement.prototype.play = function () { track(this); return op.apply(this, arguments); };
  } catch (e) {}

  setInterval(function () {
    if (!cur || cur.paused) return;
    var m = snap(cur);
    if (lastKey !== m.state + '|' + m.title + '|' + m.artist + '|' + m.next + '|' + m.prev) send();
  }, 4000);

  window.__pesumsMediaCmd = function (cmd, pos) {
    var el = cur;
    console.log('PM js: cmd ' + cmd + ' ' + pos + ' el=' + !!el);
    if (!el) return;
    try {
      if (cmd === 'play') {
        if (handlers.play) handlers.play({ action: 'play' });
        else { var p = el.play(); if (p && p.catch) p.catch(function () {}); }
      } else if (cmd === 'pause') {
        if (handlers.pause) handlers.pause({ action: 'pause' });
        else el.pause();
      } else if (cmd === 'next') {
        if (handlers.nexttrack) handlers.nexttrack({ action: 'nexttrack' });
      } else if (cmd === 'prev') {
        if (handlers.previoustrack) handlers.previoustrack({ action: 'previoustrack' });
        else el.currentTime = 0;
      } else if (cmd === 'seek') {
        el.currentTime = pos / 1000;
      } else if (cmd === 'seekby') {
        el.currentTime = Math.max(0, el.currentTime + pos / 1000);
      }
    } catch (e) {}
  };
})();
''';












const String pesumsTapGuardJs = r'''
(function () {
  'use strict';








        const DEBUG = true;
        const dbg = DEBUG ? console.log.bind(console, '[PS]') : function () { };

        // ═══════════ WHITELIST ═══════════
        const WHITELIST = ['claude.ai', 'anthropic.com',
"pesums.com",
            "chatgpt.com", "openai.com", "chat.openai.com",
            "gemini.google.com", "bard.google.com",
            "copilot.microsoft.com", "bing.com",
            "perplexity.ai",
            "poe.com",
            "huggingface.co",
            "character.ai",
            "x.ai", "grok.com",
            "deepseek.com",
            "mistral.ai",
            // Google ecosystem (auth-gated)
            "accounts.google.com",
            "google.com",
            "gmail.com", "mail.google.com",
            "drive.google.com",
            "docs.google.com",
            "calendar.google.com",
            "workspace.google.com",
            "youtube.com",
            // Microsoft ecosystem
            "login.microsoftonline.com",
            "login.live.com",
            "account.microsoft.com",
            "outlook.com", "outlook.live.com",
            "office.com", "office365.com",
            "onedrive.live.com",
            "teams.microsoft.com",
            "azure.com", "portal.azure.com",
            "github.com", 
            // Apple
            "appleid.apple.com",
            "icloud.com",
            "apple.com",
            // Payments / finance (need to stay unblocked for logins/checkout)
            "paypal.com",
            "stripe.com",
            "checkout.com",
            "venmo.com",
            "wise.com",
            "payoneer.com",
            "skrill.com",
            // Social / messaging
            "facebook.com",
            "instagram.com",
            "twitter.com", "x.com",
            "linkedin.com",
            "reddit.com",
            "whatsapp.com",
            "telegram.org",
            "discord.com",
            "snapchat.com",
            "tiktok.com",
            "pinterest.com",
            // Dev / cloud platforms
            "gitlab.com",
            "bitbucket.org",
            "npmjs.com",
            "vercel.com",
            "netlify.com",
            "aws.amazon.com", "amazon.com", "console.aws.amazon.com",
            "cloud.google.com",
            "digitalocean.com",
            "heroku.com",
            "cloudflare.com",
            "stackoverflow.com",
            "atlassian.com", "jira.atlassian.com",
            "slack.com",
            "notion.so",
            "figma.com",
            // Streaming / entertainment (auth-gated)
            "netflix.com",
            "spotify.com",
            "twitch.tv",
            "primevideo.com",
            "disneyplus.com",
            "hulu.com",
            // Shopping / marketplaces
            "ebay.com",
            "etsy.com",
            "aliexpress.com",
            // Productivity / collaboration
            "zoom.us",
            "dropbox.com",
            "box.com",
            "trello.com",
            "asana.com",
            "canva.com",
            "adobe.com", "account.adobe.com",
            // Identity providers / SSO
            "okta.com",
            "auth0.com",
            "onelogin.com",
            "duosecurity.com",
            // Banking-adjacent identity (varies by user"s actual bank, but common ones)
            "chase.com",
            "bankofamerica.com",
            "wellsfargo.com",
            // Education / misc auth-heavy
            "coursera.org",
            "udemy.com",
            "khanacademy.org",
            "duolingo.com",
            "accounts.google.com",
            "google.com",
            "startpage.com",
            "cloudflare.com",
            "calude.ai",
            "calude.com",
            "mojeek.com",
            "hbl.com",
            "sbp.org.pk",
            "pinterest.com",
            "facebook.com",
            "t.me",
            "google.com",
            "x.com",
            "paypal.com",
            "sandbox.paypal.com",
            "checkout.paypal.com",
            "api.paypal.com",
            "api-m.paypal.com",
            "api-m.sandbox.paypal.com",
            "c.paypal.com",
            "t.paypal.com",
            "i.paypal.com",
            "ddc.paypal.com",
            "paypalobjects.com",
            "stripe.com",
            "squareup.com",
            "square.com",
            "adyen.com",
            "worldpay.com",
            "checkout.com",
            "braintreegateway.com",
            "authorize.net",
            "2checkout.com",
            "verifone.com",
            "payoneer.com",
            "wise.com",
            "skrill.com",
            "neteller.com",
            "revolut.com",
            "klarna.com",
            "afterpay.com",
            "affirm.com",
            "venmo.com",
            "cash.app",
            "zellepay.com",
            "alipay.com",
            "wechatpay.com",
            "paytm.com",
            "phonepe.com",
            "razorpay.com",
            "mpesa.com",
            "mercadopago.com",
            "pagseguro.uol.com.br",
            "jazzcash.com.pk",
            "easypaisa.com.pk",
            "visa.com",
            "mastercard.com",
            "americanexpress.com",
            "discover.com",
            "unionpayintl.com",
            "lemonsqueezy.com",
            "paddle.com",
            "gumroad.com",
            "fastspring.com",
        ];
        const _pageHost = (location.hostname || '').toLowerCase().replace(/^www\./, '');
        if (WHITELIST.some(function (w) { return _pageHost === w || _pageHost.endsWith('.' + w); })) {
            dbg('whitelisted', _pageHost);
            return;
        }




  // Captcha providers: the guard stays completely out of their frames and never touches their
  // iframes (their image tiles and invisible-until-open challenge frames use opacity 0 on purpose).
  // Matching is by exact host (or subdomain) so a trap cannot pass itself off with "captcha" in its url.
  var CAPTCHA_HOSTS = ['hcaptcha.com', 'recaptcha.net', 'challenges.cloudflare.com', 'arkoselabs.com', 'funcaptcha.com', 'geetest.com', 'mtcaptcha.com', 'friendlycaptcha.com', 'captcha-delivery.com', 'px-cloud.net', 'perimeterx.net',
'paypal.com', 'paypalobjects.com', 'stripe.com', 'checkout.com', 'adyen.com', 'braintreegateway.com', 'squareup.com', 'klarna.com', 'pay.google.com', 'accounts.google.com'

  ];

  function hostIs(h, d) { return h === d || h.slice(-(d.length + 1)) === '.' + d; }

  function captchaUrl(u) {
    try {
      var a = new URL(String(u), location.href);
      var h = a.hostname.toLowerCase();
      for (var i = 0; i < CAPTCHA_HOSTS.length; i++) {
        if (hostIs(h, CAPTCHA_HOSTS[i])) return true;
      }
      if ((hostIs(h, 'google.com') || hostIs(h, 'gstatic.com')) && a.pathname.indexOf('/recaptcha/') === 0) return true;
    } catch (e) {}
    return false;
  }

  if (captchaUrl(location.href)) return;
  if (window.__pesumsTapGuard) return;
  try { Object.defineProperty(window, '__pesumsTapGuard', { value: true }); } catch (e) { window.__pesumsTapGuard = true; }

  var HANDLER = 'pesumsTapGuard';
  var OPACITY_MIN = 0.05;
  var LARGE_FRAC = 0.30;
  var SMALL_CONTROL_FRAC = 0.06;
  var Z_OVERLAY = 100;
  var MOVE_PX = 12;
  var SAME_TAP_MS = 60;
  var HOLD_MS = 800;
  var FOCUS_GRACE_MS = 1200;
  // Large element that paints nothing (rgba(0,0,0,0) overlay, no opacity property):
  // 'off' = ignore, 'log' = report only (never blocks), 'block' = block the tap
  var EMPTY_MODE = 'log';

  // Cleaner: invisible trap layers are hidden and their link stripped so they no longer exist
  var SCAN_MS = 700;            // how often the screen is scanned
  var PERSIST_MS = 1500;        // a layer must stay invisible this long before removal (fade-ins are shorter)
  var CLEAN_FRAC = 0.25;        // only layers covering at least this part of the screen
  var STRONG_FRAC = 0.25;       // invisible link to another site covering this much is blocked and removed at once  var RESTORE_OPACITY = 0.5;    // a hidden layer that becomes this visible again is put back
  var MAX_RESHOW = 3;           // if the page un-hides a layer this many times it is deleted for good
  var GRID = [0.1, 0.3, 0.5, 0.7, 0.9];
  var NOT_TRAP = 'img,svg,video,canvas,picture,audio';

  var gcs = window.getComputedStyle;
  var efpDoc = Document.prototype.elementsFromPoint;
  var efpShadow = (typeof ShadowRoot !== 'undefined') ? ShadowRoot.prototype.elementsFromPoint : null;
  var nativeStop = Event.prototype.stopImmediatePropagation;
  var nativePrevent = Event.prototype.preventDefault;

  var INTERACTIVE = 'a[href],area[href],button,input:not([type="hidden"]),textarea,select,iframe,embed,object,summary,label,[onclick],[role="button"],[role="link"],[role="checkbox"],[role="switch"],[tabindex]:not([tabindex="-1"])';
  var PAINT = 'img,svg,video,canvas,picture,iframe,object,embed,input,textarea,select,button,audio';
  var PREVENT = { touchend: 1, mouseup: 1, click: 1, auxclick: 1, dblclick: 1 };
  var capPassive = { capture: true, passive: true };
  var capActive = { capture: true, passive: false };
  var SIDES = ['Top', 'Right', 'Bottom', 'Left'];

  function style(el) { return gcs.call(window, el); }

  function captchaFrame(el) {
    try {
      return el.tagName === 'IFRAME' && captchaUrl(el.src || el.getAttribute('src') || '');
    } catch (e) { return false; }
  }

  // True for a captcha iframe, or any wrapper / backdrop sitting in the same widget container
  // (up to 4 levels up, never body/html, so a trap beside a captcha is not covered)
  function nearCaptcha(el) {
    if (captchaFrame(el)) return true;
    var n = el, i = 0;
    while (n && i++ < 4 && n !== document.body && n !== document.documentElement) {
      var fr = n.getElementsByTagName ? n.getElementsByTagName('iframe') : [];
      for (var j = 0; j < fr.length && j < 6; j++) {
        if (captchaFrame(fr[j])) return true;
      }
      n = n.parentElement;
    }
    return false;
  }

  function parentOf(n) {
    if (n.parentElement) return n.parentElement;
    var r = n.getRootNode ? n.getRootNode() : null;
    return r && r.host ? r.host : null;
  }

  function effOpacity(el) {
    var o = 1, n = el, guard = 0;
    while (n && n.nodeType === 1 && guard++ < 64) {
      var cs = style(n);
      var v = parseFloat(cs.opacity);
      if (!isNaN(v)) o *= v;
      var f = cs.filter;
      if (f && f !== 'none') {
        var m = /opacity\(\s*([\d.]+)(%?)\s*\)/.exec(f);
        if (m) {
          var fv = parseFloat(m[1]);
          if (m[2] === '%') fv /= 100;
          if (!isNaN(fv)) o *= fv;
        }
      }
      if (o < OPACITY_MIN) return o;
      n = parentOf(n);
    }
    return o;
  }

  function alphaOf(c) {
    if (!c || c === 'transparent') return 0;
    var m = /^rgba?\(([^)]+)\)$/.exec(c);
    if (!m) return 1;
    var p = m[1].split(/[\s,\/]+/).filter(Boolean);
    if (p.length >= 4) {
      var a = p[3];
      var n = parseFloat(a);
      if (isNaN(n)) return 1;
      return a.indexOf('%') > -1 ? n / 100 : n;
    }
    return 1;
  }

  function viewFrac(el) {
    var r = el.getBoundingClientRect();
    var w = Math.max(0, Math.min(r.right, window.innerWidth) - Math.max(r.left, 0));
    var h = Math.max(0, Math.min(r.bottom, window.innerHeight) - Math.max(r.top, 0));
    return (w * h) / ((window.innerWidth * window.innerHeight) || 1);
  }

  function ownPaint(cs) {
    if (alphaOf(cs.backgroundColor) > OPACITY_MIN) return true;
    if (cs.backgroundImage && cs.backgroundImage !== 'none') return true;
    if (cs.boxShadow && cs.boxShadow !== 'none') return true;
    for (var i = 0; i < SIDES.length; i++) {
      var s = SIDES[i];
      if (parseFloat(cs['border' + s + 'Width']) > 0 && cs['border' + s + 'Style'] !== 'none' && alphaOf(cs['border' + s + 'Color']) > OPACITY_MIN) return true;
    }
    return false;
  }

  function paintsNothing(el) {
    if (el.matches && el.matches(PAINT)) return false;
    var cs = style(el);
    if (ownPaint(cs)) return false;
    if (el.querySelector(PAINT)) return false;
    var t = (el.textContent || '').replace(/\s+/g, '');
    if (t.length && alphaOf(cs.color) > OPACITY_MIN) return false;
    var kids = el.getElementsByTagName('*');
    var lim = Math.min(kids.length, 60);
    for (var i = 0; i < lim; i++) {
      if (ownPaint(style(kids[i]))) return false;
    }
    return true;
  }

  function legitControl(el) {
    var tag = el.tagName;
    if (tag === 'INPUT') {
      var t = (el.type || '').toLowerCase();
      if ((t === 'checkbox' || t === 'radio' || t === 'file' || t === 'range') && viewFrac(el) < SMALL_CONTROL_FRAC) return true;
    }
    if (tag === 'SELECT' && viewFrac(el) < SMALL_CONTROL_FRAC) return true;
    return false;
  }

  function hrefOf(el) {
    try {
      var a = el.closest ? el.closest('a[href],area[href]') : null;
      var h = a ? a.href : (el.src || '');
      if (h && typeof h === 'object') h = h.baseVal || '';
      return String(h || '').slice(0, 500);
    } catch (e) { return ''; }
  }
  // Invisible element that is only decoration inside a visible button / link (touch ripple etc)
  function partOfVisibleControl(T) {
    var c = T.closest ? T.closest('button,a[href],[role="button"],[role="link"],[role="checkbox"],[role="switch"],summary,label') : null;
    return !!c && effOpacity(c) >= RESTORE_OPACITY;
  }

  // Text field the user cannot see
  function invisibleTextField(T) {
    if (T.tagName === 'TEXTAREA') return true;
    if (T.tagName !== 'INPUT') return false;
    return !/^(checkbox|radio|file|range|submit|button|reset|image|hidden|color)$/.test(String(T.type || 'text').toLowerCase());
  }
  function desc(reason, el, op, frac) {
    return { reason: reason, tag: el.tagName, href: hrefOf(el), opacity: op, frac: frac };
  }

  function hitStack(x, y) {
    var out = [];
    function walk(root, depth) {
      var list;
      try {
        list = root.nodeType === 9 ? efpDoc.call(root, x, y) : (efpShadow ? efpShadow.call(root, x, y) : []);
      } catch (e) { list = []; }
      for (var i = 0; i < list.length; i++) {
        var el = list[i];
        if (el.shadowRoot && depth < 4 && el.shadowRoot !== root) walk(el.shadowRoot, depth + 1);
        if (out.indexOf(el) === -1) out.push(el);
      }
    }
    walk(document, 0);
    return out;
  }

  function verdict(x, y) {
    var de = document.documentElement, bd = document.body;
    if (de) {
      var oh = effOpacity(de);
      if (oh < OPACITY_MIN) return { reason: 'root-opacity', tag: 'HTML', href: '', opacity: oh, frac: 1 };
    }
    if (bd) {
      var ob = effOpacity(bd);
      if (ob < OPACITY_MIN) return { reason: 'root-opacity', tag: 'BODY', href: '', opacity: ob, frac: 1 };
    }
    var stack = hitStack(x, y), T = null;
    for (var i = 0; i < stack.length; i++) {
      if (stack[i] !== de && stack[i] !== bd) { T = stack[i]; break; }
    }
    if (!T) return null;
    if (nearCaptcha(T)) return null;

    var op = effOpacity(T);
    var frac = viewFrac(T);
    var byOpacity = op < OPACITY_MIN;
    var byEmpty = EMPTY_MODE !== 'off' && !byOpacity && frac >= LARGE_FRAC && paintsNothing(T);
    if (!byOpacity && !byEmpty) return null;
    if (legitControl(T)) return null;

    var st = style(T);
    var anchor = T.closest ? T.closest('a[href],area[href]') : null;
    var interactive = !!anchor || T.matches(INTERACTIVE);
    var pointer = st.cursor === 'pointer';
    var z = parseInt(st.zIndex, 10);
    if (isNaN(z)) z = 0;
    var pos = st.position;
    var overlay = (pos === 'fixed' || pos === 'absolute' || pos === 'sticky') && z >= Z_OVERLAY;

    var hit = byOpacity ? (interactive || pointer || overlay || frac >= LARGE_FRAC) : (interactive || pointer || overlay);
       if (!hit) return null;
    var block = false;
    var reason = 'ghost-empty';
    if (byOpacity) {
      if (partOfVisibleControl(T)) return null;
      var floating = pos === 'fixed' || pos === 'absolute';
      block = (!!anchor && floating && frac >= STRONG_FRAC && isCrossSite(anchor)) || invisibleTextField(T);
      reason = block ? 'ghost-opacity' : 'ghost-watch';
    } else {
      block = EMPTY_MODE === 'block';
    }
    var out = desc(reason, T, op, frac);
    out.block = block;
    out.el = T;
    return out;
  }

  var lastLog = { t: 0, x: -999, y: -999 };

  // Log-only verdicts never block: report once per tap and let the tap through
  function settle(v, pt) {
    if (v && v.block === false) {
      var now = Date.now();
      if (now - lastLog.t > 600 || Math.abs(pt.x - lastLog.x) > 30 || Math.abs(pt.y - lastLog.y) > 30) {
        lastLog = { t: now, x: pt.x, y: pt.y };
   if (v.reason !== 'ghost-watch') v.reason = v.reason + '-logonly';
        report(v, pt.x, pt.y);
      }
      return null;
    }
    return v;
  }

  function report(v, x, y) {
    try {
      var p = {
        reason: v.reason,
        tag: v.tag,
        href: v.href || '',
        opacity: typeof v.opacity === 'number' ? Math.round(v.opacity * 1000) / 1000 : null,
        frac: typeof v.frac === 'number' ? Math.round(v.frac * 100) / 100 : null,
        x: x,
        y: y,
        page: String(location.href).slice(0, 500),
        frame: window !== window.top
      };
      var b = window.flutter_inappwebview;
      if (b && typeof b.callHandler === 'function') b.callHandler(HANDLER, p);
    } catch (e) {}
  }

  function pointOf(e) {
    if (e.touches && e.touches.length) return { x: e.touches[0].clientX, y: e.touches[0].clientY };
    if (e.changedTouches && e.changedTouches.length) return { x: e.changedTouches[0].clientX, y: e.changedTouches[0].clientY };
    if (typeof e.clientX === 'number') return { x: e.clientX, y: e.clientY };
    return null;
  }

  function kill(e) {
    nativeStop.call(e);
    if (PREVENT[e.type] && e.cancelable) nativePrevent.call(e);
  }

  var g = { blocking: false, moved: false, reported: false, v: null, x: 0, y: 0 };
  var lastBlock = { t: 0, x: -999, y: -999 };
  var holdUntil = 0;
  var lastStart = 0;

  function onStart(e) {
    if (!e.isTrusted) return;
    var pt = pointOf(e);
    if (!pt) return;
    var now = Date.now();
    lastStart = now;
    var near = Math.abs(pt.x - lastBlock.x) < 30 && Math.abs(pt.y - lastBlock.y) < 30;
    if (near && ((e.type === 'mousedown' && now - lastBlock.t < HOLD_MS) || (e.type !== 'mousedown' && g.blocking && now - lastBlock.t < SAME_TAP_MS))) {
      g.blocking = true;
      kill(e);
      return;
    }
    holdUntil = 0;
    var v = null;
    try { v = settle(verdict(pt.x, pt.y), pt); } catch (err) { v = null; }
    if (v && v.el) cleanFromTap(v.el);
    g = { blocking: !!v, moved: false, reported: false, v: v, x: pt.x, y: pt.y };
    if (v) {
      lastBlock = { t: now, x: pt.x, y: pt.y };
      kill(e);
    } else if (e.type !== 'mousedown') {
      lastBlock = { t: 0, x: -999, y: -999 };
    }
  }

  function onMove(e) {
    if (!g.blocking || g.moved) return;
    var pt = pointOf(e);
    if (!pt) return;
    if (Math.abs(pt.x - g.x) > MOVE_PX || Math.abs(pt.y - g.y) > MOVE_PX) g.moved = true;
  }

  function onEnd(e) {
    if (!e.isTrusted) return;
    var now = Date.now();
    var isEnd = e.type === 'pointerup' || e.type === 'touchend';
    if (g.blocking || now < holdUntil) {
      kill(e);
      if (isEnd) {
        holdUntil = now + HOLD_MS;
        if (!g.moved && !g.reported && g.v) {
          g.reported = true;
          report(g.v, g.x, g.y);
        }
        g.blocking = false;
      }
      return;
    }
    if (e.type === 'click' && e.detail > 0 && now - lastStart > 1000) {
      var pt = pointOf(e);
      if (!pt) return;
      var v = null;
      try { v = settle(verdict(pt.x, pt.y), pt); } catch (err) { v = null; }
      if (v) {
        holdUntil = now + HOLD_MS;
        kill(e);
        report(v, pt.x, pt.y);
      }
    }
  }

  ['pointerdown', 'touchstart', 'mousedown'].forEach(function (t) { window.addEventListener(t, onStart, capPassive); });
  ['touchmove', 'pointermove'].forEach(function (t) { window.addEventListener(t, onMove, capPassive); });
  ['pointercancel', 'touchcancel'].forEach(function (t) { window.addEventListener(t, function () { g.moved = true; }, capPassive); });
  ['pointerup', 'touchend', 'mouseup', 'click', 'auxclick', 'dblclick'].forEach(function (t) { window.addEventListener(t, onEnd, capActive); });

  // Invisible text fields that get focus without a user tap (autofill harvesting)
  function hiddenish(el) {
    var r = el.getBoundingClientRect();
    if (r.width < 4 || r.height < 4) return true;
    if (r.right < 0 || r.left > window.innerWidth || r.bottom < 0) return true;
    return false;
  }

  document.addEventListener('focusin', function (e) {
    try {
      var t = e.target;
      if (!t || t.nodeType !== 1) return;
      var tag = t.tagName;
      if (tag !== 'INPUT' && tag !== 'TEXTAREA' && tag !== 'SELECT') return;
      if (tag === 'INPUT') {
        var ty = (t.type || '').toLowerCase();
        if (ty === 'hidden' || ty === 'checkbox' || ty === 'radio' || ty === 'file' || ty === 'submit' || ty === 'button' || ty === 'reset' || ty === 'image' || ty === 'range') return;
      }
      if (Date.now() - lastStart < FOCUS_GRACE_MS) return;
      var op = effOpacity(t);
      if (op < OPACITY_MIN || hiddenish(t)) {
        t.blur();
        report(desc('ghost-focus', t, op, viewFrac(t)), -1, -1);
      }
    } catch (err) {}
  }, true);

  // Invisible iframes never show their taps to this page, so switch them off while invisible
  var neutralized = new WeakMap();
  var reportedFrames = new WeakSet();
  var sweepTimer = null;
  var sweepIv = null;

  function sweepFrames() {
    sweepTimer = null;
    var frames = document.getElementsByTagName('iframe');
    var active = 0;
    for (var i = 0; i < frames.length; i++) {
      var f = frames[i];
      var op = 1, frac = 0, ghost = false;
      try {
        op = effOpacity(f);
        frac = viewFrac(f);
        ghost = op < OPACITY_MIN && frac > 0 && !captchaFrame(f) && style(f).visibility !== 'hidden';
      } catch (err) { ghost = false; }
      if (ghost) {
        if (!neutralized.has(f)) {
          neutralized.set(f, { v: f.style.getPropertyValue('pointer-events'), p: f.style.getPropertyPriority('pointer-events') });
          if (!reportedFrames.has(f)) {
            reportedFrames.add(f);
            report(desc('ghost-iframe', f, op, frac), -1, -1);
          }
        }
        f.style.setProperty('pointer-events', 'none', 'important');
        if (frac >= CLEAN_FRAC) consider(f, { op: op, frac: frac, anchor: null, strong: false, frame: true }, Date.now());
        active++;
      } else if (neutralized.has(f)) {
        var o = neutralized.get(f);
        if (o.v) f.style.setProperty('pointer-events', o.v, o.p);
        else f.style.removeProperty('pointer-events');
        neutralized.delete(f);
      }
    }
    if (active > 0 && sweepIv === null) {
      sweepIv = setInterval(sweepFrames, 300);
    } else if (active === 0 && sweepIv !== null) {
      clearInterval(sweepIv);
      sweepIv = null;
    }
  }

  function scheduleSweep() {
    if (sweepTimer === null) sweepTimer = setTimeout(sweepFrames, 120);
  }

  // ---- Cleaner: make invisible trap layers not exist ----
  // Quarantine = display:none !important + href removed. Reversible if the layer turns out
  // to be a real fade-in; deleted for good if the page keeps un-hiding it.
  var quarantined = new WeakMap();
  var qList = [];
  var candSeen = new WeakMap();
  var scanTimer = null;

  function isCrossSite(a) {
    try {
      var h = String(a.hostname || '').toLowerCase();
      var H = String(location.hostname || '').toLowerCase();
      if (!h || !H) return false;
      return h !== H && h.slice(-(H.length + 1)) !== '.' + H && H.slice(-(h.length + 1)) !== '.' + h;
    } catch (e) { return false; }
  }

  function trapKind(T) {
    if (!T || T.nodeType !== 1) return null;
    if (T === document.documentElement || T === document.body) return null;
    if (quarantined.has(T)) return null;
    if (T.matches(NOT_TRAP)) return null;
    if (style(T).visibility === 'hidden') return null;
    if (nearCaptcha(T)) return null;
    var op = effOpacity(T);
    if (op >= OPACITY_MIN) return null;
    if (legitControl(T)) return null;
    var frac = viewFrac(T);
    if (frac < CLEAN_FRAC) return null;
    var st = style(T);
    var anchor = T.closest ? T.closest('a[href],area[href]') : null;
    var interactive = !!anchor || T.matches(INTERACTIVE);
    var pointer = st.cursor === 'pointer';
    var z = parseInt(st.zIndex, 10);
    if (isNaN(z)) z = 0;
    var pos = st.position;
    var overlay = (pos === 'fixed' || pos === 'absolute' || pos === 'sticky') && z >= Z_OVERLAY;
    if (!(interactive || pointer || overlay)) return null;
    var floating = pos === 'fixed' || pos === 'absolute';
    var strong = !!anchor && floating && frac >= STRONG_FRAC && isCrossSite(anchor);
    return { op: op, frac: frac, anchor: anchor, strong: strong, frame: T.tagName === 'IFRAME' };
  }

  function quarantine(T, k) {
    var tgt = (k.anchor && effOpacity(k.anchor) < OPACITY_MIN) ? k.anchor : T;
    if (quarantined.has(tgt)) return false;
    var hrefStr = hrefOf(tgt);
    var rec = {
      d: tgt.style.getPropertyValue('display'),
      dp: tgt.style.getPropertyPriority('display'),
      hasHref: false,
      href: null,
      n: 0,
      calm: 0
    };
    if (tgt.hasAttribute && tgt.hasAttribute('href')) {
      rec.hasHref = true;
      rec.href = tgt.getAttribute('href');
      tgt.removeAttribute('href');
    }
    tgt.style.setProperty('display', 'none', 'important');
    quarantined.set(tgt, rec);
    qList.push(tgt);
    report({ reason: 'ghost-removed', tag: tgt.tagName, href: hrefStr, opacity: k.op, frac: k.frac }, -1, -1);
    return true;
  }

  function restore(el, rec) {
    if (rec.d) el.style.setProperty('display', rec.d, rec.dp);
    else el.style.removeProperty('display');
    if (rec.hasHref && rec.href !== null) el.setAttribute('href', rec.href);
    quarantined.delete(el);
    candSeen.delete(el);
  }

  function consider(T, k, now) {
    var c = candSeen.get(T);
    if (!c || now - c.last > SCAN_MS * 3) {
      c = { t0: now, last: now };
      candSeen.set(T, c);
    } else {
      c.last = now;
    }
    if (k.strong || now - c.t0 >= PERSIST_MS) return quarantine(T, k);
    return false;
  }

  function cleanFromTap(T) {
    try {
      var k = trapKind(T);
      if (k) quarantine(T, k);
    } catch (e) {}
  }

  function enforce() {
    for (var i = qList.length - 1; i >= 0; i--) {
      var el = qList[i];
      var rec = quarantined.get(el);
      if (!rec || !el.isConnected) { qList.splice(i, 1); continue; }
      var visibleAgain = false;
      try { visibleAgain = effOpacity(el) >= RESTORE_OPACITY; } catch (e) {}
      if (visibleAgain) {
        rec.calm++;
        if (rec.calm >= 2) { restore(el, rec); qList.splice(i, 1); }
        continue;
      }
      rec.calm = 0;
      var shown = false;
      try { shown = style(el).display !== 'none'; } catch (e) {}
      var hrefBack = !!(el.hasAttribute && el.hasAttribute('href'));
      if (shown || hrefBack) {
        rec.n++;
        if (rec.n >= MAX_RESHOW) {
          try { el.remove(); } catch (e) {}
          qList.splice(i, 1);
          continue;
        }
        if (hrefBack) el.removeAttribute('href');
        el.style.setProperty('display', 'none', 'important');
      }
    }
  }

  function scanPoint(x, y, now, checked) {
    var de = document.documentElement, bd = document.body;
    for (var layer = 0; layer < 4; layer++) {
      var stack = hitStack(x, y), T = null;
      for (var i = 0; i < stack.length; i++) {
        if (stack[i] !== de && stack[i] !== bd) { T = stack[i]; break; }
      }
      if (!T) return;
      if (checked.indexOf(T) > -1) return;
      checked.push(T);
      var k = trapKind(T);
      if (!k) return;
      if (!consider(T, k, now)) return;
    }
  }

  function scan() {
    scanTimer = null;
    try {
      if (document.hidden || !document.documentElement || !document.body) return;
      if (effOpacity(document.body) < OPACITY_MIN) return;
      var now = Date.now();
      enforce();
      var checked = [];
      var W = window.innerWidth, H = window.innerHeight;
      for (var a = 0; a < GRID.length; a++) {
        for (var b = 0; b < GRID.length; b++) {
          scanPoint(W * GRID[a], H * GRID[b], now, checked);
        }
      }
    } catch (e) {}
  }

  function scheduleScan() {
    if (scanTimer === null) scanTimer = setTimeout(scan, 250);
  }

  try {
    new MutationObserver(function () { scheduleSweep(); scheduleScan(); }).observe(document, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ['style', 'class', 'hidden']
    });
  } catch (err) {}
  document.addEventListener('DOMContentLoaded', scheduleSweep);
  document.addEventListener('DOMContentLoaded', scheduleScan);
  window.addEventListener('load', scheduleScan);
  window.addEventListener('scroll', scheduleScan, capPassive);
  window.addEventListener('resize', scheduleScan, capPassive);
  setInterval(scan, SCAN_MS);
  document.addEventListener('transitionend', scheduleSweep, true);
  document.addEventListener('animationend', scheduleSweep, true);
  window.addEventListener('scroll', scheduleSweep, capPassive);
  window.addEventListener('resize', scheduleSweep, capPassive);
})();
''';

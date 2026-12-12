const String pesumsShieldScrollbarZoomJS = r'''

  (function () {
    'use strict';

    if (window.__pesumsShieldUI) { window.__pesumsShieldRefresh && window.__pesumsShieldRefresh(); return; }

    var V_BAR = '__ps_vbar', V_THUMB = '__ps_vthumb', H_BAR = '__ps_hbar', H_THUMB = '__ps_hthumb', STYLE = '__ps_style';
    var BAR_THICK = 5, MIN_THUMB = 28;
    var _vDragging = false, _hDragging = false;
    var vHideT, hHideT;
    var state = {};

    function enforceViewport() {
      var content = 'width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=6, user-scalable=yes';
      var meta = document.querySelector('meta[name="viewport"]');
      if (!meta) {
        meta = document.createElement('meta');
        meta.name = 'viewport';
        (document.head || document.documentElement).appendChild(meta);
      }
      if (meta.getAttribute('content') !== content) meta.setAttribute('content', content);
    }

    function watchViewport() {
      enforceViewport();
      var head = document.head || document.documentElement;
      new MutationObserver(enforceViewport).observe(head, {
        childList: true, subtree: true, attributes: true, attributeFilter: ['content']
      });
    }

    function injectStyle() {
      if (document.getElementById(STYLE)) return;
      var css = `
      *::-webkit-scrollbar{display:none!important;width:0!important;height:0!important}
      html,body{-ms-overflow-style:none!important;scrollbar-width:none!important}
#${V_BAR},#${H_BAR}{position:absolute;top:0;left:0;z-index:2147483647;pointer-events:none;opacity:0;transition:opacity .25s ease;will-change:transform}      #${V_THUMB}{position:absolute;right:0;width:${BAR_THICK}px;border-radius:0px;background:rgba(196, 196, 196, 0);pointer-events:none;touch-action:none}
      #${H_THUMB}{position:absolute;bottom:0;height:${BAR_THICK}px;border-radius:0px;background:rgba(255, 255, 255, 0);pointer-events:none;touch-action:none}
    `;
      var s = document.createElement('style');
      s.id = STYLE; s.textContent = css;
      document.documentElement.appendChild(s);
    }

    function buildBars() {
      injectStyle();
      var vBar = document.getElementById(V_BAR);
      if (!vBar) {
        vBar = document.createElement('div'); vBar.id = V_BAR;
        var vThumbEl = document.createElement('div'); vThumbEl.id = V_THUMB;
        vBar.appendChild(vThumbEl);
        document.documentElement.appendChild(vBar);
      }
      var hBar = document.getElementById(H_BAR);
      if (!hBar) {
        hBar = document.createElement('div'); hBar.id = H_BAR;
        var hThumbEl = document.createElement('div'); hThumbEl.id = H_THUMB;
        hBar.appendChild(hThumbEl);
        document.documentElement.appendChild(hBar);
      }
      return {
        vBar: vBar, vThumb: document.getElementById(V_THUMB),
        hBar: hBar, hThumb: document.getElementById(H_THUMB)
      };
    }

    function metricsCheap() {
      var vv = window.visualViewport;
      state.scale = vv ? vv.scale : 1;
      state.pageTop = vv ? vv.pageTop : (window.scrollY || document.documentElement.scrollTop);
      state.pageLeft = vv ? vv.pageLeft : (window.scrollX || document.documentElement.scrollLeft);
    }

    function metricsExpensive() {
      var vv = window.visualViewport;
      state.vh = vv ? vv.height : window.innerHeight;
      state.vw = vv ? vv.width : window.innerWidth;
      state.sH = document.documentElement.scrollHeight;
      state.sW = document.documentElement.scrollWidth;
    }

    // Runs every frame — pins the bar TRACK to the actual current visible
    // screen rectangle, recomputed live, so zoom/pan never leaves it stranded.
    function positionTrack(els) {
      els.vBar.style.width = BAR_THICK + 'px';
      els.vBar.style.height = state.vh + 'px';
      els.vBar.style.transform =
        'translate(' + (state.pageLeft + state.vw - BAR_THICK - 2) + 'px,' + state.pageTop + 'px)';

      els.hBar.style.width = state.vw + 'px';
      els.hBar.style.height = BAR_THICK + 'px';
      els.hBar.style.transform =
        'translate(' + state.pageLeft + 'px,' + (state.pageTop + state.vh - BAR_THICK - 2) + 'px)';
    }

    function positionThumbs(els) {
      if (state.sH > state.vh + 1) {
        var ratio = state.vh / state.sH;
        state.thumbH = Math.max(MIN_THUMB, ratio * state.vh);
        var maxTop = state.vh - state.thumbH;
        var scrollY = window.scrollY || document.documentElement.scrollTop;
        var t = Math.min(maxTop, Math.max(0, (scrollY / (state.sH - state.vh)) * maxTop || 0));
        els.vThumb.style.height = state.thumbH + 'px';
        els.vThumb.style.top = t + 'px';
        els.vBar.style.opacity = '1';
        els.vThumb.style.pointerEvents = 'auto';
        clearTimeout(vHideT);
        vHideT = setTimeout(function () {
          els.vBar.style.opacity = '0';
          els.vThumb.style.pointerEvents = 'none'; // always disable on hide, drag or not
        }, 2000);
      } else {
        els.vBar.style.opacity = '0';
        els.vThumb.style.pointerEvents = 'none';
      }

      var canScrollX = state.sW > state.vw + 1;
      if (canScrollX && (state.scale > 1.02 || state.sW > window.innerWidth + 1)) {
        var ratioX = state.vw / state.sW;
        state.thumbW = Math.max(MIN_THUMB, ratioX * state.vw);
        var maxLeft = state.vw - state.thumbW;
        var scrollX = window.scrollX || document.documentElement.scrollLeft;
        var l = Math.min(maxLeft, Math.max(0, (scrollX / (state.sW - state.vw)) * maxLeft || 0));
        els.hThumb.style.width = state.thumbW + 'px';
        els.hThumb.style.left = l + 'px';
        els.hBar.style.opacity = '1';
        els.hThumb.style.pointerEvents = 'auto';
        clearTimeout(hHideT);
        hHideT = setTimeout(function () {
          els.hBar.style.opacity = '0';
          els.hThumb.style.pointerEvents = 'none'; // always disable on hide, drag or not
        }, 2000);
      } else {
        els.hBar.style.opacity = '0';
        els.hThumb.style.pointerEvents = 'none';
      }
    }

    function wireDrag(els) {
      var startY = 0, startScrollY = 0, trackH = 0, scrollableH = 0;
      els.vThumb.addEventListener('pointerdown', function (e) {
        _vDragging = true;
        els.vThumb.setPointerCapture(e.pointerId);
        startY = e.clientY;
        startScrollY = window.scrollY || document.documentElement.scrollTop;
        metricsCheap(); metricsExpensive();
        trackH = state.vh - state.thumbH;
        scrollableH = state.sH - state.vh;
        e.preventDefault();
      });
      els.vThumb.addEventListener('pointermove', function (e) {
        if (!_vDragging || trackH <= 0) return;
        var dy = e.clientY - startY;
        var newScrollY = startScrollY + dy * (scrollableH / trackH);
        newScrollY = Math.min(Math.max(0, newScrollY), scrollableH);
        window.scrollTo(window.scrollX, newScrollY);
        e.preventDefault();
      });
      function endVDrag() { _vDragging = false; }
      els.vThumb.addEventListener('pointerup', endVDrag);
      els.vThumb.addEventListener('pointercancel', endVDrag);

      var startX = 0, startScrollX = 0, trackW = 0, scrollableW = 0;
      els.hThumb.addEventListener('pointerdown', function (e) {
        _hDragging = true;
        els.hThumb.setPointerCapture(e.pointerId);
        startX = e.clientX;
        startScrollX = window.scrollX || document.documentElement.scrollLeft;
        metricsCheap(); metricsExpensive();
        trackW = state.vw - state.thumbW;
        scrollableW = state.sW - state.vw;
        e.preventDefault();
      });
      els.hThumb.addEventListener('pointermove', function (e) {
        if (!_hDragging || trackW <= 0) return;
        var dx = e.clientX - startX;
        var newScrollX = startScrollX + dx * (scrollableW / trackW);
        newScrollX = Math.min(Math.max(0, newScrollX), scrollableW);
        window.scrollTo(newScrollX, window.scrollY);
        e.preventDefault();
      });
      function endHDrag() { _hDragging = false; }
      els.hThumb.addEventListener('pointerup', endHDrag);
      els.hThumb.addEventListener('pointercancel', endHDrag);
    }

    function wireEvents(els) {
      var raf = null;

      function onFrame() {
        if (raf) return;
        raf = requestAnimationFrame(function () {
          raf = null;
          metricsCheap();
          positionTrack(els);
          positionThumbs(els);
        });
      }

      function onResize() {
        metricsExpensive();
        onFrame();
      }

      window.addEventListener('scroll', onFrame, { passive: true, capture: true });
      window.addEventListener('resize', onResize, { passive: true });
      if (window.visualViewport) {
        window.visualViewport.addEventListener('resize', onResize);
        window.visualViewport.addEventListener('scroll', onFrame);
      }
      wireDrag(els);
      onResize();

      // ── Safety net: force-clear drag state on ANY pointerup/cancel anywhere
      // in the document, not just on the thumb element itself.
      window.addEventListener('pointerup', function () {
        _vDragging = false;
        _hDragging = false;
      }, true);
      window.addEventListener('pointercancel', function () {
        _vDragging = false;
        _hDragging = false;
      }, true);

      new MutationObserver(function () {
        if (!document.getElementById(V_BAR) || !document.getElementById(H_BAR)) {
          var fresh = buildBars();
          els.vBar = fresh.vBar; els.vThumb = fresh.vThumb;
          els.hBar = fresh.hBar; els.hThumb = fresh.hThumb;
          wireDrag(els);
        }
        onResize();
      }).observe(document.documentElement, { childList: true, subtree: true });

      window.__pesumsShieldRefresh = onResize;
    }

    function init() {
      watchViewport();
      if (document.body) {
        wireEvents(buildBars());
      } else {
        document.addEventListener('DOMContentLoaded', function () { wireEvents(buildBars()); });
      }
      window.__pesumsShieldUI = true;
    }

    init();
  })();

''';





// const String pesumsShieldScrollbarZoomJS = r'''

// (function () {
//   if (window.__pesumsShieldUI) { window.__pesumsShieldRefresh && window.__pesumsShieldRefresh(); return; }

//   var V_BAR='__ps_vbar', V_THUMB='__ps_vthumb', H_BAR='__ps_hbar', H_THUMB='__ps_hthumb', STYLE='__ps_style';
//   var BAR_THICK = 5, MIN_THUMB = 28;
//   var _vDragging = false, _hDragging = false;
//   var vHideT, hHideT;

//   // ── CACHED STABLE DIMS (only change on resize/mutation, never on scroll) ───
//   var _sH = 0, _sW = 0;
//   var _dimsStale = true;

//   function refreshStableDims() {
//     _sH = document.documentElement.scrollHeight;
//     _sW = document.documentElement.scrollWidth;
//     _dimsStale = false;
//   }

//   // ── VIEWPORT ENFORCEMENT ────────────────────────────────────────────────────
//   function enforceViewport() {
//     var content = 'width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=6, user-scalable=yes';
//     var meta = document.querySelector('meta[name="viewport"]');
//     if (!meta) {
//       meta = document.createElement('meta');
//       meta.name = 'viewport';
//       (document.head || document.documentElement).appendChild(meta);
//     }
//     if (meta.getAttribute('content') !== content) meta.setAttribute('content', content);
//   }

//   function watchViewport() {
//     enforceViewport();
//     var head = document.head || document.documentElement;
//     new MutationObserver(enforceViewport).observe(head, {
//       childList: true, subtree: true, attributes: true, attributeFilter: ['content']
//     });
//   }

//   // ── STYLE ───────────────────────────────────────────────────────────────────
//   function injectStyle() {
//     if (document.getElementById(STYLE)) return;
//     var css = [
//       '*::-webkit-scrollbar{display:none!important;width:0!important;height:0!important}',
//       'html,body{-ms-overflow-style:none!important;scrollbar-width:none!important}',
//       // position:absolute — bars move with JS to track the real visible screen
//       // rectangle in document coordinates (pageTop/pageLeft from visualViewport)
//       '#' + V_BAR + ',#' + H_BAR + '{',
//         'position:absolute;z-index:2147483647;',
//         'pointer-events:none;opacity:0;',
//         'transition:opacity .2s ease;',
//         'will-change:transform;',
//       '}',
//       '#' + V_THUMB + '{',
//         'position:absolute;right:0;top:0;',
//         'width:' + BAR_THICK + 'px;',
//         'border-radius:0;',
//         'background:rgba(196,196,196,0.467);',
//         'will-change:transform;',
//         'pointer-events:none;touch-action:none;',
//       '}',
//       '#' + H_THUMB + '{',
//         'position:absolute;bottom:0;left:0;',
//         'height:' + BAR_THICK + 'px;',
//         'border-radius:0;',
//         'background:rgba(196,196,196,0.467);',
//         'will-change:transform;',
//         'pointer-events:none;touch-action:none;',
//       '}',
//     ].join('');
//     var s = document.createElement('style');
//     s.id = STYLE; s.textContent = css;
//     document.documentElement.appendChild(s);
//   }

//   // ── BUILD ───────────────────────────────────────────────────────────────────
//   function buildBars() {
//     injectStyle();
//     var vBar = document.getElementById(V_BAR);
//     if (!vBar) {
//       vBar = document.createElement('div'); vBar.id = V_BAR;
//       vBar.innerHTML = '<div id="' + V_THUMB + '"></div>';
//       document.documentElement.appendChild(vBar);
//     }
//     var hBar = document.getElementById(H_BAR);
//     if (!hBar) {
//       hBar = document.createElement('div'); hBar.id = H_BAR;
//       hBar.innerHTML = '<div id="' + H_THUMB + '"></div>';
//       document.documentElement.appendChild(hBar);
//     }
//     return {
//       vBar: vBar, vThumb: document.getElementById(V_THUMB),
//       hBar: hBar, hThumb: document.getElementById(H_THUMB)
//     };
//   }

//   // ── CORE UPDATE ─────────────────────────────────────────────────────────────
//   // Bars use position:absolute anchored to the REAL visible screen rectangle
//   // in document coordinates — this is what keeps them on the screen edge
//   // during zoom/pan. visualViewport.pageTop/pageLeft is the key.
//   // Performance: stable dims cached, only scrollY/scrollX read per scroll event,
//   // thumbs move via transform:translateY/X (compositor path, no layout).
//   function updateBars(els) {
//     if (_dimsStale) refreshStableDims();

//     var vv       = window.visualViewport;
//     var vh       = vv ? vv.height   : window.innerHeight;
//     var vw       = vv ? vv.width    : window.innerWidth;
//     var scale    = vv ? vv.scale    : 1;
//     var pageTop  = vv ? vv.pageTop  : (window.scrollY || document.documentElement.scrollTop);
//     var pageLeft = vv ? vv.pageLeft : (window.scrollX || document.documentElement.scrollLeft);
//     var scrollY  = window.scrollY || document.documentElement.scrollTop;
//     var scrollX  = window.scrollX || document.documentElement.scrollLeft;

//     // Position the bar tracks to match the visible screen rectangle exactly.
//     // These writes only change when the viewport moves/resizes — cheap.
//     els.vBar.style.top    = pageTop + 'px';
//     els.vBar.style.left   = (pageLeft + vw - BAR_THICK - 2) + 'px';
//     els.vBar.style.width  = BAR_THICK + 'px';
//     els.vBar.style.height = vh + 'px';

//     els.hBar.style.left   = pageLeft + 'px';
//     els.hBar.style.top    = (pageTop + vh - BAR_THICK - 2) + 'px';
//     els.hBar.style.width  = vw + 'px';
//     els.hBar.style.height = BAR_THICK + 'px';

//     // ── vertical thumb ──
//     if (_sH > vh + 1) {
//       var thumbH  = Math.max(MIN_THUMB, (vh / _sH) * vh);
//       var maxTop  = vh - thumbH;
//       var t       = (_sH > vh) ? Math.min(maxTop, Math.max(0, scrollY / (_sH - vh) * maxTop)) : 0;

//       els.vThumb.style.height    = thumbH + 'px';
//       // transform moves the thumb inside the track — compositor only
//       els.vThumb.style.transform = 'translateY(' + t + 'px)';
//       els.vThumb.style.pointerEvents = 'auto';
//       els.vBar.style.opacity     = '1';

//       clearTimeout(vHideT);
//       if (!_vDragging) {
//         vHideT = setTimeout(function () {
//           els.vBar.style.opacity = '0';
//           els.vThumb.style.pointerEvents = 'none';
//         }, 2000);
//       }
//     } else {
//       els.vBar.style.opacity = '0';
//       els.vThumb.style.pointerEvents = 'none';
//     }

//     // ── horizontal thumb ──
//     if (_sW > vw + 1 && (scale > 1.02 || _sW > window.innerWidth + 1)) {
//       var thumbW  = Math.max(MIN_THUMB, (vw / _sW) * vw);
//       var maxLeft = vw - thumbW;
//       var l       = (_sW > vw) ? Math.min(maxLeft, Math.max(0, scrollX / (_sW - vw) * maxLeft)) : 0;

//       els.hThumb.style.width     = thumbW + 'px';
//       els.hThumb.style.transform = 'translateX(' + l + 'px)';
//       els.hThumb.style.pointerEvents = 'auto';
//       els.hBar.style.opacity     = '1';

//       clearTimeout(hHideT);
//       if (!_hDragging) {
//         hHideT = setTimeout(function () {
//           els.hBar.style.opacity = '0';
//           els.hThumb.style.pointerEvents = 'none';
//         }, 2000);
//       }
//     } else {
//       els.hBar.style.opacity = '0';
//       els.hThumb.style.pointerEvents = 'none';
//     }
//   }

//   // ── DRAG ────────────────────────────────────────────────────────────────────
//   function wireDrag(els) {
//     var startY = 0, startScrollY = 0, trackH = 0, scrollableH = 0;

//     els.vThumb.addEventListener('pointerdown', function (e) {
//       _vDragging = true;
//       els.vThumb.setPointerCapture(e.pointerId);
//       startY       = e.clientY;
//       startScrollY = window.scrollY || document.documentElement.scrollTop;
//       if (_dimsStale) refreshStableDims();
//       var vv   = window.visualViewport;
//       var vh   = vv ? vv.height : window.innerHeight;
//       var thumbH = Math.max(MIN_THUMB, (vh / _sH) * vh);
//       trackH     = vh - thumbH;
//       scrollableH = _sH - vh;
//       e.preventDefault();
//     });
//     els.vThumb.addEventListener('pointermove', function (e) {
//       if (!_vDragging || trackH <= 0) return;
//       var dy = e.clientY - startY;
//       window.scrollTo(window.scrollX, Math.min(Math.max(0, startScrollY + dy * (scrollableH / trackH)), scrollableH));
//       e.preventDefault();
//     });
//     function endVDrag() { _vDragging = false; }
//     els.vThumb.addEventListener('pointerup', endVDrag);
//     els.vThumb.addEventListener('pointercancel', endVDrag);

//     var startX = 0, startScrollX = 0, trackW = 0, scrollableW = 0;

//     els.hThumb.addEventListener('pointerdown', function (e) {
//       _hDragging = true;
//       els.hThumb.setPointerCapture(e.pointerId);
//       startX       = e.clientX;
//       startScrollX = window.scrollX || document.documentElement.scrollLeft;
//       if (_dimsStale) refreshStableDims();
//       var vv   = window.visualViewport;
//       var vw   = vv ? vv.width : window.innerWidth;
//       var thumbW = Math.max(MIN_THUMB, (vw / _sW) * vw);
//       trackW     = vw - thumbW;
//       scrollableW = _sW - vw;
//       e.preventDefault();
//     });
//     els.hThumb.addEventListener('pointermove', function (e) {
//       if (!_hDragging || trackW <= 0) return;
//       var dx = e.clientX - startX;
//       window.scrollTo(Math.min(Math.max(0, startScrollX + dx * (scrollableW / trackW)), scrollableW), window.scrollY);
//       e.preventDefault();
//     });
//     function endHDrag() { _hDragging = false; }
//     els.hThumb.addEventListener('pointerup', endHDrag);
//     els.hThumb.addEventListener('pointercancel', endHDrag);
//   }

//   // ── EVENTS ──────────────────────────────────────────────────────────────────
//   function wireEvents(els) {

//     // No RAF gate — updateBars is cheap enough to call directly every event
//     function onScroll() { updateBars(els); }
//     function onResize() { _dimsStale = true; updateBars(els); }

//     window.addEventListener('scroll', onScroll, { passive: true, capture: true });
//     window.addEventListener('resize', onResize, { passive: true });
//     if (window.visualViewport) {
//       window.visualViewport.addEventListener('resize', onResize);
//       // visualViewport scroll fires during zoom-pan — critical for repositioning
//       window.visualViewport.addEventListener('scroll', onScroll);
//     }

//     wireDrag(els);
//     _dimsStale = true;
//     updateBars(els);

//     new MutationObserver(function () {
//       if (!document.getElementById(V_BAR) || !document.getElementById(H_BAR)) {
//         var fresh = buildBars();
//         els.vBar = fresh.vBar; els.vThumb = fresh.vThumb;
//         els.hBar = fresh.hBar; els.hThumb = fresh.hThumb;
//         wireDrag(els);
//         _dimsStale = true;
//         updateBars(els);
//       }
//     }).observe(document.documentElement, { childList: true, subtree: false });

//     window.__pesumsShieldRefresh = function () { _dimsStale = true; updateBars(els); };
//   }

//   function init() {
//     watchViewport();
//     if (document.body) {
//       wireEvents(buildBars());
//     } else {
//       document.addEventListener('DOMContentLoaded', function () { wireEvents(buildBars()); });
//     }
//     window.__pesumsShieldUI = true;
//   }

//   init();
// })();

// ''';



























// const String pesumsShieldScrollbarZoomJS = r'''

// (function () {
//   if (window.__pesumsShieldUI) { window.__pesumsShieldRefresh && window.__pesumsShieldRefresh(); return; }

//   var V_BAR='__ps_vbar', V_THUMB='__ps_vthumb', H_BAR='__ps_hbar', H_THUMB='__ps_hthumb', STYLE='__ps_style';
//   var BAR_THICK = 5, MIN_THUMB = 28;
//   var _vDragging = false, _hDragging = false;
//   var vHideT, hHideT;

//   // stable dims — only stale on resize/mutation, never on scroll
//   var _sH = 0, _sW = 0, _dimsStale = true;

//   function refreshStableDims() {
//     _sH = document.documentElement.scrollHeight;
//     _sW = document.documentElement.scrollWidth;
//     _dimsStale = false;
//   }

//   function enforceViewport() {
//     var content = 'width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=6, user-scalable=yes';
//     var meta = document.querySelector('meta[name="viewport"]');
//     if (!meta) { meta = document.createElement('meta'); meta.name = 'viewport'; (document.head || document.documentElement).appendChild(meta); }
//     if (meta.getAttribute('content') !== content) meta.setAttribute('content', content);
//   }

//   function watchViewport() {
//     enforceViewport();
//     new MutationObserver(enforceViewport).observe(document.head || document.documentElement, {
//       childList: true, subtree: true, attributes: true, attributeFilter: ['content']
//     });
//   }

//   function injectStyle() {
//     if (document.getElementById(STYLE)) return;
//     var css = [
//       '*::-webkit-scrollbar{display:none!important;width:0!important;height:0!important}',
//       'html,body{-ms-overflow-style:none!important;scrollbar-width:none!important}',

//       // Both bars: position:absolute at (0,0) — never moved via top/left.
//       // ALL repositioning happens via transform only — compositor path, no layout.
//       '#' + V_BAR + ',#' + H_BAR + '{',
//         'position:absolute;top:0;left:0;',
//         'z-index:2147483647;pointer-events:none;opacity:0;',
//         'transition:opacity .2s ease;',
//         'will-change:transform;',
//       '}',
//       '#' + V_BAR + '{width:' + (BAR_THICK + 4) + 'px;}',
//       '#' + H_BAR + '{height:' + (BAR_THICK + 4) + 'px;}',

//       '#' + V_THUMB + '{',
//         'position:absolute;right:0;top:0;',
//         'width:' + BAR_THICK + 'px;',
//         'border-radius:0;background:rgba(196,196,196,0.467);',
//         'will-change:transform;pointer-events:none;touch-action:none;',
//       '}',
//       '#' + H_THUMB + '{',
//         'position:absolute;bottom:0;left:0;',
//         'height:' + BAR_THICK + 'px;',
//         'border-radius:0;background:rgba(196,196,196,0.467);',
//         'will-change:transform;pointer-events:none;touch-action:none;',
//       '}',
//     ].join('');
//     var s = document.createElement('style'); s.id = STYLE; s.textContent = css;
//     document.documentElement.appendChild(s);
//   }

//   function buildBars() {
//     injectStyle();
//     var vBar = document.getElementById(V_BAR);
//     if (!vBar) { vBar = document.createElement('div'); vBar.id = V_BAR; vBar.innerHTML = '<div id="' + V_THUMB + '"></div>'; document.documentElement.appendChild(vBar); }
//     var hBar = document.getElementById(H_BAR);
//     if (!hBar) { hBar = document.createElement('div'); hBar.id = H_BAR; hBar.innerHTML = '<div id="' + H_THUMB + '"></div>'; document.documentElement.appendChild(hBar); }
//     return { vBar: vBar, vThumb: document.getElementById(V_THUMB), hBar: hBar, hThumb: document.getElementById(H_THUMB) };
//   }

//   function updateBars(els) {
//     if (_dimsStale) refreshStableDims();

//     var vv       = window.visualViewport;
//     var vh       = vv ? vv.height   : window.innerHeight;
//     var vw       = vv ? vv.width    : window.innerWidth;
//     var scale    = vv ? vv.scale    : 1;
//     var pageTop  = vv ? vv.pageTop  : (window.scrollY  || document.documentElement.scrollTop);
//     var pageLeft = vv ? vv.pageLeft : (window.scrollX  || document.documentElement.scrollLeft);
//     var scrollY  = window.scrollY  || document.documentElement.scrollTop;
//     var scrollX  = window.scrollX  || document.documentElement.scrollLeft;

//     // ── vertical bar ──
//     // Bar track: translate to the right screen edge in document coords.
//     // One transform write — no top/left, no paint, compositor only.
//     var vBarX = pageLeft + vw - BAR_THICK - 2;
//     els.vBar.style.transform = 'translate3d(' + vBarX + 'px,' + pageTop + 'px,0)';
//     els.vBar.style.height    = vh + 'px';  // height only changes on resize, cheap

//     if (_sH > vh + 1) {
//       var thumbH = Math.max(MIN_THUMB, (vh / _sH) * vh);
//       var maxTop = vh - thumbH;
//       var t      = Math.min(maxTop, Math.max(0, scrollY / (_sH - vh) * maxTop));
//       els.vThumb.style.height    = thumbH + 'px';
//       els.vThumb.style.transform = 'translateY(' + t + 'px)';
//       els.vThumb.style.pointerEvents = 'auto';
//       els.vBar.style.opacity = '1';
//       clearTimeout(vHideT);
//       if (!_vDragging) vHideT = setTimeout(function () { els.vBar.style.opacity = '0'; els.vThumb.style.pointerEvents = 'none'; }, 2000);
//     } else {
//       els.vBar.style.opacity = '0';
//       els.vThumb.style.pointerEvents = 'none';
//     }

//     // ── horizontal bar ──
//     var hBarY = pageTop + vh - BAR_THICK - 2;
//     els.hBar.style.transform = 'translate3d(' + pageLeft + 'px,' + hBarY + 'px,0)';
//     els.hBar.style.width     = vw + 'px';

//     if (_sW > vw + 1 && (scale > 1.02 || _sW > window.innerWidth + 1)) {
//       var thumbW  = Math.max(MIN_THUMB, (vw / _sW) * vw);
//       var maxLeft = vw - thumbW;
//       var l       = Math.min(maxLeft, Math.max(0, scrollX / (_sW - vw) * maxLeft));
//       els.hThumb.style.width     = thumbW + 'px';
//       els.hThumb.style.transform = 'translateX(' + l + 'px)';
//       els.hThumb.style.pointerEvents = 'auto';
//       els.hBar.style.opacity = '1';
//       clearTimeout(hHideT);
//       if (!_hDragging) hHideT = setTimeout(function () { els.hBar.style.opacity = '0'; els.hThumb.style.pointerEvents = 'none'; }, 2000);
//     } else {
//       els.hBar.style.opacity = '0';
//       els.hThumb.style.pointerEvents = 'none';
//     }
//   }

//   function wireDrag(els) {
//     var startY = 0, startScrollY = 0, trackH = 0, scrollableH = 0;
//     els.vThumb.addEventListener('pointerdown', function (e) {
//       _vDragging = true; els.vThumb.setPointerCapture(e.pointerId);
//       startY = e.clientY; startScrollY = window.scrollY || document.documentElement.scrollTop;
//       if (_dimsStale) refreshStableDims();
//       var vh = window.visualViewport ? window.visualViewport.height : window.innerHeight;
//       trackH = vh - Math.max(MIN_THUMB, (vh / _sH) * vh); scrollableH = _sH - vh;
//       e.preventDefault();
//     });
//     els.vThumb.addEventListener('pointermove', function (e) {
//       if (!_vDragging || trackH <= 0) return;
//       window.scrollTo(window.scrollX, Math.min(Math.max(0, startScrollY + (e.clientY - startY) * (scrollableH / trackH)), scrollableH));
//       e.preventDefault();
//     });
//     function endV() { _vDragging = false; } els.vThumb.addEventListener('pointerup', endV); els.vThumb.addEventListener('pointercancel', endV);

//     var startX = 0, startScrollX = 0, trackW = 0, scrollableW = 0;
//     els.hThumb.addEventListener('pointerdown', function (e) {
//       _hDragging = true; els.hThumb.setPointerCapture(e.pointerId);
//       startX = e.clientX; startScrollX = window.scrollX || document.documentElement.scrollLeft;
//       if (_dimsStale) refreshStableDims();
//       var vw = window.visualViewport ? window.visualViewport.width : window.innerWidth;
//       trackW = vw - Math.max(MIN_THUMB, (vw / _sW) * vw); scrollableW = _sW - vw;
//       e.preventDefault();
//     });
//     els.hThumb.addEventListener('pointermove', function (e) {
//       if (!_hDragging || trackW <= 0) return;
//       window.scrollTo(Math.min(Math.max(0, startScrollX + (e.clientX - startX) * (scrollableW / trackW)), scrollableW), window.scrollY);
//       e.preventDefault();
//     });
//     function endH() { _hDragging = false; } els.hThumb.addEventListener('pointerup', endH); els.hThumb.addEventListener('pointercancel', endH);
//   }

//   function wireEvents(els) {
//     function onScroll() { updateBars(els); }
//     function onResize() { _dimsStale = true; updateBars(els); }

//     window.addEventListener('scroll', onScroll, { passive: true, capture: true });
//     window.addEventListener('resize', onResize, { passive: true });
//     if (window.visualViewport) {
//       window.visualViewport.addEventListener('resize', onResize);
//       window.visualViewport.addEventListener('scroll', onScroll);
//     }

//     wireDrag(els);
//     _dimsStale = true;
//     updateBars(els);

//     new MutationObserver(function () {
//       if (!document.getElementById(V_BAR) || !document.getElementById(H_BAR)) {
//         var fresh = buildBars(); els.vBar = fresh.vBar; els.vThumb = fresh.vThumb; els.hBar = fresh.hBar; els.hThumb = fresh.hThumb;
//         wireDrag(els); _dimsStale = true; updateBars(els);
//       }
//     }).observe(document.documentElement, { childList: true, subtree: false });

//     window.__pesumsShieldRefresh = function () { _dimsStale = true; updateBars(els); };
//   }

//   function init() {
//     watchViewport();
//     if (document.body) { wireEvents(buildBars()); }
//     else { document.addEventListener('DOMContentLoaded', function () { wireEvents(buildBars()); }); }
//     window.__pesumsShieldUI = true;
//   }

//   init();
// })();

// ''';









































// ============================================================================
// ZOOM ONLY — viewport meta enforcement. No scrollbar code, no scroll
// listeners, no drag logic. Completely standalone.
// ============================================================================
const String pesumsShieldZoomJS = r'''

  (function () {
    'use strict';

    if (window.__pesumsShieldZoom) { return; }

    function enforceViewport() {
      var content = 'width=device-width, initial-scale=1, minimum-scale=1, maximum-scale=6, user-scalable=yes';
      var meta = document.querySelector('meta[name="viewport"]');
      if (!meta) {
        meta = document.createElement('meta');
        meta.name = 'viewport';
        (document.head || document.documentElement).appendChild(meta);
      }
      if (meta.getAttribute('content') !== content) meta.setAttribute('content', content);
    }

    function watchViewport() {
      enforceViewport();
      var head = document.head || document.documentElement;
      new MutationObserver(enforceViewport).observe(head, {
        childList: true, subtree: true, attributes: true, attributeFilter: ['content']
      });
    }

    function init() {
      watchViewport();
      window.__pesumsShieldZoom = true;
    }

    init();
  })();

''';

// ============================================================================
// SCROLLBAR ONLY — custom scrollbar UI (bars, thumbs, drag, positioning).
// No viewport/zoom code at all. Completely standalone.
// ============================================================================
const String pesumsShieldScrollbarJS = r'''

  (function () {
    'use strict';

    if (window.__pesumsShieldScrollbar) { window.__pesumsShieldScrollbarRefresh && window.__pesumsShieldScrollbarRefresh(); return; }

    var V_BAR = '__ps_vbar', V_THUMB = '__ps_vthumb', H_BAR = '__ps_hbar', H_THUMB = '__ps_hthumb', STYLE = '__ps_style';
    var BAR_THICK = 5, MIN_THUMB = 28;
    var _vDragging = false, _hDragging = false;
    var vHideT, hHideT;
    var state = {};

    function injectStyle() {
      if (document.getElementById(STYLE)) return;
      var css = `
      *::-webkit-scrollbar{display:none!important;width:0!important;height:0!important}
      html,body{-ms-overflow-style:none!important;scrollbar-width:none!important}
#${V_BAR},#${H_BAR}{position:absolute;top:0;left:0;z-index:2147483647;pointer-events:none;opacity:0;transition:opacity .25s ease;will-change:transform}      #${V_THUMB}{position:absolute;right:0;width:${BAR_THICK}px;border-radius:0px;background:rgba(196, 196, 196, 0);pointer-events:none;touch-action:none}
      #${H_THUMB}{position:absolute;bottom:0;height:${BAR_THICK}px;border-radius:0px;background:rgba(255, 255, 255, 0);pointer-events:none;touch-action:none}
    `;
      var s = document.createElement('style');
      s.id = STYLE; s.textContent = css;
      document.documentElement.appendChild(s);
    }

    function buildBars() {
      injectStyle();
      var vBar = document.getElementById(V_BAR);
      if (!vBar) {
        vBar = document.createElement('div'); vBar.id = V_BAR;
        var vThumbEl = document.createElement('div'); vThumbEl.id = V_THUMB;
        vBar.appendChild(vThumbEl);
        document.documentElement.appendChild(vBar);
      }
      var hBar = document.getElementById(H_BAR);
      if (!hBar) {
        hBar = document.createElement('div'); hBar.id = H_BAR;
        var hThumbEl = document.createElement('div'); hThumbEl.id = H_THUMB;
        hBar.appendChild(hThumbEl);
        document.documentElement.appendChild(hBar);
      }
      return {
        vBar: vBar, vThumb: document.getElementById(V_THUMB),
        hBar: hBar, hThumb: document.getElementById(H_THUMB)
      };
    }

    function metricsCheap() {
      var vv = window.visualViewport;
      state.scale = vv ? vv.scale : 1;
      state.pageTop = vv ? vv.pageTop : (window.scrollY || document.documentElement.scrollTop);
      state.pageLeft = vv ? vv.pageLeft : (window.scrollX || document.documentElement.scrollLeft);
    }

    function metricsExpensive() {
      var vv = window.visualViewport;
      state.vh = vv ? vv.height : window.innerHeight;
      state.vw = vv ? vv.width : window.innerWidth;
      state.sH = document.documentElement.scrollHeight;
      state.sW = document.documentElement.scrollWidth;
    }

    // Runs every frame — pins the bar TRACK to the actual current visible
    // screen rectangle, recomputed live, so zoom/pan never leaves it stranded.
    function positionTrack(els) {
      els.vBar.style.width = BAR_THICK + 'px';
      els.vBar.style.height = state.vh + 'px';
      els.vBar.style.transform =
        'translate(' + (state.pageLeft + state.vw - BAR_THICK - 2) + 'px,' + state.pageTop + 'px)';

      els.hBar.style.width = state.vw + 'px';
      els.hBar.style.height = BAR_THICK + 'px';
      els.hBar.style.transform =
        'translate(' + state.pageLeft + 'px,' + (state.pageTop + state.vh - BAR_THICK - 2) + 'px)';
    }

    function positionThumbs(els) {
      if (state.sH > state.vh + 1) {
        var ratio = state.vh / state.sH;
        state.thumbH = Math.max(MIN_THUMB, ratio * state.vh);
        var maxTop = state.vh - state.thumbH;
        var scrollY = window.scrollY || document.documentElement.scrollTop;
        var t = Math.min(maxTop, Math.max(0, (scrollY / (state.sH - state.vh)) * maxTop || 0));
        els.vThumb.style.height = state.thumbH + 'px';
        els.vThumb.style.top = t + 'px';
        els.vBar.style.opacity = '1';
        els.vThumb.style.pointerEvents = 'auto';
        clearTimeout(vHideT);
        vHideT = setTimeout(function () {
          els.vBar.style.opacity = '0';
          els.vThumb.style.pointerEvents = 'none'; // always disable on hide, drag or not
        }, 2000);
      } else {
        els.vBar.style.opacity = '0';
        els.vThumb.style.pointerEvents = 'none';
      }

      var canScrollX = state.sW > state.vw + 1;
      if (canScrollX && (state.scale > 1.02 || state.sW > window.innerWidth + 1)) {
        var ratioX = state.vw / state.sW;
        state.thumbW = Math.max(MIN_THUMB, ratioX * state.vw);
        var maxLeft = state.vw - state.thumbW;
        var scrollX = window.scrollX || document.documentElement.scrollLeft;
        var l = Math.min(maxLeft, Math.max(0, (scrollX / (state.sW - state.vw)) * maxLeft || 0));
        els.hThumb.style.width = state.thumbW + 'px';
        els.hThumb.style.left = l + 'px';
        els.hBar.style.opacity = '1';
        els.hThumb.style.pointerEvents = 'auto';
        clearTimeout(hHideT);
        hHideT = setTimeout(function () {
          els.hBar.style.opacity = '0';
          els.hThumb.style.pointerEvents = 'none'; // always disable on hide, drag or not
        }, 2000);
      } else {
        els.hBar.style.opacity = '0';
        els.hThumb.style.pointerEvents = 'none';
      }
    }

    function wireDrag(els) {
      var startY = 0, startScrollY = 0, trackH = 0, scrollableH = 0;
      els.vThumb.addEventListener('pointerdown', function (e) {
        _vDragging = true;
        els.vThumb.setPointerCapture(e.pointerId);
        startY = e.clientY;
        startScrollY = window.scrollY || document.documentElement.scrollTop;
        metricsCheap(); metricsExpensive();
        trackH = state.vh - state.thumbH;
        scrollableH = state.sH - state.vh;
        e.preventDefault();
      });
      els.vThumb.addEventListener('pointermove', function (e) {
        if (!_vDragging || trackH <= 0) return;
        var dy = e.clientY - startY;
        var newScrollY = startScrollY + dy * (scrollableH / trackH);
        newScrollY = Math.min(Math.max(0, newScrollY), scrollableH);
        window.scrollTo(window.scrollX, newScrollY);
        e.preventDefault();
      });
      function endVDrag() { _vDragging = false; }
      els.vThumb.addEventListener('pointerup', endVDrag);
      els.vThumb.addEventListener('pointercancel', endVDrag);

      var startX = 0, startScrollX = 0, trackW = 0, scrollableW = 0;
      els.hThumb.addEventListener('pointerdown', function (e) {
        _hDragging = true;
        els.hThumb.setPointerCapture(e.pointerId);
        startX = e.clientX;
        startScrollX = window.scrollX || document.documentElement.scrollLeft;
        metricsCheap(); metricsExpensive();
        trackW = state.vw - state.thumbW;
        scrollableW = state.sW - state.vw;
        e.preventDefault();
      });
      els.hThumb.addEventListener('pointermove', function (e) {
        if (!_hDragging || trackW <= 0) return;
        var dx = e.clientX - startX;
        var newScrollX = startScrollX + dx * (scrollableW / trackW);
        newScrollX = Math.min(Math.max(0, newScrollX), scrollableW);
        window.scrollTo(newScrollX, window.scrollY);
        e.preventDefault();
      });
      function endHDrag() { _hDragging = false; }
      els.hThumb.addEventListener('pointerup', endHDrag);
      els.hThumb.addEventListener('pointercancel', endHDrag);
    }

    function wireEvents(els) {
      var raf = null;

      function onFrame() {
        if (raf) return;
        raf = requestAnimationFrame(function () {
          raf = null;
          metricsCheap();
          positionTrack(els);
          positionThumbs(els);
        });
      }

      function onResize() {
        metricsExpensive();
        onFrame();
      }

      window.addEventListener('scroll', onFrame, { passive: true, capture: true });
      window.addEventListener('resize', onResize, { passive: true });
      if (window.visualViewport) {
        window.visualViewport.addEventListener('resize', onResize);
        window.visualViewport.addEventListener('scroll', onFrame);
      }
      wireDrag(els);
      onResize();

      // ── Safety net: force-clear drag state on ANY pointerup/cancel anywhere
      // in the document, not just on the thumb element itself.
      window.addEventListener('pointerup', function () {
        _vDragging = false;
        _hDragging = false;
      }, true);
      window.addEventListener('pointercancel', function () {
        _vDragging = false;
        _hDragging = false;
      }, true);

      new MutationObserver(function () {
        if (!document.getElementById(V_BAR) || !document.getElementById(H_BAR)) {
          var fresh = buildBars();
          els.vBar = fresh.vBar; els.vThumb = fresh.vThumb;
          els.hBar = fresh.hBar; els.hThumb = fresh.hThumb;
          wireDrag(els);
        }
        onResize();
      }).observe(document.documentElement, { childList: true, subtree: true });

      window.__pesumsShieldScrollbarRefresh = onResize;
    }

    function init() {
      if (document.body) {
        wireEvents(buildBars());
      } else {
        document.addEventListener('DOMContentLoaded', function () { wireEvents(buildBars()); });
      }
      window.__pesumsShieldScrollbar = true;
    }

    init();
  })();

''';




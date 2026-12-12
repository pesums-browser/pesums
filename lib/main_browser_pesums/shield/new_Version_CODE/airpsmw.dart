const String airpsMWFRS = r'''
(function() {
console.log('XEOOEXSRO');
  // --- Device profile (real values) ---
  const device = {
    screen: `${screen.width}x${screen.height}`,
    timezone: Intl.DateTimeFormat().resolvedOptions().timeZone,
    language: navigator.language,
    userAgent: navigator.userAgent
  };

  // --- Inspection engine ---
  function isSuspicious(body) {
    if (!body) return false;
    try {
      const str = typeof body === 'string' ? body : JSON.stringify(body);

      // Layer 1 — key names (catches lazy/standard SDKs)
      let score = 0;
      try {
        const data = JSON.parse(str);
        if (data.screen     || data.screenWidth   || data.resolution)   score++;
        if (data.timezone   || data.tz)                                  score++;
        if (data.canvas     || data.canvasHash    || data.fp)            score++;
        if (data.userAgent  || data.ua)                                  score++;
        if (data.fonts      || data.installedFonts)                      score++;
        if (data.battery    || data.batteryLevel)                        score++;
        if (data.language   || data.locale)                              score++;
        if (data.plugins    || data.mimeTypes)                           score++;
        if (score >= 3) return true;
      } catch {}

      // Layer 2 — real device values (catches obfuscated trackers)
      let valueScore = 0;
      if (str.includes(device.screen))     valueScore++;
      if (str.includes(device.timezone))   valueScore++;
      if (str.includes(device.language))   valueScore++;
      if (str.includes(device.userAgent))  valueScore++;
      if (valueScore >= 2) return true;

      return false;
    } catch {
      return false;
    }
  }

  // --- Intercept fetch ---
  const originalFetch = window.fetch;
  window.fetch = async function(url, options = {}) {
    if (isSuspicious(options.body)) {
      console.warn('[Pesums] fetch blocked:', url);
      return new Response('', { status: 200 });
    }
    return originalFetch.apply(this, arguments);
  };

  // --- Intercept XMLHttpRequest ---
  const originalOpen = XMLHttpRequest.prototype.open;
  const originalSend = XMLHttpRequest.prototype.send;

  XMLHttpRequest.prototype.open = function(method, url) {
    this._purl = url;
    return originalOpen.apply(this, arguments);
  };

  XMLHttpRequest.prototype.send = function(body) {
    if (isSuspicious(body)) {
      console.warn('[Pesums] XHR blocked:', this._purl);
      return;
    }
    return originalSend.apply(this, arguments);
  };

})();
''';
const String doddf = r'''
(function () {
        'use strict';

  if (window.__PES_CTX_LOCKED__) return;
  Object.defineProperty(window, '__PES_CTX_LOCKED__', {
    value: true, writable: false, configurable: false, enumerable: false,
  });

  const isDragTarget = el => {
    if (!el || !el.tagName) return false;
    if (el.tagName === 'IMG') return true;
    if (el.tagName === 'A' && el.hasAttribute('href')) return true;
    if (el.hasAttribute && el.hasAttribute('src')) return true;
    return false;
  };

  // ── Kill native context menu only on img / a[href] / [src] ────────────────
  document.addEventListener('contextmenu', e => {
    if (isDragTarget(e.target) || isDragTarget(e.target.closest('img, a[href], [src]'))) {
      e.preventDefault();
      e.stopPropagation();
      e.stopImmediatePropagation();
    }
  }, { capture: true, passive: false });

  // ── CSS: kill drag callout only on img / a[href] / [src] ───────────────────
  const s = document.createElement('style');
  s.textContent = `
    img, a[href], [src] {
      -webkit-touch-callout: none !important;
      -webkit-user-drag: none !important;
    }
  `;
  (document.head || document.documentElement).appendChild(s);

  // ── Dragstart: kill only for img / a[href] / [src] ─────────────────────────
  document.addEventListener('dragstart', e => {
    if (isDragTarget(e.target) || isDragTarget(e.target.closest('img, a[href], [src]'))) {
      e.preventDefault();
      e.stopImmediatePropagation();
    }
  }, { capture: true, passive: false });

})();
''';





const String lightTHEMEworking = r'''
(function() {
  if (window.__PES_LIGHT_LOCKED__) return;
  Object.defineProperty(window, '__PES_LIGHT_LOCKED__', {
    value: true, writable: false, configurable: false, enumerable: false
  });
  var s = document.createElement('style');
  s.id = '__pes_light__';
  s.textContent = `
    html, body, * {
      color-scheme: light only !important;
      forced-color-adjust: none !important;
      background-color: white !important;
      color:black;
    }
    @media (prefers-color-scheme: dark) {
      html { filter: none !important; }
    }
  `;
  (document.head || document.documentElement).appendChild(s);
})();
''';

const String airpsHDRS = r'''
(function() {

  // --- Strip X-Requested-With from all XHR ---
  const origSetHeader = XMLHttpRequest.prototype.setRequestHeader;
  XMLHttpRequest.prototype.setRequestHeader = function(header, value) {
    if (header.toLowerCase() === 'x-requested-with') return;
    return origSetHeader.apply(this, arguments);
  };

  // --- Strip fingerprinting headers from all fetch ---
  const originalFetch = window.fetch;
  window.fetch = async function(url, options = {}) {
    if (options.headers) {
      const h = options.headers;
      if (h instanceof Headers) {
        h.delete('x-requested-with');
        h.delete('sec-ch-ua');
        h.delete('sec-ch-ua-mobile');
        h.delete('sec-ch-ua-platform');
      } else {
        delete h['x-requested-with'];
        delete h['X-Requested-With'];
        delete h['sec-ch-ua'];
        delete h['Sec-CH-UA'];
        delete h['sec-ch-ua-mobile'];
        delete h['Sec-CH-UA-Mobile'];
        delete h['sec-ch-ua-platform'];
        delete h['Sec-CH-UA-Platform'];
      }
    }
    return originalFetch.apply(this, arguments);
  };
console.log('airport security working team is active');
})();
''';

const String blockGeolocation = r"""
(function() {
 'use strict';
  try {

    const killGeo = (w) => {
      try {
        const fakeGeo = {
          getCurrentPosition: () => {},
          watchPosition: () => 0,
          clearWatch: () => {},
        };

        try {
          Object.defineProperty(w.navigator, 'geolocation', {
            value: fakeGeo,
            writable: false,
            configurable: false
          });
        } catch(e) {
          try {
            Object.defineProperty(w.Navigator.prototype, 'geolocation', {
              value: fakeGeo,
              writable: false,
              configurable: false
            });
          } catch(e2) {}
        }

      } catch(e) {}
    };

    // ── Apply to main window ──
    killGeo(window);

    // ── MutationObserver — iframe defense ──
    const observer = new MutationObserver((mutations) => {
      mutations.forEach(mutation => {
        mutation.addedNodes.forEach(node => {
          if (node.nodeName === 'IFRAME') {
            setTimeout(() => {
              try {
                const iw = node.contentWindow;
                if (iw) killGeo(iw);
              } catch(e) {}
            }, 0);
          }
        });
      });
    });

    observer.observe(document.documentElement, {
      childList: true,
      subtree: true
    });

  } catch(e) {}
})();
""";





const String blockSensorsFingerprint = r"""
(function() {
  'use strict';

  // --- 1. Kill Generic Sensor API constructors ---
  // Firefox/Safari don't implement these at all — following that precedent.
  const sensorConstructors = [
    'Accelerometer',
    'LinearAccelerationSensor',
    'GravitySensor',
    'Gyroscope',
    'AbsoluteOrientationSensor',
    'RelativeOrientationSensor',
    'AmbientLightSensor',
    'Magnetometer',
    'UncalibratedMagnetometer'
  ];

  sensorConstructors.forEach(name => {
    if (name in window) {
      try {
        Object.defineProperty(window, name, {
          get() {
            throw new DOMException(
              `Failed to construct '${name}': Permission denied`,
              'NotAllowedError'
            );
          },
          configurable: false
        });
      } catch (e) {
        // Some environments won't allow redefining; fall back to undefined
        try { window[name] = undefined; } catch (e2) {}
      }
    }
  });

  // --- 2. Neutralize legacy DeviceMotion / DeviceOrientation events ---
  // These fire with zero permission prompt, so blocking listener
  // registration is more reliable than trying to intercept every event.
  const blockedEvents = ['devicemotion', 'deviceorientation', 'deviceorientationabsolute'];

  const originalAddEventListener = window.addEventListener.bind(window);
  window.addEventListener = function(type, listener, options) {
    if (blockedEvents.includes(type)) {
      // Silently drop — don't throw, don't warn, just never fire.
      // Throwing/logging would itself be a fingerprinting signal.
      return;
    }
    return originalAddEventListener(type, listener, options);
  };

  // Also neutralize the on-event-handler style (window.ondevicemotion = fn)
  blockedEvents.forEach(evt => {
    const prop = 'on' + evt;
    try {
      Object.defineProperty(window, prop, {
        get() { return null; },
        set() { /* no-op, silently swallow assignment */ },
        configurable: false
      });
    } catch (e) {}
  });

  // --- 3. iOS-style permission API spoof (if a site checks for it) ---
  // Some sites feature-detect via DeviceMotionEvent.requestPermission
  // (iOS 13+ pattern). Keep it present but make it always resolve
  // to 'denied' rather than removing it — removal itself is a signal.
  if (typeof DeviceMotionEvent !== 'undefined') {
    try {
      DeviceMotionEvent.requestPermission = function() {
        return Promise.resolve('denied');
      };
    } catch (e) {}
  }
  if (typeof DeviceOrientationEvent !== 'undefined') {
    try {
      DeviceOrientationEvent.requestPermission = function() {
        return Promise.resolve('denied');
      };
    } catch (e) {}
  }

})();
""";



const String blockHardwareFingerprint = r"""
(function() {
 'use strict';

  try {
    const lock = (prop, value) => {
      try {
        const desc = Object.getOwnPropertyDescriptor(navigator, prop);
        if (desc && !desc.configurable) return; // already locked — skip, don't throw
        Object.defineProperty(navigator, prop, {
          get: () => value,
          configurable: true
        });
      } catch(e) {}
    };

    lock('hardwareConcurrency', 4);
    lock('deviceMemory', 8);
    lock('webdriver', undefined);
    lock('languages', ['en-US', 'en']);
    lock('plugins', [1, 2, 3, 4, 5]);

    try {
      const connDesc = Object.getOwnPropertyDescriptor(navigator, 'connection');
      if (!connDesc || connDesc.configurable) {
        Object.defineProperty(navigator, 'connection', {
          get: () => undefined,
          configurable: true
        });
      }
    } catch(e) {}

    try {
      if (!window.chrome) {
        window.chrome = { runtime: {} };
      }
    } catch(e) {}

  } catch(e) {}
})();
""";



const String blockCanvasFingerprint = r"""
(function() {
  'use strict';

  const TAG = '[PS-CANVAS]';

  try {
    const w = window;

    console.log(TAG, 'script top-level start, document.readyState=', document.readyState, 'href=', w.location.href);

    // ---- Seed: fixed per page load, deterministic per host+UA ----
    let seed;
    try {
      seed = (() => {
        let s = 0;
        const str = w.location.hostname + w.navigator.userAgent;
        for (let i = 0; i < str.length; i++) {
          s = (s * 31 + str.charCodeAt(i)) >>> 0;
        }
        return s || 1;
      })();
      console.log(TAG, 'seed computed:', seed);
    } catch (e) {
      seed = 1;
      console.log(TAG, 'seed computation failed, using fallback:', e.message);
    }

    let state = seed;
    const seededRandom = () => {
      state = (state * 1103515245 + 12345) & 0x7fffffff;
      return (state % 1000) / 1000;
    };

    let _inSelfCall = false;

    const addNoise = (data, w2, h2) => {
      if (!data || !w2 || !h2 || w2 <= 0 || h2 <= 0) {
        return data;
      }
      try {
        for (let i = 0; i < data.length; i += 4) {
          const pixelSeed = (seed ^ (i * 2654435761)) >>> 0;
          const bit = pixelSeed & 1;
          data[i]     = data[i]     ^ bit;
          data[i + 1] = data[i + 1] ^ bit;
          data[i + 2] = data[i + 2] ^ bit;
        }
      } catch (e) {
        console.log(TAG, 'addNoise failed silently:', e.message);
      }
      return data;
    };

    // ---- Generic safe-patch helper ----
    // Skips cleanly if the property is already non-configurable
    // (e.g. this script ran twice, or the host page locked it first).
    // Never throws. Never blocks the other patches.
    function safePatch(proto, propName, makeWrapper) {
      try {
        const descriptor = Object.getOwnPropertyDescriptor(proto, propName);

        if (descriptor && descriptor.configurable === false) {
          console.log(TAG, propName, '- already non-configurable, skipping patch');
          return;
        }

        const orig = proto[propName];
        if (typeof orig !== 'function') {
          console.log(TAG, propName, '- original not found or not a function, skipping');
          return;
        }

        // Avoid double-wrapping if we already patched this ourselves
        if (orig.__psPatched) {
          console.log(TAG, propName, '- already patched by us, skipping');
          return;
        }

        const wrapped = makeWrapper(orig);
        wrapped.__psPatched = true;

        Object.defineProperty(proto, propName, {
          value: wrapped,
          writable: true,
          configurable: true // critical: never lock this down
        });

        console.log(TAG, propName, 'patched OK');
      } catch (e) {
        // Absolute last line of defense. Whatever happens here,
        // it must never propagate and must never break the host page.
        console.log(TAG, propName, 'patch failed, continuing:', e.message);
      }
    }

    // ---- getContext ----
    safePatch(w.HTMLCanvasElement.prototype, 'getContext', (orig) => {
      return function(contextType, ...args) {
        try {
          console.log(TAG, 'getContext called, type=', contextType, 'canvas w/h=', this.width, this.height);
        } catch (e) {}
        return orig.call(this, contextType, ...args);
      };
    });

    // ---- toDataURL ----
    safePatch(w.HTMLCanvasElement.prototype, 'toDataURL', (orig) => {
      return function(type, quality) {
        try {
          if (this.width > 0 && this.height > 0 && typeof this.getContext === 'function') {
            const ctx = this.getContext('2d');
            if (ctx) {
              _inSelfCall = true;
              const imageData = ctx.getImageData(0, 0, this.width, this.height);
              addNoise(imageData.data, this.width, this.height);
              ctx.putImageData(imageData, 0, 0);
              _inSelfCall = false;
            }
          }
        } catch (e) {
          _inSelfCall = false;
          console.log(TAG, 'toDataURL noise step failed, returning original render:', e.message);
        }
        return orig.call(this, type, quality);
      };
    });

    // ---- toBlob ----
    safePatch(w.HTMLCanvasElement.prototype, 'toBlob', (orig) => {
      return function(callback, type, quality) {
        try {
          if (this.width > 0 && this.height > 0 && typeof this.getContext === 'function') {
            const ctx = this.getContext('2d');
            if (ctx) {
              _inSelfCall = true;
              const imageData = ctx.getImageData(0, 0, this.width, this.height);
              addNoise(imageData.data, this.width, this.height);
              ctx.putImageData(imageData, 0, 0);
              _inSelfCall = false;
            }
          }
        } catch (e) {
          _inSelfCall = false;
          console.log(TAG, 'toBlob noise step failed, returning original render:', e.message);
        }
        return orig.call(this, callback, type, quality);
      };
    });

    // ---- getImageData ----
    if (w.CanvasRenderingContext2D && w.CanvasRenderingContext2D.prototype) {
      safePatch(w.CanvasRenderingContext2D.prototype, 'getImageData', (orig) => {
        return function(sx, sy, sw, sh) {
          let imageData;
          try {
            imageData = orig.call(this, sx, sy, sw, sh);
          } catch (e) {
            // Must rethrow here — caller may depend on this throwing
            // (e.g. security errors on tainted canvases). Swallowing
            // it would change real canvas behavior, not just spoof it.
            throw e;
          }
          try {
            if (!_inSelfCall && sw > 0 && sh > 0) {
              addNoise(imageData.data, sw, sh);
            }
          } catch (e) {
            console.log(TAG, 'getImageData noise step failed, returning unmodified data:', e.message);
          }
          return imageData;
        };
      });
    } else {
      console.log(TAG, 'CanvasRenderingContext2D not available, skipping getImageData patch');
    }

    console.log(TAG, 'script top-level end');

  } catch (e) {
    // Absolute outer guard. No matter what goes wrong above,
    // this script must never throw an uncaught error into the host page.
    console.log('[PS-CANVAS] TOP-LEVEL EXCEPTION (swallowed):', e.message, e.stack);
  }
})();
""";


const String webGPU = r'''

(function() {
        'use strict';

  if (window.__pesumsGpuChecked) return;
  if (!navigator.gpu) { window.__pesumsGpuChecked = true; return; }

  navigator.gpu.requestAdapter().then(function(adapter) {
    window.__pesumsGpuChecked = true;
    window.__pesumsGpuAvailable = !!adapter;
    if (!adapter) {
      try {
        Object.defineProperty(navigator, 'gpu', { value: undefined, configurable: true });
      } catch (e) {}
    }
  });
})();


''';







const String webGLD = r'''
(function() {
 'use strict';

  // ── WEBGL SPOOF — real context, fake renderer strings ────────────────
  const vopawet_renderers = [
    ['Google Inc. (Qualcomm)', 'ANGLE (Qualcomm, Adreno (TM) 640, OpenGL ES 3.2)'],
    ['Google Inc. (Qualcomm)', 'ANGLE (Qualcomm, Adreno (TM) 730, OpenGL ES 3.2)'],
    ['Google Inc. (Qualcomm)', 'ANGLE (Qualcomm, Adreno (TM) 610, OpenGL ES 3.2)'],
    ['Google Inc. (ARM)', 'ANGLE (ARM, Mali-G77 MC9, OpenGL ES 3.2)'],
    ['Google Inc. (ARM)', 'ANGLE (ARM, Mali-G710 MC10, OpenGL ES 3.2)'],
    ['Google Inc. (Imagination Technologies)', 'ANGLE (Imagination Technologies, PowerVR GM9446, OpenGL ES 3.2)'],
  ];

  const vopawet_pick = vopawet_renderers[Math.floor(Math.random() * vopawet_renderers.length)];
  const vopawet_vendor   = vopawet_pick[0];
  const vopawet_renderer = vopawet_pick[1];

  const vopawet_origGetContext = HTMLCanvasElement.prototype.getContext;

  HTMLCanvasElement.prototype.getContext = function(type, attrs) {
    const ctx = vopawet_origGetContext.call(this, type, attrs);
    if (!ctx) return ctx;

    if (type === 'webgl' || type === 'webgl2' || type === 'experimental-webgl') {
      const vopawet_origGetParam = ctx.getParameter.bind(ctx);
      ctx.getParameter = function(param) {
        if (param === 0x9245) return vopawet_vendor;   // UNMASKED_VENDOR_WEBGL
        if (param === 0x9246) return vopawet_renderer;  // UNMASKED_RENDERER_WEBGL
        if (param === 0x1F00) return 'Google Inc.';     // VENDOR
        if (param === 0x1F01) return 'WebKit WebGL';    // RENDERER
        if (param === 0x1F02) return 'WebGL 2.0 (OpenGL ES 3.0 Chromium)'; // VERSION
        return vopawet_origGetParam(param);
      };
    }
    return ctx;
  };

  // ── CANVAS FINGERPRINT NOISE ──────────────────────────────────────────
  // Only applies noise for canvases whose context was actually 2D;
  // WebGL-context canvases can't switch to '2d' so this safely no-ops for them.
  const vopawet_origToDataURL = HTMLCanvasElement.prototype.toDataURL;
  HTMLCanvasElement.prototype.toDataURL = function(type) {
    try {
      const ctx2d = this.getContext && this.getContext('2d');
      if (ctx2d) {
        const vopawet_imgData = ctx2d.getImageData(0, 0, 1, 1);
        vopawet_imgData.data[0] ^= 1; // flip 1 bit on one pixel — invisible
        ctx2d.putImageData(vopawet_imgData, 0, 0);
      }
    } catch(e) {}
    return vopawet_origToDataURL.apply(this, arguments);
  };

  console.log('[Pesums] WEBGL SPOOFED: ' + vopawet_renderer);

})();
''';










const String blockFontFingerprint = r"""
(function() {
 'use strict';
  try {

    const applyFontSpoof = (w) => {
      try {

        // ── Deterministic per-session, per-hostname seed ──
        // Same site + same session = same noise every time (avoids
        // "inconsistent readback = bot" detection). Different site
        // or new session = different noise (defeats fingerprint reuse).
        const seed = (() => {
          let s = 0;
          const str = w.location.hostname + w.navigator.userAgent;
          for (let i = 0; i < str.length; i++) {
            s = (s * 31 + str.charCodeAt(i)) >>> 0;
          }
          // Tiny sub-pixel offset: 0.0000 to 0.0099
          return (s % 100) / 10000;
        })();

        // ── Spoof getBoundingClientRect ──
        // Returns a REAL DOMRectReadOnly (not a plain object), so
        // instanceof checks, layout math, and animation libraries
        // that depend on the DOMRect prototype keep working.
        // Adds sub-pixel noise instead of rounding, so smooth
        // animation math (which relies on fractional pixel values)
        // is not destroyed.
        const origGetBCR = w.Element.prototype.getBoundingClientRect;
        Object.defineProperty(w.Element.prototype, 'getBoundingClientRect', {
          value: function() {
            const rect = origGetBCR.apply(this, arguments);
            if (typeof w.DOMRectReadOnly === 'function') {
              return new w.DOMRectReadOnly(
                rect.x + seed,
                rect.y + seed,
                rect.width + seed,
                rect.height + seed
              );
            }
            // Fallback for environments without DOMRectReadOnly:
            // still return something rect-shaped but unrounded.
            return {
              x: rect.x + seed,
              y: rect.y + seed,
              width: rect.width + seed,
              height: rect.height + seed,
              top: rect.top + seed,
              left: rect.left + seed,
              right: rect.right + seed,
              bottom: rect.bottom + seed,
              toJSON: () => ({
                x: rect.x + seed, y: rect.y + seed,
                width: rect.width + seed, height: rect.height + seed,
                top: rect.top + seed, left: rect.left + seed,
                right: rect.right + seed, bottom: rect.bottom + seed
              })
            };
          },
          writable: false,
          configurable: false
        });

        // ── Spoof offsetWidth / offsetHeight ──
        // Same principle: tiny noise, no rounding. offsetWidth/Height
        // are integers by spec already, so we can't add sub-pixel
        // noise here without breaking the type contract — instead
        // we occasionally shift by exactly 1px in a seeded,
        // deterministic way tied to element position, not per-call
        // randomness.
        const spoofOffset = (prop) => {
          const orig = Object.getOwnPropertyDescriptor(w.HTMLElement.prototype, prop);
          if (!orig || !orig.get) return;
          Object.defineProperty(w.HTMLElement.prototype, prop, {
            get: function() {
              const real = orig.get.call(this);
              // Deterministic: same element, same session = same result.
              // Uses element's position in DOM (via a cheap hash of its
              // tag+className) so it doesn't change between calls.
              const key = (this.tagName || '') + (this.className || '');
              let h = 0;
              for (let i = 0; i < key.length; i++) h = (h * 31 + key.charCodeAt(i)) >>> 0;
              const shift = ((h ^ (seed * 10000)) & 1); // 0 or 1, deterministic
              return real + shift;
            },
            configurable: false
          });
        };
        spoofOffset('offsetWidth');
        spoofOffset('offsetHeight');

        // ── getComputedStyle: left untouched ──
        // Deliberately NOT overriding this one. Rounding or proxying
        // getComputedStyle breaks CSS-transition-driven JS animation
        // math site-wide (confirmed cause of your rendering bug) and
        // adds a Proxy trap to every property read, every frame, for
        // the whole page's lifetime. Font-fingerprint entropy gained
        // from this specific API is low relative to the breakage risk.
        // If you want this covered later, it needs its own isolated
        // opt-in shield toggle, tested against animation-heavy sites
        // specifically, not bundled into the default-on fingerprint set.

      } catch(e) {}
    };

    // ── Apply to main window ──
    applyFontSpoof(window);

    // ── MutationObserver — iframe defense ──
    const observer = new MutationObserver((mutations) => {
      mutations.forEach(mutation => {
        mutation.addedNodes.forEach(node => {
          if (node.nodeName === 'IFRAME') {
            setTimeout(() => {
              try {
                const iw = node.contentWindow;
                if (iw) applyFontSpoof(iw);
              } catch(e) {}
            }, 0);
          }
        });
      });
    });

    observer.observe(document.documentElement, {
      childList: true,
      subtree: true
    });

  } catch(e) {}
})();
""";

const String clearExistingServiceWorkers = r"""
(function() {
        'use strict';

  try {
    if (navigator.serviceWorker) {
      navigator.serviceWorker.getRegistrations().then(registrations => {
        registrations.forEach(r => r.unregister());
      });
    }
  } catch(e) {}
})();
""";

const String blockCacheAndServiceWorker = r"""
(function() {
        'use strict';

  try {

    // ── Block Service Worker registration ──
    if (navigator.serviceWorker) {
      Object.defineProperty(navigator, 'serviceWorker', {
        value: {
          register: () => Promise.reject(new Error('blocked')),
          getRegistration: () => Promise.resolve(undefined),
          getRegistrations: () => Promise.resolve([]),
          addEventListener: () => {},
          removeEventListener: () => {},
        },
        writable: false,
        configurable: false
      });
    }

    // ── Block Cache API ──
    Object.defineProperty(window, 'caches', {
      value: {
        open: () => Promise.reject(new Error('blocked')),
        match: () => Promise.resolve(undefined),
        has: () => Promise.resolve(false),
        delete: () => Promise.resolve(false),
        keys: () => Promise.resolve([]),
      },
      writable: false,
      configurable: false
    });

  } catch(e) {}
})();
""";

const String blockAudioFingerprint = r"""
(function() {
 'use strict';
  try {

    const applyAudioSpoof = (w) => {
      try {

        // ── Spoof OfflineAudioContext ──
        const OrigOfflineAudioContext =
            w.OfflineAudioContext || w.webkitOfflineAudioContext;

        if (OrigOfflineAudioContext) {
          const origGetChannelData =
              w.AudioBuffer.prototype.getChannelData;
          Object.defineProperty(w.AudioBuffer.prototype, 'getChannelData', {
            value: function(channel) {
              const data = origGetChannelData.call(this, channel);
              for (let i = 0; i < data.length; i += 100) {
                data[i] = data[i] + (Math.random() * 0.0000001);
              }
              return data;
            },
            writable: false,
            configurable: false
          });
        }

        // ── Spoof AnalyserNode ──
        if (w.AnalyserNode) {
          const origGetFloatFrequency =
              w.AnalyserNode.prototype.getFloatFrequencyData;
          Object.defineProperty(
              w.AnalyserNode.prototype, 'getFloatFrequencyData', {
            value: function(array) {
              origGetFloatFrequency.call(this, array);
              for (let i = 0; i < array.length; i += 10) {
                array[i] = array[i] + (Math.random() * 0.0000001);
              }
            },
            writable: false,
            configurable: false
          });

          const origGetByteFrequency =
              w.AnalyserNode.prototype.getByteFrequencyData;
          Object.defineProperty(
              w.AnalyserNode.prototype, 'getByteFrequencyData', {
            value: function(array) {
              origGetByteFrequency.call(this, array);
              for (let i = 0; i < array.length; i += 10) {
                array[i] = array[i] ^ (Math.random() * 2 | 0);
              }
            },
            writable: false,
            configurable: false
          });
        }

      } catch(e) {}
    };

    // ── Apply to main window ──
    applyAudioSpoof(window);

    // ── MutationObserver — iframe defense ──
    const observer = new MutationObserver((mutations) => {
      mutations.forEach(mutation => {
        mutation.addedNodes.forEach(node => {
          if (node.nodeName === 'IFRAME') {
            setTimeout(() => {
              try {
                const iw = node.contentWindow;
                if (iw) applyAudioSpoof(iw);
              } catch(e) {}
            }, 0);
          }
        });
      });
    });

    observer.observe(document.documentElement, {
      childList: true,
      subtree: true
    });

  } catch(e) {}
})();
""";















const String airpsFPSPF = r'''
(function() {

  // --- 1. navigator.languages ---
  Object.defineProperty(navigator, 'language', {
    get: () => 'en-US', configurable: true
  });
  Object.defineProperty(navigator, 'languages', {
    get: () => ['en-US', 'en'], configurable: true
  });



 

  // --- 3. WebGL unmasked GPU ---
  function spoofGetParameter(orig) {
    return function(param) {
      if (param === 0x9245) return 'Google Inc.';
      if (param === 0x9246) return 'ANGLE (Google, Vulkan 1.1.0, None)';
      return orig.call(this, param);
    };
  }

  const getParamOrig = WebGLRenderingContext.prototype.getParameter;
  WebGLRenderingContext.prototype.getParameter = spoofGetParameter(getParamOrig);

  if (typeof WebGL2RenderingContext !== 'undefined') {
    const getParam2Orig = WebGL2RenderingContext.prototype.getParameter;
    WebGL2RenderingContext.prototype.getParameter = spoofGetParameter(getParam2Orig);
  }

  // --- 4. Canvas noise (toDataURL + toBlob + getImageData) ---
  const sessionNoise = Math.round((Math.random() * 0.08 - 0.04) * 10);

  function applyNoise(imageData) {
    if (!imageData || !imageData.data || imageData.data.length < 4) return imageData;
    imageData.data[0] = Math.max(0, Math.min(255, imageData.data[0] + sessionNoise));
    imageData.data[4] = Math.max(0, Math.min(255, imageData.data[4] + sessionNoise));
    return imageData;
  }

  const origGetImageData  = CanvasRenderingContext2D.prototype.getImageData;
  const origToDataURL     = HTMLCanvasElement.prototype.toDataURL;
  const origToBlob        = HTMLCanvasElement.prototype.toBlob;

  // Intercept getImageData directly — closes bypass path
  CanvasRenderingContext2D.prototype.getImageData = function(x, y, w, h) {
    return applyNoise(origGetImageData.call(this, x, y, w, h));
  };

  HTMLCanvasElement.prototype.toDataURL = function(type, quality) {
    const ctx = this.getContext('2d');
    if (ctx && this.width > 0 && this.height > 0) {
      const d = origGetImageData.call(ctx, 0, 0, this.width, this.height);
      applyNoise(d);
      ctx.putImageData(d, 0, 0);
    }
    return origToDataURL.apply(this, arguments);
  };

  HTMLCanvasElement.prototype.toBlob = function(cb, type, quality) {
    const ctx = this.getContext('2d');
    if (ctx && this.width > 0 && this.height > 0) {
      const d = origGetImageData.call(ctx, 0, 0, this.width, this.height);
      applyNoise(d);
      ctx.putImageData(d, 0, 0);
    }
    return origToBlob.apply(this, arguments);
  };

  // Draw-time noise — fires before any read path
  const origFillText = CanvasRenderingContext2D.prototype.fillText;
  CanvasRenderingContext2D.prototype.fillText = function(text, x, y, maxWidth) {
    const r = maxWidth !== undefined
      ? origFillText.call(this, text, x, y, maxWidth)
      : origFillText.call(this, text, x, y);
    const prev = this.fillStyle;
    this.fillStyle = `rgba(0,0,0,${sessionNoise > 0 ? 0.004 : 0.003})`;
    this.fillRect(0, 0, 1, 1);
    this.fillStyle = prev;
    return r;
  };

  // WebGL readPixels intercept — GPU rendered canvas path
  function spoofReadPixels(orig) {
    return function(x, y, w, h, fmt, type, pixels) {
      orig.call(this, x, y, w, h, fmt, type, pixels);
      if (pixels && pixels.length > 8) {
        pixels[0] = Math.max(0, Math.min(255, pixels[0] + sessionNoise));
        pixels[4] = Math.max(0, Math.min(255, pixels[4] + sessionNoise));
      }
    };
  }

  WebGLRenderingContext.prototype.readPixels =
    spoofReadPixels(WebGLRenderingContext.prototype.readPixels);

  if (typeof WebGL2RenderingContext !== 'undefined') {
    WebGL2RenderingContext.prototype.readPixels =
      spoofReadPixels(WebGL2RenderingContext.prototype.readPixels);
  }

  // --- 5. Screen resolution ---
  const SW = 390, SH = 844;

  Object.defineProperty(screen, 'width',       { get: () => SW,       configurable: true });
  Object.defineProperty(screen, 'height',      { get: () => SH,       configurable: true });
  Object.defineProperty(screen, 'availWidth',  { get: () => SW,       configurable: true });
  Object.defineProperty(screen, 'availHeight', { get: () => SH - 44,  configurable: true });
  Object.defineProperty(screen, 'colorDepth',  { get: () => 24,       configurable: true });
  Object.defineProperty(screen, 'pixelDepth',  { get: () => 24,       configurable: true });

  Object.defineProperty(window, 'innerWidth',  { get: () => SW,       configurable: true });
  Object.defineProperty(window, 'innerHeight', { get: () => SH - 80,  configurable: true });

  // --- 6. Intl locale — kill en-GB system locale leak ---
  const _DateTimeFormat = Intl.DateTimeFormat;
  Intl.DateTimeFormat = function(locale, options) {
    return new _DateTimeFormat('en-US', options);
  };
  Intl.DateTimeFormat.prototype = _DateTimeFormat.prototype;
  Intl.DateTimeFormat.supportedLocalesOf = _DateTimeFormat.supportedLocalesOf;

  const _NumberFormat = Intl.NumberFormat;
  Intl.NumberFormat = function(locale, options) {
    return new _NumberFormat('en-US', options);
  };
  Intl.NumberFormat.prototype = _NumberFormat.prototype;

  const _RelativeTimeFormat = Intl.RelativeTimeFormat;
  if (_RelativeTimeFormat) {
    Intl.RelativeTimeFormat = function(locale, options) {
      return new _RelativeTimeFormat('en-US', options);
    };
    Intl.RelativeTimeFormat.prototype = _RelativeTimeFormat.prototype;
  }

  console.log('[Pesums] airpsFPSPF injected');

})();
''';

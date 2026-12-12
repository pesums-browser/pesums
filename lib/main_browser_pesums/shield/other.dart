const String pesumsBlockedThirdPartyCookies = r"""
(function () {
  "use strict";
  function blockThirdPartyCookies() {
    
console.log("☣ pesumsBlockedThirdPartyCookies");
    function isThirdParty(url) {
        try {
            const target = new URL(url, location.href);
            return target.hostname !== location.hostname;
        } catch (_) {
            return false;
        }
    }

    /***********************
     *  document.cookie BLOCK only 3rd party
     ***********************/
    const cookieSetter = function(val) {
        // if website tries to set cookie for another domain → block
        if (val.includes("domain=")) {
            try {
                const domain = val.split("domain=")[1].split(";")[0].trim();
                if (domain && domain !== location.hostname && !domain.endsWith(location.hostname)) {
                    return ""; // block
                }
            } catch (_) {}
        }
        return ""; // let browser handle normal 1st-party cookie
    };

    Object.defineProperty(document, "cookie", {
        configurable: false,
        enumerable: true,
        get() { return document.__realCookie || ""; },
        set(v) { return cookieSetter(v); }
    });

    // Store real cookies read-only
    document.__realCookie = document.cookie;


    /***********************
     *  FETCH: remove cookies ONLY for 3rd party
     ***********************/
    const origFetch = window.fetch;
    Object.defineProperty(window, "fetch", {
        configurable: false,
        value: function(input, init = {}) {
            let url = input;

            if (input instanceof Request) url = input.url;

            if (isThirdParty(url)) {
                init = init || {};
                init.credentials = "omit"; // 🚫 no cookies sent
            }

            return origFetch(input, init);
        }
    });


    /***********************
     *  XHR: remove cookies ONLY for 3rd party
     ***********************/
    const origOpen = XMLHttpRequest.prototype.open;
    const origSend = XMLHttpRequest.prototype.send;

    XMLHttpRequest.prototype.__targetURL = "";

    Object.defineProperty(XMLHttpRequest.prototype, "open", {
        configurable: false,
        value: function(method, url) {
            this.__targetURL = url;
            return origOpen.apply(this, arguments);
        }
    });

    Object.defineProperty(XMLHttpRequest.prototype, "send", {
        configurable: false,
        value: function() {
            if (isThirdParty(this.__targetURL)) {
                this.withCredentials = false; // 🚫 block cookies
            }
            return origSend.apply(this, arguments);
        }
    });

  }

  // Freeze the function itself
  Object.freeze(blockThirdPartyCookies);
  Object.freeze(blockThirdPartyCookies.prototype);

  // Create container
  const ccocblockThirdPartyCookies = {};

  // Add function into container BEFORE freezing
  Object.defineProperty(ccocblockThirdPartyCookies, "blockThirdPartyCookies", {
    value: blockThirdPartyCookies,
    writable: false,
    configurable: false,
    enumerable: false
  });

  // Now freeze the whole container
  Object.freeze(ccocblockThirdPartyCookies);

  // Expose locked object
  Object.defineProperty(window, "blockThirdPartyCookiesstone", {
    value: ccocblockThirdPartyCookies,
    writable: false,
    configurable: false,
    enumerable: false
  });
  blockThirdPartyCookies();
})();

""";

const String pesumsBlockedAllCookies = r"""
(function () {
   "use strict";
  function allCookiesBlocked() {

    /***********************
     *  BLOCK COOKIES
     ***********************/
    Object.defineProperty(document, "cookie", {
        configurable: false,
        enumerable: true,
        get() { return ""; },
        set() { return ""; }
    });

    // Delete all readable cookies
    try {
        document.cookie.split(";").forEach(c => {
            document.cookie = c.replace(/^ +/, "")
                .replace(/=.*/, "=;expires=Thu, 01 Jan 1970 00:00:00 GMT;path=/;SameSite=None;Secure");
        });
    } catch (_) {}


    /***********************
     *  BLOCK localStorage + sessionStorage
     ***********************/
    const emptyStorage = {
        getItem() { return null; },
        setItem() { return undefined; },
        removeItem() {},
        clear() {},
        key() { return null; },
        length: 0
    };

    ["localStorage", "sessionStorage"].forEach(name => {
        try {
            Object.defineProperty(window, name, {
                configurable: false,
                enumerable: true,
                get() { return emptyStorage; }
            });
        } catch (_) {}
    });


    /***********************
     *  BLOCK IndexedDB
     ***********************/
    const fakeIndexedDB = {
        open() { return { onerror:null, onsuccess:null, readyState:"done" }; },
        deleteDatabase() { return { onerror:null, onsuccess:null }; }
    };

    ["indexedDB", "mozIndexedDB", "webkitIndexedDB", "msIndexedDB"].forEach(name => {
        if (name in window) {
            try {
                Object.defineProperty(window, name, {
                    configurable: false,
                    enumerable: true,
                    get() { return fakeIndexedDB; }
                });
            } catch (_) {}
        }
    });


    /***********************
     *  BLOCK FINGERPRINTING
     ***********************/

    /* BLOCK Navigator Fingerprints */
    const blockNav = (prop, val="") => {
        if (prop in navigator) {
            Object.defineProperty(navigator, prop, {
                configurable: false,
                enumerable: true,
                get() { return val; }
            });
        }
    };

    [
        "userAgent", "platform", "hardwareConcurrency", "deviceMemory",
        "languages", "language", "vendor", "maxTouchPoints"
    ].forEach(p => blockNav(p, ""));


    /* BLOCK WebGL Fingerprinting */
    const blockWebGL = gl => ({
        getSupportedExtensions() { return []; },
        getParameter() { return null; },
        getShaderPrecisionFormat() { return {precision:0, rangeMax:0, rangeMin:0}; }
    });

    ["getContext", "webkitGetContext", "experimental-webgl"].forEach(ctx => {
        try {
            const orig = HTMLCanvasElement.prototype.getContext;
            Object.defineProperty(HTMLCanvasElement.prototype, "getContext", {
                configurable: false,
                enumerable: false,
                value: function(type, attrs) {
                    if (type && type.toLowerCase().includes("webgl")) {
                        const gl = orig.call(this, type, attrs);
                        if (!gl) return gl;
                        return new Proxy(gl, {
                            get(t, prop) {
                                if (prop in blockWebGL()) return blockWebGL()[prop];
                                return t[prop];
                            }
                        });
                    }
                    return orig.call(this, type, attrs);
                }
            });
        } catch (_) {}
    });


    /* BLOCK Canvas Fingerprinting */
    const blankCanvas = function() {
        return "";
    };

    [
        "toDataURL",
        "toBlob",
        "getImageData"
    ].forEach(fn => {
        try {
            if (HTMLCanvasElement.prototype[fn]) {
                Object.defineProperty(HTMLCanvasElement.prototype, fn, {
                    configurable: false,
                    enumerable: false,
                    value: blankCanvas
                });
            }
        } catch (_) {}
    });


    /* BLOCK Audio Fingerprinting */
    try {
        if (window.AudioContext) {
            Object.defineProperty(window, "AudioContext", {
                configurable: false,
                enumerable: true,
                value: class FakeAudioContext { constructor() {} }
            });
        }
        if (window.webkitAudioContext) {
            Object.defineProperty(window, "webkitAudioContext", {
                configurable: false,
                enumerable: true,
                value: class FakeAudioContext { constructor() {} }
            });
        }
    } catch (_) {}

    /* BLOCK WebRTC (IP leaks) */
    try {
        Object.defineProperty(window, "RTCPeerConnection", {
            configurable: false,
            enumerable: true,
            value: undefined
        });
        Object.defineProperty(window, "webkitRTCPeerConnection", {
            configurable: false,
            enumerable: true,
            value: undefined
        });
    } catch (_) {}


    /***********************
     *  BLOCK Service Workers (tracking)
     ***********************/
    try {
        if ("serviceWorker" in navigator) {
            navigator.serviceWorker.getRegistrations().then(regs => {
                regs.forEach(r => r.unregister());
            });

            Object.defineProperty(navigator, "serviceWorker", {
                configurable: false,
                enumerable: true,
                get() { return undefined; }
            });
        }
    } catch (_) {}

    /***********************
     *  BLOCK Cookies in Fetch/XHR traffic
     ***********************/
    try {
        const origFetch = window.fetch;
        Object.defineProperty(window, "fetch", {
            configurable: false,
            enumerable: true,
            value: function(input, init = {}) {
                init.credentials = "omit";
                return origFetch(input, init);
            }
        });

        const origOpen = XMLHttpRequest.prototype.open;
        Object.defineProperty(XMLHttpRequest.prototype, "open", {
            configurable: false,
            enumerable: false,
            value: function() {
                this.withCredentials = false;
                return origOpen.apply(this, arguments);
            }
        });
    } catch (_) {}

  }

  // Freeze the function itself
  Object.freeze(allCookiesBlocked);
  Object.freeze(allCookiesBlocked.prototype);

  // Create container
  const ccocallCookiesBlocked = {};

  // Add function into container BEFORE freezing
  Object.defineProperty(ccocallCookiesBlocked, "allCookiesBlocked", {
    value: allCookiesBlocked,
    writable: false,
    configurable: false,
    enumerable: false
  });

  // Now freeze the whole container
  Object.freeze(ccocallCookiesBlocked);

  // Expose locked object
  Object.defineProperty(window, "allCookiesBlockedstone", {
    value: ccocallCookiesBlocked,
    writable: false,
    configurable: false,
    enumerable: false
  });
  allCookiesBlocked();
})();
""";

const String pesumsPrivacySHIELDStandards = r"""
console.log('☣ pesumsPrivacySHIELDStandards');
""";

const String takingcareOfFingerprinting = r"""
(function () {
  "use strict";
  
  function ampibfmws() {
console.log("☣ takingcareOfFingerprinting");

  const rand = (min, max) => Math.floor(Math.random() * (max - min + 1)) + min;
  const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];
  const shallowFreeze = (obj) => { try { Object.freeze(obj); } catch(e){} return obj; };

  // Deterministic-ish small noise function (per-run random seed)
  const seed = Math.floor(Math.random() * 2**31);
  const noise = (x) => {
    // simple xorshift-ish based on seed and x
    let v = (seed ^ (x|0)) >>> 0;
    v ^= v << 13; v ^= v >>> 17; v ^= v << 5;
    return (v % 1000) / 1000000; // tiny noise 0..0.000999
  };

  // --- Sample user agent list (mobile-focused) ---
  const SAMPLE_UAS = [
    // iPhones
    "Mozilla/5.0 (iPhone; CPU iPhone OS 17_4 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1",
    "Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1",
    // Samsung Android
    "Mozilla/5.0 (Linux; Android 14; SM-S98x) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 13; SAMSUNG SM-G99) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Mobile Safari/537.36",
    // Huawei / Vivo / Xiaomi
    "Mozilla/5.0 (Linux; Android 13; vivo 2306) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/121.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 12; HUAWEI YAL-L21) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36",
    "Mozilla/5.0 (Linux; Android 12; Mi 11) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36",
    // Generic Android
    "Mozilla/5.0 (Linux; Android 11; Pixel 6) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/115.0.0.0 Mobile Safari/537.36",
    // Some desktops to confuse fingerprinters occasionally
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36"
  ];

  // --- Profile generator (makes 10-30 random prototypes per run) ---
  function generateProfiles(count) {
    const profiles = [];
    for (let i=0;i<count;i++) {
      const ua = pick(SAMPLE_UAS);
      // pick rough device type by UA presence
      const isMobile = /Android|iPhone|Pixel|SM-/.test(ua);
      const mem = pick([1,2,3,4,6,8,12,16]); // deviceMemory in GB; we'll randomize view later
      const concurrency = pick([1,2,4,6,8,12]);
      const pixelRatio = pick([1,1.5,2,2.5,3,3.5]);
      const screenW = pick([360,375,390,412,428,720,1080,1440]);
      const screenH = pick([640,780,800,812,844,1520,2340,2960]);
      const storageReported = pick([32,64,128,256,512,1024]); // GB
      const timezone = pick(["UTC","Europe/London","America/New_York","Asia/Karachi","Asia/Kolkata","Asia/Shanghai"]);
      const language = pick(["en-US","en-GB","fr-FR","ru-RU","zh-CN","ar-SA","es-ES"]);
      profiles.push({
        id: i,
        ua, isMobile, mem, concurrency, pixelRatio, screenW, screenH,
        storageReported, timezone, language,
        hwModel: pick(["Qualcomm SM-", "Exynos ", "HiSilicon ", "MediaTek "]) + rand(1000,9999)
      });
    }
    return profiles;
  }

  const profiles = generateProfiles(rand(10,30));
  const chosen = pick(profiles);

  // --- Low-level override helper that sets configurable:false ---
  function setProp(obj, prop, value, options = {}) {
    const desc = {
      configurable: false,
      enumerable: options.enumerable !== undefined ? options.enumerable : true
    };
    if (typeof value === "function") {
      desc.get = value;
    } else {
      desc.value = value;
      desc.writable = false;
    }
    try {
      Object.defineProperty(obj, prop, desc);
    } catch (e) {
      // best-effort; ignore
    }
  }

  // --- navigator overrides ---
  try {
    const nav = navigator;
    setProp(nav, "userAgent", chosen.ua);
    setProp(nav, "platform", (() => chosen.isMobile ? (chosen.ua.includes("iPhone") ? "iPhone" : "Linux armv8l") : "Win32"));
    setProp(nav, "language", chosen.language);
    setProp(nav, "languages", [chosen.language]);
    setProp(nav, "deviceMemory", chosen.mem);
    setProp(nav, "hardwareConcurrency", chosen.concurrency);
    setProp(nav, "maxTouchPoints", chosen.isMobile ? 5 : 0);
    // webdriver / driver detection
    setProp(nav, "webdriver", false);
    // vendor / product
    setProp(nav, "vendor", chosen.ua.includes("Apple") || chosen.ua.includes("iPhone") ? "Apple Computer, Inc." : "Google Inc.");
  } catch (e) {}

  // --- screen overrides ---
  try {
    setProp(window, "devicePixelRatio", chosen.pixelRatio);
    const fakeScreen = {
      width: chosen.screenW,
      height: chosen.screenH,
      availWidth: chosen.screenW,
      availHeight: chosen.screenH - (chosen.isMobile ? 80 : 0),
      colorDepth: 24,
      pixelDepth: 24,
      orientation: { type: "portrait-primary", angle: 0 }
    };
    setProp(window, "screen", shallowFreeze(fakeScreen));
  } catch (e) {}

  // --- storage estimate spoofing (StorageManager.estimate) ---
  if (navigator.storage && navigator.storage.estimate) {
    try {
      const originalEstimate = navigator.storage.estimate.bind(navigator.storage);
      navigator.storage.estimate = function() {
        // return a promise resolving to a fake usage/quota
        return originalEstimate().then(orig => {
          const fakeQuotaBytes = chosen.storageReported * 1024 * 1024 * 1024;
          const fakeUsage = Math.min(orig.usage || 0, fakeQuotaBytes * 0.1) + Math.floor(Math.random() * 1024);
          return { usage: fakeUsage, quota: fakeQuotaBytes };
        }).catch(_ => {
          return Promise.resolve({ usage: 0, quota: chosen.storageReported * 1024 * 1024 * 1024 });
        });
      };
      try { Object.defineProperty(navigator.storage, "estimate", { configurable: false }); } catch(e){}
    } catch(e){}
  }

  // --- permissions.query override to hide certain permission combinations ---
  try {
    const origQuery = navigator.permissions && navigator.permissions.query && navigator.permissions.query.bind(navigator.permissions);
    if (origQuery) {
      navigator.permissions.query = function(params) {
        // block giving away fine-grain permission signals; return "denied" for exotic combos
        const name = params ? params.name : null;
        if (name === "camera" || name === "microphone" || name === "accelerometer" || name === "gyroscope") {
          return Promise.resolve({ state: "denied", onchange: null });
        }
        return origQuery(params);
      };
      try { Object.defineProperty(navigator.permissions, "query", { configurable: false }); } catch(e){}
    }
  } catch(e){}

  // --- canvas fingerprinting mitigation ---
  (function() {
    const toDataURLNoise = noise(1);
    const toBlobNoise = noise(2);
    const origToDataURL = HTMLCanvasElement.prototype.toDataURL;
    const origGetImageData = CanvasRenderingContext2D.prototype.getImageData;
    try {
      HTMLCanvasElement.prototype.toDataURL = function(type, encoderOptions) {
        // small, deterministic pixel alteration before returning data URL
        try {
          const ctx = this.getContext("2d");
          if (ctx) {
            const w = Math.max(1, Math.floor(this.width));
            const h = Math.max(1, Math.floor(this.height));
            // operate on a tiny area to reduce cost
            const x = Math.floor(Math.min(3, w-1));
            const y = Math.floor(Math.min(3, h-1));
            const img = ctx.getImageData(x, y, 1, 1);
            // tweak one channel by tiny noise
            img.data[0] = (img.data[0] + Math.floor(toDataURLNoise*100)) & 255;
            ctx.putImageData(img, x, y);
          }
        } catch (e){}
        return origToDataURL.apply(this, arguments);
      };
      try { Object.defineProperty(HTMLCanvasElement.prototype, "toDataURL", { configurable: false }); } catch(e){}
    } catch(e){}

    try {
      CanvasRenderingContext2D.prototype.getImageData = function(...args) {
        const data = origGetImageData.apply(this, args);
        // tiny consistent noise to returned pixel array
        try {
          if (data && data.data && data.data.length > 0) {
            data.data[0] = (data.data[0] + Math.floor(toBlobNoise * 100)) & 255;
          }
        } catch(e){}
        return data;
      };
      try { Object.defineProperty(CanvasRenderingContext2D.prototype, "getImageData", { configurable: false }); } catch(e){}
    } catch(e){}
  })();

  // --- WebGL fingerprint mitigation ---
  (function() {
    const origGetParameter = WebGLRenderingContext.prototype.getParameter;
    const fakeUnmaskedVendor = "Intel Inc.";
    const fakeUnmaskedRenderer = "Intel(R) UHD Graphics";
    try {
      WebGLRenderingContext.prototype.getParameter = function(param) {
        // constants for UNMASKED_VENDOR_WEBGL / UNMASKED_RENDERER_WEBGL are large numbers,
        // but we'll check common enums to spoof vendor/renderer
        try {
          if (param === 37445 /* UNMASKED_VENDOR_WEBGL */) return fakeUnmaskedVendor;
          if (param === 37446 /* UNMASKED_RENDERER_WEBGL */) return fakeUnmaskedRenderer;
        } catch (e){}
        return origGetParameter.apply(this, arguments);
      };
      try { Object.defineProperty(WebGLRenderingContext.prototype, "getParameter", { configurable: false }); } catch(e){}
    } catch(e){}

    // small noisy alteration of readPixels or other pixels used for fingerprinting
    try {
      const origReadPixels = WebGLRenderingContext.prototype.readPixels;
      WebGLRenderingContext.prototype.readPixels = function(...args) {
        const result = origReadPixels.apply(this, args);
        // if result is a typed array, nudge a byte
        try {
          if (result && result.length > 0) {
            const idx = Math.min(0, result.length - 1);
            result[idx] = (result[idx] + Math.floor(noise(3)*100)) & 255;
          }
        } catch(e){}
        return result;
      };
      try { Object.defineProperty(WebGLRenderingContext.prototype, "readPixels", { configurable: false }); } catch(e){}
    } catch(e){}
  })();

  // --- Audio fingerprint mitigation (basic) ---
  (function(){
    try {
      const origCreateAnalyser = AudioContext.prototype.createAnalyser;
      AudioContext.prototype.createAnalyser = function() {
        const analyser = origCreateAnalyser.apply(this, arguments);
        // slight change to frequencyBinCount to produce different system fingerprint
        try {
          Object.defineProperty(analyser, "frequencyBinCount", { value: analyser.frequencyBinCount + Math.floor(noise(4)*10), configurable: false });
        } catch(e){}
        return analyser;
      };
      try { Object.defineProperty(AudioContext.prototype, "createAnalyser", { configurable: false }); } catch(e){}
    } catch(e){}
  })();

  // --- WebAssembly observation (wrap compile/instantiate to tag/alter exports if needed) ---
  (function(){
    if (typeof WebAssembly !== "undefined") {
      try {
        const origCompile = WebAssembly.compile;
        WebAssembly.compile = function(bufferSource) {
          // we cannot prevent/rewrite WASM binary safely in JS; just allow and mark
          // but we can wrap returned module in a proxy when instantiated to intercept exported functions if used for fingerprinting
          return origCompile.apply(this, arguments).then(mod => mod);
        };
        try { Object.defineProperty(WebAssembly, "compile", { configurable: false }); } catch(e){}
      } catch(e){}
      try {
        const origInstantiate = WebAssembly.instantiate;
        WebAssembly.instantiate = function(bufferSource, importObject) {
          return origInstantiate.apply(this, arguments).then(result => {
            // wrap exports so any exported functions called by page see slightly noisy outputs if numeric
            try {
              const exports = result.instance ? result.instance.exports : result.exports;
              if (exports && typeof exports === "object") {
                for (const k of Object.keys(exports)) {
                  if (typeof exports[k] === "function") {
                    const orig = exports[k];
                    exports[k] = function(...args) {
                      const out = orig.apply(this, args);
                      if (typeof out === "number") {
                        return out + noise(5);
                      }
                      return out;
                    };
                  }
                }
              }
            } catch(e){}
            return result;
          });
        };
        try { Object.defineProperty(WebAssembly, "instantiate", { configurable: false }); } catch(e){}
      } catch(e){}
    }
  })();

  // --- Fonts enumeration mitigation: intercept document.fonts and CSS queries ---
  (function(){
    try {
      if (document && document.fonts) {
        const fakeFontsList = [{ family: "Arial", style: "normal" }, { family:"Times New Roman", style:"normal" }];
        try {
          Object.defineProperty(document, "fonts", {
            configurable: false,
            enumerable: true,
            get: () => ({ // minimal shim
              check: (font) => true,
              load: (desc) => Promise.resolve([]),
              // provide a short list to avoid enumerating system fonts
              values: () => fakeFontsList
            })
          });
        } catch(e){}
      }
    } catch(e){}
  })();

  // --- navigator.plugins / mimeTypes spoofing ---
  (function(){
    try {
      const fakePlugins = [
        { name: "Chrome PDF Plugin", filename: "internal-pdf-viewer", description: "Portable Document Format" }
      ];
      const fakeMimeTypes = [
        { type: "application/pdf", suffixes: "pdf", description: "Portable Document Format", __pluginName: "Chrome PDF Plugin" }
      ];
      try {
        Object.defineProperty(navigator, "plugins", { configurable: false, enumerable: true, value: fakePlugins });
        Object.defineProperty(navigator, "mimeTypes", { configurable: false, enumerable: true, value: fakeMimeTypes });
      } catch (e) {}
    } catch(e){}
  })();

  // --- sensor APIs spoofing (DeviceOrientation / DeviceMotion) ---
  (function(){
    try {
      // prefer not to add expensive sensors; return no data
      const fakeSensorHandler = () => {};
      try {
        window.addEventListener = new Proxy(window.addEventListener, {
          apply: function(target, thisArg, args) {
            const evt = args && args[0];
            if (evt === "deviceorientation" || evt === "devicemotion") {
              // swallow or provide no-op sensor data
              return target.apply(thisArg, [evt, function(){}, ...(args.slice(2))]);
            }
            return target.apply(thisArg, args);
          }
        });
        try { Object.defineProperty(window, "addEventListener", { configurable: false }); } catch(e){}
      } catch(e){}
    } catch(e){}
  })();

  // --- small DOM quirks (getClientRects, innerWidth/innerHeight) ---
  (function(){
    try {
      const origGetClientRects = Element.prototype.getClientRects;
      Element.prototype.getClientRects = function(...a){
        const rects = origGetClientRects.apply(this, a);
        // don't modify live collections — but add a small property so fingerprinters see minor difference
        try { rects._poison = true; } catch(e){}
        return rects;
      };
      try { Object.defineProperty(Element.prototype, "getClientRects", { configurable: false }); } catch(e){}
    } catch(e){}
    try {
      setProp(window, "innerWidth", chosen.screenW - 0);
      setProp(window, "innerHeight", chosen.screenH - (chosen.isMobile ? 80 : 0));
    } catch(e){}
  })();

  // --- WebRTC / RTCPeerConnection hints: minimize leaking host info but don't fully disable media ---
  (function(){
    try {
      const OrigRTCPeerConnection = window.RTCPeerConnection || window.webkitRTCPeerConnection || null;
      if (OrigRTCPeerConnection) {
        window.RTCPeerConnection = function(config, constraints) {
          // mask ICE servers from config (fingerprinters often enumerate STUN/TURN)
          if (config && config.iceServers) {
            config = Object.assign({}, config, { iceServers: [] });
          }
          return new OrigRTCPeerConnection(config, constraints);
        };
        try { Object.defineProperty(window, "RTCPeerConnection", { configurable: false }); } catch(e){}
      }
    } catch(e){}
  })();

  // --- Expose a small debugging handle (if page opened by devtools, will be accessible) ---
  try {
    setProp(window, "__fingerprint_defender_profile__", shallowFreeze({
      seed,
      chosen,
      profileCount: profiles.length,
      timestamp: Date.now()
    }), { enumerable: false });
  } catch(e){}

  // --- Final note to console (not required) ---
  try {
    console.info("☣ [fingerprint-defender] profile applied:", chosen);
  } catch(e){}

  // --- Important: NOTE/LIMITATIONS --- (exposed programmatically)
  // Provide a programmatic list of limitations in case user needs it:
  try {
    setProp(window, "__fingerprint_defender_limits__", {
      // JA3/JA4 / TLS ClientHello fingerprinting cannot be altered by in-page JS.
      // Network-level attributes (IP, TCP characteristics, TLS ciphers) require native/intercept or VPN-level changes.
      // Perfect prevention is impossible: server-side correlation + out-of-band signals may still deanonymize.
      canModifyJSVisibleAPIs: true,
      cannotModifyTLSClientHello: true,
      cannotChangeHostIP: true,
      cannot_modify_hardware_at_native_layer: true
    }, { enumerable: false });
  } catch(e){}

  }

  // Freeze the function itself
  Object.freeze(ampibfmws);
  Object.freeze(ampibfmws.prototype);

  // Create container
  const ccocampibfmws = {};

  // Add function into container BEFORE freezing
  Object.defineProperty(ccocampibfmws, "ampibfmws", {
    value: ampibfmws,
    writable: false,
    configurable: false,
    enumerable: false
  });

  // Now freeze the whole container
  Object.freeze(ccocampibfmws);

  // Expose locked object
  Object.defineProperty(window, "ampibfmwsstone", {
    value: ccocampibfmws,
    writable: false,
    configurable: false,
    enumerable: false
  });
  ampibfmws();
})();

""";

const String newTabOpner = r"""
(function () {

  function ntopner() {
     if (window.__clickLoggerAttached) return;
      window.__clickLoggerAttached = true;

      let lastClickSentAt = 0;
      function sendLogOnce(event, label) {
        if (event.timeStamp === lastClickSentAt) return;
        lastClickSentAt = event.timeStamp;
        window.flutter_inappwebview?.callHandler('logEvent', label);
      }

      document.addEventListener('click', function (e) {
        const el = e.target.closest('a');
        if (!el) return;

        const href = el.getAttribute('href') || '';
        const target = el.getAttribute('target') || '';

        if (target === '_blank') {
          sendLogOnce(e, `<a> new tab: \${href}`);
        } else {
          sendLogOnce(e, `<a> same tab: \${href}`);
        }
      }, true);

      const originalOpen = window.open;
      window.open = function (...args) {
        window.flutter_inappwebview?.callHandler('logEvent', `window.open → new tab: \${args[0]}`);
        return originalOpen.apply(this, args);
      };
  }

  // Freeze the function itself
  Object.freeze(ntopner);
  Object.freeze(ntopner.prototype);

  // Create container
  const ccocnto = {};

  // Add function into container BEFORE freezing
  Object.defineProperty(ccocnto, "ntopner", {
    value: ntopner,
    writable: false,
    configurable: false,
    enumerable: false
  });

  // Now freeze the whole container
  Object.freeze(ccocnto);

  // Expose locked object
  Object.defineProperty(window, "ntopnerstone", {
    value: ccocnto,
    writable: false,
    configurable: false,
    enumerable: false
  });
  ntopner();
})();

""";

const String pesumsThemeApply = r"""
(function () {
  function pesumsTheme() {
     if (window.__themeInjected) return;
        window.__themeInjected = true;

        function applyTheme() {
          let defaultBgColor = window.getComputedStyle(document.body || document.documentElement).backgroundColor;
          let themeColor = defaultBgColor && defaultBgColor !== 'rgba(0, 0, 0, 0)' ? defaultBgColor : '#ffffff';

          const styles = [
            'body, html { background-color: ' + themeColor + ' !important; }',
            '::-webkit-selection, ::selection, *::selection { background-color: #b7e31bd1 !important; color: #000 !important; }',
            '::-webkit-resizer, ::-webkit-selection-handle { background-color: #ffa500 !important; border-color: #ffa500 !important; }'
          ];

          let style = document.createElement('style');
          style.type = 'text/css';
          style.innerHTML = styles.join(" ");
          (document.head || document.documentElement).appendChild(style);

          console.log("✅ Theme applied: " + themeColor);
        }

        applyTheme();
        document.addEventListener('DOMContentLoaded', applyTheme);
  }

  // Freeze the function itself
  Object.freeze(pesumsTheme);
  Object.freeze(pesumsTheme.prototype);

  // Create container
  const ccoct = {};

  // Add function into container BEFORE freezing
  Object.defineProperty(ccoct, "pesumsTheme", {
    value: pesumsTheme,
    writable: false,
    configurable: false,
    enumerable: false
  });

  // Now freeze the whole container
  Object.freeze(ccoct);

  // Expose locked object
  Object.defineProperty(window, "pesumsThemestone", {
    value: ccoct,
    writable: false,
    configurable: false,
    enumerable: false
  });
  pesumsTheme();
})();

""";


const String contentSECURITYPOLICY = r"""
(function () {
  function cspPesums() {
    try {
      const POLICY =
        "default-src 'self'; " +
        "script-src 'self'; " +
        "style-src 'self'; " +
        "img-src 'self'; " +
        "font-src 'self'; " +
        "connect-src 'self'; " +
        "frame-ancestors 'none'; " +
        "object-src 'none'; " +
        "base-uri 'none'; " +  // fixed space
        "form-action 'self';";

      const meta = document.createElement("meta");
      meta.setAttribute("http-equiv", "Content-Security-Policy");
      meta.setAttribute("content", POLICY);

      // Lock removal
      Object.defineProperty(meta, "remove", {
        value: () => {},
        writable: false,
        configurable: false
      });

      // Lock attributes
      const origSet = meta.setAttribute.bind(meta);
      Object.defineProperty(meta, "setAttribute", {
        value: function (name, value) {
          if (name.toLowerCase() === "content") return;
          if (name.toLowerCase() === "http-equiv") return;
          return origSet(name, value);
        },
        writable: false,
        configurable: false
      });

      document.head.prepend(meta);

      console.log("☣ Locked global CSP applied");
    } catch (err) {
      console.warn("CSP injection failed", err);
    }
  }

  // Freeze the function itself
  Object.freeze(cspPesums);

  // Container
  const box = {};
  Object.defineProperty(box, "cspPesums", {
    value: cspPesums,
    writable: false,
    configurable: false,
    enumerable: false
  });
  Object.freeze(box);

  // Expose locked object
  Object.defineProperty(window, "cspPesumsstone", {
    value: box,
    writable: false,
    configurable: false,
    enumerable: false
  });

  // Run immediately
  cspPesums();

})();
""";












// const String pesumsContentFILTER = r"""
// (function () {

//   function contentFilter() {

//     const adClasses = [
//       'ad','wpadblock','ads','rngrk','smartbanner','ad-banner','ad-container',
//       'ad-slot','ad-unit','adsbygoogle','advert','advertisement','banner','banner-ad',
//       'google-ad','sponsored','promoted','affiliate','interstitial','popup',
//       'cookie','cookies','cookie-banner','atcontainer','intent://'
//     ];

//     const adIds = [
//       'google_ads_iframe_','standardad','wpadblock','atcontainer','adslot',
//       'adsby','adserver','intent://','adsense'
//     ];

//     const adTexts = [
//       'advertisement','token','track','storageimagedisplay','doubleclick','click',
//       'jup.ag','advertising','adver','-ad-','intent://','sponsored','promoted',
//       'cookies','cookie','try the duckduckgo app','switch to our browser',
//       'get it on google play','use the app now!','brave search uses private usage metrics',
//       'qwant search','smartbanner','banner','utm_campaign','wpadblock','renownsteeringscholar'
//     ];

//     function scanElement(el) {
//       if (!el || el.nodeType !== 1) return;

//       const elements = [el, ...el.querySelectorAll('*')];

//       for (const sub of elements) {
//         const tag = sub.tagName.toLowerCase();
//         const text = (sub.textContent || "").toLowerCase().trim();
//         const id = (sub.id || "").toLowerCase();
//         const cls = sub.classList ? [...sub.classList].map(c => c.toLowerCase()) : [];

//         let hide = false;

//         if (cls.some(c => adClasses.includes(c))) hide = true;
//         if (adIds.some(x => id.includes(x))) hide = true;
//         if (text && text.length < 150 && adTexts.some(t => text.includes(t))) hide = true;

//         if (tag === "ins" && cls.includes("adsbygoogle")) hide = true;
//         if (tag === "iframe" && (id.includes("ad") || cls.some(c => c.includes("ad")))) hide = true;

//         if (hide && tag !== "a") {
//           sub.style.display = "none";
//           sub.style.visibility = "hidden";
//           sub.style.opacity = "0";
//         }
//       }
//     }

//     scanElement(document.documentElement);

//     const mo = new MutationObserver(muts => {
//       for (const m of muts) {
//         if (m.type === "childList") {
//           for (const n of m.addedNodes) {
//             if (n.nodeType === 1) scanElement(n);
//           }
//         } else if (m.type === "attributes") {
//           scanElement(m.target);
//         }
//       }
//     });

//     mo.observe(document.documentElement, {
//       childList: true,
//       subtree: true,
//       attributes: true,
//       attributeFilter: ["class", "id"]
//     });
//   }

//   Object.freeze(contentFilter);

//   const ccocb = {};
//   Object.defineProperty(ccocb, "contentFilter", {
//     value: contentFilter,
//     writable: false,
//     configurable: false,
//     enumerable: false
//   });

//   Object.freeze(ccocb);

//   Object.defineProperty(window, "contentFilterstone", {
//     value: ccocb,
//     writable: false,
//     configurable: false,
//     enumerable: false
//   });

//   // run instantly
//   contentFilter();

// })();
// """;


















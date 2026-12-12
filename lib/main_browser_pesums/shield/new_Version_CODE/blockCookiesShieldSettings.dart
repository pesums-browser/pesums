const String blockAllCookies = r"""
(function() {
 'use strict';
  try {
    const CF_WHITELIST = ['cf_clearance', '__cf_bm', 'cf_chl_2'];

    const killCookies = (doc) => {
      try {
        let _realCookie = '';
        Object.defineProperty(doc, 'cookie', {
          get: () => {
            // return only whitelisted cookies
            return _realCookie.split(';')
              .map(c => c.trim())
              .filter(c => CF_WHITELIST.some(w => c.startsWith(w + '=')))
              .join('; ');
          },
          set: (val) => {
            if (!val) return;
            const name = val.split('=')[0].trim();
            // only allow whitelisted cookies to be set
            if (CF_WHITELIST.some(w => name === w)) {
              _realCookie = _realCookie
                .split(';')
                .filter(c => !c.trim().startsWith(name + '='))
                .concat([val.split(';')[0]])
                .join('; ');
            }
            // all other cookies silently dropped
          },
          configurable: false
        });
      } catch(e) {}
    };

    // --- CookieStore API patch (async cookie surface, bypasses document.cookie) ---
    const killCookieStore = (win) => {
      try {
        if (!win.cookieStore) return;

        const fakeStore = {
          get: async (nameOrOptions) => {
            // whitelisted cookies aren't served via cookieStore at all —
            // CF challenge cookies are consumed server/network-side, not needed here
            return null;
          },
          getAll: async (nameOrOptions) => {
            return [];
          },
          set: async (nameOrOptions, value) => {
            // silently drop all writes
            return undefined;
          },
          delete: async (nameOrOptions) => {
            return undefined;
          },
          addEventListener: () => {},
          removeEventListener: () => {},
          dispatchEvent: () => false,
          onchange: null
        };

        Object.defineProperty(win, 'cookieStore', {
          get: () => fakeStore,
          set: () => {},
          configurable: false
        });
      } catch(e) {}
    };

    killCookies(document);
    killCookieStore(window);

    const observer = new MutationObserver((mutations) => {
      mutations.forEach(mutation => {
        mutation.addedNodes.forEach(node => {
          if (node.nodeName === 'IFRAME') {
            setTimeout(() => {
              try {
                const idoc = node.contentDocument;
                const iwin = node.contentWindow;
                if (idoc) killCookies(idoc);
                if (iwin) killCookieStore(iwin);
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











const String allowAllCookies = r"""
(function() {
 'use strict';
  try {
    // "Allow all" = real cookies pass through untouched.
    // The ONLY thing this script does is stop page/third-party scripts
    // from hijacking the cookie API itself (e.g. wrapping the setter to
    // siphon values to a remote endpoint). It never blocks, filters,
    // or drops any cookie read/write.

    const protectCookieAPI = (doc) => {
      try {
        const descriptor = Object.getOwnPropertyDescriptor(Document.prototype, 'cookie')
          || Object.getOwnPropertyDescriptor(doc, 'cookie');
        if (!descriptor || !descriptor.get || !descriptor.set) return;

        const realGet = descriptor.get.bind(doc);
        const realSet = descriptor.set.bind(doc);

        Object.defineProperty(doc, 'cookie', {
          get: () => realGet(),
          set: (val) => realSet(val),
          configurable: false // locks the passthrough itself from being re-wrapped later
        });
      } catch(e) {}
    };

    const protectCookieStore = (win) => {
      try {
        if (!win.cookieStore) return;
        const real = win.cookieStore;

        Object.defineProperty(win, 'cookieStore', {
          get: () => real,
          set: () => {}, // block page from swapping in a fake cookieStore
          configurable: false
        });
      } catch(e) {}
    };

    protectCookieAPI(document);
    protectCookieStore(window);

    const observer = new MutationObserver((mutations) => {
      mutations.forEach(mutation => {
        mutation.addedNodes.forEach(node => {
          if (node.nodeName === 'IFRAME') {
            setTimeout(() => {
              try {
                const idoc = node.contentDocument;
                const iwin = node.contentWindow;
                if (idoc) protectCookieAPI(idoc);
                if (iwin) protectCookieStore(iwin);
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
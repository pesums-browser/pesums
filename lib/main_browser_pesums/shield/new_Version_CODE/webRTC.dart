const String webRTCshutDOWN = r"""
  (function () {
   'use strict';
    if (location.hostname.includes('challenges.cloudflare.com')) {
            return;
        }
    try {

      // ── Lock helper ──
      const lock = (obj, prop) => {
        try {
          Object.defineProperty(obj, prop, {
            value: undefined,
            writable: false,
            configurable: false
          });
        } catch (e) { }
      };

      // ── Kill RTCPeerConnection and all supporting APIs on any window object ──
      const killRTC = (w) => {
        try {
          w.RTCPeerConnection = undefined;
          w.webkitRTCPeerConnection = undefined;
          w.mozRTCPeerConnection = undefined;
          w.RTCIceCandidate = undefined;
          w.RTCSessionDescription = undefined;
          w.RTCDataChannel = undefined;
          w.RTCRtpSender = undefined;
          w.RTCRtpReceiver = undefined;

          lock(w, 'RTCPeerConnection');
          lock(w, 'webkitRTCPeerConnection');
          lock(w, 'mozRTCPeerConnection');
          lock(w, 'RTCIceCandidate');
          lock(w, 'RTCSessionDescription');
          lock(w, 'RTCDataChannel');
          lock(w, 'RTCRtpSender');
          lock(w, 'RTCRtpReceiver');
        } catch (e) { }
      };

      // ── Kill media devices — only if natively exists, never create ──
      const killMedia = (w) => {
        try {
          // Kill entirely — no fake object
          try {
            Object.defineProperty(w.navigator, 'mediaDevices', {
              value: undefined,
              writable: false,
              configurable: false
            });
          } catch (e) {
            try {
              Object.defineProperty(w.Navigator.prototype, 'mediaDevices', {
                value: undefined,
                writable: false,
                configurable: false
              });
            } catch (e2) { }
          }

          // Legacy paths
          try { Object.defineProperty(w.navigator, 'getUserMedia', { value: undefined, writable: false, configurable: false }); } catch (e) { }
          try { Object.defineProperty(w.navigator, 'webkitGetUserMedia', { value: undefined, writable: false, configurable: false }); } catch (e) { }
          try { Object.defineProperty(w.navigator, 'mozGetUserMedia', { value: undefined, writable: false, configurable: false }); } catch (e) { }

        } catch (e) { }
      };

      // ── Apply to main window ──
      killRTC(window);
      killMedia(window);

      // ── MutationObserver — iframe defense only ──
      const observer = new MutationObserver((mutations) => {
        mutations.forEach(mutation => {
          mutation.addedNodes.forEach(node => {
            if (node.nodeName === 'IFRAME') {
              setTimeout(() => {
                try {
                  const iw = node.contentWindow;
                  if (iw) {
                    killRTC(iw);
                    killMedia(iw);
                  }
                } catch (e) { }
              }, 0);
            }
          });
        });
      });

      observer.observe(document.documentElement, {
        childList: true,
        subtree: true
      });

    } catch (e) { }
  })();
""";
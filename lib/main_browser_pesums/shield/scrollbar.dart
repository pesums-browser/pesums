// String customCSS = """
// (function() {
//   'use strict';

//   if (window.__FORCE_LIGHT_THEME__) return;
//   Object.defineProperty(window, '__FORCE_LIGHT_THEME__', {
//     value: true,
//     writable: false,
//     configurable: false
//   });

//   // Create a style element to override dark mode media queries
//   const style = document.createElement('style');
//   style.id = '__force_light_style__';
//   style.textContent = `
//     /* Force light mode by disabling dark media queries */
//     @media (prefers-color-scheme: dark) {
//       :root, html, body {
//         color-scheme: light !important;
//       }
//     }
//     /* Optional: If the site uses a .dark class, remove it */
//     .dark {
//       display: none !important; /* Or adjust based on site */
//     }
//   `;
  
//   // Insert early in <head> or <body> to apply before rendering
//   (document.head || document.documentElement).appendChild(style);

//   // Optional: Override localStorage if site stores theme
//   if (localStorage.getItem('theme') === 'dark') {
//     localStorage.setItem('theme', 'light');
//   }

//   // Optional: Add meta tag for better compatibility
//   const meta = document.createElement('meta');
//   meta.id = '__force_light_meta__';
//   meta.name = 'color-scheme';
//   meta.content = 'light only';
//   (document.head || document.documentElement).appendChild(meta);

//   // Protect against removal or changes
//   const observer = new MutationObserver((mutations) => {
//     mutations.forEach((mutation) => {
//       if (mutation.removedNodes) {
//         mutation.removedNodes.forEach((node) => {
//           if (node.id === '__force_light_style__') {
//             (document.head || document.documentElement).appendChild(style.cloneNode(true));
//           }
//           if (node.id === '__force_light_meta__') {
//             (document.head || document.documentElement).appendChild(meta.cloneNode(true));
//           }
//         });
//       }
//     });
//   });

//   observer.observe(document.documentElement, { childList: true, subtree: true });

//   // Prevent overriding the property
//   Object.seal(window);
// })();
// """;





const String scrollBARorZOOM = r"""
(function(){
  'use strict';

  if(window.__SIMPLE_ZOOM_SCROLL__) return;


  Object.defineProperty(window, '__SIMPLE_ZOOM_SCROLL__', {
    value: true,
    writable: false,
    configurable: false
  });




  let zoomLevel = 0.6;
  let targetZoom = 0.6;
  const minZoom = 0.1;
  const maxZoom = 4;
  const zoomStep = 1; // smaller = slower smoother zoom
  const smoothFactor = 1; // animation smoothing

  // Smooth zoom animation loop
  function smoothZoomAnimation(){
    if(Math.abs(targetZoom - zoomLevel) > 0.0001){
      zoomLevel += (targetZoom - zoomLevel) * smoothFactor;
      document.body.style.zoom = zoomLevel;
      updateThumb();
    }
    requestAnimationFrame(smoothZoomAnimation);
  }
  smoothZoomAnimation();

  // Add custom scrollbar
  const scrollbar = document.createElement('div');
  const thumb = document.createElement('div');

  scrollbar.style.cssText = `
    position: fixed;
    top: 0;
    right: 2px;
    width: 4px;
    height: 100%;
    background: rgba(23, 23, 23, 0);
    z-index: 2147483647;
    border-radius: 0px;
  `;

  thumb.style.cssText = `
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 80px;
    background: #d4d4d4c4;
    border: none;
    border-radius: 0px;
    cursor: pointer;
    transition: opacity 0.1s ease-out;
  `;

  scrollbar.appendChild(thumb);
  document.documentElement.appendChild(scrollbar);

  let hideTimer;

  function showThumb() {
    thumb.style.opacity = '1';
    clearTimeout(hideTimer);
    hideTimer = setTimeout(() => {
      thumb.style.opacity = '0';
    }, 1000);
  }

  function updateThumb(){
    const sh = document.documentElement.scrollHeight;
    const ch = window.innerHeight;

    if (sh <= ch) {
      thumb.style.opacity = '0';
      return;
    }

    showThumb();

    // Removed dynamic height: thumb.style.height = Math.max(20, (ch/sh)*ch) + 'px'; // Keep fixed at 80px

    const maxScroll = sh - ch;
    const maxThumb = ch - thumb.offsetHeight;
    thumb.style.top = (document.documentElement.scrollTop/maxScroll) * maxThumb + 'px';
  }

  window.addEventListener('scroll', updateThumb);
  window.addEventListener('resize', updateThumb);
  setTimeout(updateThumb,100);

  // Thumb drag
  let dragging = false, startY = 0, startScroll = 0;
  thumb.addEventListener('pointerdown', e=>{
    dragging = true;
    startY = e.clientY;
    startScroll = document.documentElement.scrollTop;
    thumb.setPointerCapture(e.pointerId);
    showThumb();
  });
  thumb.addEventListener('pointermove', e=>{
    if(!dragging) return;
    const dy = e.clientY - startY;
    const sh = document.documentElement.scrollHeight;
    const ch = window.innerHeight;
    const maxScroll = sh - ch;
    const maxThumb = ch - thumb.offsetHeight;
    document.documentElement.scrollTop = startScroll + dy*(maxScroll/maxThumb);
    showThumb();
  });
  thumb.addEventListener('pointerup', e=>{
    dragging=false;
    thumb.releasePointerCapture(e.pointerId);
  });

  // Add hover to show thumb
  scrollbar.addEventListener('mouseover', showThumb);

  // ----------------
  // Smooth Wheel Zoom
  // ----------------
  document.addEventListener('wheel', e=>{
    if(e.ctrlKey){
      e.preventDefault();
      if(e.deltaY > 0) targetZoom -= zoomStep;
      else targetZoom += zoomStep;

      targetZoom = Math.max(minZoom, Math.min(maxZoom, targetZoom));
      showThumb();
    }
  }, {passive:false});

  // ----------------
  // Smooth Pinch Zoom
  // ----------------
  let startDistance = 0;
  document.addEventListener('touchstart', e=>{
    if(e.touches.length===2){
      const dx = e.touches[0].clientX - e.touches[1].clientX;
      const dy = e.touches[0].clientY - e.touches[1].clientY;
      startDistance = Math.sqrt(dx*dx + dy*dy);
    }
  }, {passive:false});

  document.addEventListener('touchmove', e=>{
    if(e.touches.length===2){
      e.preventDefault();

      const dx = e.touches[0].clientX - e.touches[1].clientX;
      const dy = e.touches[0].clientY - e.touches[1].clientY;
      const newDistance = Math.sqrt(dx*dx + dy*dy);

      const diff = newDistance - startDistance;

      // very small increments for smooth feeling
      targetZoom += diff * 0.01;

      targetZoom = Math.max(minZoom, Math.min(maxZoom, targetZoom));

      startDistance = newDistance; // incremental mode
      showThumb();
    }
  }, {passive:false});

})();
""";
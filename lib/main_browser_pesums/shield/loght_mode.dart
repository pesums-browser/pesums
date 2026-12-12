const String lightmode = r"""
(function() {
    'use strict';

    // Prevent running multiple times
    if (window.__FORCE_LIGHT_EARLY_APPLIED__) return;
    window.__FORCE_LIGHT_EARLY_APPLIED__ = true;

    // Force some storage (many sites check this on load)
    try {
        localStorage.setItem('theme', 'light');
        localStorage.setItem('color-theme', 'light');
        localStorage.setItem('prefers-color-scheme', 'light');
        sessionStorage.setItem('theme', 'light');
    } catch (e) {}

    // Function to apply changes when DOM is ready
    function applyLightTheme() {
        if (!document.documentElement || !document.body) return;

        // Remove dark classes
        const root = document.documentElement;
        const body = document.body;
        ['dark', 'theme-dark', 'mode-dark'].forEach(cls => {
            root.classList.remove(cls);
            body.classList.remove(cls);
        });

        root.setAttribute('data-theme', 'light');
        root.style.colorScheme = 'light';

        body.style.background = 'white';
        body.style.color = 'black';

        // Add/force meta color-scheme
        let meta = document.querySelector('meta[name="color-scheme"]');
        if (!meta) {
            meta = document.createElement('meta');
            meta.name = 'color-scheme';
            (document.head || document.documentElement).appendChild(meta);
        }
        meta.content = 'light only';
    }

    // Run now if DOM is ready
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', applyLightTheme);
    } else {
        applyLightTheme();
    }

    // Re-apply on mutations (for dynamic sites)
    const observer = new MutationObserver(() => {
        document.documentElement.setAttribute('data-theme', 'light');
        document.documentElement.classList.remove('dark', 'theme-dark', 'mode-dark');
    });

    observer.observe(document.documentElement, {
        attributes: true,
        childList: true,
        subtree: true
    });

    // Initial apply
    applyLightTheme();
})();
    """;
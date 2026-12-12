const String pesumsforeverlighttheme = r"""
(function () {
        'use strict';

Object.defineProperty(window, 'matchMedia', {
  writable: true,
  configurable: true,
  enumerable: true,
  value: function(query) {
    return {
      matches: false,
      media: query,
      onchange: null,
      addListener: function() {},
      removeListener: function() {},
      addEventListener: function() {},
      removeEventListener: function() {},
      dispatchEvent: function() { return false; }
    };
  }
});
})();
""";
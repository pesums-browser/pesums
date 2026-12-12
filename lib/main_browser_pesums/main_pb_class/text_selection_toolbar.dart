const String textSELECTIONtoolbar = r"""
 (function() {
  const style = document.createElement('style');
  style.textContent = `::selection { background: #009cd0; color: white; }`;
  document.head
    ? document.head.appendChild(style)
    : document.addEventListener('DOMContentLoaded', () => {
        document.head.appendChild(style);
      });
})();
""";
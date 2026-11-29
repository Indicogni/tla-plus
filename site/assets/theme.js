// SPDX-License-Identifier: MIT
// Blocking, tiny: apply the saved theme and symbol preference before first paint.
(function () {
  try {
    var s = JSON.parse(localStorage.getItem('tla-plus:v1') || '{}') || {};
    var d = document.documentElement;
    if (s.theme === 'light' || s.theme === 'dark') d.setAttribute('data-theme', s.theme);
    if (s.symbols === 'typeset') d.setAttribute('data-symbols', 'typeset');
  } catch (e) { /* storage blocked: defaults apply */ }
})();

'use strict';
// Applies live-settings.js (written by linux-wallpaper/xmb-ctl) while the wallpaper runs.
// It is loaded with a <script> tag because pages opened from file:// can't use fetch().
(function () {
  const POLL_MS = 500;
  const groups = { spline: window.SPLINE_SETTINGS, particles: window.PARTICLE_SETTINGS };
  const defaults = { spline: Object.assign({}, groups.spline), particles: Object.assign({}, groups.particles) };
  let applied = '';
  window.XMB_SPEED = 1;
  if (!window.XMB_WALLPAPER) return;

  function apply() {
    const live = window.XMB_LIVE;
    const text = JSON.stringify(live);
    if (!live || text === applied) return;
    applied = text;
    window.XMB_SPEED = Number.isFinite(live.speed) ? live.speed : 1;
    Object.keys(groups).forEach(function (g) {
      const wanted = live[g] || {};
      Object.keys(defaults[g]).forEach(function (k) {
        groups[g][k] = typeof wanted[k] === typeof defaults[g][k] ? wanted[k] : defaults[g][k];
      });
    });
  }

  function poll() {
    const s = document.createElement('script');
    s.src = 'live-settings.js?t=' + Date.now();
    s.onload = s.onerror = function () {
      s.remove();
      apply();
      setTimeout(poll, POLL_MS);
    };
    document.head.appendChild(s);
  }
  poll();
})();

/* Guard: in-app "not found" screen, a calm global error banner, and nothing else. No network, no logging, no storage writes. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function $(i) { return document.getElementById(i); }
  function txt(el, s) { el.textContent = s; }

  // ── not found (bad route or unknown lab id) ──
  KL.notFound = function (kind, what) {
    var h = $('nfTitle'), m = $('nfMsg'), l = $('nfLinks'); if (!h || !m) return;
    var q = String(what || '').slice(0, 60);
    if (kind === 'lab') { txt(h, 'Lab not found'); txt(m, q ? 'There is no lab called "' + q + '". It may have been renamed, or the link has a typo.' : 'That link does not point to a lab.'); }
    else { txt(h, 'Page not found'); txt(m, q ? 'There is no page called "' + q + '".' : 'That link does not point to a page.'); }
    if (l) l.hidden = false;
    document.querySelectorAll('.page').forEach(function (p) { p.classList.remove('active'); });
    var pg = $('page-notfound'); if (pg) { pg.classList.add('active'); window.scrollTo(0, 0); var t = $('nfTitle'); if (t) { t.setAttribute('tabindex', '-1'); try { t.focus({ preventScroll: true }); } catch (e) { /* ignore */ } } }
    window.dispatchEvent(new CustomEvent('kl:page', { detail: { name: 'notfound' } }));
  };

  // ── global error banner: shown once per page load, never for harmless browser noise ──
  var shown = false, NOISE = /ResizeObserver|^Script error\.?$|Non-Error promise rejection|AbortError/i;
  function banner(msg) {
    if (shown || NOISE.test(String(msg || ''))) return; shown = true;
    var b = document.createElement('div'); b.id = 'klErr'; b.setAttribute('role', 'alert');
    b.innerHTML = '<span>Something went wrong in this view. Your progress is saved in this browser.</span> <button type="button" id="klErrReload">Reload</button> <a href="https://github.com/eknatha/KubeLab/issues" target="_blank" rel="noopener noreferrer">Report it</a> <button type="button" id="klErrX" aria-label="Dismiss">✕</button>';
    document.body.appendChild(b);
    $('klErrReload').onclick = function () { location.reload(); }; $('klErrX').onclick = function () { b.remove(); };
  }
  window.addEventListener('error', function (e) { banner(e && e.message); });
  window.addEventListener('unhandledrejection', function (e) { banner(e && e.reason && (e.reason.message || String(e.reason))); });
  KL.showError = banner;
})();

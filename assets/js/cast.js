/* The KubeBreak cast: three original characters, each with one job.
   Fixbot (robot)  - the coach in the corner and the "fixed" moment when every check passes.
   Kuro (cat)      - the "something broke" moment when a lab starts.
   Shelly (crab)   - the face of the brand: home page, 404, empty states.
   Rules: Learn mode only for the lab moments, never in Exam or Real mode, no moments on phones,
   no speech longer than a short line, nothing animates under data-motion=off or prefers-reduced-motion,
   and one switch (kubebreak:kubo) turns the whole cast off. */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {};
  var KEY = 'kubebreak:kubo';
  function $(id) { return document.getElementById(id); }
  function ls(k, v) { try { if (v === undefined) return localStorage.getItem(k); localStorage.setItem(k, v); } catch (e) { /* storage may be blocked */ } return null; }
  function on() { return ls(KEY) !== 'off'; }
  function reduced() { return document.documentElement.getAttribute('data-motion') === 'off' || (root.matchMedia && root.matchMedia('(prefers-reduced-motion: reduce)').matches); }
  function wide() { return !root.matchMedia || root.matchMedia('(min-width: 761px)').matches; }
  function run() { return KL.runner && KL.runner.cur && KL.runner.cur(); }
  function set(v) { ls(KEY, v ? 'on' : 'off'); root.dispatchEvent(new CustomEvent('kl:cast', { detail: { on: !!v } })); }

  // ── drawings ──
  var FACE = { idle: 'M20 40 q8 5 16 0', happy: 'M18 38 q10 11 20 0', think: 'M22 42 h12', oops: 'M20 44 q8 -6 16 0' };
  /* Fixbot as the coach (56x60). Keeps the l2-kb-* hooks that the coach code uses. */
  function fixbot() {
    return '<svg viewBox="0 0 56 60" width="52" height="56" aria-hidden="true" focusable="false">' +
      '<line x1="28" y1="6" x2="28" y2="13" stroke="#4a5f85" stroke-width="2"/><circle cx="28" cy="5" r="3.5" fill="#c9a24b" class="l2-kb-ant"/>' +
      '<rect x="6" y="13" width="44" height="40" rx="15" fill="#2b3a55" stroke="#5c6f96" stroke-width="2"/>' +
      '<rect x="11" y="19" width="34" height="18" rx="9" fill="#0b1220"/>' +
      '<g class="l2-kb-eyes"><circle cx="21" cy="28" r="3.6" fill="#5dcaa5"/><circle cx="35" cy="28" r="3.6" fill="#5dcaa5"/></g>' +
      '<path class="l2-kb-m" d="' + FACE.idle + '" stroke="#5dcaa5" stroke-width="2.4" fill="none" stroke-linecap="round"/>' +
      '<circle cx="28" cy="49" r="1.8" fill="#c9a24b"/></svg>';
  }
  /* Shelly: a hermit crab whose shell is a shipping container (120x120). */
  function shelly(cls) {
    return '<svg class="' + (cls || '') + '" viewBox="0 0 120 120" aria-hidden="true" focusable="false">' +
      '<g class="cs-walk"><g class="cs-stalk"><line x1="72" y1="78" x2="76" y2="62" stroke="#993c1d" stroke-width="3" stroke-linecap="round"/><circle cx="76" cy="60" r="6" fill="#fff" stroke="#993c1d" stroke-width="2"/><circle cx="78" cy="60" r="2.5" fill="#2b1a12"/></g>' +
      '<g class="cs-stalk cs-d"><line x1="86" y1="80" x2="92" y2="66" stroke="#993c1d" stroke-width="3" stroke-linecap="round"/><circle cx="92" cy="64" r="6" fill="#fff" stroke="#993c1d" stroke-width="2"/><circle cx="94" cy="64" r="2.5" fill="#2b1a12"/></g>' +
      '<path d="M62 100Q62 82 82 80Q104 80 104 100Z" fill="#f0997b" stroke="#993c1d" stroke-width="2.5"/>' +
      '<g class="cs-claw"><path d="M96 88L108 82Q114 80 112 88Q110 94 104 92Z" fill="#f0997b" stroke="#993c1d" stroke-width="2.5" stroke-linejoin="round"/></g>' +
      '<path d="M68 100L64 108M80 100L78 108M92 100L94 108" stroke="#993c1d" stroke-width="3" stroke-linecap="round"/>' +
      '<rect x="8" y="42" width="62" height="52" rx="4" fill="#378add" stroke="#0c447c" stroke-width="2.5"/>' +
      '<path d="M18 44V92M28 44V92M38 44V92M48 44V92M58 44V92" stroke="#0c447c" stroke-width="2" opacity=".55"/>' +
      '<rect x="8" y="42" width="62" height="7" fill="#185fa5" stroke="#0c447c" stroke-width="2"/>' +
      '<rect x="30" y="64" width="10" height="9" rx="2" fill="#fac775" stroke="#633806" stroke-width="1.5"/></g></svg>';
  }
  /* A moment is a short scene on a dark card. who: kuro | fixbot. */
  var KURO = '<g transform="translate(4 2) scale(.72)"><g class="cs-tail"><path d="M36 94Q14 90 20 66Q22 56 30 60" fill="none" stroke="#1a2236" stroke-width="8" stroke-linecap="round"/></g>' +
    '<ellipse cx="55" cy="82" rx="22" ry="18" fill="#1a2236" stroke="#3b4a6b" stroke-width="2"/><polygon points="50,46 52,30 61,42" fill="#1a2236" stroke="#3b4a6b" stroke-width="2"/><polygon points="64,42 73,30 75,46" fill="#1a2236" stroke="#3b4a6b" stroke-width="2"/>' +
    '<circle cx="62" cy="58" r="15" fill="#1a2236" stroke="#3b4a6b" stroke-width="2"/><ellipse cx="57" cy="57" rx="3" ry="4.5" fill="#c9a24b"/><ellipse cx="68" cy="57" rx="3" ry="4.5" fill="#c9a24b"/><rect x="56.4" y="53" width="1.4" height="8" fill="#0b1220"/><rect x="67.4" y="53" width="1.4" height="8" fill="#0b1220"/></g>';
  function sceneKuro() {
    return '<svg viewBox="0 0 240 110" width="240" height="110" aria-hidden="true" focusable="false"><rect width="240" height="110" rx="10" fill="#101a2b"/>' +
      '<rect x="6" y="74" width="150" height="4" rx="2" fill="#5c6f96"/><rect x="6" y="104" width="228" height="2" fill="#26344f"/>' + KURO +
      '<g class="cs-paw"><path d="M54 55L106 66" stroke="#1a2236" stroke-width="8" stroke-linecap="round" fill="none"/><circle cx="108" cy="66" r="4.5" fill="#26344f"/></g>' +
      '<g class="cs-pod"><rect x="112" y="54" width="20" height="20" rx="4" fill="#1e2b45" stroke="#5c6f96" stroke-width="1.8"/><path class="cs-crack" d="M122 54L118 62L125 67L121 74" fill="none" stroke="#e24b4a" stroke-width="2" stroke-linecap="round"/></g></svg>';
  }
  function sceneFixbot() {
    return '<svg viewBox="0 0 240 110" width="240" height="110" aria-hidden="true" focusable="false"><rect width="240" height="110" rx="10" fill="#101a2b"/><rect x="6" y="104" width="228" height="2" fill="#26344f"/>' +
      '<g class="cs-bot"><g transform="translate(200 30) scale(-.62 .62)"><g class="cs-hov">' +
      '<ellipse cx="95" cy="104" rx="10" ry="3" fill="#5dcaa5" opacity=".7"/><path d="M74 70L60 86" stroke="#4a5f85" stroke-width="6" stroke-linecap="round" fill="none"/>' +
      '<rect x="72" y="56" width="46" height="42" rx="20" fill="#2b3a55" stroke="#4a5f85" stroke-width="2"/><circle cx="95" cy="78" r="5" fill="#5dcaa5"/>' +
      '<path d="M118 68L150 88" stroke="#4a5f85" stroke-width="6" stroke-linecap="round" fill="none"/><circle cx="152" cy="89" r="3.5" fill="#c9a24b"/>' +
      '<rect x="76" y="26" width="38" height="30" rx="14" fill="#3a4c70" stroke="#4a5f85" stroke-width="2"/><rect x="81" y="32" width="28" height="16" rx="8" fill="#0b1220"/>' +
      '<circle cx="90" cy="40" r="3" fill="#5dcaa5"/><circle cx="100" cy="40" r="3" fill="#5dcaa5"/><line x1="95" y1="26" x2="95" y2="17" stroke="#4a5f85" stroke-width="2.5"/><circle cx="95" cy="15" r="3.5" fill="#c9a24b"/></g></g></g>' +
      '<rect x="64" y="78" width="26" height="26" rx="4" fill="#1e2b45" stroke="#5c6f96" stroke-width="1.8"/>' +
      '<path class="cs-bad" d="M77 78L72 88L81 94L76 104" fill="none" stroke="#e24b4a" stroke-width="2.2" stroke-linecap="round"/>' +
      '<path class="cs-seam" d="M77 78L72 88L81 94L76 104" fill="none" stroke="#c9a24b" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>' +
      '<circle class="cs-spk" cx="92" cy="88" r="2.4" fill="#e8c46a"/><circle class="cs-spk cs-s2" cx="95" cy="84" r="1.8" fill="#fff"/><circle class="cs-spk cs-s3" cx="90" cy="92" r="1.8" fill="#e8c46a"/></svg>';
  }

  // ── moments ──
  var seen = {}, busy = false;
  function canMoment() {
    var r = run(); var lr = $('labRunner');
    return on() && wide() && !reduced() && r && r.mode === 'learn' && lr && lr.offsetParent;
  }
  function moment(who, text, ms) {
    if (busy || !canMoment()) return false;
    var anchor = $('lrDia'); if (!anchor || !anchor.offsetParent) anchor = $('labRunner');
    var b = anchor.getBoundingClientRect(); if (b.width < 260) return false;
    busy = true;
    var d = document.createElement('div'); d.className = 'cs-moment cs-' + who; d.setAttribute('aria-hidden', 'true');
    d.style.top = Math.min(Math.max(80, b.top + 8), Math.max(80, root.innerHeight - 126)) + 'px'; d.style.left = Math.max(8, b.right - 252) + 'px';
    d.innerHTML = (who === 'kuro' ? sceneKuro() : sceneFixbot()) + '<div class="cs-cap">' + text + '</div>';
    document.body.appendChild(d);
    setTimeout(function () { d.remove(); busy = false; }, ms || 3600);
    return true;
  }
  root.addEventListener('kl:runner', function (e) {
    var lab = e.detail && e.detail.lab; if (!lab) return; var id = lab.id; if (seen[id]) return; seen[id] = 1;
    setTimeout(function () { var r = run(); if (r && r.lab && r.lab.id === id) moment('kuro', 'Something broke.', 3600); }, 900);
  });
  root.addEventListener('kl:result', function (e) {
    var r = e.detail && e.detail.run, res = e.detail && e.detail.res; if (!r || !res || !res.ok) return;
    if (!r.cs) r.cs = {}; if (r.cs.fixed) return; r.cs.fixed = 1;
    setTimeout(function () { moment('fixbot', 'Fixed.', 3600); }, 500);
  });
  root.addEventListener('kl:page', function () { document.querySelectorAll('.cs-moment').forEach(function (x) { x.remove(); }); busy = false; });

  // ── Shelly on the home page, and in empty states ──
  function twoCols() { var g = document.querySelector('#page-home .hero-grid'); return !!g && getComputedStyle(g).gridTemplateColumns.split(' ').length > 1; }
  function home() {
    var t = document.querySelector('#page-home .hero-terminal'); if (!t) return;
    var cur = $('csHome'), inTerm = twoCols();
    if (!on()) { if (cur) cur.remove(); return; }
    if (cur && cur.classList.contains('cs-in') === inTerm) return;
    if (cur) cur.remove();
    var d = document.createElement('div'); d.id = 'csHome'; d.className = 'cs-home' + (inTerm ? ' cs-in' : ''); d.setAttribute('aria-hidden', 'true');
    d.innerHTML = '<div class="cs-ground"></div><div class="cs-roam">' + shelly('cs-shelly') + '</div>';
    if (inTerm) t.appendChild(d); else t.parentNode.insertBefore(d, t.nextSibling);
  }
  var rz; root.addEventListener('resize', function () { clearTimeout(rz); rz = setTimeout(home, 250); });
  function syncHome() { home(); }
  root.addEventListener('kl:page', function (e) { if (e.detail && e.detail.name === 'home') setTimeout(home, 80); });
  root.addEventListener('kl:cast', syncHome);
  document.addEventListener('DOMContentLoaded', function () { setTimeout(home, 300); });
  if (document.readyState !== 'loading') setTimeout(home, 300);
  function empty(msg) {
    return '<div class="cs-empty" role="status">' + shelly('cs-shelly cs-sm') + '<div><b>' + msg + '</b><br><span>Shelly looked everywhere. Try another filter.</span></div></div>';
  }

  // ── Settings row: Characters On/Off ──
  if (KL.route) KL.route('settings', function () {
    setTimeout(function () {
      var host = $('setTheme'); if (!host || $('csSet')) return; var card = host.closest('.u3-card') || host.parentNode;
      var d = document.createElement('div'); d.id = 'csSet';
      function draw() { var o = on(); d.innerHTML = '<div class="u3-eyebrow" style="margin-top:12px">Characters</div><div class="seg" role="group" aria-label="Characters">' +
        '<button type="button" data-cs="on" aria-pressed="' + o + '">On</button><button type="button" data-cs="off" aria-pressed="' + !o + '">Off</button></div>' +
        '<p class="cs-note">Fixbot (coach), Kuro and Shelly. Learn mode only; never in Exam mode.</p>'; }
      draw(); card.appendChild(d);
      d.onclick = function (e) { var b = e.target.closest('[data-cs]'); if (!b) return; set(b.dataset.cs === 'on'); draw(); };
    }, 80);
  });

  KL.cast = { on: on, set: set, fixbot: fixbot, shelly: shelly, moment: moment, empty: empty, FACE: FACE, scenes: { kuro: sceneKuro, fixbot: sceneFixbot } };
})(typeof window !== 'undefined' ? window : this);

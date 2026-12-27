/* Maps page: a security map in the style of a "vulnerable by design" playground (spot the flaw in each place an attacker looks), and a concept map of Kubernetes objects.
   Nothing here touches a cluster. Progress (which flaws you spotted) is stored on this device only. */
(function () {
  'use strict';
  var KL = window.KL, M = KL.maps, KEY = 'kubebreak:maps', S = { tab: 'sec', sec: null, node: null, grp: 'all', picked: {} };
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function load() { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } }
  function save(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) { /* ignore */ } }
  function root() { return document.getElementById('mapsRoot'); }
  function labsFor(re) { var r = new RegExp(re, 'i'); return (KL.Labs && KL.Labs.list || []).filter(function (l) { return r.test(l.id + ' ' + l.title); }).slice(0, 5); }
  function labList(re) {
    var ls = labsFor(re); if (!ls.length) return '<p class="pro-note">No lab matches yet.</p>';
    return '<ul class="mp-labs">' + ls.map(function (l) { return '<li><a href="#lab/' + esc(l.id) + '">' + esc(l.num + ' · ' + l.title) + '</a></li>'; }).join('') + '</ul>';
  }
  function shuffle(a) { a = a.slice(); for (var i = a.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; } return a; }
  function tabs() { return '<div class="dr-tabs" role="tablist"><button type="button" role="tab" data-tab="sec" class="' + (S.tab === 'sec' ? 'on' : '') + '" aria-selected="' + (S.tab === 'sec') + '">🛡️ Security map</button><button type="button" role="tab" data-tab="con" class="' + (S.tab === 'con' ? 'on' : '') + '" aria-selected="' + (S.tab === 'con') + '">🗺️ Concept map</button></div>'; }

  // ── security map ──
  function secHtml() {
    var d = load(), done = d.spot || {}, n = Object.keys(done).filter(function (k) { return done[k]; }).length, zones = [];
    M.SEC.forEach(function (c) { if (zones.indexOf(c.zone) < 0) zones.push(c.zone); });
    var h = '<p class="section-desc">Twelve places an attacker looks. Pick one, read the configuration, and spot what is wrong. Nothing here is a real cluster: it is reading practice, the same skill you use before you fix anything. <b>' + n + ' of ' + M.SEC.length + ' spotted.</b></p>';
    zones.forEach(function (z) {
      h += '<h3 class="mp-zone">' + esc(z) + '</h3><div class="mp-grid">' + M.SEC.filter(function (c) { return c.zone === z; }).map(function (c) {
        return '<button type="button" class="mp-card' + (S.sec === c.id ? ' on' : '') + (done[c.id] ? ' done' : '') + '" data-id="' + c.id + '" aria-pressed="' + (S.sec === c.id) + '"><b>' + esc(c.name) + '</b><span>' + (done[c.id] ? '✓ spotted' : 'not yet') + '</span></button>'; }).join('') + '</div>';
    });
    return h + '<div id="mpDetail" class="mp-detail" role="region" aria-live="polite" aria-label="Detail">' + (S.sec ? secDetail(M.SEC.filter(function (c) { return c.id === S.sec; })[0]) : '<p class="pro-note">Choose a place above.</p>') + '</div>';
  }
  function secDetail(c) {
    var order = S.picked[c.id] || (S.picked[c.id] = { opts: shuffle(c.opts.map(function (t, i) { return { t: t, i: i }; })), got: null });
    var h = '<h3>' + esc(c.name) + '</h3><p>' + esc(c.risk) + '</p><p class="pro-note">What is wrong here?</p><pre class="mp-pre">' + esc(c.flaw) + '</pre><div class="mp-opts" role="group" aria-label="Choose the flaw">';
    order.opts.forEach(function (o) { var st = order.got === null ? '' : (o.i === c.ok ? ' good' : (order.got === o.i ? ' bad' : '')); h += '<button type="button" class="mp-opt' + st + '" data-i="' + o.i + '"' + (order.got !== null ? ' disabled' : '') + '>' + esc(o.t) + '</button>'; });
    h += '</div>';
    if (order.got !== null) h += '<div class="mp-fix"><p><b>' + (order.got === c.ok ? 'Spotted.' : 'Not that one.') + '</b> ' + esc(c.opts[c.ok]) + '</p><p><b>Hardening</b></p><ul>' + c.fix.map(function (f) { return '<li>' + esc(f) + '</li>'; }).join('') + '</ul><p><b>Practise it</b></p>' + labList(c.re) + '<p><a href="' + esc(c.doc[1]) + '" target="_blank" rel="noopener noreferrer">Docs: ' + esc(c.doc[0]) + '</a></p><button type="button" class="btn-secondary" id="mpAgain">Try again</button></div>';
    return h;
  }
  function bindSec() {
    Array.prototype.forEach.call(document.querySelectorAll('.mp-card'), function (b) { b.onclick = function () { S.sec = b.dataset.id; delete S.picked[S.sec]; draw(); var dt = document.getElementById('mpDetail'); if (dt) { try { dt.scrollIntoView({ block: 'nearest' }); } catch (e) { /* ignore */ } } }; });
    Array.prototype.forEach.call(document.querySelectorAll('.mp-opt'), function (b) { b.onclick = function () { var c = M.SEC.filter(function (x) { return x.id === S.sec; })[0], i = +b.dataset.i; S.picked[c.id].got = i; if (i === c.ok) { var d = load(); d.spot = d.spot || {}; d.spot[c.id] = 1; save(d); } draw(); var f = document.querySelector('.mp-fix'); if (f) { try { f.scrollIntoView({ block: 'nearest' }); } catch (e) { /* ignore */ } } }; });
    var a = document.getElementById('mpAgain'); if (a) a.onclick = function () { delete S.picked[S.sec]; draw(); };
  }

  // ── concept map ──
  var GN = { all: 'All', w: 'Workloads', n: 'Networking', s: 'Storage and config', i: 'Identity', c: 'Cluster' };
  function related(id) { var r = { out: [], inn: [] }; M.EDGES.forEach(function (e) { if (e[0] === id) r.out.push(e); if (e[2] === id) r.inn.push(e); }); return r; }
  function conHtml() {
    var rel = S.node ? related(S.node) : null, near = {}; if (rel) { near[S.node] = 1; rel.out.forEach(function (e) { near[e[2]] = 1; }); rel.inn.forEach(function (e) { near[e[0]] = 1; }); }
    var byId = {}; M.NODES.forEach(function (n) { byId[n.id] = n; });
    var h = '<p class="section-desc">Select an object to see what creates it, what it points at, how it usually breaks, and labs that practise it. Arrows point from the object that acts to the object it acts on.</p><div class="mp-chips" role="group" aria-label="Filter by area">' + Object.keys(GN).map(function (k) { return '<button type="button" class="gl-cat' + (S.grp === k ? ' on' : '') + '" data-g="' + k + '" aria-pressed="' + (S.grp === k) + '">' + GN[k] + '</button>'; }).join('') + '</div>';
    h += '<div class="mp-svgwrap"><svg class="mp-svg" viewBox="0 0 960 460" role="group" aria-label="Kubernetes concept map" focusable="false"><defs><marker id="mpA" viewBox="0 0 10 10" refX="9" refY="5" markerUnits="userSpaceOnUse" markerWidth="9" markerHeight="9" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" class="mp-arrow"/></marker></defs>';
    M.EDGES.forEach(function (e) { var a = byId[e[0]], b = byId[e[2]], x1 = a.x + 75, y1 = a.y + 18, x2 = b.x + 75, y2 = b.y + 18, dx = x2 - x1, dy = y2 - y1, l = Math.sqrt(dx * dx + dy * dy) || 1, k = 22; var sx = x1, sy = y1, tx = x2, ty = y2;
      // start and end on the box edges
      function clip(nx, ny, ox, oy) { var ddx = ox - nx, ddy = oy - ny, sc = Math.min(75 / Math.abs(ddx || 1e-6), 18 / Math.abs(ddy || 1e-6)); return [nx + ddx * sc, ny + ddy * sc]; }
      var p1 = clip(x1, y1, x2, y2), p2 = clip(x2, y2, x1, y1); sx = p1[0]; sy = p1[1]; tx = p2[0]; ty = p2[1]; void dx; void dy; void l; void k;
      var on = rel && (e[0] === S.node || e[2] === S.node); h += '<line x1="' + sx.toFixed(1) + '" y1="' + sy.toFixed(1) + '" x2="' + tx.toFixed(1) + '" y2="' + ty.toFixed(1) + '" class="mp-edge' + (on ? ' on' : (rel ? ' dim' : '')) + '" marker-end="url(#mpA)"/>'; });
    M.NODES.forEach(function (n) {
      var dim = (S.grp !== 'all' && n.g !== S.grp) || (rel && !near[n.id]);
      h += '<g class="mp-node g-' + n.g + (S.node === n.id ? ' sel' : '') + (dim ? ' dim' : '') + '" tabindex="0" role="button" aria-label="' + esc(n.id) + '" aria-pressed="' + (S.node === n.id) + '" data-id="' + esc(n.id) + '"><rect x="' + n.x + '" y="' + n.y + '" width="150" height="36" rx="8"/><text x="' + (n.x + 75) + '" y="' + (n.y + 23) + '" text-anchor="middle">' + esc(n.id) + '</text></g>'; });
    h += '</svg></div><div id="mpDetail" class="mp-detail" role="region" aria-live="polite" aria-label="Detail">';
    if (!S.node) h += '<p class="pro-note">Choose an object on the map.</p>';
    else { var n = byId[S.node], r = rel; h += '<h3>' + esc(n.id) + '</h3><p>' + esc(n.what) + '</p><p><b>How it usually breaks:</b> ' + esc(n.breaks) + '</p>';
      if (r.inn.length) h += '<p><b>Comes from or is used by</b></p><ul>' + r.inn.map(function (e) { return '<li><button type="button" class="mp-link" data-id="' + esc(e[0]) + '">' + esc(e[0]) + '</button> ' + esc(e[1]) + ' ' + esc(n.id) + '</li>'; }).join('') + '</ul>';
      if (r.out.length) h += '<p><b>Acts on</b></p><ul>' + r.out.map(function (e) { return '<li>' + esc(n.id) + ' ' + esc(e[1]) + ' <button type="button" class="mp-link" data-id="' + esc(e[2]) + '">' + esc(e[2]) + '</button></li>'; }).join('') + '</ul>';
      h += '<p><b>Practise it</b></p>' + labList(n.re) + '<p><a href="' + esc(n.doc) + '" target="_blank" rel="noopener noreferrer">Docs: ' + esc(n.id) + '</a></p>'; }
    return h + '</div>';
  }
  function bindCon() {
    Array.prototype.forEach.call(document.querySelectorAll('.mp-node'), function (g) { function pick() { S.node = S.node === g.dataset.id ? null : g.dataset.id; draw(); var s = document.querySelector('.mp-node[data-id="' + S.node + '"]') || document.querySelector('.mp-node[data-id="' + g.dataset.id + '"]'); if (s) s.focus(); } g.onclick = pick; g.onkeydown = function (e) { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); pick(); } }; });
    Array.prototype.forEach.call(document.querySelectorAll('.mp-link'), function (b) { b.onclick = function () { S.node = b.dataset.id; draw(); }; });
    Array.prototype.forEach.call(document.querySelectorAll('.mp-chips button'), function (b) { b.onclick = function () { S.grp = b.dataset.g; draw(); var on = document.querySelector('.mp-chips .on'); if (on) on.focus(); }; });
  }
  function draw() {
    var el = root(); if (!el) return;
    el.innerHTML = '<div class="section-header"><div class="section-tag">Maps</div><h2 class="section-title">' + (S.tab === 'sec' ? 'Security map' : 'Concept map') + '</h2></div>' + tabs() + (S.tab === 'sec' ? secHtml() : conHtml());
    Array.prototype.forEach.call(el.querySelectorAll('.dr-tabs button'), function (b) { b.onclick = function () { S.tab = b.dataset.tab; draw(); }; });
    if (S.tab === 'sec') bindSec(); else bindCon();
  }
  KL.route('maps', function (rest) { if (rest === 'concept') S.tab = 'con'; else if (rest === 'security') S.tab = 'sec'; draw(); });
  KL.mapsPage = { draw: draw, state: S };
})();

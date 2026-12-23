/* Live cluster extras for the lab screen, plus XP, the Kubo coach and colour packs.
   Diagram: a pulse on failing pods, OOM pop,
   the reason each node was rejected for a Pending pod, service traffic lines (with near-miss label hints),
   a packet trail for exec+wget/curl tests, and a "cluster healthy" sweep.
   Everything is drawn from the simulator state already in the browser. Movement uses transform and opacity only and is dropped under
   prefers-reduced-motion or html[data-motion=off]; the same facts are always available as text. Nothing here changes the cluster or any check. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function $(i) { return document.getElementById(i); }
  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
  function reduced() { return document.documentElement.getAttribute('data-motion') === 'off' || (window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches); }
  function run() { return KL.runner && KL.runner.cur && KL.runner.cur(); }
  function ls(k, v) { try { if (v === undefined) return localStorage.getItem(k); if (v === null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch (e) { /* storage may be blocked */ } return null; }
  function U() { return (KL.Sim && KL.Sim.util) || {}; }
  function st(r) { return r.l2 || (r.l2 = { seen: {}, first: true, sig: '', healthy: false, tips: {}, fails: 0, anims: [] }); }
  function cls(el, c, ms) { if (!el) return; el.classList.add(c); setTimeout(function () { el.classList.remove(c); }, ms); }

  // ── 1. diagram extras ──
  function podFx(r, root) {
    root.querySelectorAll('.dia-pod[data-k]').forEach(function (el) {
      var oom = /OOMKilled/.test(el.dataset.st || '');
      if (oom && !el.classList.contains('l2-oom')) { el.classList.add('l2-oom'); cls(el, 'l2-oompop', 700); } else if (!oom) el.classList.remove('l2-oom');
    });
  }
  function rel(root, el) { var a = el.getBoundingClientRect(), b = root.getBoundingClientRect(); return { x: a.left - b.left + root.scrollLeft, y: a.top - b.top + root.scrollTop, w: a.width, h: a.height }; }
  function layer(root) {
    var L = root.querySelector('.l2-layer'); if (!L) { L = document.createElement('div'); L.className = 'l2-layer'; L.setAttribute('aria-hidden', 'true'); root.appendChild(L); }
    return L;
  }
  // a dot that travels between two elements; kind: ok | blocked (used for the exec + wget/curl packet trail)
  function fly(root, from, to, kind, done) {
    if (reduced() || !from || !to || !from.getBoundingClientRect || !root.animate) { if (done) done(); return; }
    var L = layer(root), a = rel(root, from), b = rel(root, to), d = document.createElement('i'); d.className = 'l2-fly ' + kind;
    var x1 = a.x + a.w / 2, y1 = a.y + a.h / 2, x2 = b.x + b.w / 2, y2 = b.y + b.h / 2, cut = kind === 'blocked' ? 0.62 : 1;
    var xe = x1 + (x2 - x1) * cut, ye = y1 + (y2 - y1) * cut;
    L.appendChild(d);
    var an = d.animate([{ transform: 'translate(' + x1 + 'px,' + y1 + 'px) scale(.6)', opacity: 0 }, { transform: 'translate(' + (x1 + (xe - x1) * 0.15) + 'px,' + (y1 + (ye - y1) * 0.15) + 'px) scale(1)', opacity: 1, offset: 0.15 }, { transform: 'translate(' + xe + 'px,' + ye + 'px) scale(1)', opacity: 1, offset: 0.9 }, { transform: 'translate(' + xe + 'px,' + ye + 'px) scale(.4)', opacity: 0 }], { duration: 850, easing: 'ease-in-out', fill: 'forwards' });
    an.onfinish = function () {
      d.remove();
      if (kind === 'blocked') { var x = document.createElement('b'); x.className = 'l2-x'; x.textContent = '✕'; x.style.transform = 'translate(' + xe + 'px,' + ye + 'px)'; L.appendChild(x); setTimeout(function () { x.remove(); }, 1100); }
      else if (kind === 'ok') cls(to, 'l2-hit', 700);
      if (done) done();
    };
  }
  var SHORT = { name: 'pinned', sched: 'cordoned', sel: 'selector', taint: 'taint', cpu: 'cpu', mem: 'memory', anti: 'anti-affinity' };
  function sched(r, root) {
    var s = r.sim, pend = null;
    try { pend = s.list('Pod').filter(function (p) { return !/^kube-/.test(p.metadata.namespace) && !p.spec.nodeName && !p.metadata.deletionTimestamp && p.status.phase === 'Pending'; })[0]; } catch (e) { pend = null; }
    var ex = null; if (pend && KL.proExplain && KL.proExplain.sched) { try { ex = KL.proExplain.sched(s, pend); } catch (e) { ex = null; } }
    root.querySelectorAll('.dia-node').forEach(function (n) {
      var h = n.querySelector('.dia-nh[data-node]'), tag = n.querySelector('.l2-rej'); if (!h) return;
      var row = ex && ex.rows.filter(function (x) { return x.name === h.getAttribute('data-node'); })[0];
      if (row && !row.pass && row.first) {
        var t = '✕ ' + (SHORT[row.firstKey] || 'rejected');
        if (!tag) { tag = document.createElement('span'); tag.className = 'l2-rej'; n.insertBefore(tag, n.querySelector('.dia-pods')); }
        if (tag.textContent !== t) tag.textContent = t;
        tag.title = pend.metadata.name + ' cannot go here: ' + row.first.msg; tag.setAttribute('aria-label', pend.metadata.name + ' cannot go here: ' + row.first.msg);
      } else if (tag) tag.remove();
    });
  }
  function matchPart(sel, labels) { var ks = Object.keys(sel), hit = 0, miss = '', keyDiff = false; ks.forEach(function (k) { if (labels[k] === sel[k]) hit++; else if (k in labels) { keyDiff = true; if (!miss) miss = k + '=' + sel[k] + ' (pod has ' + k + '=' + labels[k] + ')'; } else if (!miss) miss = k + '=' + sel[k] + ' (pod has no ' + k + ')'; }); return { hit: hit, total: ks.length, miss: miss, near: (hit > 0 && hit < ks.length) || keyDiff }; }
  function lines(r, root) {
    var s = r.sim, L = layer(root), segs = [], dots = [], stubs = [];
    root.querySelectorAll('.dia-svc[data-svc]').forEach(function (b) {
      var key = b.getAttribute('data-svc'), p = key.split('/'), svc = s.get('Service', p[0], p[1]); if (!svc || !svc.spec || svc.spec.type === 'ExternalName') return;
      var sel = svc.spec.selector; if (!sel || !Object.keys(sel).length) return;
      var eps = []; try { eps = s.endpointsFor(svc); } catch (e) { eps = []; }
      var a = rel(root, b), x1 = a.x + a.w / 2, y1 = a.y + a.h;
      eps.forEach(function (pod) { var el = root.querySelector('.dia-pod[data-k="' + p[0] + '/' + pod.metadata.name + '"]'); if (!el) return; var q = rel(root, el); segs.push({ x1: x1, y1: y1, x2: q.x + q.w / 2, y2: q.y, c: 'ok' }); });
      if (!eps.length) {
        var near = 0, why = '';
        s.list('Pod', p[0]).forEach(function (pod) { if (near >= 2) return; var m = matchPart(sel, pod.metadata.labels || {}); if (m.near) { var el = root.querySelector('.dia-pod[data-k="' + p[0] + '/' + pod.metadata.name + '"]'); if (!el) return; var q = rel(root, el); near++; why = why || (pod.metadata.name + ' almost matches: ' + m.miss); segs.push({ x1: x1, y1: y1, x2: q.x + q.w / 2, y2: q.y, c: 'near', t: m.miss }); } });
        stubs.push({ x: x1, y: y1, t: key.split('/')[1] + ' has no endpoints' + (why ? '. ' + why : '') });
      }
    });
    var sig = segs.map(function (g) { return [g.c, Math.round(g.x1), Math.round(g.y1), Math.round(g.x2), Math.round(g.y2)].join(','); }).join('|') + '#' + stubs.map(function (g) { return Math.round(g.x) + ',' + Math.round(g.y); }).join('|') + '#' + root.scrollWidth + 'x' + root.scrollHeight + (reduced() ? 'r' : '');
    var S = st(r); if (S.sig === sig && L.firstChild) return; S.sig = sig;
    var svg = '<svg class="l2-svg" width="' + root.scrollWidth + '" height="' + root.scrollHeight + '" focusable="false">';
    segs.slice(0, 40).forEach(function (g) { var dy = Math.max(14, (g.y2 - g.y1) / 2); svg += '<path class="l2-ln ' + g.c + '" d="M' + g.x1 + ' ' + g.y1 + ' C' + g.x1 + ' ' + (g.y1 + dy) + ' ' + g.x2 + ' ' + (g.y2 - dy) + ' ' + g.x2 + ' ' + g.y2 + '"><title>' + esc(g.c === 'ok' ? 'traffic reaches this pod through the selector' : 'near miss: ' + g.t) + '</title></path>'; });
    stubs.forEach(function (g) { svg += '<path class="l2-ln stub" d="M' + g.x + ' ' + g.y + ' v18"><title>' + esc(g.t) + '</title></path><text class="l2-stubx" x="' + (g.x - 4) + '" y="' + (g.y + 30) + '">✕</text>'; });
    L.innerHTML = svg + '</svg>';
    S.anims.forEach(function (a) { try { a.cancel(); } catch (e) { /* gone */ } }); S.anims = [];
    if (reduced() || !root.animate) return;
    segs.filter(function (g) { return g.c === 'ok'; }).slice(0, 24).forEach(function (g, i) {
      var d = document.createElement('i'); d.className = 'l2-pk'; L.appendChild(d);
      S.anims.push(d.animate([{ transform: 'translate(' + g.x1 + 'px,' + g.y1 + 'px)', opacity: 0 }, { opacity: 1, offset: 0.2 }, { opacity: 1, offset: 0.8 }, { transform: 'translate(' + g.x2 + 'px,' + g.y2 + 'px)', opacity: 0 }], { duration: 1700, delay: (i % 6) * 260, iterations: Infinity, easing: 'ease-in-out' }));
    });
  }
  function refresh() {
    var r = run(), root = $('lrDia'); if (!r || !r.sim || !root || !root.offsetParent || !root.querySelector('.dia-nodes')) return;
    var S = st(r);
    try { podFx(r, root); sched(r, root); lines(r, root); } catch (e) { /* the diagram keeps working without extras */ }
    S.first = false;
  }
  setInterval(refresh, 1300);
  window.addEventListener('resize', function () { var r = run(); if (r && r.l2) r.l2.sig = ''; setTimeout(refresh, 120); });
  window.addEventListener('kl:runner', function () { var r = run(); if (r) r.l2 = null; [250, 900, 1800].forEach(function (ms) { setTimeout(refresh, ms); }) });

  // ── 2. healthy sweep + tick ripple ──
  window.addEventListener('kl:result', function (e) {
    var r = e.detail && e.detail.run, res = e.detail && e.detail.res; if (!r) return; var S = st(r), root = $('lrDia');
    if (!(res && res.ok)) { S.healthy = false; return; }
    if (S.healthy || !root) return; S.healthy = true; if (reduced()) return;
    root.classList.add('l2-healthy'); setTimeout(function () { root.classList.remove('l2-healthy'); }, 1800);
    var b = document.createElement('div'); b.className = 'l2-okchip'; b.setAttribute('aria-hidden', 'true'); b.textContent = '✓ Cluster healthy'; root.appendChild(b); setTimeout(function () { b.remove(); }, 3200);
    root.querySelectorAll('.dia-pod.st-ok').forEach(function (el, i) { if (i < 24) { el.style.animationDelay = (i * 60) + 'ms'; cls(el, 'l2-glow', 900 + i * 60); } });
  });

  // ── 3. packet trail (exec + wget/curl/nc) ──
  var KINDRE = /^(po|pod|pods)$/;
  function trailFor(line, res) {
    var r = run(); if (!r || r.mode === 'real') return; var root = $('lrDia'); if (!root || !root.offsetParent) return;
    var m = /^\s*(?:kubectl|k)\s+exec\s+(.*?)\s+--\s+(.*)$/.exec(line); if (!m) return;
    var pre = m[1].split(/\s+/).filter(function (x) { return x && x[0] !== '-'; }), inner = m[2].split(/\s+/);
    if (!/^(wget|curl|nc|ping)$/.test(inner[0])) return;
    var nsM = /(?:-n|--namespace)[ =](\S+)/.exec(line), ns = nsM ? nsM[1] : r.sim.ctxNs, podName = pre[pre.length - 1].replace(/^pods?\//, '');
    var host = ''; inner.slice(1).forEach(function (x) { if (x[0] !== '-' && !/^\d+$/.test(x)) host = x; });
    host = host.replace(/^https?:\/\//, '').replace(/[\/].*$/, '').replace(/:\d+$/, ''); if (!host) return;
    var src = root.querySelector('.dia-pod[data-k="' + ns + '/' + podName + '"]'), dst = null, first = host.split('.')[0];
    var svcEl = root.querySelector('.dia-svc[data-svc="' + (host.split('.')[1] && /^[a-z0-9-]+$/.test(host.split('.')[1]) && host.split('.')[1] !== 'svc' ? host.split('.')[1] : ns) + '/' + first + '"]') || root.querySelector('.dia-svc[data-svc="' + ns + '/' + first + '"]');
    if (svcEl) dst = svcEl; else { r.sim.list('Pod').forEach(function (p) { if (!dst && p.status && p.status.podIP === host) dst = root.querySelector('.dia-pod[data-k="' + p.metadata.namespace + '/' + p.metadata.name + '"]'); }); }
    if (!src || !dst) return;
    var out = (res.stdout || '') + ' ' + (res.stderr || ''), blocked = res.code !== 0 || /timed out|refused|bad address|can't connect|unreachable|could not resolve|failed/i.test(out);
    fly(root, src, dst, blocked ? 'blocked' : 'ok');
  }
  window.addEventListener('kl:cmd', function (e) {
    var d = e.detail || {}, line = d.line || '', res = d.res || {};
    setTimeout(function () { refresh(); trailFor(line, res); }, 80);
  });

  // ── 4. XP and level ──
  function xpNow() { var n = 0; try { (KL.Labs && KL.Labs.list || []).forEach(function (l) { if (!l.variantOf && KL.store.labDone(l.id)) n++; }); } catch (e) { /* ignore */ } var sk = 0; try { sk = Math.min(30, KL.store.streak() || 0); } catch (e) { /* ignore */ } return { labs: n, xp: n * 20 + sk * 5 }; }
  function lvlOf(xp) { var l = Math.floor(Math.sqrt(xp / 40)) + 1; return { lvl: l, from: 40 * (l - 1) * (l - 1), to: 40 * l * l }; }
  function xpChip() {
    var b = $('themeBtn'); if (!b || !b.parentNode) return; var x = xpNow(), v = lvlOf(x.xp), c = $('l2Xp');
    if (!c) { c = document.createElement('a'); c.id = 'l2Xp'; c.className = 'l2-xp'; c.href = '#progress'; b.parentNode.insertBefore(c, b); }
    var pct = Math.max(0, Math.min(1, (x.xp - v.from) / (v.to - v.from)));
    c.innerHTML = '<b>Lv ' + v.lvl + '</b><span class="l2-xpb" aria-hidden="true"><i style="transform:scaleX(' + pct.toFixed(3) + ')"></i></span>';
    c.setAttribute('aria-label', 'Lv ' + v.lvl + ', level ' + v.lvl + ', ' + x.xp + ' XP, ' + (v.to - x.xp) + ' to the next level. Open your progress.');
    c.title = x.xp + ' XP: 20 per lab fixed, plus 5 per streak day (up to 30). It is a simple count of practice, not a skill score.';
    return v.lvl;
  }
  function levelUp(l) {
    if (document.querySelector('.l2-lvl')) return;
    var d = document.createElement('div'); d.className = 'l2-lvl'; d.setAttribute('role', 'status');
    var p = ''; if (!reduced()) for (var i = 0; i < 14; i++) { var a = (i / 14) * 6.283; p += '<i style="--dx:' + Math.round(Math.cos(a) * 70) + 'px;--dy:' + Math.round(Math.sin(a) * 70) + 'px;--c:' + (i % 3) + '"></i>'; }
    d.innerHTML = '<div class="l2-lvl-p" aria-hidden="true">' + p + '</div><b>Level ' + l + '</b><span>Keep going. Every fixed lab adds XP.</span><button type="button" aria-label="Dismiss">✕</button>';
    document.body.appendChild(d); var x = function () { d.remove(); }; d.querySelector('button').onclick = x; setTimeout(x, 5200);
  }
  function xpCheck() { var l = xpChip(); if (!l) return; var old = parseInt(ls('kubebreak:lvl') || '0', 10); ls('kubebreak:lvl', String(l)); if (old && l > old) levelUp(l); }
  window.addEventListener('kl:labdone', function () { setTimeout(xpCheck, 700); });
  window.addEventListener('kl:page', function () { setTimeout(xpChip, 100); });
  setTimeout(xpCheck, 400);

  // ── 5. Kubo, the optional coach ──
  var FACE = { idle: 'M20 38 q8 6 16 0', happy: 'M18 36 q10 12 20 0', think: 'M22 40 h12', oops: 'M20 42 q8 -6 16 0' };
  function kuboOn() { return ls('kubebreak:kubo') !== 'off'; }
  function kuboSvg() { return '<svg viewBox="0 0 56 60" width="52" height="56" aria-hidden="true" focusable="false"><line x1="28" y1="6" x2="28" y2="13" stroke="#5eead4" stroke-width="2"/><circle cx="28" cy="5" r="3.5" fill="#fbbf24" class="l2-kb-ant"/><rect x="6" y="13" width="44" height="38" rx="14" fill="#0f766e" stroke="#5eead4" stroke-width="2"/><g class="l2-kb-eyes"><circle cx="20" cy="29" r="4.2" fill="#f0fdfa"/><circle cx="36" cy="29" r="4.2" fill="#f0fdfa"/><circle cx="21" cy="29.5" r="1.8" fill="#042f2e"/><circle cx="37" cy="29.5" r="1.8" fill="#042f2e"/></g><path class="l2-kb-m" d="' + FACE.idle + '" stroke="#f0fdfa" stroke-width="2.4" fill="none" stroke-linecap="round"/><rect x="14" y="51" width="9" height="6" rx="3" fill="#0f766e"/><rect x="33" y="51" width="9" height="6" rx="3" fill="#0f766e"/></svg>'; }
  function kuboEl() {
    var k = $('l2Kubo'); if (k) return k;
    k = document.createElement('div'); k.id = 'l2Kubo'; k.className = 'l2-kubo'; k.dataset.mood = 'idle';
    k.innerHTML = '<div class="l2-kb-bub" id="l2Kb" role="status" aria-live="polite" hidden></div><button type="button" class="l2-kb-btn" id="l2KbBtn" aria-label="Kubo, your coach. Press to hear the last tip.">' + kuboSvg() + '</button><button type="button" class="l2-kb-hide" id="l2KbHide" aria-label="Hide Kubo" title="Hide Kubo">✕</button>';
    document.body.appendChild(k);
    k.querySelector('#l2KbBtn').onclick = function () { var r = run(); say(r && r.l2 && r.l2.lastTip || 'Tip: get, describe, then change one thing at a time.', 'idle'); };
    k.querySelector('#l2KbHide').onclick = function () { ls('kubebreak:kubo', 'off'); syncKubo(); var c = $('l2KuboOn'); if (c) c.checked = false; };
    return k;
  }
  function mood(m, ms) { var k = $('l2Kubo'); if (!k) return; k.dataset.mood = m; var p = k.querySelector('.l2-kb-m'); if (p) p.setAttribute('d', FACE[m] || FACE.idle); clearTimeout(mood.t); if (m !== 'idle') mood.t = setTimeout(function () { mood('idle'); }, ms || 4200); }
  function say(text, m) { var r = run(); if (!kuboOn() || !r || r.mode !== 'learn') return; var k = kuboEl(), b = $('l2Kb'); if (r.l2) r.l2.lastTip = text; b.hidden = false; k.classList.add('talk'); b.textContent = text; mood(m || 'idle'); clearTimeout(say.t); say.t = setTimeout(function () { b.hidden = true; k.classList.remove('talk'); }, 9000); }
  function syncKubo() { var r = run(), k = $('l2Kubo'), on = kuboOn() && r && r.mode === 'learn' && $('labRunner') && $('labRunner').offsetParent; if (on) kuboEl(); else if (k) k.remove(); }
  function tipOnce(key, text, m) { var r = run(); if (!r) return; var S = st(r); if (S.tips[key]) return; S.tips[key] = 1; say(text, m); }
  function idleArm() { clearTimeout(idleArm.t); idleArm.t = setTimeout(function () { var r = run(); if (r && r.mode === 'learn' && $('labRunner') && $('labRunner').offsetParent) tipOnce('idle' + Math.floor(Date.now() / 240000), 'Stuck? Take it in order: get, describe, read the Events, change one thing, then Check.', 'think'); }, 90000); }
  window.addEventListener('kl:runner', function () { setTimeout(function () { syncKubo(); toolsToggle(); idleArm(); }, 500); });
  window.addEventListener('kl:page', function (e) { if (e.detail && e.detail.name !== 'lab') { var k = $('l2Kubo'); if (k) k.remove(); clearTimeout(idleArm.t); } });
  window.addEventListener('kl:cmd', function (e) {
    idleArm(); var d = e.detail || {}, res = d.res || {}, out = (res.stdout || '') + '\n' + (res.stderr || '');
    if (/CrashLoopBackOff/.test(out)) tipOnce('crash', 'CrashLoopBackOff: the container keeps dying. Logs of the previous run (--previous) usually say why.', 'think');
    else if (/ImagePullBackOff|ErrImagePull/.test(out)) tipOnce('pull', 'Image pull problem: describe the pod and read the Events at the bottom for the exact reason.', 'think');
    else if (/\bPending\b/.test(out) && /get pods?|get po\b/.test(d.line || '')) tipOnce('pend', 'A Pending pod has not been placed yet. Describe it: the scheduler writes the reason in Events.', 'think');
    else if (res.code && /forbidden/i.test(res.stderr || '')) tipOnce('forb', 'Forbidden means RBAC. Try: kubectl auth can-i <verb> <resource> and look at the Role and RoleBinding.', 'oops');
    else if (res.code && /not ?found/i.test(res.stderr || '')) tipOnce('nf', 'Not found. Check the namespace (-n) or list the kind with -A to see where it lives.', 'oops');
    else if (res.code && /unknown field|error validating|invalid/i.test(res.stderr || '')) tipOnce('inv', 'The manifest was rejected. kubectl explain <kind>.<field> shows the valid fields and types.', 'oops');
  });
  window.addEventListener('kl:check', function (e) {
    var r = e.detail && e.detail.run, res = e.detail && e.detail.res; if (!r || !res || r.mode !== 'learn') return; var S = st(r), now = res.tasks.filter(function (t) { return t.ok; }).length;
    if (res.ok) { say('All tasks pass. Open the debrief to see what the fix was really about.', 'happy'); S.fails = 0; }
    else if (S.okN != null && now > S.okN) { say('Nice, another task passes.', 'happy'); S.fails = 0; }
    else if (S.okN != null && now <= S.okN) { S.fails++; if (S.fails >= 2) say('Two checks in a row without progress. Re-read the failing line under the task, or open a hint.', 'think'); }
    S.okN = now;
  });
  function toolsToggle() {
    var p = document.querySelector('.lr-tools-panel'); if (!p || $('l2KuboOn')) return;
    var l = document.createElement('label'); l.className = 'l2-kt'; l.innerHTML = '<input type="checkbox" id="l2KuboOn"> Show Kubo, the coach';
    p.appendChild(l); var c = l.firstChild; c.checked = kuboOn(); c.onchange = function () { ls('kubebreak:kubo', c.checked ? 'on' : 'off'); syncKubo(); if (c.checked) say('Hi, I am Kubo. I only give nudges, never the answer.', 'happy'); };
  }

  // ── 6. colour packs: Terminal (dark base) and Paper (light base) ──
  var PACKS = [['dark', '', 'Dark'], ['light', '', 'Light'], ['dark', 'terminal', 'Terminal green'], ['light', 'paper', 'Paper']];
  function curPack() { var t = document.documentElement.dataset.theme || 'dark', p = document.documentElement.dataset.pack || ''; for (var i = 0; i < PACKS.length; i++) if (PACKS[i][0] === t && PACKS[i][1] === p) return i; return t === 'light' ? 1 : 0; }
  function applyPack(i) {
    var P = PACKS[i]; document.documentElement.dataset.theme = P[0]; if (P[1]) document.documentElement.dataset.pack = P[1]; else delete document.documentElement.dataset.pack;
    ls('kubebreak:theme', P[0]); ls('kubebreak:pack', P[1] || null);
    var b = $('themeBtn'); if (b) { b.setAttribute('aria-label', 'Colour theme: ' + P[2] + '. Press for the next one.'); b.title = 'Theme: ' + P[2]; b.removeAttribute('aria-pressed'); }
    document.querySelectorAll('[data-l2pack]').forEach(function (x) { x.setAttribute('aria-pressed', String(+x.dataset.l2pack === i)); });
  }
  (function initPack() {
    var p = ls('kubebreak:pack'), t = ls('kubebreak:theme') || (matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark');
    if (p) { for (var i = 0; i < PACKS.length; i++) if (PACKS[i][1] === p) { if (PACKS[i][0] === t) document.documentElement.dataset.pack = p; } }
    var b = $('themeBtn'); if (b) { b.onclick = function () { applyPack((curPack() + 1) % PACKS.length); }; applyPack(curPack()); }
  })();
  KL.route('settings', function () {
    setTimeout(function () {
      var host = $('setTheme'); if (!host || $('l2Packs')) return; var card = host.closest('.u3-card') || host.parentNode;
      var d = document.createElement('div'); d.id = 'l2Packs'; d.innerHTML = '<div class="u3-eyebrow" style="margin-top:12px">Colour pack</div><div class="seg" role="group" aria-label="Colour pack">' + PACKS.map(function (P, i) { return '<button type="button" data-l2pack="' + i + '" aria-pressed="' + (curPack() === i) + '">' + P[2] + '</button>'; }).join('') + '</div>';
      card.appendChild(d); d.onclick = function (e) { var b = e.target.closest('[data-l2pack]'); if (b) applyPack(+b.dataset.l2pack); };
    }, 60);
  });

  // ── 7. page enter and skeleton ──
  window.addEventListener('kl:page', function (e) {
    if (reduced()) return; var p = $('page-' + (e.detail && e.detail.name)); if (!p) return; p.classList.remove('l2-enter'); void p.offsetWidth; p.classList.add('l2-enter'); setTimeout(function () { p.classList.remove('l2-enter'); }, 400);
  });

  KL.live2 = { lvlOf: lvlOf, xpNow: xpNow, PACKS: PACKS, refresh: refresh, matchPart: matchPart };
})();

/* Motion pass 2: smooth Visualize scenes (DOM patching instead of redraw), three new teaching scenes, terminal feedback,
   progress/reward cues. Every cue sits on top of text that already says the same thing, and is inert under
   html[data-motion=off] or prefers-reduced-motion. Only transform/opacity/width are animated. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function $(i) { return document.getElementById(i); }
  var RM = window.matchMedia ? matchMedia('(prefers-reduced-motion: reduce)') : { matches: false };
  function off() { return document.documentElement.getAttribute('data-motion') === 'off' || RM.matches; }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }

  // ───────── 1. stage patching: scenes keep their DOM between steps, so CSS transitions actually run ─────────
  function live(a) { return Array.prototype.filter.call(a.childNodes, function (n) { return !(n.nodeType === 1 && n.classList.contains('an-gone')); }); }
  function sync(x, y) {
    var i, n; for (i = x.attributes.length - 1; i >= 0; i--) { n = x.attributes[i].name; if (!y.hasAttribute(n)) x.removeAttribute(n); }
    for (i = 0; i < y.attributes.length; i++) { n = y.attributes[i]; if (x.getAttribute(n.name) !== n.value) x.setAttribute(n.name, n.value); }
  }
  function patch(a, b, anim) {
    var ac = live(a), bc = Array.prototype.slice.call(b.childNodes), i, x, y, n;
    for (i = 0; i < bc.length; i++) {
      x = ac[i]; y = bc[i];
      if (!x) { n = y.cloneNode(true); if (anim && n.nodeType === 1 && !off()) n.classList.add('an-in'); a.appendChild(n); continue; }
      // packets are always new nodes: their travel is a two-phase move driven by the scene
      if (x.nodeType !== y.nodeType || x.nodeName !== y.nodeName || (y.nodeType === 1 && y.classList.contains('an-pkt')) || (x.nodeType === 1 && x.classList.contains('an-pkt'))) { a.replaceChild(y.cloneNode(true), x); continue; }
      if (y.nodeType === 3) { if (x.nodeValue !== y.nodeValue) x.nodeValue = y.nodeValue; continue; }
      if (y.nodeType !== 1) continue;
      sync(x, y); patch(x, y, anim);
    }
    for (i = ac.length - 1; i >= bc.length; i--) {
      x = ac[i];
      if (x.nodeType === 1 && anim && !off()) { x.classList.add('an-gone'); (function (z) { setTimeout(function () { if (z.parentNode) z.parentNode.removeChild(z); }, 240); })(x); }
      else a.removeChild(x);
    }
  }
  KL.morphStage = function (st) {
    if (!st || st.__m) return; st.__m = 1; var d = Object.getOwnPropertyDescriptor(Element.prototype, 'innerHTML');
    Object.defineProperty(st, 'innerHTML', { configurable: true, get: function () { return d.get.call(st); }, set: function (h) { var t = document.createElement('template'); t.innerHTML = h; patch(st, t.content, st.childNodes.length > 0); } });
    st.__clear = function () { d.set.call(st, ''); };
  };

  // packet helper: start at `from`, then travel to `to` (percent coordinates inside the stage)
  function packet(st, from, to, cls, txt) {
    var p = document.createElement('div'); p.className = 'an-pkt ' + (cls || ''); p.id = 'anPkt'; p.style.left = from[0] + '%'; p.style.top = from[1] + '%'; if (txt) p.textContent = txt;
    var old = st.querySelector('.an-pkt'); if (old) old.remove(); st.appendChild(p);
    requestAnimationFrame(function () { requestAnimationFrame(function () { p.style.left = to[0] + '%'; p.style.top = to[1] + '%'; }); });
  }

  // ───────── 2. new scenes ─────────
  KL.scenes = KL.scenes || {};
  // 2a. reconcile loop
  var RC = [
    { cap: 'You declare <b>desired state</b>: <code>replicas: 3</code>. Actual state is 0 pods. The two numbers disagree.', want: 3, pods: [], d: 1 },
    { cap: 'The ReplicaSet controller notices 0 ≠ 3 and creates three Pod objects. They are <b>Pending</b>: no node yet.', want: 3, pods: ['pend', 'pend', 'pend'] },
    { cap: 'The scheduler binds each pod and kubelets start the containers: <b>ContainerCreating</b>.', want: 3, pods: ['mk', 'mk', 'mk'] },
    { cap: 'All three are <b>Running</b>. Actual equals desired, so the loop goes quiet. It is still watching.', want: 3, pods: ['run', 'run', 'run'], a: 1 },
    { cap: 'A node problem kills one pod. Actual is now 2, desired still 3: <b>drift</b>.', want: 3, pods: ['run', 'run', 'dead'], a: 1 },
    { cap: 'The controller does not ask what happened. It only sees 2 ≠ 3, and creates a replacement.', want: 3, pods: ['run', 'run', 'pend'] },
    { cap: 'Back in sync. This is why deleting a pod that belongs to a Deployment only makes a new one.', want: 3, pods: ['run', 'run', 'run'], a: 1 },
    { cap: '<code>kubectl scale --replicas=5</code> changes only the <b>desired</b> number. The controller adds two pods to match.', want: 5, pods: ['run', 'run', 'run', 'pend', 'pend'], d: 1 },
    { cap: 'Five running, five desired. You never told it how to get there, only where to end up.', want: 5, pods: ['run', 'run', 'run', 'run', 'run'], a: 1 }];
  var RCL = { pend: 'Pending', mk: 'Creating', run: 'Running', dead: 'Killed' };
  KL.scenes.recon = { title: '🔁 Reconcile loop', steps: RC, render: function (st, s, i) {
    var act = s.pods.filter(function (p) { return p === 'run'; }).length, ok = act === s.want;
    st.innerHTML = '<div class="rc"><div class="rc-hd"><span class="rc-k">desired</span><b class="rc-v' + (s.d ? ' pa' + (i % 2) : '') + '">' + s.want + '</b><span class="rc-k">actual</span><b class="rc-v' + (s.a ? ' pa' + (i % 2) : '') + '">' + act + '</b><span class="rc-st ' + (ok ? 'ok' : 'bad') + '">' + (ok ? '✓ in sync' : '≠ drift: the controller will act') + '</span></div>' +
      '<div class="rc-pods">' + s.pods.map(function (p) { return '<div class="rc-pod rc-' + p + '"><i></i><span>' + RCL[p] + '</span></div>'; }).join('') + '</div></div>';
  } };

  // 2b. selector wires
  var SW = [
    { cap: 'A Service finds its pods by <b>label selector</b>: <code>app=web</code>. It has no wires yet, so no endpoints.', w: [0, 0, 0], l: ['app=web', 'app=web', 'app=wbe'], ep: [] },
    { cap: 'Pod web-1 carries <code>app=web</code>, so the selector wires it in and it becomes an endpoint.', w: [1, 0, 0], l: ['app=web', 'app=web', 'app=wbe'], ep: [1] },
    { cap: 'Same for web-2. Two endpoints.', w: [1, 1, 0], l: ['app=web', 'app=web', 'app=wbe'], ep: [1, 2] },
    { cap: 'web-3 has a typo: <code>app=wbe</code>. Nothing connects, and nothing warns you. The pod runs fine but gets no traffic.', w: [1, 1, 2], l: ['app=web', 'app=web', 'app=wbe'], ep: [1, 2] },
    { cap: 'Fix the label: <code>kubectl label pod web-3 app=web --overwrite</code>. The wire completes and web-3 joins.', w: [1, 1, 1], l: ['app=web', 'app=web', 'app=web'], ep: [1, 2, 3] }];
  KL.scenes.selwire = { title: '🏷️ Selector wires', steps: SW, render: function (st, s) {
    st.innerHTML = '<div class="sw"><div class="sw-svc"><b>Service web</b><small>selector: app=web</small><span class="sw-ep">endpoints: ' + (s.ep.length ? s.ep.map(function (n) { return 'web-' + n; }).join(', ') : '(none)') + '</span></div>' +
      '<div class="sw-rows">' + [0, 1, 2].map(function (i) { var w = s.w[i]; return '<div class="sw-row"><div class="sw-wire ' + (w === 1 ? 'w-on' : w === 2 ? 'w-bad' : 'w-off') + '"><b>' + (w === 2 ? '✗' : '') + '</b></div><div class="sw-pod ' + (w === 1 ? 'ok' : w === 2 ? 'bad' : '') + '">web-' + (i + 1) + '<small>' + esc(s.l[i]) + '</small></div></div>'; }).join('') + '</div></div>';
  } };

  // 2c. packet hops (curl): the path, then where it stops
  var HA = { client: [9, 50, 'client pod'], dns: [34, 16, 'CoreDNS'], svc: [58, 50, 'Service web'], pod: [88, 50, 'web pod'] };
  var HOPS = [
    { cap: 'In a pod you run <code>curl http://web</code>. The client has only a name.', a: ['client'] },
    { cap: 'It asks CoreDNS. <code>web</code> resolves to the Service\'s ClusterIP.', a: ['client', 'dns'], pkt: ['client', 'dns'] },
    { cap: 'The request goes to the ClusterIP. kube-proxy rules on the node choose one ready endpoint.', a: ['client', 'svc'], pkt: ['client', 'svc'] },
    { cap: 'The packet reaches the pod and the app answers. <b>200 OK</b>.', a: ['svc', 'pod'], pkt: ['svc', 'pod'], ok: 1 },
    { cap: 'Now the selector has a typo and the Service has <b>no endpoints</b>. DNS still works, so the name resolves.', a: ['svc'], dead: 1 },
    { cap: 'The packet reaches the Service and has nowhere to go: <b>connection refused</b>. First check: <code>kubectl get endpoints web</code>.', a: ['client', 'svc'], pkt: ['client', 'svc'], bad: 1, dead: 1 }];
  KL.scenes.hops = { title: '📡 Packet hops', steps: HOPS, render: function (st, s) {
    var h = '<svg class="an-svg" viewBox="0 0 100 100" preserveAspectRatio="none">';
    [['client', 'dns'], ['client', 'svc'], ['svc', 'pod']].forEach(function (l) { var a = HA[l[0]], b = HA[l[1]], on = s.a.indexOf(l[0]) >= 0 && s.a.indexOf(l[1]) >= 0, dead = s.dead && l[1] === 'pod'; h += '<line x1="' + a[0] + '" y1="' + a[1] + '" x2="' + b[0] + '" y2="' + b[1] + '" class="' + (on ? 'on' : '') + (dead ? ' cut' : '') + '"/>'; });
    h += '</svg>';
    Object.keys(HA).forEach(function (k) { var a = HA[k]; h += '<div class="an-actor' + (s.a.indexOf(k) >= 0 ? ' on' : '') + (k === 'svc' && s.dead ? ' nope' : '') + (k === 'pod' && s.ok ? ' got-ok' : '') + (k === 'svc' && s.bad ? ' got-bad' : '') + '" style="left:' + a[0] + '%;top:' + a[1] + '%">' + a[2] + (k === 'svc' ? '<small>' + (s.dead ? 'endpoints: none' : 'endpoints: 1') + '</small>' : '') + '</div>'; });
    st.innerHTML = h;
    if (s.pkt) { var f = HA[s.pkt[0]], t = HA[s.pkt[1]]; packet(st, f, s.bad ? [t[0] - 6, t[1]] : t, s.ok ? 'ok' : s.bad ? 'bad' : '', s.bad ? '✗' : ''); }
  } };

  // ───────── 3. terminal feedback ─────────
  function watchOut() {
    var o = $('lrOut'); if (!o || o.dataset.ws) return; o.dataset.ws = '1';
    new MutationObserver(function (ms) {
      if (off()) return; var add = []; ms.forEach(function (m) { Array.prototype.forEach.call(m.addedNodes, function (n) { if (n.nodeType === 1 && n.classList.contains('lr-o')) add.push(n); }); });
      if (add.length > 60) return; add.forEach(function (n, i) { n.style.animationDelay = Math.min(i * 18, 360) + 'ms'; n.classList.add('os-in'); });
    }).observe(o, { childList: true });
  }
  function watchNext() {
    var s = $('lrNext'); if (!s || s.dataset.wn || s.tagName === 'A') return; s.dataset.wn = '1';
    new MutationObserver(function () {
      var b = s.querySelector('b'), t = b ? b.textContent : ''; if (t === s.dataset.last) return; var first = s.dataset.last === undefined; s.dataset.last = t; if (first || off() || s.hidden) return;
      s.classList.remove('nx-slide'); void s.offsetWidth; s.classList.add('nx-slide');
    }).observe(s, { childList: true, subtree: true, characterData: true });
  }
  window.addEventListener('kl:runner', function () { setTimeout(function () { var i = $('lrIn'); if (i && !i.getAttribute('placeholder')) i.setAttribute('placeholder', ' '); }, 60); setTimeout(watchOut, 90); setTimeout(watchNext, 250); });
  window.addEventListener('kl:check', function (e) {
    var r = e.detail && e.detail.res; if (!r || off()) return;
    setTimeout(function () {
      var rows = document.querySelectorAll('#lrTasks .lr-task:not(.ok)'); if (r.ok) return;
      Array.prototype.forEach.call(rows, function (li, i) { li.style.setProperty('--i', i); li.classList.remove('tk-nudge'); void li.offsetWidth; li.classList.add('tk-nudge'); });
    }, 80);
  });

  // ───────── 4. progress and reward ─────────
  // streak ring on the daily card: drawn once per day when the challenge is done
  function ring() {
    var s = document.querySelector('#dailyCard .daily.done .daily-s'); if (!s || s.querySelector('.dr-ring')) return;
    var m = /(\d+)-day streak/.exec(s.textContent), n = m ? +m[1] : 1, f = Math.min(n, 7) / 7, key = new Date().toDateString(), seen = false;
    try { seen = sessionStorage.getItem('kl.ring') === key; sessionStorage.setItem('kl.ring', key); } catch (e) { /* ignore */ }
    var C = 2 * Math.PI * 9;
    s.insertAdjacentHTML('afterbegin', '<svg class="dr-ring' + (seen || off() ? ' still' : '') + '" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="9" class="bg"/><circle cx="12" cy="12" r="9" class="fg" style="stroke-dasharray:' + C.toFixed(1) + ';--to:' + (C * (1 - f)).toFixed(1) + ';stroke-dashoffset:' + (C * (1 - f)).toFixed(1) + '"/></svg>');
  }
  // bars fill when they scroll into view
  var io = null;
  function bars() {
    if (!('IntersectionObserver' in window)) return;
    if (!io) io = new IntersectionObserver(function (es) { es.forEach(function (e) { if (e.isIntersecting) { if (!off()) e.target.classList.add('bar-in'); io.unobserve(e.target); } }); }, { threshold: .2 });
    document.querySelectorAll('.rd-band:not([data-bi]), .sc-bar:not([data-bi]), .ilab-prog:not([data-bi])').forEach(function (b) { b.dataset.bi = '1'; io.observe(b); });
  }
  // level change on the practice-level panel
  function level() {
    var f = $('lfFade'); if (!f) return; var on = f.querySelector('.fd-b.on'); if (!on) return; var lv = +on.dataset.l, prev = f.dataset.lv ? +f.dataset.lv : 0; f.dataset.lv = lv;
    if (!prev || lv <= prev || off()) return; var sm = f.querySelector('summary'); if (!sm) return;
    sm.classList.add('lv-up'); sm.insertAdjacentHTML('beforeend', '<i class="lv-burst" aria-hidden="true"></i>'); setTimeout(function () { sm.classList.remove('lv-up'); var b = sm.querySelector('.lv-burst'); if (b) b.remove(); }, 900);
  }
  var tick = null;
  new MutationObserver(function () { if (tick) return; tick = setTimeout(function () { tick = null; ring(); bars(); level(); }, 60); }).observe(document.body, { childList: true, subtree: true });
  window.addEventListener('hashchange', function () { setTimeout(function () { ring(); bars(); }, 200); });
})();

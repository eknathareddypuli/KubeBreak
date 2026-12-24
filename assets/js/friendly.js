/* Friendlier labs: time and status filters on the lab list, "Continue where you left off", "Explain my last command", suggestions
   and a smarter Tab for resource names, flags and namespaces, a cheat-sheet drawer that inserts (never runs) a command, a next-steps card
   after a pass, and a gentle backup reminder. Learn-mode aids only: none of these appear in Exam or Real mode.
   Everything reads state already in this browser. Nothing is sent anywhere and no check or score is changed. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function $(i) { return document.getElementById(i); }
  function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
  function ls(k, v) { try { if (v === undefined) return localStorage.getItem(k); if (v === null) localStorage.removeItem(k); else localStorage.setItem(k, v); } catch (e) { /* storage may be blocked */ } return null; }
  function run() { return KL.runner && KL.runner.cur && KL.runner.cur(); }
  function learn() { var r = run(); return r && r.mode === 'learn' ? r : null; }
  function mins(l) { var m = /(\d+)/.exec(l.time || ''); return m ? +m[1] : 10; }

  // ── 1. lab-list filters and "continue" ──
  var CH = { f: 'all' };
  var CHIPS = [['all', 'Any length'], ['q', '⏱ Quick (≤ 10 min)'], ['m', '⏱ Medium (11–20)'], ['l', '⏱ Long (20+)'], ['new', '🆕 Not tried yet'], ['due', '🔁 Due for review'], ['inc', '🚨 Incidents']];
  function chipMatch(l, f) {
    var s = KL.store, id = l.variantOf || l.id;
    if (f === 'q') return mins(l) <= 10; if (f === 'm') return mins(l) > 10 && mins(l) <= 20; if (f === 'l') return mins(l) > 20;
    if (f === 'new') { var t = s.labTasks(id) || {}; return !s.labDone(id) && !Object.keys(t).some(function (k) { return t[k]; }); }
    if (f === 'due') { try { return KL.labReview && KL.labReview.due().indexOf(id) >= 0; } catch (e) { return false; } }
    if (f === 'inc') return !!l.incident; return true;
  }
  function applyChips() {
    var list = $('ilabsList'); if (!list) return; var n = 0, tot = 0;
    list.querySelectorAll('.ilab-card[data-id]').forEach(function (c) { var l = KL.Labs.byId[c.dataset.id]; tot++; var ok = !l || CH.f === 'all' || chipMatch(l, CH.f); c.hidden = !ok; if (ok) n++; });
    var st = $('l2ChipN'); if (st) st.textContent = CH.f === 'all' ? '' : 'Showing ' + n + ' of ' + tot + ' labs.';
    var em = $('l2Empty'); if (n === 0 && tot > 0) { if (!em) { em = document.createElement('div'); em.id = 'l2Empty'; list.parentNode.insertBefore(em, list); } em.innerHTML = KL.cast ? KL.cast.empty('No labs match this filter.') : '<p>No labs match this filter.</p>'; } else if (em) em.remove();
  }
  function chips() {
    var tb = document.querySelector('.labs-toolbar'); if (!tb || $('l2Chips')) return;
    var g = document.createElement('div'); g.id = 'l2Chips'; g.className = 'labs-filter'; g.setAttribute('role', 'group'); g.setAttribute('aria-label', 'Length and status');
    g.innerHTML = CHIPS.map(function (c) { return '<button type="button" class="filter-btn' + (c[0] === CH.f ? ' active' : '') + '" data-f="' + c[0] + '" aria-pressed="' + (c[0] === CH.f) + '">' + c[1] + '</button>'; }).join('') + '<span class="lib-note" id="l2ChipN" aria-live="polite"></span>';
    tb.appendChild(g);
    g.onclick = function (e) { var b = e.target.closest('[data-f]'); if (!b) return; CH.f = b.dataset.f; g.querySelectorAll('[data-f]').forEach(function (x) { var on = x === b; x.classList.toggle('active', on); x.setAttribute('aria-pressed', String(on)); }); applyChips(); };
    var list = $('ilabsList'); if (list) new MutationObserver(function () { applyChips(); }).observe(list, { childList: true });
    applyChips();
  }
  function cont() {
    var host = $('l2Cont'), last; try { last = JSON.parse(ls('kubebreak:last') || 'null'); } catch (e) { last = null; }
    var l = last && KL.Labs.byId[last.id]; var s = KL.store, anchor = $('dailyCard'); if (!anchor) return;
    if (!l || s.labDone(l.id)) { if (host) host.remove(); return; }
    var t = s.labTasks(l.id) || {}, done = Object.keys(t).filter(function (k) { return t[k]; }).length, total = l.tasks ? l.tasks.length : 0;
    if (!host) { host = document.createElement('div'); host.id = 'l2Cont'; anchor.parentNode.insertBefore(host, anchor); }
    host.innerHTML = '<div class="daily"><div class="daily-l"><span class="daily-tag">▶ Continue</span><b>' + esc(l.num + ' ' + l.title) + '</b><span class="lib-note">' + done + ' of ' + total + ' tasks done. Your terminal and files are restored as you left them.</span></div><a class="btn-primary" href="#lab/' + esc(last.vid || l.id) + '">Resume</a></div>';
  }
  window.addEventListener('kl:runner', function (e) { var lab = e.detail && e.detail.lab; if (lab) ls('kubebreak:last', JSON.stringify({ id: lab.variantOf || lab.id, vid: lab.id, t: Date.now() })); });
  KL.route('labs', function () { setTimeout(function () { chips(); applyChips(); cont(); backup(); }, 60); });

  // ── 2. backup reminder ──
  function backup() {
    var host = $('l2Bk'), s = KL.store, n = 0; try { (KL.Labs.list || []).forEach(function (l) { if (!l.variantOf && s.labDone(l.id)) n++; }); } catch (e) { /* ignore */ }
    var last = parseInt(ls('kubebreak:lastExport') || '0', 10), snooze = parseInt(ls('kubebreak:bkSnooze') || '0', 10), age = last ? Math.floor((Date.now() - last) / 864e5) : null;
    if (host) host.remove(); if (n < 3 || (age != null && age < 14) || Date.now() < snooze) return;
    var sum = $('labsSummary'); if (!sum) return;
    host = document.createElement('div'); host.id = 'l2Bk'; host.className = 'l2-bk'; host.setAttribute('role', 'region'); host.setAttribute('aria-label', 'Backup reminder');
    host.innerHTML = '<span>💾 <b>Back up your progress.</b> ' + n + ' labs fixed, and ' + (age == null ? 'no backup yet' : 'the last backup was ' + age + ' days ago') + '. It lives only in this browser; clearing site data would erase it.</span><button type="button" class="btn-secondary" id="l2BkGo">⬇ Export a backup file</button><a class="btn-secondary" href="#device">⬆ Import or install…</a><button type="button" class="l2-bk-x" id="l2BkX" aria-label="Remind me in a week">Later</button>';
    sum.parentNode.insertBefore(host, sum);
    $('l2BkGo').onclick = function () { try { var a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([KL.progressIO.exportAll()], { type: 'application/json' })); a.download = 'kubebreak-backup-' + new Date().toISOString().slice(0, 10) + '.json'; document.body.appendChild(a); a.click(); a.remove(); ls('kubebreak:lastExport', String(Date.now())); host.innerHTML = '<span>✓ Backup file saved to your downloads. Keep it somewhere safe; import it from the Install and back up page.</span>'; setTimeout(function () { host.remove(); }, 6000); } catch (e) { host.innerHTML = '<span>Could not create the file: ' + esc(e.message) + '</span>'; } };
    $('l2BkX').onclick = function () { ls('kubebreak:bkSnooze', String(Date.now() + 7 * 864e5)); host.remove(); };
  }

  // ── 3. explain my last command ──
  var VERB = {
    get: 'list objects (read only)', describe: 'show details and recent Events for one object (read only)', logs: 'print a container\'s output', exec: 'run a command inside a running container',
    apply: 'create or update objects from a file, keeping the file as the source of truth', create: 'create an object (fails if it already exists)', delete: 'remove objects',
    edit: 'open the live object in an editor; saving applies it', patch: 'change fields of a live object without a file', scale: 'change the number of replicas', rollout: 'manage a rollout (status, history, undo, restart, pause, resume)',
    expose: 'create a Service for a workload', run: 'start a single pod', label: 'add or change labels', annotate: 'add or change annotations', taint: 'add or remove a node taint', cordon: 'mark a node unschedulable',
    uncordon: 'make a node schedulable again', drain: 'cordon a node and evict its pods', top: 'show requested-vs-used CPU and memory (needs metrics)', explain: 'show the documented fields of a kind',
    'port-forward': 'forward a local port to a pod', cp: 'copy files to or from a container', set: 'change one part of a workload (image, env, resources)', auth: 'check permissions (can-i)',
    config: 'read or change kubeconfig (contexts, namespaces)', events: 'list cluster events', wait: 'block until a condition is true', diff: 'show what apply would change', replace: 'replace an object from a file', autoscale: 'create an autoscaler', certificate: 'approve or deny certificate requests'
  };
  var FLAG = {
    '-n': 'namespace to use', '--namespace': 'namespace to use', '-A': 'all namespaces', '--all-namespaces': 'all namespaces', '-o': 'output format', '--output': 'output format', '-l': 'label selector (filter by labels)', '--selector': 'label selector',
    '-f': 'read the object(s) from this file', '--filename': 'read the object(s) from this file', '--dry-run=client': 'do not send anything; only build the object locally', '--dry-run=server': 'validate on the server but do not store', '--replicas': 'number of copies',
    '--image': 'container image', '--port': 'container port', '--previous': 'the previous (crashed) container instance', '-c': 'which container', '--container': 'which container', '-it': 'interactive terminal', '-i': 'keep stdin open', '-t': 'allocate a terminal',
    '--sort-by': 'sort the output by a field', '--field-selector': 'filter by field values', '--show-labels': 'add a LABELS column', '-w': 'keep watching for changes', '--watch': 'keep watching for changes', '--force': 'skip graceful steps (use with care)',
    '--grace-period': 'seconds to wait before killing', '--overwrite': 'allow replacing an existing value', '--all': 'apply to all matching objects', '--now': 'shortcut for a grace period of 1 second', '--type': 'patch type (strategic, merge, json)', '-p': 'the patch body',
    '--as': 'act as another user (impersonate)', '--tail': 'only the last N lines', '--since': 'only logs newer than this', '--to-revision': 'roll back to this revision number', '--cascade': 'what happens to dependents', '--ignore-not-found': 'do not fail if missing',
    '--record': 'old flag, no longer useful', '-R': 'recurse into folders', '--from-literal': 'a key=value to store', '--from-file': 'load a value from a file', '--dry-run': 'do not send anything'
  };
  var OUT = { wide: 'extra columns (node, IP)', yaml: 'the full object as YAML', json: 'the full object as JSON', name: 'only kind/name', jsonpath: 'pick fields with a JSONPath expression', 'custom-columns': 'choose your own columns' };
  var ALIAS = { po: 'Pod', pod: 'Pod', pods: 'Pod', deploy: 'Deployment', deployment: 'Deployment', deployments: 'Deployment', svc: 'Service', service: 'Service', services: 'Service', rs: 'ReplicaSet', replicaset: 'ReplicaSet', sts: 'StatefulSet', statefulset: 'StatefulSet', ds: 'DaemonSet', daemonset: 'DaemonSet', cm: 'ConfigMap', configmap: 'ConfigMap', secret: 'Secret', secrets: 'Secret', ns: 'Namespace', namespace: 'Namespace', namespaces: 'Namespace', no: 'Node', node: 'Node', nodes: 'Node', pv: 'PersistentVolume', pvc: 'PersistentVolumeClaim', sa: 'ServiceAccount', ing: 'Ingress', ingress: 'Ingress', netpol: 'NetworkPolicy', networkpolicy: 'NetworkPolicy', job: 'Job', jobs: 'Job', cronjob: 'CronJob', cj: 'CronJob', hpa: 'HorizontalPodAutoscaler', pdb: 'PodDisruptionBudget', role: 'Role', rolebinding: 'RoleBinding', clusterrole: 'ClusterRole', clusterrolebinding: 'ClusterRoleBinding', ep: 'Endpoints', endpoints: 'Endpoints', sc: 'StorageClass', crd: 'CustomResourceDefinition', event: 'Event', events: 'Event' };
  var CLUSTER = { Node: 1, Namespace: 1, PersistentVolume: 1, ClusterRole: 1, ClusterRoleBinding: 1, StorageClass: 1, CustomResourceDefinition: 1 };
  function explain(line) {
    var parts = String(line).split('|'), out = [], t = parts[0].trim().split(/\s+/);
    if (t[0] === 'k') t[0] = 'kubectl'; if (t[0] !== 'kubectl') return [['', 'This is a shell command, not kubectl: ' + esc(t[0] || line) + '. ' + (t[0] === 'cat' ? 'It prints a file.' : t[0] === 'ls' ? 'It lists files.' : t[0] === 'vi' || t[0] === 'nano' ? 'It opens an editor.' : t[0] === 'curl' || t[0] === 'wget' ? 'It makes an HTTP request.' : t[0] === 'echo' ? 'It prints text.' : 'See `help` in the terminal.')]];
    var verb = '', i, pos = [];
    for (i = 1; i < t.length; i++) { var w = t[i]; if (w[0] === '-') { var key = w.split('=')[0], val = w.indexOf('=') > 0 ? w.slice(w.indexOf('=') + 1) : null;
        if (/^(-n|--namespace|-o|--output|-l|--selector|-f|--filename|--replicas|--image|--port|-c|--container|--sort-by|--field-selector|-p|--type|--as|--tail|--since|--to-revision|--grace-period|--from-literal|--from-file|--cascade)$/.test(key) && val == null && t[i + 1]) { val = t[++i]; }
        var base = FLAG[w] || FLAG[key + (val != null ? '=' + val : '')] || FLAG[key], extra = ''; if ((key === '-o' || key === '--output') && val) { var o = val.split('=')[0].split('-')[0]; extra = OUT[val.split('=')[0]] || OUT[o] || ''; base = 'output format: ' + (extra || val); }
        else if (val != null && base) base = base + ' = ' + val; out.push([w + (val != null && w.indexOf('=') < 0 ? ' ' + val : ''), base || 'a flag; run `kubectl ' + (verb || 'options') + ' --help`']); }
      else if (!verb) verb = w; else pos.push(w); }
    var head = [];
    if (verb) head.push([verb, VERB[verb] || 'a kubectl command']);
    var k = 0, clusterKind = false; if (/^(rollout|set|auth|config)$/.test(verb) && pos.length) { head.push([pos[0], 'the sub-command']); k = 1; }
    if (pos[k]) {
      var a0 = pos[k], slash = a0.indexOf('/') > 0, kind = ALIAS[a0.split('/')[0].toLowerCase()], used = k + 1, j;
      if (slash && kind) { head.push([a0, 'kind/name: a ' + kind + ' named ' + a0.split('/')[1]]); clusterKind = !!CLUSTER[kind]; }
      else if (kind && !/^(logs|exec|port-forward|cp|run|attach)$/.test(verb)) { head.push([a0, 'the kind: ' + kind + (CLUSTER[kind] ? ' (cluster-wide, no namespace)' : '')]); clusterKind = !!CLUSTER[kind]; if (pos[k + 1]) { head.push([pos[k + 1], 'the object name']); used = k + 2; } }
      else head.push([a0, /^(logs|exec|port-forward|attach)$/.test(verb) ? 'the pod' : verb === 'run' ? 'the name for the new pod' : verb === 'cp' ? 'source (pod:path or a local path)' : 'the target']);
      for (j = used; j < pos.length; j++) head.push([pos[j], verb === 'set' && /=/.test(pos[j]) ? 'container=value to set' : verb === 'cp' ? 'destination' : 'an extra argument']);
    }
    var ctx = ''; if (out.every(function (x) { return !/^(-n|--namespace|-A|--all-namespaces)/.test(x[0]); }) && !clusterKind && !/^(config|auth|explain|api-resources|version|cluster-info|cordon|uncordon|drain|taint)$/.test(verb)) ctx = 'No -n given, so it uses the current namespace.';
    var res = head.concat(out); if (parts[1]) res.push(['| ' + parts.slice(1).join('|').trim(), 'the output is piped to another program (usually a filter like grep, wc or head)']);
    if (ctx) res.push(['', ctx]); return res;
  }
  function explainBox() {
    var r = learn(); if (!r) return; var hist = r.hist || [], line = hist[hist.length - 1];
    var box = $('l2Ex'); if (!box) { box = document.createElement('div'); box.id = 'l2Ex'; box.className = 'l2-ex'; box.setAttribute('role', 'region'); box.setAttribute('aria-label', 'Explanation of your last command'); var bar = $('l2Bar'); bar.parentNode.insertBefore(box, bar.nextSibling); }
    if (!line) { box.innerHTML = '<p class="lib-note">Run a command first, then press this to see what each part does.</p>'; return; }
    var rows = explain(line);
    box.innerHTML = '<div class="l2-ex-h"><code>' + esc(line) + '</code><button type="button" class="l2-x" aria-label="Close the explanation">✕</button></div><dl>' + rows.map(function (x) { return x[0] ? '<dt><code>' + esc(x[0]) + '</code></dt><dd>' + esc(x[1]) + '</dd>' : '<dd class="l2-ex-n">' + esc(x[1]) + '</dd>'; }).join('') + '</dl><p class="lib-note">Plain-language reading of the command text. It does not run anything.</p>';
    box.querySelector('.l2-x').onclick = function () { box.remove(); var b = $('l2ExBtn'); if (b) b.focus(); };
  }

  // ── 4. suggestion chips (the Tab completion itself already exists in pro-term.js; this shows the same candidates as tappable chips) ──
  function cands(v, r) {
    var last = v.split(/\s+/).pop() || '', hits = [];
    try { hits = (KL.proComplete ? KL.proComplete(r, v) : []).filter(function (x, i, a) { return a.indexOf(x) === i && x !== last; }).slice(0, 8); } catch (e) { hits = []; }
    return { last: last, hits: hits, k: 'next' };
  }
  function sugDraw() {
    var r = learn(), inp = $('lrIn'), box = $('l2Sug'); if (!box || !inp) return; if (!r) { box.innerHTML = ''; return; }
    var c = inp.value ? cands(inp.value, r) : null;
    if (!c || !c.hits.length) { box.innerHTML = ''; return; }
    box.innerHTML = '<span class="l2-sg-l">Tap or press Tab:</span>' + c.hits.map(function (h) { return '<button type="button" class="l2-chip" data-h="' + esc(h) + '">' + esc(h) + '</button>'; }).join('');
  }
  function insert(text, replaceLast) {
    var inp = $('lrIn'); if (!inp) return; var v = inp.value;
    if (replaceLast) { var p = v.split(/(\s+)/); var i = p.length - 1; while (i > 0 && !p[i].trim()) i--; if (/\s$/.test(v)) p.push(text + ' '); else p[i] = text; v = p.join(''); inp.value = /\s$/.test(v) ? v : v + ' '; } else inp.value = (v && !/\s$/.test(v) ? v + ' ' : v) + text;
    inp.focus(); inp.dispatchEvent(new Event('input', { bubbles: true }));
  }
  function wireInput() {
    var inp = $('lrIn'); if (!inp || inp.dataset.l2) return; inp.dataset.l2 = '1';
    inp.addEventListener('input', sugDraw);
  }

  // ── 5. cheat drawer ──
  function cheat() {
    var r = learn(), d = $('l2Cheat'); if (d) { d.hidden = !d.hidden; document.body.classList.toggle('l2-cheat-on', !d.hidden); $('l2CheatBtn').setAttribute('aria-expanded', String(!d.hidden)); if (!d.hidden) { var s = d.querySelector('input'); if (s) s.focus(); } return; }
    if (!r || typeof CHEATSHEET === 'undefined') return;
    d = document.createElement('aside'); d.id = 'l2Cheat'; d.className = 'l2-cheat'; d.setAttribute('aria-label', 'Command cheat sheet');
    d.innerHTML = '<div class="l2-ch-h"><b>Cheat sheet</b><button type="button" class="l2-x" aria-label="Close the cheat sheet">✕</button></div><label class="sr-only" for="l2ChQ">Filter commands</label><input id="l2ChQ" class="cheat-search" placeholder="Filter commands…" autocomplete="off"><p class="lib-note">Press a command to put it in the terminal. It is not run until you press Enter; <code>&lt;name&gt;</code> parts are yours to fill in.</p><div id="l2ChL"></div>';
    document.body.appendChild(d);
    var draw = function (q) { q = (q || '').toLowerCase(); $('l2ChL').innerHTML = CHEATSHEET.map(function (g, gi) { var items = g.cmds.filter(function (c) { return !q || (c.cmd + ' ' + c.exp).toLowerCase().indexOf(q) >= 0; }); return items.length ? '<details' + (q || gi === 0 ? ' open' : '') + '><summary>' + esc(g.title) + ' <span class="lib-note">' + items.length + '</span></summary>' + items.map(function (c) { return '<button type="button" class="l2-cmd" data-c="' + esc(c.cmd) + '"><code>' + esc(c.cmd) + '</code><span>' + esc(c.exp) + '</span></button>'; }).join('') + '</details>' : ''; }).join('') || '<p class="lib-note">No match.</p>'; };
    draw('');
    d.querySelector('#l2ChQ').oninput = function () { draw(this.value); };
    d.onclick = function (e) { var b = e.target.closest('.l2-cmd'); if (b) { var inp = $('lrIn'); if (inp) { inp.value = b.dataset.c; inp.focus(); inp.dispatchEvent(new Event('input', { bubbles: true })); } } if (e.target.closest('.l2-x')) cheat(); };
    d.addEventListener('keydown', function (e) { if (e.key === 'Escape') { e.stopPropagation(); cheat(); var b = $('l2CheatBtn'); if (b) b.focus(); } });
    document.body.classList.add('l2-cheat-on'); $('l2CheatBtn').setAttribute('aria-expanded', 'true'); d.querySelector('input').focus();
  }

  // ── 6. the little bar under the terminal ──
  function bar() {
    var r = run(); var old = $('l2Bar'); if (old) old.remove(); var e = $('l2Ex'); if (e) e.remove(); var c = $('l2Cheat'); if (c) c.remove(); document.body.classList.remove('l2-cheat-on');
    if (!r || r.mode !== 'learn') return; var term = $('lrTerm'); if (!term) return;
    var b = document.createElement('div'); b.id = 'l2Bar'; b.className = 'l2-bar2';
    b.innerHTML = '<div class="l2-btns"><button type="button" class="btn-secondary" id="l2ExBtn" title="Plain-language reading of the last command you ran" aria-label="Explain last command">❓ Explain last</button><button type="button" class="btn-secondary" id="l2CheatBtn" aria-expanded="false" aria-controls="l2Cheat" title="Commands you can insert into the terminal">📋 Cheat sheet</button></div><div id="l2Sug" class="l2-sug" role="group" aria-label="Suggestions"></div>';
    var keys = $('lrKeys'); (keys || term).parentNode.insertBefore(b, (keys || term).nextSibling);
    $('l2ExBtn').onclick = explainBox; $('l2CheatBtn').onclick = cheat;
    $('l2Sug').onclick = function (ev) { var x = ev.target.closest('.l2-chip'); if (x) insert(x.dataset.h, true); };
    wireInput();
  }
  window.addEventListener('kl:runner', function () { [400, 1100].forEach(function (ms) { setTimeout(function () { if (!$('l2Bar')) bar(); }, ms); }); });
  window.addEventListener('kl:cmd', function () { setTimeout(sugDraw, 30); var e = $('l2Ex'); if (e) e.remove(); });
  window.addEventListener('kl:page', function (e) { if (e.detail && e.detail.name !== 'lab') { var c = $('l2Cheat'); if (c) c.remove(); document.body.classList.remove('l2-cheat-on'); } });
  document.addEventListener('keydown', function (e) { var d = $('l2Cheat'); if (e.key === 'Escape' && d && !d.hidden) cheat(); });

  // ── 7. next steps after a pass ──
  window.addEventListener('kl:result', function (e) {
    var r = e.detail && e.detail.run, res = e.detail && e.detail.res; if (!r || !res || !res.ok || r.mode !== 'learn') return;
    setTimeout(function () {
      var fb = $('lrFeedback'); if (!fb || $('l2Next')) return; var lab = r.lab, id = lab.variantOf || lab.id, comp = (KL.COMP && KL.COMP.of(id)) || [], meta = (KL.COMP && KL.COMP.meta) || {};
      var skills = comp.map(function (c) { return meta[c] ? meta[c].name : ''; }).filter(Boolean).slice(0, 4);
      var docs = []; try { docs = (KL.docs.view(lab, '', false).links || []).slice(0, 3); } catch (er) { docs = []; }
      var s = KL.store, rel = KL.Labs.list.filter(function (l) { return !l.variantOf && l.id !== id && !s.labDone(l.id) && (l.domain === lab.domain || (KL.COMP.of(l.id) || []).some(function (c) { return comp.indexOf(c) >= 0; })); }).sort(function (a, b) { return Math.abs(mins(a) - mins(lab)) - Math.abs(mins(b) - mins(lab)); }).slice(0, 2);
      var d = document.createElement('div'); d.id = 'l2Next'; d.className = 'l2-next';
      d.innerHTML = '<h4>What next</h4>' + (skills.length ? '<p><b>You practised:</b> ' + skills.map(esc).join(' · ') + '</p>' : '') + (docs.length ? '<p><b>Read:</b> ' + docs.map(function (x) { return '<a href="' + esc(x.u) + '" target="_blank" rel="noopener">' + esc(x.t) + '</a>'; }).join(' · ') + ' <span class="lib-note">(official docs, needs a connection)</span></p>' : '') +
        (rel.length ? '<p><b>Try next:</b> ' + rel.map(function (l) { return '<a class="lib-lab" href="#lab/' + esc(l.id) + '">' + esc(l.num + ' ' + l.title) + '</a>'; }).join(' ') + '</p>' : '');
      fb.appendChild(d);
    }, 400);
  });

  KL.friendly = { explain: explain, cands: cands, chipMatch: chipMatch, CHIPS: CHIPS };
})();

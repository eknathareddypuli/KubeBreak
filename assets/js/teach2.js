/* Teaching extras: practice page #teach (predict the outcome, spot the bug, type the command), Sprint mode (time-boxed lab runs),
   a postmortem writer after incident labs, the "due for review" card on the labs page, and the automated version stamp inside a lab.
   Everything is local (localStorage "kubebreak:teach", "kubebreak:sprint", "kubebreak:postmortem"). Nothing is sent anywhere. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function $(i) { return document.getElementById(i); }
  function ls(k) { try { return JSON.parse(localStorage.getItem(k)) || {}; } catch (e) { return {}; } }
  function lsSet(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) { /* storage full or blocked */ } }
  function mmss(s) { return Math.floor(s / 60) + ':' + ('0' + (s % 60)).slice(-2); }
  var T = function () { return KL.teach2 || { predict: [], bugs: [], speed: [] }; };

  // ── Speed matcher (also used by the tests) ──
  function norm(cmd) {
    var t = String(cmd).trim().replace(/\s+/g, ' ').split(' ');
    if (t[0] === 'k') t[0] = 'kubectl';
    var out = [], i;
    for (i = 0; i < t.length; i++) {
      var w = t[i];
      if (/^--?[a-z-]+$/i.test(w) && t[i + 1] && !/^-/.test(t[i + 1]) && /^(--image|--replicas|--port|--as|--dry-run|--output|-o|--namespace|-n)$/.test(w)) { out.push(w + '=' + t[i + 1]); i++; } else out.push(w);
    }
    return out.map(function (x) { return x.replace(/^(-o|--output)=(.*)$/, '-o=$2').replace(/^-o(yaml|json)$/, '-o=$1').replace(/^(-o=jsonpath)=?(.*)$/, '$1=$2').replace(/^['"]|['"]$/g, ''); });
  }
  function speedOk(item, cmd) {
    var toks = norm(cmd).map(function (x) { return x.replace(/^(-o=jsonpath=)['"]?(.*?)['"]?$/, '$1$2'); });
    if (toks[0] !== 'kubectl') return false;
    return item.need.every(function (n) { return n.split('|').some(function (alt) { return toks.indexOf(alt) >= 0 || (alt.indexOf('-o=jsonpath') === 0 && toks.indexOf(alt) >= 0); }); });
  }

  // ── Practice page ──
  var S = { tab: 'predict', i: 0, pick: null, done: false, order: {} };
  function listOf(tab) { return T()[tab === 'bug' ? 'bugs' : tab === 'diff' ? 'diffs' : tab] || []; }
  var SEL = {};
  function order(tab) { var n = listOf(tab).length; if (!S.order[tab]) { var a = [], i; for (i = 0; i < n; i++) a.push(i); a.sort(function () { return Math.random() - 0.5; }); S.order[tab] = a; } return S.order[tab]; }
  function stats() { return ls('kubebreak:teach'); }
  function bump(tab, ok) { var d = stats(), o = d[tab] = d[tab] || { n: 0, ok: 0 }; o.n++; if (ok) o.ok++; lsSet('kubebreak:teach', d); }
  function tabBtn(id, label) { return '<button type="button" class="gl-cat' + (S.tab === id ? ' on' : '') + '" data-t2tab="' + id + '" aria-pressed="' + (S.tab === id) + '">' + label + '</button>'; }
  function draw() {
    var host = $('teachRoot'); if (!host) return;
    var st = stats(), sum = ['predict', 'bug', 'diff', 'speed', 'sec'].map(function (t) { var o = st[t]; return o ? o.ok + '/' + o.n : '0/0'; });
    var h = '<div class="section-header"><div class="section-tag">Practice</div><h2 class="section-title">Predict, spot, type</h2><p class="section-desc">Three short drills that train the habits behind fast, calm debugging. Items are original; no exam questions. Your score stays on this device.</p></div>' +
      '<div class="gl-cats" role="group" aria-label="Practice type">' + tabBtn('predict', 'Predict the output') + tabBtn('bug', 'Spot the bug') + tabBtn('diff', 'Diff and explain') + tabBtn('sec', 'Spot the security hole') + tabBtn('speed', 'Type the command') + '</div>' +
      '<p class="lib-note">Correct so far: predict ' + sum[0] + ' · spot ' + sum[1] + ' · diff ' + sum[2] + ' · type ' + sum[3] + ' · security ' + sum[4] + '</p><div id="t2Body"></div>';
    host.innerHTML = h; body();
    Array.prototype.forEach.call(host.querySelectorAll('[data-t2tab]'), function (b) { b.onclick = function () { S.tab = b.getAttribute('data-t2tab'); S.i = 0; S.pick = null; S.done = false; draw(); }; });
  }
  function body() {
    var host = $('t2Body'); if (!host) return;
    var list = listOf(S.tab), ord = order(S.tab), it = list[ord[S.i % ord.length]];
    if (!it) { host.innerHTML = '<p>No items.</p>'; return; }
    var nextBtn = '<button type="button" class="btn-secondary" id="t2Next">Next item</button>', fb = '<div id="t2Fb" role="status" aria-live="polite"></div>', h = '';
    if (S.tab === 'predict') {
      h = '<div class="lib-card"><div class="lib-body"><p>' + esc(it.ctx) + '</p><pre class="lib-pre" tabindex="0" aria-label="Command">$ ' + esc(it.cmd) + '</pre><p>What happens?</p><div class="gl-cats" role="group" aria-label="Your prediction">' +
        [['ok', 'Prints data'], ['empty', 'Works, but nothing / none'], ['error', 'Fails with an error']].map(function (o) { return '<button type="button" class="gl-cat" data-t2p="' + o[0] + '">' + o[1] + '</button>'; }).join('') + '</div>' + fb + '</div></div>';
      host.innerHTML = h;
      Array.prototype.forEach.call(host.querySelectorAll('[data-t2p]'), function (b) { b.onclick = function () { if (S.done) return; S.done = true; var ok = b.getAttribute('data-t2p') === it.ans; bump('predict', ok); $('t2Fb').innerHTML = '<p class="' + (ok ? 'lib-ok' : 'lib-no') + '"><b>' + (ok ? 'Right.' : 'Not quite.') + '</b> ' + esc(it.why) + '</p>' + nextBtn; bindNext(); }; });
    } else if (S.tab === 'bug') {
      h = '<div class="lib-card"><div class="lib-body"><p><b>' + esc(it.title) + '</b>. Which line is the problem?</p><div role="group" aria-label="Manifest lines" class="t2-lines">' +
        it.lines.map(function (l, i) { return '<button type="button" class="t2-line" data-t2l="' + (i + 1) + '"><span class="t2-n" aria-hidden="true">' + (i + 1) + '</span><code>' + esc(l || ' ') + '</code><span class="sr-only"> line ' + (i + 1) + '</span></button>'; }).join('') + '</div>' + fb + '</div></div>';
      host.innerHTML = h;
      Array.prototype.forEach.call(host.querySelectorAll('[data-t2l]'), function (b) { b.onclick = function () { if (S.done) return; S.done = true; var n = +b.getAttribute('data-t2l'), ok = n === it.bug; bump('bug', ok); b.classList.add(ok ? 'ok' : 'no'); var c = host.querySelector('[data-t2l="' + it.bug + '"]'); if (c) c.classList.add('ok'); $('t2Fb').innerHTML = '<p class="' + (ok ? 'lib-ok' : 'lib-no') + '"><b>' + (ok ? 'Right.' : 'Not that line (line ' + it.bug + ').') + '</b> ' + esc(it.why) + '</p>' + nextBtn; bindNext(); }; });
    } else if (S.tab === 'diff') {
      var full = function (v) { var a = it.base.slice(); a[it.at - 1] = v; return a; }, good = full(it.good), bad = full(it.bad);
      h = '<div class="lib-card"><div class="lib-body"><p><b>' + esc(it.title) + '</b>. The first manifest works. The second is a copy that fails, with exactly one line different. Which line?</p>' +
        '<p class="lib-note">Working</p><pre class="lib-pre" tabindex="0" aria-label="Working manifest">' + esc(good.join('\n')) + '</pre>' +
        '<p class="lib-note">Failing: pick the line that differs</p><div role="group" aria-label="Failing manifest lines" class="t2-lines">' +
        bad.map(function (l, i) { return '<button type="button" class="t2-line" data-t2d="' + (i + 1) + '"><span class="t2-n" aria-hidden="true">' + (i + 1) + '</span><code>' + esc(l || ' ') + '</code><span class="sr-only"> line ' + (i + 1) + '</span></button>'; }).join('') + '</div><div id="t2Why"></div>' + fb + '</div></div>';
      host.innerHTML = h;
      Array.prototype.forEach.call(host.querySelectorAll('[data-t2d]'), function (b) { b.onclick = function () {
        if (S.done || S.pick) return; var n = +b.getAttribute('data-t2d');
        if (n !== it.at) { S.done = true; bump('diff', false); b.classList.add('no'); var c = host.querySelector('[data-t2d="' + it.at + '"]'); if (c) c.classList.add('ok'); $('t2Fb').innerHTML = '<p class="lib-no"><b>Not that line.</b> The difference is on line ' + it.at + '. ' + esc(it.why) + '</p>' + nextBtn; bindNext(); return; }
        S.pick = 1; b.classList.add('ok');
        var idx = [0, 1, 2].sort(function () { return Math.random() - 0.5; });
        $('t2Why').innerHTML = '<p>Right line. What does the difference break?</p><div role="group" aria-label="What it breaks" class="t2-opts">' + idx.map(function (k) { return '<button type="button" class="gl-cat" data-t2o="' + k + '">' + esc(it.opts[k]) + '</button>'; }).join('') + '</div>';
        Array.prototype.forEach.call($('t2Why').querySelectorAll('[data-t2o]'), function (o) { o.onclick = function () { if (S.done) return; S.done = true; var ok = o.getAttribute('data-t2o') === '0'; bump('diff', ok); $('t2Fb').innerHTML = '<p class="' + (ok ? 'lib-ok' : 'lib-no') + '"><b>' + (ok ? 'Right.' : 'Not quite: ' + esc(it.opts[0]) + '.') + '</b> ' + esc(it.why) + '</p>' + nextBtn; bindNext(); }; });
        var f = $('t2Why').querySelector('button'); if (f) f.focus();
      }; });
    } else if (S.tab === 'sec') {
      SEL = {};
      h = '<div class="lib-card"><div class="lib-body"><p><b>' + esc(it.title) + '</b>. Tap every line that is a security risk, then press Check. Some risks span more than one line; tapping any line of one counts.</p><div role="group" aria-label="Manifest lines" class="t2-lines">' +
        it.lines.map(function (l, i) { return '<button type="button" class="t2-line" aria-pressed="false" data-t2s="' + (i + 1) + '"><span class="t2-n" aria-hidden="true">' + (i + 1) + '</span><code>' + esc(l || ' ') + '</code><span class="sr-only"> line ' + (i + 1) + '</span></button>'; }).join('') + '</div>' +
        '<p><button type="button" class="btn-primary" id="t2Chk">Check</button> <span class="lib-note" id="t2Cnt">0 lines marked</span></p>' + fb + '</div></div>';
      host.innerHTML = h;
      var cnt = function () { var n = Object.keys(SEL).filter(function (k) { return SEL[k]; }).length; $('t2Cnt').textContent = n + (n === 1 ? ' line marked' : ' lines marked'); };
      Array.prototype.forEach.call(host.querySelectorAll('[data-t2s]'), function (b) { b.onclick = function () { if (S.done) return; var n = b.getAttribute('data-t2s'); SEL[n] = !SEL[n]; b.classList.toggle('sel', !!SEL[n]); b.setAttribute('aria-pressed', String(!!SEL[n])); cnt(); }; });
      $('t2Chk').onclick = function () {
        if (S.done) return; var res = secScore(it, SEL); S.done = true; bump('sec', res.ok);
        Array.prototype.forEach.call(host.querySelectorAll('[data-t2s]'), function (b) { var n = +b.getAttribute('data-t2s'); b.classList.remove('sel'); if (res.inHole[n]) b.classList.add(SEL[n] ? 'ok' : 'miss'); else if (SEL[n]) b.classList.add('no'); });
        $('t2Fb').innerHTML = '<p class="' + (res.ok ? 'lib-ok' : 'lib-no') + '"><b>' + (res.ok ? 'All found, no false alarms.' : res.found + ' of ' + res.total + ' risks found' + (res.false ? ', ' + res.false + ' safe line' + (res.false === 1 ? '' : 's') + ' marked by mistake' : '') + '.') + '</b></p><ul>' + it.holes.map(function (h, i) { return '<li class="' + (res.hit[i] ? 'lib-ok' : 'lib-no') + '"><b>' + (res.hit[i] ? 'Found' : 'Missed') + ' (line' + (h.at.length > 1 ? 's ' : ' ') + h.at.join(', ') + ').</b> ' + esc(h.why) + '</li>'; }).join('') + '</ul>' + nextBtn; bindNext();
      };
    } else {
      h = '<div class="lib-card"><div class="lib-body"><p>' + esc(it.q) + '</p><label for="t2In" class="lib-note">Type one kubectl command (aliases like <code>k</code>, <code>deploy</code>, <code>ns</code> are accepted; flag order does not matter).</label><form id="t2Form" novalidate><input id="t2In" class="t2-in" type="text" autocomplete="off" spellcheck="false" autocapitalize="off"><div><button type="submit" class="btn-primary" id="t2Go">Check</button> <button type="button" class="btn-secondary" id="t2Show">Show an answer</button></div></form>' + fb + '</div></div>';
      host.innerHTML = h;
      var go = function () { if (S.done) return; var v = $('t2In').value; if (!v.trim()) return; var ok = speedOk(it, v); if (ok) { S.done = true; bump('speed', true); $('t2Fb').innerHTML = '<p class="lib-ok"><b>Right.</b></p>' + nextBtn; bindNext(); } else { $('t2Fb').innerHTML = '<p class="lib-no">Not yet. Re-read the task: which verb, which object, which flags?</p>'; } };
      $('t2Form').onsubmit = function (e) { e.preventDefault(); go(); };
      $('t2Show').onclick = function () { if (!S.done) { S.done = true; bump('speed', false); } $('t2Fb').innerHTML = '<p>One accepted answer: <code>' + esc(exampleOf(it)) + '</code></p>' + nextBtn; bindNext(); };
    }
  }
  function secScore(it, sel) {
    var inHole = {}, hit = [], found = 0, fa = 0;
    it.holes.forEach(function (h, i) { var got = false; h.at.forEach(function (n) { inHole[n] = true; if (sel[n]) got = true; }); hit[i] = got; if (got) found++; });
    Object.keys(sel).forEach(function (k) { if (sel[k] && !inHole[k]) fa++; });
    return { hit: hit, found: found, total: it.holes.length, false: fa, ok: found === it.holes.length && fa === 0, inHole: inHole };
  }
  function exampleOf(it) { return 'kubectl ' + it.need.map(function (n) { return n.split('|')[0]; }).join(' ').replace(/^kubectl /, ''); }
  function bindNext() { var n = $('t2Next'); if (n) { n.onclick = function () { S.i++; S.pick = null; S.done = false; body(); var f = $('t2Body'); if (f) { var x = f.querySelector('button,input'); if (x) x.focus(); } }; n.focus(); } }
  KL.route('teach', draw);

  // ── Sprint mode (inside a lab, learn mode) ──
  var SP = { id: null, end: 0, secs: 0, timer: null, hints0: 0 };
  function spData() { return ls('kubebreak:sprint'); }
  function boxSecs(lab) { var m = /(\d+)/.exec(lab.time || ''), est = m ? +m[1] : 10; return Math.max(240, Math.ceil(est / 2.5) * 60); }
  function hintsOf(r) { return Object.keys(r.hintIdx || {}).reduce(function (a, k) { return a + (r.hintIdx[k] || 0); }, 0); }
  function spStop() { if (SP.timer) clearInterval(SP.timer); SP.timer = null; SP.id = null; var el = $('spBar'); if (el) el.remove(); }
  function spUi(r) {
    if ($('spBar') || !r || !r.lab || r.mode === 'exam') return;
    var host = document.querySelector('.lr-real') || document.querySelector('.lr-about') || document.querySelector('.lr-left .lr-chips'); if (!host) return;
    var id = r.lab.variantOf || r.lab.id, best = (spData()[id] || {}).best, box = boxSecs(r.lab);
    var d = document.createElement('div'); d.id = 'spBar'; d.className = 'sp-bar';
    d.innerHTML = '<button type="button" class="btn-secondary" id="spGo">⚡ Sprint: ' + Math.round(box / 60) + ' min box</button><span class="sp-t" id="spT" aria-hidden="true"></span><span class="lib-note" id="spN">' + (best ? 'Best sprint: ' + mmss(best) + '. ' : '') + 'Hints end the sprint bonus. Your ordinary progress is unchanged.</span><span class="sr-only" id="spLive" role="status" aria-live="polite"></span>';
    host.parentNode.insertBefore(d, host.nextSibling);
    $('spGo').onclick = function () { if (SP.id) { spStop(); spUi(KL.runner.cur()); return; } SP.id = id; SP.secs = box; SP.end = Date.now() + box * 1000; SP.hints0 = hintsOf(r); $('spGo').textContent = 'Stop sprint'; $('spLive').textContent = 'Sprint started: ' + Math.round(box / 60) + ' minutes.';
      SP.timer = setInterval(function () { var left = Math.max(0, Math.round((SP.end - Date.now()) / 1000)); var t = $('spT'); if (t) t.textContent = mmss(left); if (!left) { var l = $('spLive'); if (l) l.textContent = 'Sprint over: time is up.'; var n = $('spN'); if (n) n.textContent = 'Time is up. You can keep going; this sprint will not count.'; clearInterval(SP.timer); SP.timer = null; SP.missed = true; var d2 = spData(), o = d2[id] = d2[id] || { runs: 0, wins: 0 }; o.runs++; lsSet('kubebreak:sprint', d2); } }, 500); };
  }
  window.addEventListener('kl:runner', function () { spStop(); SP.missed = false; setTimeout(function () { spUi(KL.runner && KL.runner.cur()); }, 400); });
  window.addEventListener('kl:result', function (e) {
    var r = e.detail && e.detail.run, res = e.detail && e.detail.res; if (!r || !res || !res.ok || !SP.id) return;
    var id = r.lab.variantOf || r.lab.id; if (id !== SP.id || SP.missed) return;
    var used = Math.round((Date.now() - (SP.end - SP.secs * 1000)) / 1000), clean = hintsOf(r) === SP.hints0 && !r.solShown, d = spData(), o = d[id] = d[id] || { runs: 0, wins: 0 };
    o.runs++; if (clean && used <= SP.secs) { o.wins++; if (!o.best || used < o.best) o.best = used; }
    lsSet('kubebreak:sprint', d); var n = $('spN'); if (n) n.textContent = clean ? 'Sprint won in ' + mmss(used) + ' (box ' + mmss(SP.secs) + ').' : 'Finished, but a hint or the solution was used, so this sprint does not count.';
    var l = $('spLive'); if (l) l.textContent = n ? n.textContent : ''; if (SP.timer) clearInterval(SP.timer); SP.timer = null; SP.id = null;
  });

  // ── Postmortem writer (after incident labs) ──
  var PM = [['impact', 'Impact: who or what was affected, and for how long?'], ['cause', 'Root cause: what actually went wrong?'], ['fix', 'Fix: what did you change to recover?'], ['prevent', 'Prevention: what stops it from happening again?']];
  window.addEventListener('kl:result', function (e) {
    var r = e.detail && e.detail.run, res = e.detail && e.detail.res; if (!r || !res || !res.ok || !r.lab.incident) return;
    setTimeout(function () {
      var fb = $('lrFeedback'); if (!fb || $('pmBox')) return; var id = r.lab.variantOf || r.lab.id, saved = ls('kubebreak:postmortem')[id] || {}, db = (KL.debrief || {})[id];
      var d = document.createElement('details'); d.id = 'pmBox'; d.className = 'lr-lib'; d.open = !saved.done;
      d.innerHTML = '<summary>Write the postmortem (4 short answers)</summary><div class="lib-body"><p class="lib-note">Blameless and specific. Your text stays on this device; nobody grades it. After you save it, compare with the debrief.</p>' +
        PM.map(function (f) { return '<label for="pm-' + f[0] + '" class="pm-l">' + esc(f[1]) + '</label><textarea id="pm-' + f[0] + '" class="t2-in" rows="2" maxlength="600">' + esc(saved[f[0]] || '') + '</textarea>'; }).join('') + '<button type="button" class="btn-secondary" id="pmSave">Save and compare</button><div id="pmCmp" role="status" aria-live="polite"></div></div>';
      fb.appendChild(d);
      var cmp = function () { $('pmCmp').innerHTML = db ? '<h4>Compare with the debrief</h4><ul><li><b>Root cause</b>: ' + esc(db[0]) + '</li><li><b>The fix</b>: ' + esc(db[1]) + '</li><li><b>Prevention</b>: ' + esc(db[3]) + '</li></ul><p class="lib-note">Did your four answers cover the same ground? Add what you missed.</p>' : ''; };
      if (saved.done) cmp();
      $('pmSave').onclick = function () { var all = ls('kubebreak:postmortem'), o = {}; PM.forEach(function (f) { o[f[0]] = $('pm-' + f[0]).value; }); o.done = PM.some(function (f) { return o[f[0]].trim(); }); all[id] = o; lsSet('kubebreak:postmortem', all); cmp(); };
    }, 300);
  });

  // ── "Due for review" card on the labs page ──
  function dueCard() {
    var daily = $('dailyCard'); if (!daily || !KL.labReview) return;
    var host = $('dueCard'); if (!host) { host = document.createElement('div'); host.id = 'dueCard'; daily.parentNode.insertBefore(host, daily); }
    var due = KL.labReview.due().slice(0, 3), L = KL.Labs;
    if (!due.length) { host.innerHTML = ''; return; }
    host.innerHTML = '<div class="daily"><div class="daily-l"><span class="daily-tag">🔁 Due for review</span><b>' + due.length + (KL.labReview.due().length > 3 ? '+' : '') + ' lab' + (due.length === 1 ? '' : 's') + ' ready to repeat</b><span class="lib-note">Spaced repetition: passed labs come back after 3, 7, 21 and 60 days.</span></div><div class="daily-r">' +
      due.map(function (id) { var l = L.byId[id]; return '<a class="lib-lab" href="#lab/' + esc(L.variantFor ? L.variantFor(id, String(Date.now())) : id) + '">' + esc(l.num + ' ' + l.title) + '</a>'; }).join('') + '</div></div>';
  }
  KL.route('labs', function () { setTimeout(dueCard, 30); });

  // ── Version stamp (automated) inside a lab ──
  function stamp() {
    var r = KL.runner && KL.runner.cur && KL.runner.cur(); if (!r || !r.lab || $('lrStamp')) return;
    var id = r.lab.variantOf || r.lab.id, s = KL.reviewed && KL.reviewed[id]; if (!s) return;
    var host = document.querySelector('.lr-lib') || document.querySelector('.lr-real') || document.querySelector('.lr-about'); if (!host) return;
    var p = document.createElement('p'); p.id = 'lrStamp'; p.className = 'lib-note lr-stamp';
    p.textContent = 'Checked for Kubernetes ' + s.v + ' on ' + s.on + ': an automatic check (the reference solution passes in the simulator and uses no removed API). It is not a review by a person.';
    host.parentNode.insertBefore(p, host.nextSibling);
  }
  window.addEventListener('kl:runner', function () { [300, 900, 1800].forEach(function (ms) { setTimeout(stamp, ms); }); });

  KL.teachPractice = { secScore: secScore, speedOk: speedOk, norm: norm, boxSecs: boxSecs };
})();

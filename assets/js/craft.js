/* Exam craft (on the Drills page): a docs hunt (find the right official page fast, from a small offline index) and YAML repair drills
   (indentation, types, separators, multi-line edits). Times are saved on this device only. The index is a teaching subset, not the live docs. */
(function () {
  'use strict';
  var KL = window.KL, C = KL.craft, KEY = 'kubebreak:craft', st = { tab: 'hunt', run: null, result: null, n: 6 }, timer = null;
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function load() { try { return JSON.parse(localStorage.getItem(KEY)) || {}; } catch (e) { return {}; } }
  function save(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) { /* ignore */ } }
  function shuffle(a) { a = a.slice(); for (var i = a.length - 1; i > 0; i--) { var j = Math.floor(Math.random() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; } return a; }
  function stop() { clearInterval(timer); timer = null; }
  function fmt(s) { s = Math.max(0, Math.round(s)); return Math.floor(s / 60) + ':' + ('0' + (s % 60)).slice(-2); }
  function root() { return document.getElementById('drillRoot'); }
  function bump(key, ok, t) { var d = load(), r = d[key] = d[key] || { runs: 0, ok: 0 }; var kind = key.split(':')[0], lg = d['log:' + kind] = d['log:' + kind] || []; lg.push({ t: Math.round(t), ok: ok ? 1 : 0, d: Date.now() }); if (lg.length > 40) lg.splice(0, lg.length - 40); r.runs++; if (ok) { r.ok++; r.best = r.best ? Math.min(r.best, Math.round(t)) : Math.round(t); } save(d); }

  // ── docs hunt ──
  var LIMIT = 90, PENALTY = 10;
  function search(q) {
    var tk = String(q || '').toLowerCase().split(/[^a-z0-9.\/-]+/).filter(function (x) { return x.length > 1; }); if (!tk.length) return [];
    return C.INDEX.map(function (p, i) { var hay = (p.t + ' ' + p.k).toLowerCase(), s = 0; tk.forEach(function (w) { if (p.t.toLowerCase().indexOf(w) >= 0) s += 3; else if (hay.indexOf(w) >= 0) s += 1; }); return { i: i, s: s }; }).filter(function (x) { return x.s > 0; }).sort(function (a, b) { return b.s - a.s; }).slice(0, 6);
  }
  C.search = search;
  function startHunt() { var ids = shuffle(C.HUNT.map(function (h, i) { return i; })).slice(0, st.n); st.run = { kind: 'hunt', ids: ids, i: 0, res: [], t0: 0, wrong: 0, searches: 0, q: '' }; st.result = null; nextHunt(); }
  function nextHunt() {
    var r = st.run; stop(); if (r.i >= r.ids.length) return finish(); r.t0 = Date.now(); r.wrong = 0; r.searches = 0; r.q = ''; r.msg = ''; drawHunt();
    timer = setInterval(function () { var el = document.getElementById('chTime'); var left = LIMIT - (Date.now() - r.t0) / 1000 - r.wrong * PENALTY; if (el) { el.textContent = fmt(left); el.classList.toggle('over', left < 15); } if (left <= 0) endHunt('time'); }, 500);
  }
  function endHunt(how, pick) {
    var r = st.run; if (!r) return; stop(); var h = C.HUNT[r.ids[r.i]], t = (Date.now() - r.t0) / 1000 + r.wrong * PENALTY;
    r.res.push({ h: h, how: how, t: Math.min(t, LIMIT), wrong: r.wrong, searches: r.searches }); bump('hunt:' + r.ids[r.i], how === 'ok', t); r.i++;
    if (how === 'ok') { r.msg = ''; setTimeout(nextHunt, 500); } else nextHunt();
  }
  function drawHunt() {
    var r = st.run, h = C.HUNT[r.ids[r.i]], res = search(r.q);
    root().innerHTML = '<div class="dr-card"><div class="dr-top"><span>Docs hunt ' + (r.i + 1) + ' of ' + r.ids.length + '</span><span class="dr-time" id="chTime" aria-label="Time left">' + fmt(LIMIT) + '</span></div>' +
      '<p class="dr-q">' + esc(h.q) + '</p><label class="pro-note" for="chQ">Search the offline page index (words from the task, an object name, a field):</label>' +
      '<input class="dr-in" id="chQ" type="text" autocomplete="off" spellcheck="false" value="' + esc(r.q) + '" placeholder="e.g. snapshot, toleration, imagePullSecrets">' +
      '<ul class="ch-res" id="chRes" aria-label="Matching pages">' + res.map(function (x) { var p = C.INDEX[x.i]; return '<li><button type="button" class="ch-pick" data-i="' + x.i + '"><b>' + esc(p.t) + '</b><span>' + esc(p.u.replace('https://kubernetes.io', '')) + '</span></button></li>'; }).join('') + (r.q && !res.length ? '<li class="pro-note">No page matches. Try a different word.</li>' : '') + '</ul>' +
      '<div class="dr-msg ' + (r.msg ? 'bad' : '') + '" id="chMsg" role="status" aria-live="polite">' + esc(r.msg || '') + '</div><div class="dr-sets"><button type="button" class="btn-secondary" id="chSkip">Skip (show the page)</button><button type="button" class="btn-secondary" id="chStop">Stop round</button></div>' +
      '<p class="pro-note">A wrong pick costs ' + PENALTY + ' seconds. Pick the one page you would open in the real docs.</p></div>';
    var q = document.getElementById('chQ'); q.focus(); try { q.setSelectionRange(q.value.length, q.value.length); } catch (e) { /* ignore */ }
    q.oninput = function () { r.q = q.value; r.searches++; var l = document.getElementById('chRes'), rs = search(r.q); l.innerHTML = rs.map(function (x) { var p = C.INDEX[x.i]; return '<li><button type="button" class="ch-pick" data-i="' + x.i + '"><b>' + esc(p.t) + '</b><span>' + esc(p.u.replace('https://kubernetes.io', '')) + '</span></button></li>'; }).join('') + (r.q && !rs.length ? '<li class="pro-note">No page matches. Try a different word.</li>' : ''); bindPicks(); };
    bindPicks();
    document.getElementById('chSkip').onclick = function () { endHunt('skip'); }; document.getElementById('chStop').onclick = function () { stop(); st.run.i = st.run.ids.length; finish(); };
  }
  function bindPicks() { Array.prototype.forEach.call(document.querySelectorAll('.ch-pick'), function (b) { b.onclick = function () { var r = st.run, h = C.HUNT[r.ids[r.i]], i = +b.dataset.i; if (i === h.a) endHunt('ok'); else { r.wrong++; r.msg = 'Not ' + C.INDEX[i].t + ': that page is about something else. +' + PENALTY + 's'; var m = document.getElementById('chMsg'); if (m) { m.textContent = r.msg; m.className = 'dr-msg bad'; } } }; }); }

  // ── YAML drills ──
  function startYaml() { var ids = shuffle(C.YAMLS.map(function (y, i) { return i; })).slice(0, st.n); st.run = { kind: 'yaml', ids: ids, i: 0, res: [], t0: 0, tries: 0 }; st.result = null; nextYaml(); }
  function nextYaml() {
    var r = st.run; stop(); if (r.i >= r.ids.length) return finish(); r.t0 = Date.now(); r.tries = 0; var y = C.YAMLS[r.ids[r.i]]; r.limit = y.par * 3; drawYaml();
    timer = setInterval(function () { var el = document.getElementById('chTime'), left = r.limit - (Date.now() - r.t0) / 1000; if (el) { el.textContent = fmt(left); el.classList.toggle('over', left < 10); } if (left <= 0) endYaml('time'); }, 500);
  }
  function endYaml(how, text) { var r = st.run; if (!r) return; stop(); var y = C.YAMLS[r.ids[r.i]], t = (Date.now() - r.t0) / 1000; r.res.push({ y: y, how: how, t: t, tries: r.tries }); bump('yaml:' + y.id, how === 'ok', t); r.i++; if (how === 'ok') setTimeout(nextYaml, 500); else nextYaml(); }
  function drawYaml() {
    var r = st.run, y = C.YAMLS[r.ids[r.i]];
    root().innerHTML = '<div class="dr-card"><div class="dr-top"><span>YAML repair ' + (r.i + 1) + ' of ' + r.ids.length + ' · ' + esc(y.title) + '</span><span class="dr-time" id="chTime" aria-label="Time left">' + fmt(r.limit) + '</span></div>' +
      '<p class="pro-note">Fix the manifest so it parses and says what it should. Check as often as you like; each check counts as a try. <b>Esc</b> then <b>Tab</b> leaves the editor.</p>' +
      '<label class="pro-note" for="chEd">Manifest</label><textarea class="dr-in ch-ed" id="chEd" rows="16" spellcheck="false" autocapitalize="off" autocomplete="off" wrap="off">' + esc(y.text) + '</textarea>' +
      '<div class="dr-msg" id="chMsg" role="status" aria-live="polite"></div><div class="dr-sets"><button type="button" class="btn-primary" id="chCheck">Check (Ctrl+Enter)</button><button type="button" class="btn-secondary" id="chSkip">Skip (show the fix)</button><button type="button" class="btn-secondary" id="chStop">Stop round</button></div>' +
      '<details class="ch-vim"><summary>vim keys for this one</summary><p class="pro-note">' + esc(y.tip) + '</p></details></div>';
    var ed = document.getElementById('chEd'), esc1 = false; ed.focus();
    ed.onkeydown = function (e) {
      if (e.key === 'Escape') { esc1 = true; return; }
      if (e.key === 'Tab' && !esc1 && !e.shiftKey) { e.preventDefault(); var s = ed.selectionStart; ed.value = ed.value.slice(0, s) + '  ' + ed.value.slice(ed.selectionEnd); ed.selectionStart = ed.selectionEnd = s + 2; return; }
      esc1 = false; if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) { e.preventDefault(); check(); }
    };
    function check() { r.tries++; var v = y.check(ed.value), m = document.getElementById('chMsg'); if (v.ok) { m.textContent = 'Correct.'; m.className = 'dr-msg good'; endYaml('ok'); } else { m.textContent = v.why; m.className = 'dr-msg bad'; } }
    document.getElementById('chCheck').onclick = check; document.getElementById('chSkip').onclick = function () { endYaml('skip'); }; document.getElementById('chStop').onclick = function () { stop(); r.i = r.ids.length; finish(); };
  }

  function finish() { var r = st.run; stop(); st.result = r; st.run = null; draw(); }
  function resultHtml(r) {
    if (!r.res.length) return '<div class="dr-card"><p>Nothing finished. Start a round when you are ready.</p></div>';
    var okc = r.res.filter(function (x) { return x.how === 'ok'; });
    if (r.kind === 'hunt') return '<div class="dr-card"><h3>Hunt finished: ' + okc.length + ' of ' + r.res.length + ' found' + (okc.length ? ' · median ' + Math.round(median(okc.map(function (x) { return x.t; }))) + 's' : '') + '</h3><table class="dr-tab"><thead><tr><th></th><th>Task</th><th>Time</th><th>Wrong picks</th><th>The page</th></tr></thead><tbody>' + r.res.map(function (x) { var p = C.INDEX[x.h.a]; return '<tr><td class="' + (x.how === 'ok' ? 'p' : 'f') + '">' + (x.how === 'ok' ? '✓' : (x.how === 'skip' ? '↷' : '✗')) + '</td><td>' + esc(x.h.q) + '</td><td>' + Math.round(x.t) + 's</td><td>' + x.wrong + '</td><td><a href="' + esc(p.u) + '" target="_blank" rel="noopener noreferrer">' + esc(p.t) + '</a><br><em>Look at ' + esc(x.h.where) + '.</em></td></tr>'; }).join('') + '</tbody></table><p class="pro-note">In the real exam, use the page\'s own search box with one or two precise words, then jump to the example with Ctrl+F. This index is a small offline subset, so real search results will differ.</p></div>';
    return '<div class="dr-card"><h3>YAML round finished: ' + okc.length + ' of ' + r.res.length + ' fixed' + (okc.length ? ' · median ' + Math.round(median(okc.map(function (x) { return x.t; }))) + 's' : '') + '</h3><table class="dr-tab"><thead><tr><th></th><th>Drill</th><th>Time</th><th>Par</th><th>Checks</th><th>The fix</th></tr></thead><tbody>' + r.res.map(function (x) { return '<tr><td class="' + (x.how === 'ok' ? 'p' : 'f') + '">' + (x.how === 'ok' ? '✓' : (x.how === 'skip' ? '↷' : '✗')) + '</td><td>' + esc(x.y.title) + '</td><td class="' + (x.how === 'ok' && x.t <= x.y.par * 2 ? 'p' : 'f') + '">' + Math.round(x.t) + 's</td><td>' + x.y.par + 's</td><td>' + x.tries + '</td><td>' + esc(x.y.fix) + '<br><em>' + esc(x.y.tip) + '</em></td></tr>'; }).join('') + '</tbody></table><p class="pro-note">The editor here is a plain text box, not vim. The vim keys shown are the real ones to practise on a node, where the exam gives you vim or nano.</p></div>';
  }
  function median(a) { a = a.slice().sort(function (x, y) { return x - y; }); return a.length ? a[Math.floor(a.length / 2)] : 0; }
  // skill meter: per-kind history of finished tasks, kept on this device only
  function meter(kind) {
    var lg = (load()['log:' + kind] || []), good = lg.filter(function (x) { return x.ok; });
    var what = kind === 'hunt' ? 'Doc-search skill' : 'YAML repair skill';
    if (lg.length < 3) return '<div class="cm-meter" id="cmMeter"><div class="cm-h">' + what + '</div><p class="pro-note">Finish three tasks to see your trend. Nothing leaves this device.</p></div>';
    var last = good.slice(-10), prev = good.slice(-20, -10), mL = median(last.map(function (x) { return x.t; })), mP = prev.length >= 3 ? median(prev.map(function (x) { return x.t; })) : null;
    var rate = Math.round(100 * lg.slice(-20).filter(function (x) { return x.ok; }).length / Math.min(20, lg.length));
    var goal = kind === 'hunt' ? 25 : 90, tier = !good.length ? 'Warming up' : mL <= goal ? 'Exam pace' : mL <= goal * 2 ? 'Getting quick' : 'Building habit';
    var trend = mP === null ? 'Not enough earlier runs to compare yet.' : (mL < mP ? 'Faster than before: median ' + mP + 's → ' + mL + 's.' : (mL > mP ? 'Slower than before: median ' + mP + 's → ' + mL + 's. Check what changed.' : 'Steady at ' + mL + 's.'));
    var pts = lg.slice(-20), W = 260, H = 48, mx = Math.max.apply(null, pts.map(function (x) { return x.t; }).concat([goal])), step = pts.length > 1 ? (W - 8) / (pts.length - 1) : 0;
    var dots = pts.map(function (x, i) { var cx = 4 + i * step, cy = H - 4 - (H - 8) * x.t / mx; return '<circle cx="' + cx.toFixed(1) + '" cy="' + cy.toFixed(1) + '" r="3" class="' + (x.ok ? 'cm-ok' : 'cm-no') + '"/>'; }).join('');
    var line = pts.map(function (x, i) { return (i ? 'L' : 'M') + (4 + i * step).toFixed(1) + ' ' + (H - 4 - (H - 8) * x.t / mx).toFixed(1); }).join(' ');
    var gy = (H - 4 - (H - 8) * goal / mx).toFixed(1);
    return '<div class="cm-meter" id="cmMeter"><div class="cm-h">' + what + ': <b>' + tier + '</b></div><div class="cm-row"><svg viewBox="0 0 ' + W + ' ' + H + '" role="img" aria-label="Time per task over your last ' + pts.length + ' tasks. Dots are filled when you succeeded. Dashed line is the exam-pace goal of ' + goal + ' seconds."><line x1="0" x2="' + W + '" y1="' + gy + '" y2="' + gy + '" class="cm-goal"/><path d="' + line + '" class="cm-line"/>' + dots + '</svg><ul><li>Success, last ' + Math.min(20, lg.length) + ': <b>' + rate + '%</b></li><li>Median time, last ' + last.length + ' wins: <b>' + mL + 's</b></li><li>Exam-pace goal: <b>' + goal + 's</b></li></ul></div><p class="pro-note">' + trend + '</p></div>';
  }
  function setup() {
    if (st.tab === 'hunt') return '<div class="dr-card"><h3>Docs hunt</h3><p class="pro-note">' + C.HUNT.length + ' tasks of the form “which official page covers this?”. Search a small offline index of ' + C.INDEX.length + ' kubernetes.io pages, pick the right one, 90 seconds each. Finding the page quickly is half of every doc-assisted task.</p><label class="pro-note" for="chN">Tasks per round</label> <select id="chN"><option>4</option><option selected>6</option><option>10</option></select> <button type="button" class="btn-primary" id="chGo">Start</button>' + meter('hunt') + '</div>';
    return '<div class="dr-card"><h3>YAML repair</h3><p class="pro-note">' + C.YAMLS.length + ' broken manifests: indentation, tabs, types, selectors, separators, repeated edits. Par time is what a practised person needs; you get three times that.</p><label class="pro-note" for="chN">Drills per round</label> <select id="chN"><option>3</option><option selected>4</option><option>6</option></select> <button type="button" class="btn-primary" id="chGo">Start</button>' + meter('yaml') + '</div>';
  }
  function tabs() { return '<div class="dr-tabs" role="tablist"><button type="button" role="tab" data-tab="cmd" aria-selected="false">⚡ Command drills</button><button type="button" role="tab" data-tab="race" aria-selected="false">📖 Doc races</button><button type="button" role="tab" data-tab="hunt" class="' + (st.tab === 'hunt' ? 'on' : '') + '" aria-selected="' + (st.tab === 'hunt') + '">🔎 Docs hunt</button><button type="button" role="tab" data-tab="yaml" class="' + (st.tab === 'yaml' ? 'on' : '') + '" aria-selected="' + (st.tab === 'yaml') + '">🧩 YAML repair</button></div>'; }
  function draw() {
    var el = root(); if (!el) return;
    if (st.run) return st.run.kind === 'hunt' ? drawHunt() : drawYaml();
    el.innerHTML = '<div class="section-header"><div class="section-tag">Speed</div><h2 class="section-title">Drills</h2><p class="section-desc">Short timed tasks for the habits the exam rewards. These two tabs train finding the right page and repairing manifests under time pressure.</p></div>' + tabs() + setup() + (st.result && st.result.kind === st.tab ? resultHtml(st.result) : '') + saved();
    document.getElementById('chGo').onclick = function () { st.n = parseInt(document.getElementById('chN').value, 10); st.tab === 'hunt' ? startHunt() : startYaml(); };
    Array.prototype.forEach.call(document.querySelectorAll('.dr-tabs button'), function (b) { b.onclick = function () { if (b.dataset.tab === 'hunt' || b.dataset.tab === 'yaml') { st.tab = b.dataset.tab; st.result = null; draw(); } else KL.craft.leave(b.dataset.tab); }; });
  }
  function saved() { var d = load(), n = Object.keys(d).filter(function (k) { return d[k].ok; }).length; return n ? '<p class="pro-note">Saved on this device: ' + n + ' of ' + (C.HUNT.length + C.YAMLS.length) + ' hunts and repairs completed at least once.</p>' : ''; }
  C.stop = stop; C.draw = draw; C.open = function (tab) { st.tab = tab; st.run = null; stop(); draw(); };
  window.addEventListener('hashchange', function () { if (!/^#drills/.test(location.hash) && st.run) { stop(); st.run = null; } });
})();

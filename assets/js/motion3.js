/* Three small rewards and cues: a milestone moment at 10, 50 and 100 fixed labs, a pop on mastery-map cells that moved since the last visit,
   and a highlight on the first command in the replay that went the wrong way. Transform and opacity only, 200-600 ms.
   Everything also works with data-motion=off or prefers-reduced-motion (the information is shown, only the movement is dropped). */
(function (root) {
  'use strict';
  var KL = root.KL = root.KL || {}, doc = root.document;
  function off() { return doc.documentElement.getAttribute('data-motion') === 'off' || (root.matchMedia && root.matchMedia('(prefers-reduced-motion: reduce)').matches); }
  function ls(k, v) { try { if (v === undefined) return root.localStorage.getItem(k); root.localStorage.setItem(k, v); } catch (e) { /* storage may be unavailable */ } return null; }
  function $(id) { return doc.getElementById(id); }
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }

  // ── 1. milestone moment ──
  var STEPS = [10, 50, 100], WORDS = { 10: 'Ten labs fixed. The habit is forming.', 50: 'Fifty labs fixed. That is real practice.', 100: 'One hundred labs fixed. Very few get here.' };
  function doneCount() { var n = 0; try { (KL.Labs && KL.Labs.list || []).forEach(function (l) { if (KL.store.labDone(l.id)) n++; }); } catch (e) { /* ignore */ } return n; }
  function seen() { try { return JSON.parse(ls('kubebreak:milestones') || '[]'); } catch (e) { return []; } }
  function milestone(n) {
    if (doc.querySelector('.ms-card')) return;
    var c = doc.createElement('div'); c.className = 'ms-card'; c.setAttribute('role', 'status');
    c.innerHTML = '<svg class="ms-ring" width="64" height="64" viewBox="0 0 64 64" aria-hidden="true"><circle cx="32" cy="32" r="28" class="ms-bg"/><circle cx="32" cy="32" r="28" class="ms-arc" pathLength="100"/></svg><div class="ms-n" aria-hidden="true">' + n + '</div><div class="ms-t"><b>' + n + ' labs</b><span>' + esc(WORDS[n]) + '</span></div><button type="button" class="ms-x" aria-label="Dismiss">×</button>';
    doc.body.appendChild(c);
    if (!off()) { void c.offsetWidth; c.classList.add('ms-in'); }
    var gone = false; function close() { if (gone) return; gone = true; c.classList.add('ms-out'); setTimeout(function () { c.remove(); }, off() ? 0 : 260); }
    c.querySelector('.ms-x').onclick = close; setTimeout(close, 6000);
  }
  root.addEventListener('kl:labdone', function () {
    setTimeout(function () {
      var n = doneCount(), s = seen(), hit = null;
      STEPS.forEach(function (m) { if (n >= m && s.indexOf(m) < 0) { s.push(m); hit = m; } });
      if (hit) { ls('kubebreak:milestones', JSON.stringify(s)); milestone(hit); }
    }, 900);
  });
  KL.milestone = { show: milestone, steps: STEPS, seen: seen };

  // ── 2. mastery map: cells that moved since the last visit pop once ──
  function masteryPop() {
    var host = $('vzMastery'); if (!host || host.dataset.pop === host.dataset.sig) return; host.dataset.pop = host.dataset.sig;
    var prev; try { prev = JSON.parse(ls('kubebreak:mastery-seen') || 'null'); } catch (e) { prev = null; }
    var now = {}, first = !prev;
    Array.prototype.forEach.call(host.querySelectorAll('.vz-hex'), function (h) {
      var m = /: (\d+) of (\d+) labs/.exec(h.getAttribute('title') || ''), k = (h.getAttribute('title') || '').split(':')[0]; if (!m) return; now[k] = +m[1];
      if (!first && (prev[k] || 0) < +m[1]) { h.classList.add('vz-pop'); if (+m[1] === +m[2]) h.classList.add('vz-full'); setTimeout(function () { h.classList.remove('vz-pop'); }, 900); }
    });
    ls('kubebreak:mastery-seen', JSON.stringify(now));
  }
  var pg = $('page-progress');
  if (pg && root.MutationObserver) new MutationObserver(function () { setTimeout(masteryPop, 0); }).observe(pg, { childList: true, subtree: true });

  // ── 3. replay: mark the first command that went wrong ──
  function replayHit() {
    var box = doc.querySelector('.rp-box'); if (!box || box.dataset.hit) return; box.dataset.hit = '1';
    var li = box.querySelector('.rp-you li.rp-fail') || box.querySelector('.rp-you li.rp-repeat'); if (!li) return;
    li.classList.add('rp-hit'); var tag = doc.createElement('em'); tag.className = 'rp-first'; tag.textContent = 'first miss'; li.appendChild(tag);
    if (!off()) { try { li.scrollIntoView({ block: 'nearest', behavior: 'smooth' }); } catch (e) { /* ignore */ } }
  }
  root.addEventListener('kl:result', function () { setTimeout(replayHit, 60); setTimeout(replayHit, 400); });
  KL.motion3 = { replayHit: replayHit, masteryPop: masteryPop };
})(typeof window !== 'undefined' ? window : globalThis);

/* Lab screen layout: five visible controls, a "next step" strip, a phone key row for the terminal, and a quieter reading column.
   Nothing is removed: the secondary tools are moved into a Tools panel with their handlers intact. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function $(i) { return document.getElementById(i); }
  var TOOLS = ['.lr-skinbox', '#lrTourBtn', '#lrMotion', '#lrBlast', '.pro-tools', '.lr-layout'];

  // ── 1. five visible controls: mode, Docs, Reset, Check, Tools ──
  function tools() {
    var bar = document.querySelector('.lr-bar'); if (!bar) return;
    var box = bar.querySelector('.lr-tools'), panel;
    if (!box) {
      box = document.createElement('div'); box.className = 'lr-tools';
      box.innerHTML = '<button type="button" class="btn-secondary" id="lrToolsBtn" aria-haspopup="true" aria-expanded="false" aria-controls="lrToolsPanel">⚙ Tools ▾</button><div class="lr-tools-panel" id="lrToolsPanel" role="group" aria-label="Lab tools" hidden></div>';
      bar.insertBefore(box, bar.querySelector(':scope > #lrDocsBtn') || bar.querySelector(':scope > #lrReset') || bar.querySelector(':scope > #lrCheck'));
      var btn = box.firstChild; panel = box.lastChild;
      function close(back) { panel.hidden = true; btn.setAttribute('aria-expanded', 'false'); if (back) btn.focus(); }
      btn.onclick = function () { var open = panel.hidden; panel.hidden = !open; btn.setAttribute('aria-expanded', String(open)); if (open) { var f = panel.querySelector('button,input,select'); if (f) f.focus(); } };
      document.addEventListener('click', function (e) { if (!panel.hidden && !box.contains(e.target)) close(false); });
      box.addEventListener('keydown', function (e) { if (e.key === 'Escape' && !panel.hidden) { e.stopPropagation(); close(true); } });
    }
    panel = box.lastChild;
    TOOLS.forEach(function (s) { var e = bar.querySelector(':scope > ' + s); if (e) panel.appendChild(e); });
    // on a phone Docs and Reset join the panel too, so the bar is mode, Tools and Check
    var phone = window.matchMedia && window.matchMedia('(max-width:760px)').matches;
    ['lrDocsBtn', 'lrReset'].forEach(function (id) { var e = $(id); if (!e) return; if (phone && e.parentNode === bar) panel.appendChild(e); else if (!phone && e.parentNode === panel) bar.insertBefore(e, bar.querySelector(':scope > #lrCheck')); });
    var pl = bar.querySelector('.lr-mode > label'); if (pl && pl.parentNode.classList.contains('lr-mode')) panel.appendChild(pl);
  }

  // ── 2. next step strip ──
  function nextStrip() {
    var ol = $('lrTasks'); if (!ol) return; var s = $('lrNext');
    if (!s) { s = document.createElement('div'); s.id = 'lrNext'; s.className = 'lr-next'; s.setAttribute('aria-live', 'polite'); ol.parentNode.insertBefore(s, ol); }
    var all = ol.querySelectorAll('.lr-task'), left = ol.querySelectorAll('.lr-task:not(.ok)'), done = all.length - left.length;
    if (!all.length) { s.hidden = true; return; } s.hidden = false;
    var bar0 = document.querySelector('.lr-bar'); if (bar0) bar0.style.setProperty('--lr-done', Math.round(100 * done / all.length) + '%');
    var t = left[0] && left[0].querySelector('.lr-t, .lr-title, b, strong, span:not(.lr-tick)');
    var txt = left[0] ? (t ? t.textContent : left[0].textContent).trim().replace(/\s+/g, ' ').slice(0, 110) : '';
    s.innerHTML = left.length ? '<span class="lr-next-k">Step ' + (done + 1) + ' of ' + all.length + '</span> <b>' + txt.replace(/[&<>]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;' }[c]; }) + '</b><span class="lr-next-p" role="img" aria-label="' + done + ' of ' + all.length + ' done">' + Array.prototype.map.call(all, function (x) { return '<i class="' + (x.classList.contains('ok') ? 'on' : '') + '"></i>'; }).join('') + '</span>' : '<span class="lr-next-k">All ' + all.length + ' tasks pass</span> <b>Read the debrief below.</b>';
  }

  // ── 3. phone key row ──
  var KEYS = [['Tab', 'Tab'], ['↑', 'ArrowUp'], ['↓', 'ArrowDown'], ['Ctrl-C', 'ctrlc'], ['-', '-'], ['=', '='], ['/', '/'], ['$', '$'], ['|', '|'], ['"', '"'], ["'", "'"], ['~', '~'], ['{', '{'], ['}', '}']];
  function keyrow() {
    var line = document.querySelector('.lr-line'), inp = $('lrIn'); if (!line || !inp || $('lrKeys')) return;
    var row = document.createElement('div'); row.id = 'lrKeys'; row.className = 'lr-keys'; row.setAttribute('role', 'toolbar'); row.setAttribute('aria-label', 'Extra keys for the terminal');
    row.innerHTML = KEYS.map(function (k) { return '<button type="button" tabindex="-1" data-k="' + k[1].replace(/"/g, '&quot;') + '" aria-label="' + ({ Tab: 'Tab, complete', ArrowUp: 'Previous command', ArrowDown: 'Next command', ctrlc: 'Control C, cancel' }[k[1]] || k[0]) + '">' + k[0] + '</button>'; }).join('');
    row.addEventListener('pointerdown', function (e) { e.preventDefault(); }); // keep the keyboard open
    row.addEventListener('click', function (e) {
      var b = e.target.closest('button'); if (!b) return; var k = b.dataset.k; inp.focus();
      if (k === 'ctrlc') inp.dispatchEvent(new KeyboardEvent('keydown', { key: 'c', ctrlKey: true, bubbles: true, cancelable: true }));
      else if (k.length > 1) inp.dispatchEvent(new KeyboardEvent('keydown', { key: k, bubbles: true, cancelable: true }));
      else { var s = inp.selectionStart == null ? inp.value.length : inp.selectionStart, en = inp.selectionEnd == null ? s : inp.selectionEnd; inp.value = inp.value.slice(0, s) + k + inp.value.slice(en); inp.setSelectionRange(s + 1, s + 1); }
    });
    line.parentNode.insertBefore(row, line);
    inp.addEventListener('focus', function () { setTimeout(function () { try { line.scrollIntoView({ block: 'center', behavior: 'smooth' }); } catch (e) { /* ignore */ } }, 250); });
  }

  // ── 4. quieter reading column: badges, tip and simulator note fold into one line ──
  function about() {
    var chips = document.querySelector('.lr-left .lr-chips'); if (!chips || document.querySelector('.lr-about')) return;
    var d = document.createElement('details'); d.className = 'lr-about'; var sum = document.createElement('summary');
    var diff = chips.querySelector('.lab-diff'), tm = Array.prototype.filter.call(chips.querySelectorAll('.tag'), function (x) { return /min/.test(x.textContent); })[0];
    sum.textContent = 'About this lab' + (diff ? ' · ' + diff.textContent : '') + (tm ? ' · ' + tm.textContent.replace('⏱ ', '') : ''); d.appendChild(sum);
    chips.parentNode.insertBefore(d, chips); d.appendChild(chips);
    [$('lrGhostTip'), document.querySelector('.lr-left .lr-pack')].forEach(function (x) { if (x) d.appendChild(x); });
  }

  if (window.matchMedia) { var mq = window.matchMedia('(max-width:760px)'); (mq.addEventListener ? mq.addEventListener.bind(mq, 'change') : mq.addListener.bind(mq))(function () { tools(); }); }
  function all() { var t = document.querySelector('.lr-title'); if (t && !t.title) t.title = t.textContent; tools(); about(); nextStrip(); keyrow(); }
  window.addEventListener('kl:runner', function () { [120, 600, 1400].forEach(function (ms) { setTimeout(all, ms); }); });
  window.addEventListener('kl:check', function () { setTimeout(nextStrip, 80); });
  window.addEventListener('kl:labdone', function () { setTimeout(nextStrip, 120); });
  KL.labChrome = { tools: tools, nextStrip: nextStrip, keyrow: keyrow, about: about };
})();

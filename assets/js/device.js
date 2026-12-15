/* Install and backup page (#device): put KubeDrill on a phone, check offline readiness, export a backup, preview an import before it is applied.
   Uses KL.progressIO (format 2 backups; older files still import). Nothing leaves the device. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function $(i) { return document.getElementById(i); }
  var deferred = null;
  window.addEventListener('beforeinstallprompt', function (e) { deferred = e; if ($('dvInstall')) draw(); });
  window.addEventListener('appinstalled', function () { deferred = null; if ($('dvRoot')) draw(); });
  var pending = null;
  function standalone() { return !!(navigator.standalone || (window.matchMedia && matchMedia('(display-mode: standalone)').matches)); }
  function platform() { var u = navigator.userAgent || ''; return /iphone|ipad|ipod/i.test(u) ? 'ios' : /android/i.test(u) ? 'android' : 'desktop'; }
  function last() { try { var t = parseInt(localStorage.getItem('kubedrill:lastExport'), 10); return t ? new Date(t) : null; } catch (e) { return null; } }
  function ago(d) { var days = Math.floor((Date.now() - d.getTime()) / 864e5); return d.toISOString().slice(0, 10) + (days <= 0 ? ' (today)' : ' (' + days + ' day' + (days === 1 ? '' : 's') + ' ago)'); }
  function offline() {
    var s = KL.pwa && KL.pwa.status ? KL.pwa.status() : null, sw = 'serviceWorker' in navigator;
    if (!sw) return 'This browser does not support offline install.';
    if (s && s.ready) return 'Ready: everything is saved on this device. You can use KubeDrill with no connection.';
    if (s && s.total) return 'Saving for offline: ' + s.done + ' of ' + s.total + ' files. Keep this page open until it finishes.';
    return 'Offline copy starts after the first visit over a normal (https) connection.';
  }
  function installCard() {
    var p = platform(), done = standalone();
    var steps = p === 'ios' ? '<ol><li>Open this page in <b>Safari</b>.</li><li>Tap the <b>Share</b> button.</li><li>Choose <b>Add to Home Screen</b>, then <b>Add</b>.</li></ol>' :
      p === 'android' ? '<ol><li>Open this page in <b>Chrome</b>.</li><li>Tap the <b>⋮</b> menu.</li><li>Choose <b>Install app</b> (or <b>Add to Home screen</b>).</li></ol>' :
      '<ol><li>In Chrome or Edge, look for the install icon at the right end of the address bar, or open the browser menu and choose <b>Install KubeDrill</b>.</li><li>On a phone, open this same address and follow the steps for your phone.</li></ol>';
    return '<div class="dv-card"><h3>Install on your phone</h3><p class="dv-state" id="dvState">' + (done ? '✓ You are running the installed app.' : deferred ? 'Your browser can install it with one tap.' : 'Install it from your browser menu.') + '</p>' +
      (deferred && !done ? '<div class="dv-row"><button class="btn-primary" id="dvInstall">Install KubeDrill</button></div>' : '') + (done ? '' : steps) +
      '<p>' + esc(offline()) + '</p><p>It opens full screen, keeps working offline, and stores your progress on the phone.</p></div>';
  }
  function backupCard() {
    var L = (KL.Labs && KL.Labs.list) || [], d = {}; try { d = KL.store.data ? KL.store.data() : {}; } catch (e) { /* ignore */ }
    var done = d && d.labs ? Object.keys(d.labs).length : 0, keys = KL.progressIO ? KL.progressIO.keys().length : 0, lx = last();
    return '<div class="dv-card"><h3>Back up or move your progress</h3><p>' + done + ' of ' + L.length + ' labs have progress, ' + keys + ' saved items on this device. Last backup: <b id="dvLast">' + (lx ? esc(ago(lx)) : 'never') + '</b>.</p>' +
      '<div class="dv-row"><button class="btn-primary" id="dvExp">⬇ Export backup (JSON)</button><label class="btn-secondary" style="cursor:pointer" for="dvImp">⬆ Import backup</label><input type="file" id="dvImp" accept="application/json,.json" class="sr-only"></div>' +
      '<div id="dvPrev" aria-live="polite"></div><p>To move to a new phone: export here, send the file to yourself, open KubeDrill on the new phone, import it. The file stays on your devices; nothing is uploaded.</p>' +
      '<div class="dv-row"><button class="btn-secondary" id="dvPersist">Ask the browser to keep my data</button></div><p id="dvPMsg" aria-live="polite"></p></div>';
  }
  function draw() {
    var root = $('dvRoot'); if (!root) return;
    root.innerHTML = '<div class="section-header"><div class="section-tag">Your device</div><h2 class="section-title">Install and back up</h2><p class="section-desc">Free, no account, no ads. Put KubeDrill on your phone like an app, and keep a backup so a cleared browser does not cost you your progress.</p></div><div class="dv-grid">' + installCard() + backupCard() + '</div>';
    var i = $('dvInstall'); if (i) i.onclick = function () { if (deferred) { deferred.prompt(); deferred.userChoice.finally(function () { deferred = null; draw(); }); } };
    $('dvExp').onclick = function () {
      try { localStorage.setItem('kubedrill:lastExport', String(Date.now())); } catch (e) { /* ignore */ }
      var a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([KL.progressIO.exportAll()], { type: 'application/json' })); a.download = 'kubedrill-backup-' + new Date().toISOString().slice(0, 10) + '.json'; document.body.appendChild(a); a.click(); a.remove(); setTimeout(function () { URL.revokeObjectURL(a.href); }, 1000);
      $('dvLast').textContent = ago(new Date());
    };
    $('dvImp').onchange = function () {
      var f = this.files[0]; if (!f) return; var rd = new FileReader(), box = $('dvPrev');
      rd.onload = function () {
        try {
          pending = KL.progressIO.parse(rd.result);
          box.innerHTML = '<div class="dv-sum"><b>This backup contains</b>: ' + pending.labs + ' lab' + (pending.labs === 1 ? '' : 's') + ' with progress' + (pending.kind === 'full' ? ', ' + pending.extraKeys + ' other saved item' + (pending.extraKeys === 1 ? '' : 's') : ' (older format, main progress only)') + (pending.saved ? ', saved ' + esc(String(pending.saved).slice(0, 10)) : '') + '.<br>Importing <b>replaces</b> the progress on this device with the file. Export first if you want to keep the current one.</div><div class="dv-row"><button class="btn-primary" id="dvApply">Replace my progress</button><button class="btn-secondary" id="dvCancel">Cancel</button></div>';
          $('dvApply').onclick = function () { try { KL.progressIO.apply(pending); box.innerHTML = '<p class="dv-state">✓ Imported. Reloading…</p>'; setTimeout(function () { location.reload(); }, 700); } catch (e) { box.innerHTML = '<p role="alert">✗ ' + esc(e.message) + '</p>'; } };
          $('dvCancel').onclick = function () { pending = null; box.innerHTML = ''; $('dvImp').value = ''; };
        } catch (e) { pending = null; box.innerHTML = '<p role="alert">✗ That file is not a KubeDrill backup (' + esc(e.message) + ').</p>'; }
      };
      rd.readAsText(f);
    };
    $('dvPersist').onclick = function () {
      var m = $('dvPMsg'); if (!(navigator.storage && navigator.storage.persist)) { m.textContent = 'This browser cannot do that. Export a backup instead.'; return; }
      navigator.storage.persist().then(function (ok) { m.textContent = ok ? '✓ The browser will keep your data unless you clear it yourself.' : 'The browser declined. Installing the app often helps; keep a backup either way.'; }).catch(function () { m.textContent = 'Could not ask. Export a backup instead.'; });
    };
  }
  KL.route('device', draw);
  window.addEventListener('kl:pwa', function () { if ($('dvState')) { var p = document.querySelector('#dvRoot .dv-card p:nth-of-type(2)'); if (p) p.textContent = offline(); } });
  KL.device = { draw: draw, platform: platform };
})();

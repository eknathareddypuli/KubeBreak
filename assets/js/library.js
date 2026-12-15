/* Library pages: real-world incidents (#incidents), common mistakes per lab (#mistakes, #mistakes/<lab id>), what changed by release (#changes)
   and free resources (#resources: official Kubernetes docs and openly licensed books only). Also adds a short panel inside each lab.
   Everything is local and works offline; the external links need a connection and are marked as such. */
(function () {
  'use strict';
  var KL = window.KL = window.KL || {};
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  function md(s) { return esc(s).replace(/`([^`]+)`/g, '<code>$1</code>'); }
  function $(i) { return document.getElementById(i); }
  function lab(id) { return KL.Labs && KL.Labs.byId && KL.Labs.byId[id]; }
  function labLinks(ids) { return ids.map(function (id) { var l = lab(id); return l ? '<a class="lib-lab" href="#lab/' + esc(id) + '">' + esc(l.num) + ' ' + esc(l.title) + '</a>' : ''; }).join(''); }
  function ext(u, t) { return '<a href="' + esc(u) + '" target="_blank" rel="noopener noreferrer">' + esc(t) + ' <span class="lib-ext" aria-hidden="true">↗</span><span class="sr-only"> (opens a new tab, needs internet)</span></a>'; }
  function head(tag, title, desc) { return '<div class="section-header"><div class="section-tag">' + tag + '</div><h2 class="section-title">' + title + '</h2><p class="section-desc">' + desc + '</p></div>'; }
  function chips(list, cur, attr) { return '<div class="gl-cats" role="group" aria-label="Filter">' + list.map(function (c) { return '<button type="button" class="gl-cat' + (cur === c[0] ? ' on' : '') + '" ' + attr + '="' + c[0] + '" aria-pressed="' + (cur === c[0]) + '">' + esc(c[1]) + '</button>'; }).join('') + '</div>'; }

  // ── Incidents ──
  var INC = { cat: 'all', open: '' };
  var CATS = [['all', 'All'], ['k8s', 'Kubernetes'], ['containers', 'Containers'], ['security', 'Security']];
  function incHtml() {
    var list = (KL.incidentLib || []).filter(function (i) { return INC.cat === 'all' || i.cat === INC.cat; });
    return list.map(function (i) {
      return '<details class="lib-card" id="inc-' + esc(i.id) + '"' + (INC.open === i.id ? ' open' : '') + '><summary><span class="lib-tag lib-' + i.cat + '">' + esc(CATS.filter(function (c) { return c[0] === i.cat; })[0][1]) + '</span> <b>' + esc(i.title) + '</b><span class="lib-meta">' + esc(i.org) + ' · ' + esc(i.date) + '</span></summary>' +
        '<div class="lib-body"><p>' + md(i.what) + '</p><h4>How it unfolded</h4><ol>' + i.chain.map(function (c) { return '<li>' + md(c) + '</li>'; }).join('') + '</ol><h4>What to take from it</h4><ul>' + i.lessons.map(function (c) { return '<li>' + md(c) + '</li>'; }).join('') + '</ul>' +
        '<h4>Check your own cluster</h4><p class="lib-note">Read-only commands. Run them on a real cluster you own; in the simulator some will show nothing.</p><pre class="lib-pre" tabindex="0" aria-label="Commands"><code>' + esc(i.check.join('\n')) + '</code></pre>' +
        '<h4>Practise the same failure class</h4><div class="lib-labs">' + labLinks(i.labs) + '</div><p class="lib-src">Primary source: ' + ext(i.src.u, i.src.t) + '</p></div></details>';
    }).join('') || '<p class="pro-note">Nothing in this filter.</p>';
  }
  function drawInc(rest) {
    var root = $('incRoot'); if (!root) return; if (rest) INC.open = rest.split('/')[0];
    root.innerHTML = head('Library', 'Real-world incidents', 'Public post-mortems from Kubernetes and container outages and security issues, each retold briefly with the chain of causes, what to take away, read-only commands to check your own cluster, and labs that practise the same kind of fault. These are learning summaries, not the companies\' own words: read the linked primary source for the full account.') +
      chips(CATS, INC.cat, 'data-c') + '<div class="lib-list" id="incList">' + incHtml() + '</div>' +
      '<p class="lib-foot">More public write-ups: ' + ext('https://k8s.af/', 'Kubernetes Failure Stories') + ', a collection of links to post-mortems.</p>';
    root.querySelectorAll('[data-c]').forEach(function (b) { b.onclick = function () { INC.cat = b.dataset.c; INC.open = ''; drawInc(); var on = root.querySelector('.gl-cat.on'); if (on) on.focus(); }; });
    if (INC.open) { var el = $('inc-' + INC.open); if (el) { el.open = true; try { el.scrollIntoView({ block: 'start' }); } catch (e) { /* ignore */ } } }
  }
  KL.route('incidents', function (rest) { INC.open = ''; if (rest) INC.cat = 'all'; drawInc(rest); });

  // ── Mistakes ──
  var MS = { q: '', track: 'all', open: '' };
  function withTrap() { return (KL.Labs ? KL.Labs.list : []).filter(function (l) { return l.trap && l.why && l.why.m; }); }
  function mistakeCard(l) {
    return '<details class="lib-card" id="mis-' + esc(l.id) + '"' + (MS.open === l.id ? ' open' : '') + '><summary><span class="lib-tag">' + esc(l.num) + '</span> <b>' + esc(l.title) + '</b></summary><div class="lib-body">' +
      '<h4>The tempting wrong move</h4><p>' + md(l.trap) + '</p><h4>Why it fails</h4><ul>' + l.why.m.map(function (m) { return '<li>' + md(m) + '</li>'; }).join('') + '</ul>' +
      (l.why.p ? '<h4>Check it yourself</h4><pre class="lib-pre" tabindex="0" aria-label="Commands"><code>' + esc(l.why.p) + '</code></pre>' : '') + '<p><a class="btn-secondary" href="#lab/' + esc(l.id) + '">Practise this lab</a></p></div></details>';
  }
  function misList() {
    var q = MS.q.trim().toLowerCase(), all = withTrap();
    var list = all.filter(function (l) { return (MS.track === 'all' || String(l.track).indexOf(MS.track) >= 0) && (!q || (l.title + ' ' + l.trap + ' ' + l.why.m.join(' ')).toLowerCase().indexOf(q) >= 0); });
    return '<p class="pro-note" id="misCount" aria-live="polite">' + list.length + ' of ' + all.length + ' labs shown. Read one before you start the lab, or after, to see what a quick fix would have cost.</p>' + list.map(mistakeCard).join('');
  }
  function drawMis(rest) {
    var root = $('misRoot'); if (!root) return; if (rest) MS.open = rest.split('/')[0];
    root.innerHTML = head('Library', 'Common mistakes', 'For each lab: the fix that looks right, why it is not, and a command that shows it. This is a page you can read in a minute per lab; there are no videos in the app, so it stays light, free and fully offline.') +
      '<div class="lib-tools"><label class="sr-only" for="misQ">Search mistakes</label><input id="misQ" class="tr-input" type="search" placeholder="Search, for example “restart”, “delete”, “selector”" value="' + esc(MS.q) + '" autocomplete="off">' + chips([['all', 'All tracks'], ['CKA', 'CKA'], ['CKAD', 'CKAD'], ['CKS', 'CKS']], MS.track, 'data-t') + '</div><div class="lib-list" id="misList">' + misList() + '</div>';
    var q = $('misQ'); q.oninput = function () { MS.q = q.value; $('misList').innerHTML = misList(); };
    root.querySelectorAll('[data-t]').forEach(function (b) { b.onclick = function () { MS.track = b.dataset.t; drawMis(); var on = root.querySelector('.gl-cat.on'); if (on) on.focus(); }; });
    if (MS.open) { var el = $('mis-' + MS.open); if (el) { el.open = true; try { el.scrollIntoView({ block: 'start' }); } catch (e) { /* ignore */ } } }
  }
  KL.route('mistakes', function (rest) { MS.open = ''; if (rest) { MS.q = ''; MS.track = 'all'; } drawMis(rest); });

  // ── What changed by release ──
  function target() { try { return KL.versions && KL.versions.getTarget ? KL.versions.getTarget() : ''; } catch (e) { return ''; } }
  function num(v) { var p = String(v).split('.'); return parseInt(p[0], 10) * 1000 + parseInt(p[1], 10); }
  var KIND = { removed: 'Removed', changed: 'Behaviour changed', stable: 'Became stable' };
  function drawChg() {
    var root = $('chgRoot'); if (!root) return; var t = target();
    root.innerHTML = head('Reference', 'What changed by release', 'The removals and behaviour changes that most often break old manifests and runbooks. ' + (t ? 'Your target version is <b>' + esc(t) + '</b>; changes at or before it are marked <b>in effect</b>.' : 'Set a target version on the Labs page to see which changes already apply to you.') + ' Always confirm against the official release notes for your exact version.') +
      '<div class="lib-list">' + KL.changes.map(function (c) {
        var on = t && num(c.v) <= num(t);
        return '<article class="lib-card lib-chg"><div class="lib-chg-h"><span class="lib-ver">' + esc(c.v) + '</span><span class="lib-tag lib-' + c.kind + '">' + KIND[c.kind] + '</span>' + (on ? '<span class="lib-tag lib-on">in effect</span>' : '') + '<b>' + esc(c.title) + '</b></div><p>' + md(c.body) + '</p><pre class="lib-pre" tabindex="0" aria-label="Commands"><code>' + esc(c.check) + '</code></pre>' + (c.labs.length ? '<div class="lib-labs">' + labLinks(c.labs) + '</div>' : '') + '</article>';
      }).join('') + '</div><p class="lib-foot">Official lists: ' + ext('https://kubernetes.io/docs/reference/using-api/deprecation-guide/', 'Kubernetes deprecated API migration guide') + ' · ' + ext('https://kubernetes.io/docs/', 'Kubernetes documentation') + '</p>';
  }
  KL.route('changes', drawChg);

  // ── Resources ──
  var DOCS = [
    ['Workloads: Pods, Deployments, Jobs', 'https://kubernetes.io/docs/concepts/workloads/', ['s02-imagepull', 's06-rollout-rollback', 's09-jobs']],
    ['Services, networking and DNS', 'https://kubernetes.io/docs/concepts/services-networking/', ['s04-no-endpoints', 's12-netpol-isolate', 's82-coredns-down']],
    ['Storage: volumes and claims', 'https://kubernetes.io/docs/concepts/storage/', []],
    ['Configuration: ConfigMaps, Secrets, resources', 'https://kubernetes.io/docs/concepts/configuration/', ['s05-config-error', 's18-secret-env', 's15-quota-limits']],
    ['Security: RBAC, Pod Security, secrets', 'https://kubernetes.io/docs/concepts/security/', ['s11-rbac-sa', 's21-psa-restricted', 's77-hardened-pod']],
    ['Debugging pods, services and nodes', 'https://kubernetes.io/docs/tasks/debug/', ['s01-pending-cpu', 's70-kubelet-down', 's177-cni-missing']],
    ['Administering a cluster (upgrades, certificates, etcd)', 'https://kubernetes.io/docs/tasks/administer-cluster/', ['s79-kubeadm-upgrade', 's63-etcd-backup', 's115-etcd-restore']],
    ['kubectl quick reference', 'https://kubernetes.io/docs/reference/kubectl/quick-reference/', []],
    ['Deprecated API migration guide', 'https://kubernetes.io/docs/reference/using-api/deprecation-guide/', []]
  ];
  var BOOKS = [
    { t: 'Kubernetes documentation', u: 'https://kubernetes.io/docs/', lic: 'CC BY 4.0', why: 'The reference for everything. Official, versioned, free to read and reuse with credit.' },
    { t: 'Cloud Native Glossary (CNCF)', u: 'https://glossary.cncf.io/', lic: 'Documentation CC BY 4.0, code Apache 2.0', why: 'Short, plain definitions of cloud-native terms. A good companion to the glossary in this app.' },
    { t: 'The Illustrated Children\'s Guide to Kubernetes (CNCF)', u: 'https://www.cncf.io/phippy/the-childrens-illustrated-guide-to-kubernetes/', lic: 'CC BY 4.0', why: 'A gentle story that explains why Kubernetes exists. Free to read and share.' },
    { t: 'Kubernetes The Hard Way (Kelsey Hightower)', u: 'https://github.com/kelseyhightower/kubernetes-the-hard-way', lic: 'Creative Commons per its README: check the repository for the exact terms before reuse', why: 'Build a cluster by hand to see what every component does. A tutorial more than a book.' },
    { t: 'Docker documentation', u: 'https://docs.docker.com/', lic: 'Source repository under Apache 2.0', why: 'For the container side: images, Dockerfiles, networking and the runtime.' }
  ];
  function drawRes() {
    var root = $('resRoot'); if (!root) return;
    root.innerHTML = head('Library', 'Free resources', 'Only the official Kubernetes documentation and openly licensed material. Nothing paid, no affiliate links, nothing from leaked or private exam content. Links open on the other site and need an internet connection; the rest of KubeDrill keeps working offline.') +
      '<h3 class="path-h">Read next to the labs</h3><div class="lib-list">' + BOOKS.map(function (b) { return '<article class="lib-card lib-res"><b>' + ext(b.u, b.t) + '</b><p>' + esc(b.why) + '</p><p class="lib-lic"><span class="lib-tag">Licence</span> ' + esc(b.lic) + '</p></article>'; }).join('') + '</div>' +
      '<h3 class="path-h">Official docs by topic, with matching labs</h3><div class="lib-list">' + DOCS.map(function (d) { return '<article class="lib-card lib-res"><b>' + ext(d[1], d[0]) + '</b>' + (d[2].length ? '<div class="lib-labs">' + labLinks(d[2]) + '</div>' : '') + '</article>'; }).join('') + '</div>' +
      '<p class="lib-foot">Licences are taken from each project\'s own site or repository and can change: check them before you copy anything. KubeDrill does not use or link leaked exam questions, and nothing here promises an exam result. See also ' + '<a href="#incidents">real-world incidents</a> and <a href="#changes">what changed by release</a>.</p>';
  }
  KL.route('resources', drawRes);

  // ── Panel inside a lab ──
  function inLab() {
    var r = KL.runner && KL.runner.cur && KL.runner.cur(); if (!r || !r.lab || document.querySelector('.lr-lib')) return;
    var host = document.querySelector('.lr-real') || document.querySelector('.lr-about') || document.querySelector('.lr-left .lr-chips'); if (!host) return;
    var l = r.lab, inc = (KL.incidentLib || []).filter(function (i) { return i.labs.indexOf(l.id) >= 0; }), chg = KL.changesFor ? KL.changesFor(l) : [], mis = !!(l.trap && l.why);
    if (!inc.length && !chg.length && !mis) return;
    var d = document.createElement('details'); d.className = 'lr-lib';
    var n = inc.length + chg.length + (mis ? 1 : 0);
    d.innerHTML = '<summary>Real world and versions: ' + n + ' note' + (n === 1 ? '' : 's') + '</summary><div class="lib-body">' +
      (mis ? '<p>' + '<a href="#mistakes/' + esc(l.id) + '">Common mistakes for this lab</a></p>' : '') +
      (inc.length ? '<h4>Seen in the real world</h4><ul>' + inc.map(function (i) { return '<li><a href="#incidents/' + esc(i.id) + '">' + esc(i.org) + ': ' + esc(i.title) + '</a></li>'; }).join('') + '</ul>' : '') +
      (chg.length ? '<h4>Version notes</h4><ul>' + chg.map(function (c) { return '<li><b>' + esc(c.v) + '</b> ' + md(c.title) + '. <a href="#changes">Details</a></li>'; }).join('') + '</ul>' : '') + '</div>';
    host.parentNode.insertBefore(d, host.nextSibling);
  }
  window.addEventListener('kl:runner', function () { [250, 800, 1600].forEach(function (ms) { setTimeout(inLab, ms); }); });
  KL.library = { drawInc: drawInc, drawMis: drawMis, drawChg: drawChg, drawRes: drawRes, withTrap: withTrap };
})();

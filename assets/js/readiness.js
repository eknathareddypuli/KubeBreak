/* Readiness RANGE (never a single number, never a pass prediction). Inputs: your recent timed-exam scores for the track, how many skills
   you have practised, and how many labs needed the full answer. Everything is computed from local progress. */
(function () {
  'use strict';
  var KL = window.KL, store = KL.store;
  function esc(s) { return String(s).replace(/[&<>"]/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]; }); }
  var PASS = { CKA: 66, CKAD: 66, CKS: 67 };   // published pass marks
  function exams(track) { return store.data().exams.filter(function (e) { return String(e.track || '').split(' ')[0] === track; }); }
  function covOf(track) { var C = KL.COMP; if (!C) return null; var tot = 0, done = 0; C.ids(track).forEach(function (id) { var labs = C.labsFor(id).filter(function (l) { return KL.Labs.byId[l]; }); if (C.nosim[id] && !labs.length) return; tot++; if (labs.some(function (l) { return store.labDone(l); })) done++; }); return tot ? done / tot : 0; }
  KL.readiness = function (track) {
    var ex = exams(track), last = ex.slice(-3).map(function (e) { return e.pct; }), pass = PASS[track] || 66, cov = covOf(track), n = ex.length;
    var r = { track: track, n: n, pass: pass, cov: cov, lo: last.length ? Math.min.apply(null, last) : null, hi: last.length ? Math.max.apply(null, last) : null, level: 'unknown', notes: [] };
    if (n < 2) r.level = 'unknown';
    else if (r.lo >= pass + 9 && cov >= 0.8 && n >= 3) r.level = 'strong';
    else if (r.lo >= pass) r.level = 'borderline';
    else r.level = 'notyet';
    if (cov !== null && cov < 0.7) r.notes.push('You have practised ' + Math.round(cov * 100) + '% of the ' + track + ' skills. Open the coverage list and fill the gaps; an exam samples across the whole curriculum.');
    var rev = KL.fade ? KL.fade.list().filter(function (l) { return (l.track || []).indexOf(track) >= 0; }).length : 0;
    if (rev) r.notes.push(rev + ' lab' + (rev > 1 ? 's' : '') + ' needed the full answer. Redo ' + (rev > 1 ? 'them' : 'it') + ' without hints (see Revisit on the Labs page).');
    return r;
  };
  var HEAD = { unknown: 'Not enough timed attempts yet', notyet: 'Not ready yet: keep practising', borderline: 'Borderline: practise more', strong: 'Looking good in the simulator: keep practising' };
  KL.readinessHtml = function (track) {
    var r = KL.readiness(track), h = '<section class="rd rd-' + r.level + '" aria-label="Readiness range for ' + esc(track) + '"><h3>🎯 Readiness range · ' + esc(track) + '</h3>';
    if (r.lo === null) h += '<p class="rd-line"><b>' + HEAD.unknown + '.</b> Take 2 or more timed exams for ' + esc(track) + ' (Exam page). A range needs at least two scores; one score is luck.</p>';
    else {
      var lo = Math.max(0, Math.min(100, r.lo)), hi = Math.max(lo, Math.min(100, r.hi));
      h += '<p class="rd-line"><b>' + HEAD[r.level] + '.</b> Your last ' + Math.min(3, r.n) + ' timed exam' + (r.n > 1 ? 's' : '') + ' scored <b>' + r.lo + '% to ' + r.hi + '%</b> (pass mark ' + r.pass + '%). ' + (r.n < 2 ? 'Take at least one more for a range.' : '') + '</p>' +
        '<div class="rd-bar" role="img" aria-label="Score range ' + r.lo + ' to ' + r.hi + ' percent, pass mark ' + r.pass + '"><i class="rd-band" style="left:' + lo + '%;width:' + Math.max(2, hi - lo) + '%"></i><i class="rd-pass" style="left:' + r.pass + '%"></i><span class="rd-pl" style="left:' + r.pass + '%">pass ' + r.pass + '</span></div>';
    }
    h += r.notes.map(function (x) { return '<p class="rd-note">• ' + esc(x) + '</p>'; }).join('');
    h += '<p class="rd-foot"><b>Practise more before you sit the real exam.</b> This range comes from simulator labs: it cannot predict a real result. The real exam is proctored and timed on live clusters, with unfamiliar wording and less hand-holding, and simulator scores usually run higher than real ones. Repeat the labs without hints, practise on a real cluster (kind or minikube), and use the practice environment that comes with your exam registration.</p></section>';
    return h;
  };

  // Per-domain meter: for each official domain (published weight) show practice done, the latest full-mock score in it, and reviews due.
  // "Spend next" orders domains by weight x gap. It is a study guide computed from this device's progress, not a prediction.
  KL.domainMeter = function (track) {
    var E = KL.exam, CU = E && E.CURR && E.CURR[track]; if (!CU || !E.bucket) return null;
    var due = {}; try { KL.labReview.due().forEach(function (id) { var l = KL.Labs.byId[id]; if (l && (l.track || []).indexOf(track) >= 0) { var d = E.bucket(track, l); due[d] = (due[d] || 0) + 1; } }); } catch (e) { /* ignore */ }
    var last = {}; exams(track).forEach(function (e) { (e.doms || []).forEach(function (d) { last[d[0]] = d[1]; }); });
    var tot = {}, done = {}; KL.Labs.list.forEach(function (l) { if ((l.track || []).indexOf(track) < 0) return; var d = E.bucket(track, l); tot[d] = (tot[d] || 0) + 1; if (store.labDone(l.id)) done[d] = (done[d] || 0) + 1; });
    return CU.map(function (c) {
      var n = tot[c[0]] || 0, dn = done[c[0]] || 0, cov = n ? dn / n : 0, m = last[c[0]], strength = m === undefined ? cov : (cov * 0.4 + (m / 100) * 0.6);
      return { name: c[0], w: c[1], n: n, done: dn, cov: cov, mock: m === undefined ? null : m, due: due[c[0]] || 0, gap: c[1] * (1 - strength) + (due[c[0]] || 0) * 0.5 };
    });
  };
  KL.domainMeterHtml = function (track) {
    var rows = KL.domainMeter(track); if (!rows) return '';
    var next = rows.slice().sort(function (a, b) { return b.gap - a.gap; })[0];
    return '<section class="rd rd-dom" aria-label="Readiness by domain for ' + esc(track) + '"><h3>🧭 By domain · ' + esc(track) + '</h3><table class="rd-dt"><thead><tr><th scope="col">Domain (published weight)</th><th scope="col">Labs done</th><th scope="col">Last full mock</th><th scope="col">Due</th></tr></thead><tbody>' + rows.map(function (r) {
      return '<tr' + (r === next ? ' class="rd-next"' : '') + '><th scope="row">' + esc(r.name) + ' <span class="rd-w">' + r.w + '%</span></th><td><span class="rd-mini" role="img" aria-label="' + Math.round(r.cov * 100) + ' percent of labs done"><i style="width:' + Math.round(r.cov * 100) + '%"></i></span> ' + r.done + '/' + r.n + '</td><td>' + (r.mock === null ? '–' : r.mock + '%') + '</td><td>' + (r.due || '–') + '</td></tr>'; }).join('') + '</tbody></table>' +
      '<p class="rd-line"><b>Spend the next hour on:</b> ' + esc(next.name) + ' (' + next.w + '% of the exam' + (next.done < next.n ? ', ' + (next.n - next.done) + ' labs not yet done' : '') + (next.due ? ', ' + next.due + ' due for review' : '') + ').</p>' +
      '<p class="rd-foot">Built from this device only: labs done, your latest full-mock score per domain, and reviews due. Weights are the published ones for the exam; a high bar here does not predict a result.</p></section>';
  };
  window.addEventListener('kl:store', function () { /* coverage page re-renders itself on kl:store */ });
})();

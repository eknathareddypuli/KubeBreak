// Data checks for the incident library, version changes, resources and manifest. No browser needed.
global.window = global; const fs = require('fs'), path = require('path'), root = path.join(__dirname, '..');
const Labs = require('../assets/js/labs-engine.js'); global.KL = global.KL || {};
fs.readdirSync(path.join(root, 'assets/js/data')).filter(f => /^labs-sim-|^traps-|^debrief/.test(f)).sort().forEach(f => require('../assets/js/data/' + f));
require('../assets/js/data/lab-meta.js'); require('../assets/js/data/incidents.js'); require('../assets/js/data/changes.js');
let bad = 0; const ok = (c, m) => { console.log((c ? '✔ ' : '✘ ') + m); if (!c) bad = 1; };
const ids = new Set(Labs.list.map(l => l.id));
const inc = KL.incidentLib;
ok(inc.length >= 7, 'at least 7 incidents (' + inc.length + ')');
ok(new Set(inc.map(i => i.id)).size === inc.length, 'incident ids are unique');
inc.forEach(i => {
  ok(['k8s', 'containers', 'security'].includes(i.cat), i.id + ': valid category');
  ok(i.title && i.org && /^\d{4}-\d{2}-\d{2}$/.test(i.date) && i.what, i.id + ': title, org, date, summary');
  ok(i.chain.length >= 3 && i.lessons.length >= 3 && i.check.length >= 2, i.id + ': chain, lessons and check commands present');
  ok(i.check.every(c => /^kubectl /.test(c)), i.id + ': check commands are kubectl and read-only');
  ok(!i.check.some(c => /\b(delete|apply|create|patch|edit|replace|drain|cordon|scale)\b/.test(c)), i.id + ': no mutating verbs in check commands');
  ok(i.labs.length >= 3 && i.labs.every(l => ids.has(l)), i.id + ': every linked lab exists (' + i.labs.filter(l => !ids.has(l)) + ')');
  ok(/^https:\/\//.test(i.src.u) && i.src.t, i.id + ': https primary source');
  const words = [i.what, ...i.chain, ...i.lessons].join(' ').split(/\s+/).length; ok(words < 330, i.id + ': summary stays short (' + words + ' words)');
});
['cat', 'security', 'containers'].length; ok(['k8s', 'containers', 'security'].every(c => inc.some(i => i.cat === c)), 'every category has an incident');
const ch = KL.changes;
ok(ch.length >= 6, 'version changes listed (' + ch.length + ')');
ch.forEach(c => { ok(/^1\.\d+$/.test(c.v) && ['removed', 'changed', 'stable'].includes(c.kind) && c.title && c.body && c.check, 'change ' + c.v + ' ' + c.title.slice(0, 30) + ': fields'); ok(c.labs.every(l => ids.has(l)), 'change ' + c.v + ': labs exist'); });
const m = JSON.parse(fs.readFileSync(path.join(root, 'manifest.webmanifest'), 'utf8'));
ok(m.id && m.name && m.short_name && m.start_url && m.display === 'standalone', 'manifest: id, names, start_url, standalone');
const purposes = m.icons.map(i => i.purpose); ok(purposes.includes('maskable') && purposes.includes('any'), 'manifest: separate any and maskable icons');
ok(m.icons.every(i => i.purpose !== 'any maskable'), 'manifest: no combined "any maskable" entry');
ok(m.icons.every(i => fs.existsSync(path.join(root, i.src))), 'manifest: every icon file exists');
ok(m.shortcuts.length >= 3 && m.shortcuts.every(s => s.url.startsWith('./#') && fs.existsSync(path.join(root, s.icons[0].src))), 'manifest: shortcuts have urls and icons');
// resources page: only the allow-listed sources, no tracking params
const src = fs.readFileSync(path.join(root, 'assets/js/library.js'), 'utf8');
const urls = [...src.matchAll(/https:\/\/[^'"\s)]+/g)].map(x => x[0]).filter(u => !/^https:\/\/(kubernetes\.io|glossary\.cncf\.io|www\.cncf\.io|github\.com\/kelseyhightower|docs\.docker\.com|k8s\.af)/.test(u));
ok(urls.length === 0, 'library.js links only to the allow-listed free sources ' + JSON.stringify(urls));
ok(!/[?&](utm_|ref=|aff|tag=)/.test(src + fs.readFileSync(path.join(root, 'assets/js/data/incidents.js'), 'utf8')), 'no tracking or affiliate parameters');
ok(!/leanpub|amazon\.|gumroad|packt|oreilly/i.test(src), 'no paid-book links on the resources page');
console.log(bad ? 'FAILED' : 'all ok'); process.exit(bad);

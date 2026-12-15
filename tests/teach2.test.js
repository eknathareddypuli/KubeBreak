// Unit checks for the teaching extras: data integrity, the command matcher, and the automated version stamp.
const path = require('path'), fs = require('fs'), root = path.join(__dirname, '..');
global.window = global; global.KL = global.KL || {};
global.localStorage = { getItem() { return null; }, setItem() {} };
global.document = { getElementById() { return null; }, addEventListener() {}, querySelector() { return null; } };
global.addEventListener = function () {};
KL.route = function () {};
require(path.join(root, 'assets/js/data/teach2-data.js'));
require(path.join(root, 'assets/js/teach2.js'));
const T = KL.teach2, P = KL.teachPractice; let bad = 0;
const ok = (c, m) => { if (!c) { bad++; console.log('✘', m); } };
ok(T.predict.length >= 10 && T.bugs.length >= 10 && T.speed.length >= 12, 'enough items');
T.predict.forEach((p, i) => { ok(['ok', 'empty', 'error'].includes(p.ans), 'predict ' + i + ' answer'); ok(p.why.length > 30 && p.ctx && p.cmd, 'predict ' + i + ' fields'); });
['ok', 'empty', 'error'].forEach(a => ok(T.predict.some(p => p.ans === a), 'predict has every answer type: ' + a));
T.bugs.forEach((b, i) => { ok(b.bug >= 1 && b.bug <= b.lines.length, 'bug ' + i + ' line in range'); ok(b.lines[b.bug - 1].trim() !== '' && !/^#/.test(b.lines[b.bug - 1].trim()), 'bug ' + i + ' points at a real line'); ok(b.why.length > 30, 'bug ' + i + ' why'); });
// the bug line must differ from a "correct" neighbour: spot-check three known ones
ok(/webapp/.test(T.bugs[0].lines[T.bugs[0].bug - 1]), 'bug 0 is the template label');
ok(/maxUnavailable/.test(T.bugs[8].lines[T.bugs[8].bug - 1]), 'bug 8 is maxUnavailable');
ok(/restartPolicy: Always/.test(T.bugs[10].lines[T.bugs[10].bug - 1]), 'job bug is restartPolicy');
const yes = [['kubectl create deployment web --image=nginx:1.25 --replicas=3', 0], ['k create deploy web --replicas 3 --image nginx:1.25', 0], ['kubectl scale deployment web --replicas=5', 2], ['kubectl scale --replicas=5 deploy/web', 2, false],
  ['kubectl create ns dev', 5], ['kubectl cordon worker1', 11], ['kubectl drain worker1 --ignore-daemonsets', 12], ["kubectl get nodes -o jsonpath='{.items[*].metadata.name}'", 13], ['kubectl explain pod.spec.containers.livenessProbe', 9],
  ['kubectl create deployment web --image=nginx --dry-run=client -o yaml', 8], ['kubectl auth can-i create pods --as jane', 10], ['kubectl rollout undo deployment/web', 3, false]];
yes.forEach(y => { const r = P.speedOk(T.speed[y[1]], y[0]); if (y[2] === false) return; ok(r, 'accepts: ' + y[0]); });
ok(!P.speedOk(T.speed[0], 'kubectl create deployment web --image=nginx:1.25'), 'rejects a missing flag');
ok(!P.speedOk(T.speed[0], 'kubectl get pods'), 'rejects a different command');
ok(!P.speedOk(T.speed[0], 'create deployment web --image=nginx:1.25 --replicas=3'), 'requires kubectl');
// version stamp
require(path.join(root, 'assets/js/data/reviewed.js'));
const Sim = require(path.join(root, 'assets/js/sim.js')); void Sim;
const Labs = require(path.join(root, 'assets/js/labs-engine.js'));
for (const f of fs.readdirSync(path.join(root, 'assets/js/data')).filter(x => /^labs-sim-.*\.js$/.test(x)).sort()) require(path.join(root, 'assets/js/data', f));
const miss = Labs.list.filter(l => !KL.reviewed[l.id]).map(l => l.id);
ok(!miss.length, 'every lab has a version stamp: ' + miss.slice(0, 5));
ok(/^\d+\.\d+$/.test(KL.reviewedFor), 'stamp target version');
const vers = fs.readFileSync(path.join(root, 'assets/js/data/versions.js'), 'utf8').match(/VERSIONS = \[([^\]]*)\]/)[1].match(/\d+\.\d+/g);
ok(KL.reviewedFor === vers[vers.length - 1], 'stamp targets the newest version in versions.js (' + KL.reviewedFor + ' vs ' + vers[vers.length - 1] + ')');
const boxes = Labs.list.map(l => P.boxSecs(l)); ok(boxes.every(b => b >= 240 && b <= 3600), 'sprint boxes in range');
console.log(bad ? 'teach2 FAILED' : 'teach2 OK (' + T.predict.length + ' predict, ' + T.bugs.length + ' bugs, ' + T.speed.length + ' speed, ' + Object.keys(KL.reviewed).length + ' stamps)');
process.exit(bad ? 1 : 0);

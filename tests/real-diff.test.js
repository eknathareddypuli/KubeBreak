// Real-cluster notes: every lab gets 2-6 notes, every rule is used by some lab, texts are present, and no note claims the simulator is identical.
const path=require('path'),fs=require('fs');global.window=global;
const Sim=require('../assets/js/sim.js');['sim-shell','sim-kubectl','sim-kubectl2','sim-kubectl3','sim-faults','sim-faults2','sim-extras','sim-linux','sim-csr','sim-explain'].forEach(f=>{try{require('../assets/js/'+f+'.js')}catch(e){}});
const Labs=require('../assets/js/labs-engine.js');global.KL=global.KL||{};KL.Labs=Labs;
for(const f of fs.readdirSync(path.join(__dirname,'../assets/js/data')).filter(x=>/^labs-sim-.*\.js$/.test(x)).sort())require('../assets/js/data/'+f);
require('../assets/js/real-diff.js');
let bad=0;const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}};
const used={};let min=99,max=0;
Labs.list.forEach(l=>{const n=KL.realDiff.notes(l);min=Math.min(min,n.length);max=Math.max(max,n.length);ok(n.length>=2&&n.length<=6,l.id+' has 2-6 notes ('+n.length+')');n.forEach(x=>used[x.id]=(used[x.id]||0)+1)});
KL.realDiff.rules.forEach(r=>{ok(r[2]&&r[3]&&r[4]&&r[4].length>40,r[0]+' is complete');ok(used[r[0]]>0,'rule '+r[0]+' applies to at least one lab');ok(!/identical|exactly like|same as a real/i.test(r[3]+r[4]),r[0]+' makes no equivalence claim')});
const ids=KL.realDiff.rules.map(r=>r[0]);ok(new Set(ids).size===ids.length,'rule ids unique');
console.log(bad?'FAILED':'real-diff OK: '+Labs.list.length+' labs, notes per lab '+min+'-'+max+', rules used: '+Object.keys(used).length+'/'+ids.length);process.exit(bad?1:0)

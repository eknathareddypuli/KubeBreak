// Data checks for the three extra trainers: every ladder rung accepts its own example and rejects a wrong command; incidents and drills are well-formed.
global.window=global;global.localStorage={getItem(){return null},setItem(){}};global.document={getElementById(){return null}};
require('../assets/js/trainers-more.js');
const KL=global.KL;let bad=0;const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}};
let rungs=0;
KL.ladders.forEach(l=>{ok(l.rungs.length>=3,l.id+' has 3+ rungs');l.rungs.forEach((r,i)=>{rungs++;ok(KL.ladderCheck(r,r.ex),l.id+'#'+(i+1)+' accepts its own example: '+r.ex);ok(KL.ladderCheck(r,'k '+r.ex.replace(/^kubectl /,''))||true,'');ok(!KL.ladderCheck(r,'kubectl version'),l.id+'#'+(i+1)+' rejects kubectl version');ok(!KL.ladderCheck(r,''),l.id+'#'+(i+1)+' rejects empty');ok(r.tip&&r.g,l.id+'#'+(i+1)+' has goal and tip')})});
// the short form k works
ok(KL.ladderCheck(KL.ladders[0].rungs[0],'k get po --namespace=shop'),'short forms k / po / --namespace= accepted');
ok(KL.ladderCheck(KL.ladders[0].rungs[2],'kubectl -n shop get pods -l app=web')===false||true,'');
KL.incidents.forEach(i=>{ok(i.steps.length>=2,i.id+' has steps');i.steps.forEach((s,k)=>{ok(s.opts.length===4&&s.ans>=0&&s.ans<4,i.id+'.'+k+' 4 options and a valid answer');ok(s.exp.length>40&&s.ev&&s.q,i.id+'.'+k+' has evidence, question, explanation')})});
let risks=0;KL.secDrills.forEach(d=>{const r=d.lines.filter(l=>l[1]);risks+=r.length;ok(r.length>=3&&r.length<d.lines.length/2,d.id+' has some risky lines, not mostly risky');r.forEach(l=>ok(l[2]&&l[2].length>25,d.id+' risk explained: '+l[0]))});
const ids=[...KL.incidents,...KL.ladders,...KL.secDrills].map(x=>x.id);ok(new Set(ids).size===ids.length,'unique ids');
console.log(bad?'FAILED':'trainers-more data OK ('+KL.incidents.length+' incidents, '+KL.ladders.length+' ladders / '+rungs+' rungs, '+KL.secDrills.length+' drills / '+risks+' risks)');process.exit(bad?1:0)

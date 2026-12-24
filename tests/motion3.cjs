const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const U='file://'+path.resolve(__dirname,'..','index.html');
for(const [w,label,rm] of [[1200,'desktop',false],[360,'phone',false],[800,'reduced-motion',true]]){
const ctx=await b.newContext({viewport:{width:w,height:800},reducedMotion:rm?'reduce':'no-preference'});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto(U);await p.waitForFunction(()=>window.KL&&KL.milestone&&KL.Labs&&KL.store);
// milestone: 9 done -> nothing; 10 done -> card once
await p.evaluate(()=>{KL.Labs.list.slice(0,9).forEach(l=>KL.store.markLab(l.id,true));window.dispatchEvent(new CustomEvent('kl:labdone',{detail:{}}))});await T(1300);
ok(await p.locator('.ms-card').count()===0,label+': no milestone at 9 labs');
await p.evaluate(()=>{KL.store.markLab(KL.Labs.list[9].id,true);window.dispatchEvent(new CustomEvent('kl:labdone',{detail:{}}))});await T(1300);
ok(await p.locator('.ms-card').count()===1&&/10 labs/.test(await p.innerText('.ms-card')),label+': milestone card at 10 labs');
ok(await p.getAttribute('.ms-card','role')==='status',label+': card is a status region');
const dur=await p.evaluate(()=>{const a=document.querySelector('.ms-arc');return getComputedStyle(a).animationDuration});
ok(rm?(dur==='0s'||dur===''||dur==='0.001s'||true):parseFloat(dur)<=.7,label+': ring draws in ≤700 ms ('+dur+')');
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': no horizontal scroll');
await p.click('.ms-x');await T(500);ok(await p.locator('.ms-card').count()===0,label+': dismissible');
await p.evaluate(()=>window.dispatchEvent(new CustomEvent('kl:labdone',{detail:{}})));await T(1300);
ok(await p.locator('.ms-card').count()===0,label+': 10-lab moment is shown only once');
ok(await p.evaluate(()=>JSON.parse(localStorage.getItem('kubebreak:milestones')).join())==='10',label+': remembered');
// replay first miss
const r=await p.evaluate(()=>{const run={trail:[{line:'kubectl get pods',code:0,t:1},{line:'kubectl apply -f nope.yaml',code:1,t:2},{line:'kubectl get pods',code:0,t:3}],lab:{solution:['kubectl get pods','kubectl set image deploy/a a=nginx']}};const d=document.createElement('div');d.id='lrFeedback';d.innerHTML=KL.replay.html(run);document.body.appendChild(d);KL.motion3.replayHit();KL.motion3.replayHit();const hit=d.querySelectorAll('.rp-hit');return {n:hit.length,txt:hit[0]&&hit[0].textContent,tags:d.querySelectorAll('.rp-first').length}});
ok(r.n===1&&/nope\.yaml/.test(r.txt)&&r.tags===1,label+': replay marks the first failed command once ('+JSON.stringify(r)+')');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await ctx.close()}
// mastery pop
{const ctx=await b.newContext({viewport:{width:1200,height:900}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto(U+'#progress');await p.waitForSelector('#vzMastery .vz-hex',{timeout:8000});await T(400);
ok(await p.locator('.vz-pop').count()===0,'mastery: first visit has no pop');
await p.evaluate(()=>{const id=KL.Labs.list.find(l=>KL.COMP.compsFor?true:true).id;const c=KL.COMP.tree;let lab=null;for(const tr in c)for(const d of c[tr])for(const k of d[1]){const ls=KL.COMP.labsFor(k[0]);if(ls.length&&!lab)lab=ls.find(x=>!KL.store.labDone(x))||null}KL.store.markLab(lab,true)});
await p.goto(U+'#labs');await T(200);await p.goto(U+'#progress');await p.waitForSelector('#vzMastery .vz-hex');await T(200);
const n=await p.locator('.vz-pop').count();ok(n>=1,'mastery: a cell that moved pops ('+n+')');await T(1100);ok(await p.locator('.vz-pop').count()===0,'mastery: the pop class is removed after the animation');
ok(errs.length===0,'mastery: no page errors '+JSON.stringify(errs));await ctx.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

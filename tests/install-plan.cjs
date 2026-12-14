const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const U='file://'+path.resolve(__dirname,'..','index.html');
for(const [w,label] of [[1200,'desktop'],[360,'phone']]){
const ctx=await b.newContext({viewport:{width:w,height:800}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
// install nudge: not before the 3rd day, then once, then hidden for 30 days after "Not now"
await p.goto(U);await T(600);
const fire=()=>p.evaluate(()=>{const e=new Event('beforeinstallprompt');e.prompt=()=>{window.__prompted=1};e.userChoice=Promise.resolve({outcome:'dismissed'});window.dispatchEvent(e)});
await fire();await T(2000);ok(await p.locator('#instNudge').count()===0,label+': no install nudge on day 1');
await p.evaluate(()=>localStorage.setItem('kubedrill:visits',JSON.stringify(['2026-01-01','2026-01-02'])));await p.reload();await T(600);
ok(await p.evaluate(()=>KL.pwa.visits())===3,label+': third day counted');await fire();await T(2000);
ok(await p.locator('#instNudge').count()===1,label+': nudge appears on the 3rd day');
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': nudge causes no horizontal scroll');
const box=await p.locator('#instGo').boundingBox();ok(box&&box.height>=44,label+': buttons are ≥44px tall');
await p.click('#instLater');ok(await p.locator('#instNudge').count()===0,label+': "Not now" closes it');
await p.reload();await T(600);await fire();await T(2000);ok(await p.locator('#instNudge').count()===0,label+': and it stays hidden after a reload');
await p.evaluate(()=>localStorage.setItem('kubedrill:install-later','0'));await p.reload();await T(600);await fire();await T(2000);
await p.click('#instGo');await T(200);ok(await p.evaluate(()=>window.__prompted===1),label+': Install opens the browser prompt');
ok(await p.locator('#offBadge').count()===1,label+': offline status badge present');
// study plan: refuses a date inside 5 days, accepts a date 40 days out
await p.goto(U+'#trainers');await p.waitForSelector('.tr-tabs');await p.locator('.tr-tabs .an-tab',{hasText:'Study plan'}).click();
const r=await p.evaluate(()=>{const f=d=>{const x=new Date(Date.now()+d*864e5);return x.toISOString().slice(0,10)};return {soon:KL.trainers.buildPlan({date:f(2),hours:6,level:'some',track:'CKA'}),ok:KL.trainers.buildPlan({date:f(40),hours:6,level:'some',track:'CKA'})}});
ok(/at least 5 days/.test(r.soon.error||''),label+': a date 2 days away is refused with a clear message');
ok(r.ok&&!r.ok.error&&r.ok.days.length===40,label+': a date 40 days away gives a 40-day plan ('+(r.ok.days&&r.ok.days.length)+')');
ok(r.ok.days.every(d=>d.items.reduce((a,i)=>a+i.mins,0)<=8*60/6+90),label+': no day is overloaded');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await ctx.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

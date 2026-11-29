const {chromium}=require('playwright-core');const BASE='file://'+require('path').resolve(__dirname,'..','index.html');
let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
async function ctx(opts){const c=await b.newContext(Object.assign({viewport:{width:1200,height:850}},opts||{}));const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));p.errs=errs;return p}
const go=(p,t,v)=>p.evaluate(([t,v])=>{const e=document.getElementById('anScrub');e.value=v;e.dispatchEvent(new Event('input',{bubbles:true}))},[t,v]);
let p=await ctx();await p.goto(BASE+'#visualize');await p.waitForSelector('.an-tab');
// stage patching keeps nodes, so transitions run
await p.click('.an-tab[data-t="quota"]');await go(p,0,0);await T(200);await p.evaluate(()=>{window.__bar=document.querySelector('.sc-bar i')});
await go(p,0,1);await T(100);ok(await p.evaluate(()=>window.__bar===document.querySelector('.sc-bar i')&&document.contains(window.__bar)),'quota bar node survives a step (width can animate)');
ok(await p.evaluate(()=>parseFloat(document.querySelector('.sc-bar i').style.width)>0),'quota bar width updated');
// rolling update: leaving pods fade out then go
await p.click('.an-tab[data-t="ru"]');await go(p,0,0);await T(200);const n0=await p.locator('.an-rs-p .an-p.old').count();
await go(p,0,9);await T(60);ok(await p.locator('.an-gone').count()>0||(await p.locator('.an-rs-p .an-p.old').count())===0,'old pods fade out');await T(400);ok(await p.locator('.an-gone').count()===0,'leaving nodes are removed afterwards');
ok(await p.locator('.an-rs-p .an-p.new').count()===4,'new pods are all there at the end ('+n0+' old at start)');
// new scenes
await p.click('.an-tab[data-t="recon"]');await go(p,0,3);await T(150);ok(/actual\s*3/i.test((await p.locator('.rc-hd').innerText()).replace(/\s+/g,' ')),'reconcile: actual counts running pods');
await go(p,0,4);await T(100);ok(/drift/.test(await p.locator('.rc-st').innerText()),'reconcile: drift is shown in words');
await p.click('.an-tab[data-t="selwire"]');await go(p,0,3);await T(100);ok(await p.locator('.sw-wire.w-bad').count()===1&&/\(?none\)?|web-1, web-2$/.test(await p.locator('.sw-ep').innerText()),'selector wires: typo pod has a broken wire and is not an endpoint');
await go(p,0,4);await T(100);ok(await p.locator('.sw-wire.w-on').count()===3,'selector wires: fixed label completes the wire');
await p.click('.an-tab[data-t="hops"]');await go(p,0,5);await T(1700);ok(await p.locator('.an-actor.got-bad').count()===1,'hops: dropped packet marks the Service');ok(await p.locator('#anPkt').count()===1,'hops: one packet at a time');
await go(p,0,3);await T(2300);ok(await p.locator('.an-actor.got-ok').count()===1,'hops: delivered packet marks the pod');
// switching tabs clears the old scene
await p.click('.an-tab[data-t="cp"]');await T(100);ok(await p.locator('.sw,.rc').count()===0,'switching scene clears the previous one');
// motion off: nothing enters/leaves with animation classes
await p.evaluate(()=>document.documentElement.setAttribute('data-motion','off'));await p.click('.an-tab[data-t="ru"]');await go(p,0,0);await go(p,0,5);await T(100);ok(await p.locator('.an-in,.an-gone').count()===0,'motion off: no enter/leave classes');
// injected DOM: ring and bars
await p.evaluate(()=>{document.documentElement.removeAttribute('data-motion');const d=document.createElement('div');d.id='dailyCard';d.innerHTML='<div class="daily done"><span class="daily-s">🔥 3-day streak</span></div>';document.body.appendChild(d)});await T(400);
ok(await p.locator('#dailyCard .dr-ring').count()===1,'streak ring is drawn on a finished daily card');
ok(p.errs.length===0,'no page errors on Visualize '+JSON.stringify(p.errs));
// lab: output stream, next strip, failing check nudge, tools panel
p=await ctx({hasTouch:false});await p.goto(BASE+'#lab/s01-pending-cpu');await p.waitForSelector('#lrIn');await T(900);
await p.fill('#lrIn','kubectl get pods');await p.press('#lrIn','Enter');await T(300);ok(await p.locator('#lrOut .os-in').count()>0,'terminal lines settle in');
await p.evaluate(()=>document.getElementById('lrCheck').click());await T(500);ok(await p.locator('.lr-task.tk-nudge').count()>0,'failing tasks nudge once on a failed check');
await p.fill('#lrIn','');await p.focus('#lrIn');ok(await p.evaluate(()=>getComputedStyle(document.getElementById('lrIn')).animationName)==='caret-b','caret blinks while the line is empty');await p.fill('#lrIn','kub');ok(await p.evaluate(()=>getComputedStyle(document.getElementById('lrIn')).animationName)==='none','caret is solid while typing');
ok(p.errs.length===0,'no page errors in the lab '+JSON.stringify(p.errs));
// reduced motion: no stage animation classes at all
p=await ctx({reducedMotion:'reduce'});await p.goto(BASE+'#visualize');await p.waitForSelector('.an-tab');await p.click('.an-tab[data-t="ru"]');await go(p,0,0);await go(p,0,3);await T(100);ok(await p.locator('.an-in,.an-gone').count()===0,'prefers-reduced-motion: no enter/leave animation classes');
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

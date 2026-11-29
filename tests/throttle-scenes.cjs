// Visualize scenes under CPU throttling: steps through every scene, reports worst frame gap and long tasks. Fails only if broken (errors, stuck loops).
const {chromium}=require('playwright-core');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
for(const rate of [1,4,6]){const ctx=await b.newContext({viewport:{width:1100,height:800}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 const cdp=await ctx.newCDPSession(p);await cdp.send('Emulation.setCPUThrottlingRate',{rate});
 await p.goto('file://'+process.cwd()+'/index.html#visualize');await p.waitForSelector('.an-tab',{timeout:60000});await p.waitForTimeout(800*rate);
 await p.evaluate(()=>{window.__g=[];window.__l=0;let last=performance.now();(function f(t){window.__g.push(t-last);last=t;requestAnimationFrame(f)})(performance.now());try{new PerformanceObserver(l=>{window.__l+=l.getEntries().length}).observe({entryTypes:['longtask']})}catch(e){}});
 const tabs=await p.$$eval('.an-tab',a=>a.map(x=>x.dataset.t));
 for(const t of tabs){await p.click('.an-tab[data-t="'+t+'"]');const max=await p.evaluate(()=>+document.getElementById('anScrub').max);
  for(let i=0;i<=max;i++){await p.evaluate(v=>{const e=document.getElementById('anScrub');e.value=v;e.dispatchEvent(new Event('input',{bubbles:true}))},i);await p.waitForTimeout(260)}}
 const m=await p.evaluate(()=>{const g=window.__g.slice(1);return{max:Math.round(Math.max(...g)),p95:Math.round(g.slice().sort((a,b)=>a-b)[Math.floor(g.length*.95)]),frames:g.length,long:window.__l}});
 console.log('rate '+rate+'x',JSON.stringify(m));ok(errs.length===0,rate+'x: no page errors');
 await p.waitForTimeout(1500);const loops=await p.evaluate(()=>document.getAnimations().filter(a=>a.playState==='running'&&a.effect.getComputedTiming().iterations===Infinity).length);ok(loops===0,rate+'x: no looping animation left running ('+loops+')');
 await ctx.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

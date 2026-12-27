const {chromium}=require('playwright-core');const path=require('path');const URL='file://'+path.resolve(__dirname,'..','index.html');let bad=0;const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}else console.log('✔ '+m)};
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});const p=await(await b.newContext({viewport:{width:1280,height:900}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto(URL+'#settings');await p.waitForTimeout(900);
ok(await p.locator('#l2Packs [data-l2pack]').count()===6,'settings: six moods');
await p.locator('#l2Packs [data-l2pack="4"]').click();
ok(await p.evaluate(()=>document.documentElement.dataset.pack==='night'&&document.documentElement.dataset.theme==='dark'),'Night shift applies (dark base)');
ok(await p.evaluate(()=>localStorage.getItem('kubebreak:pack')!==null),'choice is saved');
await p.reload();await p.waitForTimeout(700);ok(await p.evaluate(()=>document.documentElement.dataset.pack==='night'),'Night shift survives reload');
await p.locator('#themeBtn').click();ok(await p.evaluate(()=>document.documentElement.dataset.pack==='focus'&&document.documentElement.dataset.theme==='light'),'theme button cycles to Focus (light base)');
await p.locator('#themeBtn').click();ok(await p.evaluate(()=>!document.documentElement.dataset.pack&&document.documentElement.dataset.theme==='dark'),'and wraps to Dark');
// skill meter
await p.evaluate(()=>{const now=Date.now(),lg=[];for(let i=0;i<12;i++)lg.push({t:60-i*3,ok:i%5?1:0,d:now});localStorage.setItem('kubebreak:craft',JSON.stringify({'log:hunt':lg}))});
await p.goto(URL+'#drills');await p.waitForTimeout(800);await p.click('.dr-tabs button[data-tab=hunt]');await p.waitForTimeout(200);
const m=await p.locator('#cmMeter').innerText();ok(/Doc-search skill/.test(m)&&/Success/.test(m)&&/Median/.test(m),'doc-search meter shows tier, success and median');
ok(await p.locator('#cmMeter svg circle').count()===12&&await p.locator('#cmMeter svg[role=img]').count()===1,'sparkline has 12 labelled points');
await p.evaluate(()=>localStorage.removeItem('kubebreak:craft'));await p.goto(URL+'#drills');await p.waitForTimeout(600);await p.click('.dr-tabs button[data-tab=hunt]');
ok(/Finish three tasks/.test(await p.locator('#cmMeter').innerText()),'meter is honest when there is no history');
// lab progress rail
await p.goto(URL+'#lab/s284-chain-503');await p.waitForTimeout(1200);
ok(await p.evaluate(()=>{const a=getComputedStyle(document.querySelector('.lr-bar'),'::after');return a.height==='3px'}),'lab: progress rail present');
ok(errs.length===0,'no page errors'+(errs[0]?': '+errs[0]:''));await b.close();console.log(bad?'mood-ui FAILED':'mood-ui OK');process.exit(bad?1:0)})();

// Browser checks for the cast (Fixbot, Kuro, Shelly): when they show, and when they must not. Real Chrome.
const {chromium}=require('playwright-core');const path=require('path');
const ROOT=path.resolve(__dirname,'..');const URL='file://'+path.join(ROOT,'index.html');let bad=0;
const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}else console.log('✔ '+m)};
async function cmd(p,c){await p.fill('#lrIn',c);await p.press('#lrIn','Enter');await p.waitForTimeout(250);for(let i=0;i<3;i++){const g=p.locator('#brGo');if(await g.count()){await g.first().click();await p.waitForTimeout(250)}const sk=p.locator('.pro-skip');if(await sk.count()){await sk.first().click();await p.waitForTimeout(250)}}}
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
async function page(vp,mobile,pre){const ctx=await b.newContext({viewport:vp,hasTouch:mobile,isMobile:mobile});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));p.on('console',m=>{if(m.type()==='error')errs.push(m.text())});p.on('dialog',d=>d.accept());if(pre)await p.addInitScript(pre);p.errs=errs;return p}
// ── desktop ──
let p=await page({width:1280,height:900},false);
await p.goto(URL);await p.waitForTimeout(1200);
ok(await p.locator('#csHome .cs-shelly').count()===1,'home: Shelly is on the home page');
ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'home: Shelly causes no horizontal overflow');
ok(await p.locator('#csHome').getAttribute('aria-hidden')==='true','home: Shelly is decorative (hidden from screen readers)');
await p.goto(URL+'#lab/s04-no-endpoints');await p.waitForSelector('#lrIn',{state:'attached'});await p.waitForTimeout(1800);
ok(await p.locator('.cs-moment.cs-kuro').count()===1,'lab start: Kuro shows the break moment');
const kb=await p.locator('.cs-moment.cs-kuro').boundingBox();ok(kb&&kb.x>=0&&kb.x+kb.width<=1280&&kb.y>=0,'lab start: the moment stays inside the window');
ok(/Something broke/.test(await p.locator('.cs-moment .cs-cap').innerText())&&(await p.locator('.cs-moment .cs-cap').innerText()).split(/\s+/).length<=4,'lab start: caption is a short line');
ok(await p.locator('.cs-moment').getAttribute('aria-hidden')==='true','lab start: moment is hidden from screen readers');
ok(await p.evaluate(()=>getComputedStyle(document.querySelector('.cs-moment')).pointerEvents==='none'),'lab start: moment never blocks clicks');
await p.waitForTimeout(3600);ok(await p.locator('.cs-moment').count()===0,'lab start: the moment removes itself');
ok(await p.locator('#l2Kubo svg .l2-kb-m').count()===1&&await p.locator('#l2Kubo').count()===1,'coach: Fixbot is the corner coach');
// the pass event carries {run,res:{ok:true}}; the checker itself is covered by other suites
await p.evaluate(()=>window.dispatchEvent(new CustomEvent('kl:result',{detail:{run:KL.runner.cur(),res:{ok:true,tasks:[]}}})));await p.waitForTimeout(1400);
ok(await p.locator('.cs-moment.cs-fixbot').count()===1,'pass: Fixbot flies in when the result is a full pass');
await p.waitForTimeout(4200);
// shorter speech
// exam mode: no moments
await p.goto(URL+'#lab/s05-config-error');await p.waitForSelector('#lrIn',{state:'attached'});await p.waitForTimeout(5200);
await p.evaluate(()=>document.getElementById('lrMode_exam').click());await p.waitForTimeout(600);
ok(await p.evaluate(()=>KL.cast.moment('kuro','x')===false),'exam mode: no moments');
ok(await p.locator('#l2Kubo').count()===0,'exam mode: the coach is gone');
// settings switch
await p.goto(URL+'#settings');await p.waitForSelector('#csSet');ok(true,'settings: Characters row exists');
await p.click('#csSet [data-cs=off]');await p.waitForTimeout(200);
ok(await p.evaluate(()=>localStorage.getItem('kubebreak:kubo')==='off'),'settings: Off is stored');
await p.goto(URL);await p.waitForTimeout(900);ok(await p.locator('#csHome').count()===0,'off: Shelly is not on the home page');
await p.goto(URL+'#lab/s04-no-endpoints');await p.waitForSelector('#lrIn',{state:'attached'});await p.waitForTimeout(2000);
ok(await p.locator('.cs-moment').count()===0&&await p.locator('#l2Kubo').count()===0,'off: no moments and no coach');
ok(p.errs.length===0,'desktop: no console errors '+JSON.stringify(p.errs.slice(0,2)));
// empty state
p=await page({width:1280,height:900},false);
await p.goto(URL+'#labs');await p.waitForSelector('#l2Chips');await p.waitForTimeout(600);
await p.evaluate(()=>{const c=[...document.querySelectorAll('#l2Chips [data-f]')].find(x=>/Due/.test(x.textContent));c.click()});await p.waitForTimeout(300);
ok(await p.locator('#l2Empty .cs-shelly').count()===1&&/No labs match/.test(await p.locator('#l2Empty').innerText()),'empty filter: Shelly says no labs match');
await p.evaluate(()=>document.querySelector('#l2Chips [data-f=all]').click());await p.waitForTimeout(300);
ok(await p.locator('#l2Empty').count()===0,'empty filter: message goes away with a result');
// motion off
p=await page({width:1280,height:900},false,"localStorage.setItem('kl.motion','off')");
await p.goto(URL+'#lab/s04-no-endpoints');await p.waitForSelector('#lrIn',{state:'attached'});await p.waitForTimeout(1800);
ok(await p.evaluate(()=>document.documentElement.getAttribute('data-motion'))==='off'&&await p.locator('.cs-moment').count()===0,'motion off: no moments');
// phone
p=await page({width:390,height:800},true);
await p.goto(URL);await p.waitForTimeout(1200);
ok(await p.locator('#csHome .cs-shelly').count()===1&&await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'phone: Shelly fits the home page');
await p.goto(URL+'#lab/s04-no-endpoints');await p.waitForSelector('#lrIn',{state:'attached'});await p.waitForTimeout(1800);
ok(await p.locator('.cs-moment').count()===0,'phone: no lab moments (they would cover content)');
ok(await p.evaluate(()=>{const k=document.getElementById('l2Kubo');return !k||getComputedStyle(k).display==='none'}),'phone: the coach stays hidden until it has a tip');
ok(p.errs.length===0,'phone: no console errors '+JSON.stringify(p.errs.slice(0,2)));
// 404
p=await page({width:390,height:800},true);
await p.goto('file://'+path.join(ROOT,'404.html'));await p.waitForTimeout(400);
ok(await p.locator('.crab svg').count()===1&&/crawled away/.test(await p.locator('h1').innerText())&&await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'404: Shelly and a one-line joke, no overflow');
await b.close();console.log(bad?bad+' FAILED':'cast-ui OK');process.exit(bad?1:0)})();

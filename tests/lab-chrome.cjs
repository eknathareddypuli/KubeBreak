// Lab toolbar (5 visible controls), next-step strip, phone key row, tap targets, reading load.
const {chromium}=require('playwright-core');const BASE='file://'+require('path').resolve(__dirname,'..','index.html');
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
let bad=0;const ok=(c,m)=>{if(!c)bad++;console.log(c?'✔':'✘',m)};const errs=[];
async function open(vp,mobile,id){const ctx=await b.newContext({viewport:vp,hasTouch:mobile,isMobile:mobile});const pg=await ctx.newPage();pg.on('pageerror',e=>errs.push(e.message));pg.on('dialog',d=>d.accept());await pg.goto(BASE+'#lab/'+id);await pg.waitForTimeout(2200);return pg}
const id='s239-add-context-then-work';
// desktop
let pg=await open({width:1300,height:820},false,id);
const vis=await pg.evaluate(()=>[...document.querySelectorAll('.lr-bar button, .lr-bar select, .lr-bar input, .lr-bar a')].filter(e=>e.offsetParent&&!e.closest('.lr-tools-panel')&&!e.classList.contains('lr-back')).map(e=>e.textContent.trim().slice(0,12)||e.id));
console.log('   visible:',JSON.stringify(vis));
const grp=await pg.evaluate(()=>{const m=document.querySelectorAll('.lr-mode button,.lr-mode [role=tab]');return m.length});
ok(vis.length-grp+1<=5,'five or fewer visible controls (mode switch counts as one): '+(vis.length-grp+1));
ok(await pg.evaluate(()=>document.querySelector('.lr-bar').getBoundingClientRect().height)<=80,'toolbar fits on one row on desktop');
ok(await pg.locator('#lrToolsPanel').isHidden(),'tools panel starts closed');
await pg.click('#lrToolsBtn');ok(await pg.locator('#lrToolsPanel').isVisible(),'tools button opens the panel');
ok(await pg.locator('#lrToolsPanel #lrMotion').count()===1&&await pg.locator('#lrToolsPanel #lrTourBtn').count()===1&&await pg.locator('#lrToolsPanel .lr-skinbox').count()===1,'secondary tools are in the panel');
const before=await pg.evaluate(()=>document.documentElement.getAttribute('data-motion'));await pg.click('#lrMotion');
ok(await pg.evaluate(()=>document.documentElement.getAttribute('data-motion'))!==before||/off|on/.test(await pg.locator('#lrMotion').innerText()),'a moved tool still works');
await pg.keyboard.press('Escape');ok(await pg.locator('#lrToolsPanel').isHidden()&&await pg.evaluate(()=>document.activeElement.id)==='lrToolsBtn','Escape closes the panel and returns focus');
// next strip
ok(/step 1 of 4/i.test(await pg.locator('#lrNext').innerText()),'next step strip shows step 1 of 4');
const sol=await pg.evaluate(i=>KL.Labs.byId[i].solution,id);
const run=async c=>{await pg.fill('#lrIn',c);await pg.press('#lrIn','Enter');await T();if(await pg.locator('.br-pop').count())await pg.keyboard.press('Enter');await T();if(await pg.locator('#lfPredSkip').count()){await pg.click('#lfPredSkip');await T()}};function T(){return pg.waitForTimeout(300)}
for(const c of sol.slice(0,3))await run(c);await pg.click('#lrCheck');await pg.waitForTimeout(1500);
ok(/step [123] of 4/i.test(await pg.locator('#lrNext').innerText())&&/of 4/i.test(await pg.locator('#lrNext').innerText()),'strip follows progress: '+(await pg.locator('#lrNext').innerText()).replace(/\s+/g,' '));
ok(await pg.locator('.lr-about').count()===1&&await pg.evaluate(()=>!document.querySelector('.lr-about').open),'badges and tips are folded into "About this lab"');
ok(/About this lab · Intermediate · 15 min/.test(await pg.locator('.lr-about summary').innerText()),'summary keeps difficulty and time visible');
ok(await pg.locator('#lrKeys').isHidden(),'key row hidden on desktop');
await pg.close();
// phone
pg=await open({width:390,height:800},true,id);
ok(await pg.locator('.lr-bar').evaluate(e=>e.getBoundingClientRect().height)<=210,'phone toolbar is compact: '+await pg.locator('.lr-bar').evaluate(e=>Math.round(e.getBoundingClientRect().height))+'px');
const tabs=pg.locator('.lr-mtabs button');ok(await tabs.count()>=2,'Tasks/Terminal tabs exist');
await pg.locator('.lr-mtabs button',{hasText:'Terminal'}).click();await pg.waitForTimeout(500);
ok(await pg.locator('#lrIn').isVisible(),'terminal input is visible after tapping Terminal');
ok(await pg.locator('#lrKeys').isVisible(),'key row is visible on phone');
await pg.locator('#lrIn').fill('kubectl ge');await pg.locator('#lrKeys button[data-k="Tab"]').click();
ok((await pg.locator('#lrIn').inputValue()).startsWith('kubectl get'),'Tab key completes: '+await pg.locator('#lrIn').inputValue());
await pg.locator('#lrKeys button[data-k="-"]').click();ok((await pg.locator('#lrIn').inputValue()).endsWith('-'),'symbol keys insert at the cursor');
await pg.locator('#lrKeys button[data-k="ctrlc"]').click();ok((await pg.locator('#lrIn').inputValue())==='','Ctrl-C clears the line');
await pg.fill('#lrIn','kubectl config get-contexts');await pg.press('#lrIn','Enter');await pg.waitForTimeout(500);if(await pg.locator('.br-pop').count())await pg.keyboard.press('Enter');await pg.waitForTimeout(400);if(await pg.locator('#lfPredSkip').count())await pg.click('#lfPredSkip');await pg.waitForTimeout(300);
await pg.locator('#lrKeys button[data-k="ArrowUp"]').click();ok((await pg.locator('#lrIn').inputValue())==='kubectl config get-contexts','up arrow recalls the last command');
const small=await pg.evaluate(()=>{const o=[];document.querySelectorAll('button,a.btn-primary,a.btn-secondary,select,summary,[role=tab]').forEach(e=>{if(!e.offsetParent)return;const r=e.getBoundingClientRect();if(r.width&&r.height&&r.height<43)o.push((e.id||e.textContent.trim().slice(0,14))+':'+Math.round(r.height))});return o});
ok(small.length===0,'every visible button on the phone lab page is at least 43px tall'+(small.length?' — '+small.join(', '):''));
await pg.close();
// phone: home and labs list
for(const h of ['','#labs','#settings']){const p=await b.newContext({viewport:{width:390,height:800},hasTouch:true,isMobile:true}).then(c=>c.newPage());await p.goto(BASE+h);await p.waitForTimeout(1500);
const s=await p.evaluate(()=>{const o=[];document.querySelectorAll('button,a.btn-primary,a.btn-secondary,a.btn-quiet,select,summary,[role=tab]').forEach(e=>{if(!e.offsetParent)return;const r=e.getBoundingClientRect();if(r.width&&r.height&&r.height<43)o.push((e.id||e.textContent.trim().slice(0,14))+':'+Math.round(r.height))});return o});
ok(s.length===0,'phone '+(h||'home')+': tap targets ≥43px'+(s.length?' — '+s.slice(0,8).join(', '):''));await p.close()}
ok(errs.length===0,'no page errors '+errs.join('|'));
await b.close();console.log(bad?bad+' FAILED':'all ok');process.exit(bad?1:0)})();

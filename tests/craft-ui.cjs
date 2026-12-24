// Browser checks for the Drills page extras: docs hunt and YAML repair. Real Chrome. Every fix is run through the real checker.
const {chromium}=require('playwright-core');const path=require('path');
const ROOT=path.resolve(__dirname,'..');const URL='file://'+path.join(ROOT,'index.html');let bad=0;
const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}else console.log('✔ '+m)};
const FIX={
 'y-spec-indent':t=>t.replace('    containers:\n    - name: web\n      image: nginx:1.27','      containers:\n      - name: web\n        image: nginx:1.27'),
 'y-tabs':t=>t.replace(/\t/g,'  '),
 'y-dash':t=>t.replace('    name: c\n    image','  - name: c\n    image'),
 'y-types':t=>t.replace('"2"','2').replace('"80"','80').replace('value: 8080','value: "8080"'),
 'y-three-images':t=>t.replace(/1\.20/g,'1.27'),
 'y-selector':t=>t.replace('app: webapp','app: web'),
 'y-separator':t=>t.replace('image: nginx:1.27\napiVersion','image: nginx:1.27\n---\napiVersion'),
 'y-resources':t=>t+'    resources:\n      requests:\n        cpu: 100m\n      limits:\n        memory: 128Mi\n',
 'y-duplicate':t=>t.replace('    image: nginx:1.26\n',''),
 'y-targetport':t=>t.replace('targetPort: 8080','targetPort: 80'),
 'y-env-misaligned':t=>t.replace('     - name: LEVEL\n      value','    - name: LEVEL\n      value')
};
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
async function page(vp){const ctx=await b.newContext({viewport:vp});const p=await ctx.newPage();p.errs=[];p.on('pageerror',e=>p.errs.push(e.message));return p}
let p=await page({width:1280,height:900});
await p.goto(URL+'#drills');await p.waitForTimeout(1200);
ok(await p.locator('.dr-tabs button[data-tab=hunt]').count()===1&&await p.locator('.dr-tabs button[data-tab=yaml]').count()===1,'drills: the two new tabs exist');
// every drill: the broken text fails, its fix passes (through the real checker in the page)
const rep=await p.evaluate(()=>KL.craft.YAMLS.map(y=>({id:y.id,text:y.text,broken:y.check(y.text).ok})));
ok(rep.length>=10&&rep.every(r=>r.broken===false),'yaml: every broken manifest fails its own check ('+rep.length+' drills)');
const passes=await p.evaluate((fx)=>{const out={};KL.craft.YAMLS.forEach(y=>{out[y.id]=null});return out},{});
for(const r of rep){const fixed=FIX[r.id]?FIX[r.id](r.text):null;ok(fixed!==null&&fixed!==r.text,'yaml '+r.id+': test has a fix');const v=await p.evaluate(([id,t])=>KL.craft.YAMLS.filter(y=>y.id===id)[0].check(t).ok,[r.id,fixed]);ok(v===true,'yaml '+r.id+': the fix passes the checker');}
// hunt: every task's answer page is found by a search on its own title words and is the first result for the page title
const hres=await p.evaluate(()=>KL.craft.HUNT.map(h=>{const t=KL.craft.INDEX[h.a].t;const r=KL.craft.search(t);return {t,top:r.length?r[0].i===h.a:false,in:r.some(x=>x.i===h.a)}}));
ok(hres.every(x=>x.in),'hunt: searching the page title always finds that page');
ok(hres.filter(x=>x.top).length>=hres.length-2,'hunt: the page title ranks the page first ('+hres.filter(x=>x.top).length+'/'+hres.length+')');
ok(await p.evaluate(()=>KL.craft.INDEX.every(x=>/^https:\/\/kubernetes\.io\/docs\//.test(x.u))),'hunt: every link is an official kubernetes.io docs page');
// UI: hunt round
await p.click('.dr-tabs button[data-tab=hunt]');await p.waitForTimeout(200);await p.selectOption('#chN','4');await p.click('#chGo');await p.waitForTimeout(300);
ok(await p.locator('#chQ').count()===1&&/Docs hunt 1 of 4/.test(await p.locator('.dr-top').innerText()),'hunt UI: round starts with a search box');
const ans=async()=>p.evaluate(()=>{const q=document.querySelector('.dr-q').textContent;return KL.craft.HUNT.filter(h=>h.q===q)[0].a});
let a=await ans();const wrong=(a+1)%34;
await p.fill('#chQ',await p.evaluate(i=>KL.craft.INDEX[i].t,wrong));await p.waitForTimeout(150);await p.locator('.ch-pick[data-i="'+wrong+'"]').first().click();
ok(/\+10s/.test(await p.locator('#chMsg').innerText()),'hunt UI: a wrong pick costs 10 seconds and says so');
await p.fill('#chQ',await p.evaluate(i=>KL.craft.INDEX[i].t,a));await p.waitForTimeout(150);await p.locator('.ch-pick[data-i="'+a+'"]').first().click();await p.waitForTimeout(900);
ok(/Docs hunt 2 of 4/.test(await p.locator('.dr-top').innerText()),'hunt UI: the right page moves to the next task');
for(let i=2;i<=4;i++){a=await ans();await p.fill('#chQ',await p.evaluate(x=>KL.craft.INDEX[x].t,a));await p.waitForTimeout(120);await p.locator('.ch-pick[data-i="'+a+'"]').first().click();await p.waitForTimeout(900);}
ok(/Hunt finished: 4 of 4/.test(await p.locator('.dr-card h3:has-text("finished")').first().innerText()),'hunt UI: result shows 4 of 4');
ok(await p.locator('.dr-tab a[href^="https://kubernetes.io/docs/"]').count()>=4,'hunt UI: result links to the official pages');
// UI: yaml round, check wrong then right, then skip
await p.click('.dr-tabs button[data-tab=yaml]');await p.waitForTimeout(200);await p.selectOption('#chN','3');await p.click('#chGo');await p.waitForTimeout(300);
ok(await p.locator('#chEd').count()===1,'yaml UI: the editor opens');
await p.click('#chCheck');ok(await p.locator('#chMsg.bad').count()===1,'yaml UI: checking the broken text says what is wrong');
let id=await p.evaluate(()=>{const t=document.querySelector('#chEd').value;return KL.craft.YAMLS.filter(y=>y.text===t)[0].id});
await p.evaluate(([id,fx])=>{const y=KL.craft.YAMLS.filter(y=>y.id===id)[0];document.getElementById('chEd').value=(new Function('t','return ('+fx+')(t)'))(y.text)},[id,FIX[id].toString()]);
await p.click('#chCheck');await p.waitForTimeout(900);ok(/YAML repair 2 of 3/.test(await p.locator('.dr-top').innerText()),'yaml UI: a correct fix moves on');
await p.click('#chSkip');await p.waitForTimeout(200);await p.click('#chSkip');await p.waitForTimeout(300);
ok(await p.locator('.dr-tab').count()===1&&/YAML round finished: 1 of 3/.test(await p.locator('.dr-card h3:has-text("finished")').first().innerText()),'yaml UI: result counts one fixed, two skipped, and shows the fixes');
// tab key inserts spaces, Esc then Tab leaves
await p.click('#chGo');await p.waitForTimeout(300);await p.focus('#chEd');const before=await p.evaluate(()=>document.getElementById('chEd').value.length);await p.keyboard.press('Tab');
ok(await p.evaluate(()=>document.getElementById('chEd').value.length)===before+2,'yaml UI: Tab inserts two spaces');
await p.keyboard.press('Escape');await p.keyboard.press('Tab');ok(await p.evaluate(()=>document.activeElement.id)!=='chEd','yaml UI: Esc then Tab leaves the editor');
// old tabs still work
await p.click('#chStop');await p.waitForTimeout(200);await p.click('.dr-tabs button[data-tab=cmd]');await p.waitForTimeout(300);
ok(await p.locator('#drGo').count()===1,'drills: the command drills tab still works after the new tabs');
ok(p.errs.length===0,'no page errors'+(p.errs.length?': '+p.errs[0]:''));
// phone fit
const m=await page({width:390,height:800});await m.goto(URL+'#drills');await m.waitForTimeout(900);await m.click('.dr-tabs button[data-tab=yaml]');await m.waitForTimeout(200);
ok(await m.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'phone: the YAML tab fits without sideways scroll');
await m.click('#chGo');await m.waitForTimeout(300);ok(await m.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'phone: the editor fits');
await b.close();console.log(bad?'craft-ui FAILED ('+bad+')':'craft-ui OK');process.exit(bad?1:0)})();

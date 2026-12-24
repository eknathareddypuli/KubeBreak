const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const U='file://'+path.resolve(__dirname,'..','index.html');
for(const [w,label] of [[1200,'desktop'],[390,'phone']]){
const ctx=await b.newContext({viewport:{width:w,height:844}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
const noScroll=async m=>ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': '+m+': no horizontal scroll');
await p.goto(U+'#teach');await p.waitForSelector('#t2Body .lib-card');
// predict: answer by reading the data, then expect feedback and a Next button
const ans=await p.evaluate(()=>{const t=KL.teach2.predict;const cmd=document.querySelector('#t2Body pre').textContent.replace(/^\$ /,'');return t.find(x=>x.cmd===cmd).ans});
await p.click('[data-t2p="'+ans+'"]');await p.waitForSelector('#t2Fb .lib-ok');ok(true,label+': a correct prediction is confirmed');
ok(await p.locator('#t2Next').count()===1,label+': Next button appears');
await p.click('#t2Next');await p.waitForSelector('#t2Body [data-t2p]');
const wrong=await p.evaluate(()=>{const t=KL.teach2.predict;const cmd=document.querySelector('#t2Body pre').textContent.replace(/^\$ /,'');const a=t.find(x=>x.cmd===cmd).ans;return ['ok','empty','error'].find(x=>x!==a)});
await p.click('[data-t2p="'+wrong+'"]');await p.waitForSelector('#t2Fb .lib-no');ok(/Not quite/.test(await p.textContent('#t2Fb')),label+': a wrong prediction explains why');
await noScroll('predict');
// bug
await p.click('[data-t2tab="bug"]');await p.waitForSelector('.t2-line');
const line=await p.evaluate(()=>{const t=document.querySelector('#t2Body b').textContent;return KL.teach2.bugs.find(x=>x.title===t).bug});
await p.click('[data-t2l="'+line+'"]');await p.waitForSelector('#t2Fb .lib-ok');ok(true,label+': the buggy line is accepted');
ok(await p.locator('.t2-line.ok').count()===1,label+': the buggy line is highlighted');await noScroll('bug');
// diff
await p.click('[data-t2tab="diff"]');await p.waitForSelector('[data-t2d]');
const dd=await p.evaluate(()=>{const t=document.querySelector('#t2Body b').textContent;const d=KL.teach2.diffs.find(x=>x.title===t);return {at:d.at,right:d.opts[0]}});
await p.click('[data-t2d="'+dd.at+'"]');await p.waitForSelector('[data-t2o]');ok(await p.locator('[data-t2o]').count()===3,label+': diff: three reasons offered after the right line');
await p.locator('[data-t2o]',{hasText:dd.right}).click();await p.waitForSelector('#t2Fb .lib-ok');ok(true,label+': diff: the right reason is accepted');await noScroll('diff');
// security hole
await p.click('[data-t2tab="sec"]');await p.waitForSelector('[data-t2s]');
const sh=await p.evaluate(()=>{const t=document.querySelector('#t2Body b').textContent;const d=KL.teach2.sec.find(x=>x.title===t);return d.holes.map(h=>h.at[0])});
await p.click('[data-t2s="1"]');await p.click('#t2Chk');await p.waitForSelector('#t2Fb .lib-no');ok(await p.locator('.t2-line.no').count()===1&&await p.locator('.t2-line.miss').count()>=1,label+': security: a false alarm and the misses are shown');
await p.click('#t2Next');await p.waitForSelector('[data-t2s]');
const sh2=await p.evaluate(()=>{const t=document.querySelector('#t2Body b').textContent;const d=KL.teach2.sec.find(x=>x.title===t);return d.holes.map(h=>h.at[0])});
for(const n of sh2)await p.click('[data-t2s="'+n+'"]');ok((await p.locator('#t2Cnt').innerText()).startsWith(sh2.length),label+': security: marked lines are counted');
ok((await p.locator('.t2-line[aria-pressed=true]').count())===sh2.length,label+': security: pressed state is exposed to assistive tech');
await p.click('#t2Chk');await p.waitForSelector('#t2Fb .lib-ok');ok(true,label+': security: marking every hole scores a full pass');await noScroll('sec');
// speed
await p.click('[data-t2tab="speed"]');await p.waitForSelector('#t2In');
const good=await p.evaluate(()=>{const q=document.querySelector('#t2Body p').textContent;const it=KL.teach2.speed.find(x=>x.q===q);return 'kubectl '+it.need.map(n=>n.split('|')[0]).join(' ')});
await p.fill('#t2In','kubectl get pods');await p.click('#t2Go');ok(/Not yet/.test(await p.textContent('#t2Fb')),label+': a wrong command is rejected');
await p.fill('#t2In',good);await p.press('#t2In','Enter');await p.waitForSelector('#t2Fb .lib-ok');ok(true,label+': a right command is accepted ('+good+')');
await noScroll('speed');
// sprint + stamp inside a lab
await p.goto(U+'#lab/s02-imagepull');await T(1800);
ok(await p.locator('#spGo').count()===1,label+': Sprint button is in the lab');
await p.click('#spGo');await T(1200);ok(/^\d+:\d\d$/.test(await p.textContent('#spT')),label+': sprint timer counts ('+await p.textContent('#spT')+')');
ok(/Stop sprint/.test(await p.textContent('#spGo')),label+': button turns into Stop');
await p.click('#spGo');ok(await p.locator('#spGo').count()===1&&/Sprint:/.test(await p.textContent('#spGo')),label+': stopping resets the button');
ok(/Checked for Kubernetes \d+\.\d+ on \d{4}-\d\d-\d\d: an automatic check/.test(await p.textContent('#lrStamp')),label+': the stamp says it is automatic');
await noScroll('lab');
// postmortem box appears for an incident lab result
await p.goto(U+'#lab/s240-incident-checkout-down');await T(1800);
await p.evaluate(()=>{const r=KL.runner.cur();let fb=document.getElementById('lrFeedback');if(!fb){fb=document.createElement('div');fb.id='lrFeedback';document.body.appendChild(fb)}window.dispatchEvent(new CustomEvent('kl:result',{detail:{run:r,res:{ok:true,passed:3,total:3}}}))});
await p.waitForSelector('#pmBox');await p.fill('#pm-cause','bad tag and selector');await p.click('#pmSave');await p.waitForSelector('#pmCmp li');
ok(/Root cause/.test(await p.textContent('#pmCmp')),label+': saving shows the debrief to compare');
ok(await p.evaluate(()=>JSON.parse(localStorage.getItem('kubebreak:postmortem'))['s240-incident-checkout-down'].cause)==='bad tag and selector',label+': postmortem is stored locally');
// due card
await p.evaluate(()=>localStorage.setItem('kubebreak:labrev',JSON.stringify({'s02-imagepull':{n:1,stage:1,due:Date.now()-1000}})));
await p.goto(U+'#labs');await p.reload();await p.waitForSelector('#dueCard .daily');ok(/Due for review/.test(await p.textContent('#dueCard')),label+': due card shows on the labs page');
await noScroll('labs');
ok(errs.length===0,label+': no page errors '+errs.join('|'));
await ctx.close();}
await b.close();console.log(bad?'teach2-ui FAILED':'teach2-ui OK');process.exit(bad);})();

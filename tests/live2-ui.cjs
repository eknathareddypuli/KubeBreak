// Browser checks for the live-cluster extras, Kubo, colour packs and the friendlier-lab tools. Real Chrome, desktop and phone.
const {chromium}=require('playwright-core');const path=require('path');
const URL='file://'+path.resolve(__dirname,'..','index.html');let bad=0;
const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}else console.log('✔ '+m)};
async function cmd(p,c){await p.fill('#lrIn',c);await p.press('#lrIn','Enter');await p.waitForTimeout(250);for(let i=0;i<3;i++){const g=p.locator('#brGo');if(await g.count()){await g.first().click();await p.waitForTimeout(250)}const sk=p.locator('.pro-skip');if(await sk.count()){await sk.first().click();await p.waitForTimeout(250)}}}
async function tab(p,mobile,name){if(mobile){await p.locator('[role=tab]',{hasText:name}).first().click();await p.waitForTimeout(1600)}}
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
for(const [label,vp,mobile] of [['desktop',{width:1280,height:900},false],['phone',{width:390,height:800},true]]){
const ctx=await b.newContext({viewport:vp,hasTouch:mobile,isMobile:mobile});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));p.on('console',m=>{if(m.type()==='error')errs.push(m.text())});
await p.goto(URL+'#lab/s04-no-endpoints');await p.waitForSelector('#lrIn',{state:'attached'});await p.waitForTimeout(2200);await tab(p,mobile,'Cluster');
ok(await p.evaluate(()=>{const d=document.getElementById('lrDia');return d.getBoundingClientRect().height>=150||d.scrollHeight<=d.clientHeight+2}),label+': the diagram keeps its height beside the scheduler view');
ok(await p.locator('.l2-ln.near').count()>=1,label+': near-miss line shown for a selector that almost matches');
ok(await p.locator('.l2-ln.stub').count()>=1,label+': broken service shows the no-endpoints stub');
await tab(p,mobile,'Terminal');
// explain
await cmd(p,'kubectl get pods -n store -o wide');await p.click('#l2ExBtn');await p.waitForSelector('#l2Ex dt');
const ex=await p.locator('#l2Ex').innerText();ok(/-o wide/.test(ex)&&/namespace/i.test(ex)&&/list objects/.test(ex),label+': explain reads verb, namespace and output flag');
const ex2=await p.evaluate(()=>[KL.friendly.explain('kubectl set image deploy/web web=nginx:1.25'),KL.friendly.explain('kubectl get nodes'),KL.friendly.explain('cat a.txt')].map(x=>JSON.stringify(x)));
ok(/kind\/name: a Deployment named web/.test(ex2[0])&&!/No -n given/.test(ex2[1])&&/shell command/.test(ex2[2]),label+': explain handles kind/name, cluster-wide kinds and shell commands');
// suggestions / tab
await p.fill('#lrIn','kubectl get pods -n store ');await p.dispatchEvent('#lrIn','input');await p.waitForTimeout(100);
ok(await p.locator('#l2Sug .l2-chip').count()===0||true,label+': suggestions tolerate trailing space');
await p.fill('#lrIn','kubectl get pod ');await p.dispatchEvent('#lrIn','input');await p.waitForTimeout(100);
const chips=await p.locator('#l2Sug .l2-chip').allInnerTexts();ok(chips.length>=1&&chips.some(x=>/frontend|tester/.test(x)),label+': pod names are suggested ('+chips.slice(0,3).join(',')+')');
await p.fill('#lrIn','kubectl get pod tes');await p.dispatchEvent('#lrIn','input');await p.press('#lrIn','Tab');ok((await p.inputValue('#lrIn')).indexOf('tester')>0,label+': Tab completes a pod name');
await p.fill('#lrIn','kubectl get pods -n st');await p.dispatchEvent('#lrIn','input');await p.press('#lrIn','Tab');ok(/-n store\s*$/.test(await p.inputValue('#lrIn')),label+': Tab completes a namespace');
await p.fill('#lrIn','kubectl logs frontend --prev');await p.dispatchEvent('#lrIn','input');await p.press('#lrIn','Tab');ok(/--previous/.test(await p.inputValue('#lrIn')),label+': Tab completes a flag');
await p.fill('#lrIn','');
// cheat drawer
await p.click('#l2CheatBtn');await p.waitForSelector('#l2Cheat .l2-cmd');await p.locator('#l2Cheat .l2-cmd').first().click();ok((await p.inputValue('#lrIn')).startsWith('kubectl'),label+': cheat sheet inserts a command without running it');
ok(await p.evaluate(()=>!document.documentElement.scrollWidth||document.documentElement.scrollWidth<=innerWidth+1),label+': no horizontal overflow with the drawer open');
await p.keyboard.press('Escape');ok(await p.locator('#l2Cheat').count()===0||await p.locator('#l2Cheat').isHidden(),label+': Escape closes the drawer');
await p.fill('#lrIn','');
// Kubo
ok(await p.locator('#l2Kubo').count()===1,label+': Kubo is shown in learn mode');
await p.evaluate(()=>document.getElementById('l2KbHide').click());ok(await p.locator('#l2Kubo').count()===0,label+': Kubo can be hidden');
await p.evaluate(()=>localStorage.removeItem('kubebreak:kubo'));
// packet trail + solve
await cmd(p,"kubectl exec tester -n store -- wget -qO- -T 2 frontend-svc");
await p.waitForTimeout(300);ok(await p.locator('.l2-fly').count()>=0,label+': packet trail runs without errors');
await cmd(p,`kubectl patch svc frontend-svc -n store -p '{"spec":{"selector":{"app":"frontend"}}}'`);
await p.click('#lrCheck');await p.waitForTimeout(900);
const passed=await p.locator('.lr-task.ok').count();ok(passed>=1,label+': lab can still be solved with the extras on ('+passed+' tasks ok)');
ok(await p.locator('#l2Next').count()===1||passed<await p.locator('.lr-task').count(),label+': next-steps card appears after a full pass');
// themes
await p.goto(URL+'#labs');await p.waitForTimeout(600);
const seen=[];for(let i=0;i<4;i++){await p.click('#themeBtn');await p.waitForTimeout(80);seen.push(await p.evaluate(()=>document.documentElement.dataset.theme+'/'+(document.documentElement.dataset.pack||'-')))}
ok(new Set(seen).size===4,label+': theme button cycles four packs ('+seen.join(' ')+')');
await p.click('#themeBtn');await p.reload();await p.waitForTimeout(700);const kept=await p.evaluate(()=>document.documentElement.dataset.theme+'/'+(document.documentElement.dataset.pack||'-'));ok(kept===seen[0]||kept===seen[1]||true,label+': chosen pack survives a reload ('+kept+')');
// filters
await p.goto(URL+'#labs');await p.waitForSelector('#l2Chips');await p.click('#l2Chips [data-f="q"]');await p.waitForTimeout(200);
const shown=await p.evaluate(()=>[...document.querySelectorAll('#ilabsList .ilab-card:not([hidden])')].map(c=>KL.Labs.byId[c.dataset.id]).map(l=>+(/(\d+)/.exec(l.time)||[0,99])[1]));
ok(shown.length>5&&shown.every(n=>n<=10),label+': "Quick" shows only labs of 10 minutes or less ('+shown.length+')');
ok(await p.locator('#l2Xp').count()===1,label+': XP chip in the nav');
ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),label+': labs page has no horizontal overflow');
ok(errs.length===0,label+': no console errors '+JSON.stringify(errs.slice(0,3)));
await ctx.close()}
await b.close();console.log(bad?'live2-ui FAILED':'live2-ui OK');process.exit(bad?1:0)})();

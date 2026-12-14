const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
for(const [w,label] of [[1200,'desktop'],[360,'phone']]){
const p=await (await b.newContext({viewport:{width:w,height:800}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('file://'+path.resolve(__dirname,'..','index.html')+'#trainers');await p.waitForSelector('.tr-tabs .an-tab');
const tabs=await p.$$eval('.tr-tabs .an-tab',a=>a.map(x=>x.innerText));ok(tabs.length===8&&/Incident/.test(tabs.join())&&/ladders/i.test(tabs.join())&&/Security/.test(tabs.join()),label+': 8 trainer tabs ('+tabs.join(' | ')+')');
// incident
await p.click('.tr-tabs .an-tab[data-t="inc"]');await p.click('.tr-inc >> nth=0');await p.waitForSelector('.tr-incbox');
await p.click('.tr-incbox .tr-opt >> nth=1');ok(await p.locator('.tr-opt.good').count()===1&&/Right/.test(await p.locator('.tr-exp').innerText()),label+': incident: right answer is marked and explained');
await p.click('#incNext');await p.click('.tr-incbox .tr-opt >> nth=0');ok(await p.locator('.tr-opt.bad').count()===1&&await p.locator('.tr-opt.good').count()===1,label+': wrong answer shows both the pick and the right one');
await p.click('#incNext');await p.click('.tr-incbox .tr-opt >> nth=1');await p.click('#incNext');ok(/of 3 right/.test(await p.locator('.tr-card h3').first().innerText()),label+': incident ends with a score');
// ladder
await p.click('.tr-tabs .an-tab[data-t="lad"]');await p.click('[data-lad="l1"]');await p.waitForSelector('#ladIn');
await p.fill('#ladIn','kubectl get nodes');await p.press('#ladIn','Enter');ok(/Not yet/.test(await p.locator('#ladMsg').innerText()),label+': ladder rejects a wrong command');
await p.fill('#ladIn','k get po --namespace=shop');await p.press('#ladIn','Enter');ok(/rung 2 of 5/.test(await p.locator('.tr-meta').innerText()),label+': ladder accepts short forms and climbs');
await p.click('#ladShow');ok((await p.inputValue('#ladIn')).startsWith('kubectl get pods'),label+': show an answer fills an accepted command');
await p.press('#ladIn','Enter');ok(/rung 3 of 5/.test(await p.locator('.tr-meta').innerText()),label+': the shown answer is accepted');
// security
await p.click('.tr-tabs .an-tab[data-t="sec"]');await p.click('[data-sec="p1"]');await p.waitForSelector('.tr-sl');
const lines=await p.$$eval('.tr-sl code',a=>a.map(x=>x.textContent));
for(const t of ['hostPID: true','privileged: true','runAsUser: 0','hostPath: {path: /}','kind: Pod']){await p.locator('.tr-sl',{hasText:t}).first().click()}
ok(await p.locator('.tr-sl.on').count()===5,label+': lines toggle on');
await p.click('#secCheck');ok(await p.locator('.tr-sl.good').count()===4&&await p.locator('.tr-sl.bad').count()===1&&await p.locator('.tr-sl.miss').count()===2,label+': found / wrong flag / missed are marked ('+await p.locator('.tr-sl.good').count()+'/'+await p.locator('.tr-sl.bad').count()+'/'+await p.locator('.tr-sl.miss').count()+')');
ok(/4 of 6 risks found, 1 wrong flag/.test(await p.locator('.tr-secbox .tr-exp').innerText()),label+': score text');
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': no horizontal scroll');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await p.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

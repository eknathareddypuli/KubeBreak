const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
for(const [w,label] of [[1200,'desktop'],[360,'phone']]){
const p=await (await b.newContext({viewport:{width:w,height:800}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
const U='file://'+path.resolve(__dirname,'..','index.html');
await p.goto(U+'#lab/'+(await (async()=>{await p.goto(U);return p.evaluate(()=>KL.Labs.list.find(l=>/HorizontalPodAutoscaler|autoscale/i.test(JSON.stringify(l.setup||'')+l.title)).id)})()));
await p.waitForSelector('.lr-real',{timeout:8000}).catch(()=>{});
ok(await p.locator('.lr-real').count()===1,label+': panel in the lab, exactly one');
const s=await p.locator('.lr-real summary').innerText();ok(/real cluster/i.test(s)&&/\d/.test(s),label+': summary says how many ('+s+')');
await p.click('.lr-real summary');await T(150);ok(await p.locator('.lr-real .rd2-row').count()>=2,label+': rows open');
ok(await p.locator('.lr-real a[href="#fidelity"]').count()===1,label+': links to fidelity page');
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': no horizontal scroll');
await p.goto(U+'#fidelity');await p.waitForSelector('#rd2Root .rd2-row',{timeout:5000}).catch(()=>{});
ok(await p.locator('#rd2Root .rd2-row').count()>=20,label+': fidelity page lists all differences');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await p.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

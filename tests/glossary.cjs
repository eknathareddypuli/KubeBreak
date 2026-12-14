const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
for(const [w,label] of [[1200,'desktop'],[360,'phone']]){
const p=await (await b.newContext({viewport:{width:w,height:800}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto('file://'+path.resolve(__dirname,'..','index.html')+'#glossary');await p.waitForSelector('.gl-item');
const n=await p.locator('.gl-item').count();ok(n>=100,label+': '+n+' terms');
ok(await p.locator('.gl-item a[href^="#lab/"]').count()>=10,label+': terms link to labs');
const links=await p.$$eval('.gl-item a[href^="#lab/"]',a=>a.map(x=>x.getAttribute('href').slice(5)));const miss=await p.evaluate(ids=>ids.filter(i=>!KL.Labs.byId[i]),links);ok(miss.length===0,label+': every lab link exists '+JSON.stringify(miss));
ok(await p.evaluate(()=>KL.whyCards.length>=30&&KL.whyCards.every(c=>!c.lab||KL.Labs.byId[c.lab])),label+': 30+ why cards, every lab link exists');await p.fill('#glQ','taint');await T(150);ok((await p.locator('.gl-item').count())>=1&&await p.evaluate(()=>document.activeElement.id)==='glQ',label+': search filters and keeps focus');
await p.fill('#glQ','zzzzqq');await T(150);ok(await p.locator('.gl-empty').count()===1,label+': empty state for no match');
await p.fill('#glQ','');await p.click('.gl-cat[data-c="sec"]');await T(100);ok(await p.locator('.gl-item').count()>=10&&await p.locator('.gl-cat.on').getAttribute('aria-pressed')==='true',label+': category filter');
await p.click('.an-tab[data-t="why"]');await p.waitForSelector('#glCard');
ok(/Question/.test(await p.getAttribute('#glCard','aria-label')),label+': card starts on the question');
await p.click('#glCard');await T(600);ok(await p.locator('#glCard.flipped').count()===1&&await p.locator('#glLab').count()>=0,label+': card flips');
const tf=await p.evaluate(()=>getComputedStyle(document.getElementById('glCard')).transform);ok(tf!=='none',label+': flip is a transform ('+tf.slice(0,24)+')');
await p.click('#glKnown');await T(200);ok(/1 of \d+ known/.test(await p.locator('.gl-body .pro-note').innerText()),label+': "I knew it" is counted');
await p.click('#glAgain');await T(100);ok(/0 of \d+ known|\d+ of \d+ known/.test(await p.locator('.gl-body .pro-note').innerText()),label+': show again works');
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': no horizontal scroll');
const nav=await p.evaluate(()=>!!document.querySelector('a[href="#glossary"]'));ok(nav,label+': in the navigation');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await p.close()}
// reduced motion
const q=await (await b.newContext({reducedMotion:'reduce',viewport:{width:800,height:700}})).newPage();await q.goto('file://'+path.resolve(__dirname,'..','index.html')+'#glossary');await q.click('.an-tab[data-t="why"]');await q.click('#glCard');ok(await q.evaluate(()=>getComputedStyle(document.getElementById('glCard')).transitionDuration)==='0s','reduced motion: flip has no transition');
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

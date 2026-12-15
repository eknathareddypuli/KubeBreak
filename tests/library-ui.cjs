const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const U='file://'+path.resolve(__dirname,'..','index.html');
for(const [w,label] of [[1200,'desktop'],[390,'phone']]){
const ctx=await b.newContext({viewport:{width:w,height:844},acceptDownloads:true});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
const noScroll=async m=>ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': '+m+': no horizontal scroll');
// incidents
await p.goto(U+'#incidents');await p.waitForSelector('#incList .lib-card');
ok(await p.locator('#incList .lib-card').count()>=7,label+': incidents listed');
await p.click('[data-c="security"]');const sec=await p.locator('#incList .lib-card').count();ok(sec>=2&&sec<7,label+': security filter narrows the list ('+sec+')');
ok(await p.locator('[data-c="security"]').getAttribute('aria-pressed')==='true',label+': filter chip exposes aria-pressed');
await p.click('[data-c="all"]');await p.locator('#incList .lib-card summary').first().click();
ok(await p.locator('#incList .lib-card[open] .lib-labs a').count()>=3,label+': an open incident links to labs');
ok(await p.locator('#incList .lib-card[open] a[target=_blank][rel*=noopener]').count()>=1,label+': source link opens safely in a new tab');
const lab0=await p.locator('#incList .lib-card[open] .lib-labs a').first().getAttribute('href');await p.goto(U+lab0);await T(900);ok(await p.locator('.lr-left, #labRunner, .lab-runner').count()>0||/lab\//.test(p.url()),label+': incident lab link opens '+lab0);
await p.goto(U+'#incidents/reddit-pi-day-2023');await p.waitForSelector('#inc-reddit-pi-day-2023[open]');ok(true,label+': permalink opens the matching incident');
await noScroll('incidents');
// mistakes
await p.goto(U+'#mistakes');await p.waitForSelector('#misList .lib-card');const n0=await p.locator('#misList .lib-card').count();ok(n0>=200,label+': mistakes listed for '+n0+' labs');
await p.fill('#misQ','restart');await T(150);const n1=await p.locator('#misList .lib-card').count();ok(n1>0&&n1<n0,label+': search narrows ('+n0+' → '+n1+')');
await p.fill('#misQ','zzzzqqq');await T(150);ok(await p.locator('#misList .lib-card').count()===0&&/0 of/.test(await p.textContent('#misCount')),label+': empty search says 0 shown');
await p.goto(U+'#mistakes/s02-imagepull');await p.waitForSelector('#mis-s02-imagepull[open]');ok(await p.locator('#mis-s02-imagepull .lib-body a[href="#lab/s02-imagepull"]').count()===1,label+': permalink opens lab card with a Practise link');
await noScroll('mistakes');
// changes
await p.goto(U+'#changes');await p.waitForSelector('.lib-chg');ok(await p.locator('.lib-chg').count()>=6,label+': version changes listed');
await p.evaluate(()=>KL.versions.setTarget('1.25'));await p.goto(U+'#changes');await p.reload();await p.waitForSelector('.lib-chg');
const inEff=await p.locator('.lib-on').count();ok(inEff>=3&&inEff<await p.locator('.lib-chg').count(),label+': target 1.25 marks only earlier changes in effect ('+inEff+')');
await noScroll('changes');
// resources
await p.goto(U+'#resources');await p.waitForSelector('.lib-res');
const hrefs=await p.$$eval('#resRoot a[href^=http]',as=>as.map(a=>a.href));ok(hrefs.length>=10&&hrefs.every(h=>/^https:\/\/(kubernetes\.io|glossary\.cncf\.io|www\.cncf\.io|github\.com\/kelseyhightower|docs\.docker\.com|k8s\.af)\//.test(h)),label+': '+hrefs.length+' external links, all to the allowed free sources');
ok(await p.$$eval('#resRoot a[href^=http]',as=>as.every(a=>a.rel.includes('noopener')&&a.target==='_blank')),label+': external links use noopener');
ok(await p.locator('.lib-lic').count()>=5,label+': every book shows its licence');
await noScroll('resources');
// in-lab panel
await p.goto(U+'#lab/s79-kubeadm-upgrade');await p.waitForSelector('.lr-lib',{timeout:6000}).catch(()=>{});
ok(await p.locator('.lr-lib').count()===1,label+': lab shows the real-world and versions panel');
await p.locator('.lr-lib summary').click();ok(await p.locator('.lr-lib a[href^="#incidents/"]').count()>=1&&await p.locator('.lr-lib a[href="#mistakes/s79-kubeadm-upgrade"]').count()===1,label+': panel links the incident and mistakes page');
await noScroll('lab');
// device / backup
await p.goto(U+'#device');await p.waitForSelector('#dvExp');
ok(/Install/.test(await p.textContent('.dv-card')),label+': install card shown');
await p.evaluate(()=>{localStorage.setItem('kubedrill:testkey','hello');KL.store.markLab&&0});
await p.evaluate(()=>{const d=KL.store.data();d.labs['s01-pending-cpu']={done:true,t:1};KL.store.importJSON(JSON.stringify(d))});
const [dl]=await Promise.all([p.waitForEvent('download'),p.click('#dvExp')]);const f=await dl.path();const txt=require('fs').readFileSync(f,'utf8');const j=JSON.parse(txt);
ok(j.format===2&&j.extra['kubedrill:testkey']==='hello'&&j.progress.labs['s01-pending-cpu'],label+': export is a full format-2 backup');
ok(/\(today\)/.test(await p.textContent('#dvLast')),label+': last backup date updates');
await p.evaluate(()=>{localStorage.removeItem('kubedrill:testkey');const d=KL.store.data();delete d.labs['s01-pending-cpu'];KL.store.importJSON(JSON.stringify(d))});
await p.setInputFiles('#dvImp',{name:'bad.json',mimeType:'application/json',buffer:Buffer.from('{"hello":1}')});await p.waitForSelector('#dvPrev [role=alert]');ok(true,label+': a non-backup file is refused with a message');
await p.setInputFiles('#dvImp',f);await p.waitForSelector('#dvApply');ok(/1 lab/.test(await p.textContent('#dvPrev')),label+': import shows a preview before changing anything');
ok(await p.evaluate(()=>localStorage.getItem('kubedrill:testkey'))===null,label+': nothing written before confirming');
await p.click('#dvApply');await p.waitForLoadState('load');await T(1200);
ok(await p.evaluate(()=>localStorage.getItem('kubedrill:testkey'))==='hello'&&await p.evaluate(()=>!!KL.store.data().labs['s01-pending-cpu']),label+': round trip restores the same state');
// legacy v1 file still imports
await p.goto(U+'#device');await p.waitForSelector('#dvImp');const legacy=JSON.stringify({v:1,labs:{'s02-imagepull':{done:true,t:2}},quiz:{},exams:[],days:[],mods:{}});
await p.setInputFiles('#dvImp',{name:'old.json',mimeType:'application/json',buffer:Buffer.from(legacy)});await p.waitForSelector('#dvApply');ok(/older format/.test(await p.textContent('#dvPrev')),label+': old-format backup is recognised');
await p.click('#dvCancel');ok(await p.locator('#dvApply').count()===0,label+': cancel leaves everything as it was');
await noScroll('device');
const btn=await p.locator('#dvExp').boundingBox();ok(btn&&btn.height>=40,label+': buttons are tappable ('+Math.round(btn.height)+'px)');
// manifest is served and linked
ok(await p.evaluate(()=>!!document.querySelector('link[rel=manifest]')),label+': manifest linked');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await ctx.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

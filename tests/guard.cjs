const {chromium}=require('playwright-core');const path=require('path');const R=path.resolve(__dirname,'..');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const p=await (await b.newContext({viewport:{width:360,height:740}})).newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
const B='file://'+R+'/index.html';
await p.goto(B+'#nope');await p.waitForTimeout(700);ok(await p.locator('#page-notfound.active').count()===1&&/Page not found/.test(await p.locator('#nfTitle').innerText()),'bad route shows Page not found');
ok(await p.locator('#nfLinks a').count()>=3,'not-found offers a way out (labs, lessons, home)');
await p.goto(B+'#lab/bogus-id');await p.waitForTimeout(700);ok(/Lab not found/.test(await p.locator('#nfTitle').innerText())&&/bogus-id/.test(await p.locator('#nfMsg').innerText()),'unknown lab id shows Lab not found with the id');
await p.goto(B+'#lab/%3Cimg%20src=x%20onerror=window.__z=1%3E');await p.waitForTimeout(600);ok(!(await p.evaluate(()=>window.__z))&&await p.locator('#nfMsg img').count()===0,'a hostile id is shown as text, not run');
await p.goto(B+'#lab/s01-pending-cpu');await p.waitForSelector('#lrIn',{state:'attached'});ok(await p.locator('#page-notfound.active').count()===0,'a real lab still opens');
await p.goto(B+'#home');await p.waitForTimeout(400);
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=361,'not-found/home: no horizontal scroll at 360px');
// error banner
await p.evaluate(()=>setTimeout(()=>{throw new Error('boom test')},0));await p.waitForTimeout(300);ok(await p.locator('#klErr[role=alert]').count()===1,'a runtime error shows the calm banner');
const st=await p.evaluate(()=>{const e=document.getElementById('klErr');const r=e.getBoundingClientRect();return {pos:getComputedStyle(e).position,inView:r.left>=0&&r.right<=innerWidth}});ok(st.pos==='fixed'&&st.inView,'banner is styled and fits a phone');
await p.evaluate(()=>setTimeout(()=>{throw new Error('boom 2')},0));await p.waitForTimeout(200);ok(await p.locator('#klErr').count()===1,'only one banner');
await p.click('#klErrX');ok(await p.locator('#klErr').count()===0,'banner can be dismissed');
{const n=await (await b.newContext()).newPage();await n.goto(B+'#home');await n.waitForTimeout(400);await n.evaluate(()=>setTimeout(()=>{throw new Error('ResizeObserver loop limit exceeded')},0));await n.waitForTimeout(250);ok(await n.locator('#klErr').count()===0,'harmless browser noise does not raise the banner')}
// standalone pages
for(const f of ['privacy.html','404.html']){const q=await (await b.newContext({viewport:{width:360,height:740}})).newPage();const e2=[];q.on('pageerror',e=>e2.push(e.message));const net=[];q.on('request',r=>{if(!r.url().startsWith('file:')&&!r.url().startsWith('data:'))net.push(r.url())});await q.goto('file://'+R+'/'+f);await q.waitForTimeout(300);
 ok((await q.evaluate(()=>document.documentElement.scrollWidth))<=361,f+': no horizontal scroll at 360px');ok(e2.length===0&&net.length===0,f+': no errors, no network requests');
 ok(await q.locator('a[href="/"]').count()>0,f+': links back home');
 if(f==='privacy.html'){const t=await q.innerText('body');ok(/linkedin\.com\/in\/eknathareddypuli/.test(await q.content()),'privacy: LinkedIn contact link');ok(/no cookies/i.test(t)&&/localStorage/.test(t)&&/GitHub Pages/.test(t),'privacy: covers cookies, storage, hosting');ok(await q.locator('a[target=_blank]:not([rel*=noopener])').count()===0,'privacy: external links use noopener');}
 await q.close()}
// footer + settings link to privacy
const foot=await p.evaluate(()=>[...document.querySelectorAll('a[href="privacy.html"]')].length);ok(foot>=1,'footer links to privacy.html');
ok(errs.length===0||errs.every(e=>/boom|ResizeObserver/.test(e)),'no unexpected page errors '+JSON.stringify(errs.filter(e=>!/boom|ResizeObserver/.test(e))));
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

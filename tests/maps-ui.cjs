// Maps page: security map (spot the flaw) and concept map. Real Chrome, keyboard and phone included.
const {chromium}=require('playwright-core');const path=require('path');
const ROOT=path.resolve(__dirname,'..');const URL='file://'+path.join(ROOT,'index.html');let bad=0;
const ok=(c,m)=>{if(!c){bad++;console.log('✘ '+m)}else console.log('✔ '+m)};
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const ctx=await b.newContext({viewport:{width:1280,height:900}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto(URL+'#maps');await p.waitForTimeout(1200);
const d=await p.evaluate(()=>{const M=KL.maps,L=KL.Labs.list;const nolab=[],lab=(re)=>L.filter(l=>new RegExp(re,'i').test(l.id+' '+l.title)).length;
 M.SEC.forEach(c=>{if(!lab(c.re))nolab.push('sec:'+c.id)});M.NODES.forEach(n=>{if(!lab(n.re))nolab.push('node:'+n.id)});
 const ids=new Set(M.NODES.map(n=>n.id));const badEdge=M.EDGES.filter(e=>!ids.has(e[0])||!ids.has(e[2]));
 const pos=M.NODES.map(n=>n.x+','+n.y);const dupPos=pos.length-new Set(pos).size;
 const docs=M.SEC.map(c=>c.doc[1]).concat(M.NODES.map(n=>n.doc));
 return {sec:M.SEC.length,nodes:M.NODES.length,edges:M.EDGES.length,nolab,badEdge:badEdge.length,dupPos,docsOk:docs.every(u=>/^https:\/\/kubernetes\.io\/docs\//.test(u)),secOk:M.SEC.every(c=>c.opts.length===3&&c.ok>=0&&c.ok<3&&c.fix.length>=2),onPage:!!document.getElementById('page-maps')}});
ok(d.sec===12,'12 security places');ok(d.nodes===25&&d.edges>=24,'concept map has '+d.nodes+' objects and '+d.edges+' relations');
ok(d.nolab.length===0,'every place and object matches at least one lab'+(d.nolab.length?': '+d.nolab:''));
ok(d.badEdge===0,'every relation names real objects');ok(d.dupPos===0,'no two objects share a position');ok(d.docsOk,'every docs link is official kubernetes.io');ok(d.secOk,'every place has 3 options, a valid answer and hardening steps');
ok(await p.locator('.mp-card').count()===12,'security: 12 cards shown');
// wrong then right
await p.click('.mp-card[data-id=etcd]');ok(await p.locator('.mp-pre').count()===1,'security: choosing a place shows the configuration');
const wrongI=await p.evaluate(()=>{const c=KL.maps.SEC.filter(x=>x.id==='etcd')[0];return [0,1,2].filter(i=>i!==c.ok)[0]});
await p.locator('.mp-opt[data-i="'+wrongI+'"]').click();ok(/Not that one/.test(await p.locator('.mp-fix').innerText()),'security: a wrong answer says so and explains');
ok(await p.locator('.mp-opt:disabled').count()===3,'security: options lock after an answer');
await p.click('#mpAgain');await p.locator('.mp-opt[data-i="0"]').click();ok(/Spotted/.test(await p.locator('.mp-fix').innerText())&&await p.locator('.mp-fix .mp-labs a').count()>=1&&await p.locator('.mp-fix a[href^="https://kubernetes.io/"]').count()===1,'security: the right answer shows hardening, labs and a docs link');
ok(await p.locator('.mp-card[data-id=etcd].done').count()===1&&/1 of 12 spotted/.test(await p.locator('#mapsRoot .section-desc').innerText()),'security: progress counts 1 of 12');
ok(await p.evaluate(()=>JSON.parse(localStorage.getItem('kubebreak:maps')).spot.etcd===1),'security: progress is saved on this device');
// concept map
await p.click('.dr-tabs button[data-tab=con]');await p.waitForTimeout(200);
ok(await p.locator('.mp-node').count()===25,'concept: 25 objects drawn');ok(await p.locator('.mp-edge').count()===d.edges,'concept: every relation drawn');
await p.locator('.mp-node[data-id=Service]').click();const t=await p.locator('#mpDetail').innerText();ok(/Service/.test(t)&&/selects/.test(t)&&/Docs: Service/.test(t),'concept: selecting Service lists what it selects and a docs link');
ok(await p.locator('.mp-node.dim').count()>=10&&await p.locator('.mp-edge.on').count()>=3,'concept: unrelated objects dim and related edges highlight');
await p.locator('.mp-link',{hasText:'Pod'}).first().click();ok(await p.locator('.mp-node.sel[data-id=Pod]').count()===1,'concept: links in the detail jump to the other object');
await p.locator('.mp-node[data-id=PVC]').focus();await p.keyboard.press('Enter');ok(await p.locator('.mp-node.sel[data-id=PVC]').count()===1,'concept: keyboard Enter selects an object');
await p.click('.mp-chips button[data-g=n]');ok(await p.locator('.mp-node.dim').count()>=18,'concept: the Networking filter dims the rest');
await p.keyboard.press('Tab');
ok(errs.length===0,'no page errors'+(errs.length?': '+errs[0]:''));
// phone
const m=await b.newContext({viewport:{width:390,height:800}});const q=await m.newPage();await q.goto(URL+'#maps');await q.waitForTimeout(900);
ok(await q.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'phone: security tab fits');
await q.click('.dr-tabs button[data-tab=con]');await q.waitForTimeout(200);ok(await q.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+1),'phone: concept map scrolls inside its box, not the page');
await b.close();console.log(bad?'maps-ui FAILED ('+bad+')':'maps-ui OK');process.exit(bad?1:0)})();

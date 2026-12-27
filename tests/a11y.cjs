// Automated accessibility audit with axe-core on the main pages, light and dark, desktop and phone.
// Covers what axe can detect (contrast, names, roles, landmarks, labels); it is not a substitute for screen-reader testing.
const {chromium}=require('playwright-core');const fs=require('fs');const path=require('path');
const AXE=fs.readFileSync(require.resolve('axe-core/axe.min.js'),'utf8');const BASE='file://'+path.resolve(__dirname,'..','index.html');
const PAGES=['','#labs','#lab/s239-add-context-then-work','#trainers','#exam','#drills','#quiz','#visualize','#settings','#field','#glossary','#fidelity','#incidents','#mistakes','#changes','#resources','#device','#teach'];
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const sum={};let total=0;const verbose=process.argv.includes('-v');
for(const theme of ['light','dark','terminal','paper','night','focus'])for(const [vn,vp,m] of [['desk',{width:1300,height:820},false],['phone',{width:390,height:800},true]]){
 const ctx=await b.newContext({viewport:vp,hasTouch:m,isMobile:m,colorScheme:(theme==='light'||theme==='paper'||theme==='focus')?'light':'dark'});const pg=await ctx.newPage();
 for(const h of PAGES){await pg.goto('about:blank');await pg.goto(BASE+h);await pg.waitForTimeout(1500);await pg.evaluate(()=>{document.querySelectorAll('.gate>div').forEach(e=>{e.style.animation='none'})});await pg.waitForTimeout(100);
  await pg.evaluate(t=>{const base=(t==='light'||t==='paper'||t==='focus')?'light':'dark';document.documentElement.setAttribute('data-theme',base);if(t==='terminal'||t==='paper'||t==='night'||t==='focus')document.documentElement.setAttribute('data-pack',t);else document.documentElement.removeAttribute('data-pack');try{localStorage.setItem('kl.theme',t)}catch(e){}},theme);await pg.waitForTimeout(1200);
  await pg.evaluate(AXE);const r=await pg.evaluate(async()=>{const x=await axe.run(document,{runOnly:{type:'tag',values:['wcag2a','wcag2aa','wcag21a','wcag21aa']}});return x.violations.map(v=>({id:v.id,impact:v.impact,n:v.nodes.length,ex:v.nodes.slice(0,3).map(n=>n.target.join(' ')+' | '+(n.any[0]&&n.any[0].message||n.all[0]&&n.all[0].message||'').slice(0,110))}))});
  for(const v of r){const k=v.id;sum[k]=sum[k]||{impact:v.impact,n:0,pages:new Set(),ex:v.ex};sum[k].n+=v.n;sum[k].pages.add(theme+'/'+vn+'/'+(h||'home'));total+=v.n}}
 await ctx.close()}
for(const k of Object.keys(sum)){const s=sum[k];console.log(`${s.impact.toUpperCase().padEnd(8)} ${k}  nodes:${s.n}  on ${s.pages.size} page-views`);if(verbose||true)s.ex.forEach(e=>console.log('     ',e))}
console.log(total?`${total} violating nodes in ${Object.keys(sum).length} rules`:'no violations');await b.close();process.exit(total?1:0)})();

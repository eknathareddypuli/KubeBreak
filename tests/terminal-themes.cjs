const {chromium}=require('playwright-core');const path=require('path');let bad=0;const ok=(c,m)=>{console.log((c?'✔ ':'✘ ')+m);if(!c)bad=1};const T=ms=>new Promise(r=>setTimeout(r,ms));
const lum=c=>{const [r,g,b]=c.match(/\d+(\.\d+)?/g).slice(0,3).map(Number).map(v=>{v/=255;return v<=.03928?v/12.92:Math.pow((v+.055)/1.055,2.4)});return .2126*r+.7152*g+.0722*b};
const cr=(a,b)=>{const x=lum(a),y=lum(b);return (Math.max(x,y)+.05)/(Math.min(x,y)+.05)};
(async()=>{const b=await chromium.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox']});
const U='file://'+path.resolve(__dirname,'..','index.html');
for(const [w,label] of [[1200,'desktop'],[360,'phone']]){
const ctx=await b.newContext({viewport:{width:w,height:800}});const p=await ctx.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
await p.goto(U+'#lab/s02-imagepull');await p.waitForSelector('#lrTerm',{state:'attached'});await T(1500);
const skins=await p.evaluate(()=>[...document.querySelectorAll('#lrSkin option')].map(o=>o.value));
ok(skins.length>=11&&['dracula','nord','gruvbox','monokai','tokyo'].every(x=>skins.includes(x)),label+': '+skins.length+' themes incl. the five new ones');
const bad2=[];for(const s of skins){await p.evaluate(v=>{const e=document.getElementById('lrSkin');e.value=v;e.dispatchEvent(new Event('change',{bubbles:true}))},s);await T(350);
 const c=await p.evaluate(()=>{const t=document.getElementById('lrTerm'),i=document.getElementById('lrIn'),cs=getComputedStyle(t);return {bg:cs.backgroundColor,fg:cs.color,inFg:i?getComputedStyle(i).color:cs.color}});
 const r=cr(c.bg,c.fg),r2=cr(c.bg,c.inFg);if(r<4.5||r2<4.5)bad2.push(s+' '+r.toFixed(1)+'/'+r2.toFixed(1))}
ok(bad2.length===0,label+': every theme has contrast ≥ 4.5:1 (WCAG AA) for output and input '+JSON.stringify(bad2));
await p.evaluate(()=>{const e=document.getElementById('lrSkin');e.value='nord';e.dispatchEvent(new Event('change',{bubbles:true}))});
for(let i=0;i<3;i++)await p.evaluate(()=>document.getElementById('lrFsP').click());
const fs=await p.evaluate(()=>getComputedStyle(document.getElementById('lrTerm')).fontSize);ok(fs==='16px','font size steps up to '+fs);
ok((await p.textContent('#lrFsV'))==='16px',label+': size readout shows 16px');
for(let i=0;i<20;i++)await p.evaluate(()=>document.getElementById('lrFsP').click());
ok((await p.evaluate(()=>getComputedStyle(document.getElementById('lrTerm')).fontSize))==='22px'&&await p.evaluate(()=>document.getElementById('lrFsP').disabled),label+': capped at 22px and the button disables');
for(let i=0;i<30;i++)await p.evaluate(()=>document.getElementById('lrFsM').click());
ok((await p.evaluate(()=>getComputedStyle(document.getElementById('lrTerm')).fontSize))==='10px',label+': floor 10px');
await p.evaluate(()=>{for(let i=0;i<4;i++)document.getElementById('lrFsP').click()});
await p.reload();await p.waitForSelector('#lrTerm',{state:'attached'});await T(1500);
ok((await p.getAttribute('#lrTerm','data-skin'))==='nord'&&(await p.evaluate(()=>getComputedStyle(document.getElementById('lrTerm')).fontSize))==='14px',label+': theme and size persist after reload');
// the input must still be usable at the largest size
await p.evaluate(()=>{for(let i=0;i<10;i++)document.getElementById('lrFsP').click()});
ok((await p.evaluate(()=>document.documentElement.scrollWidth))<=w+1,label+': no horizontal scroll at 22px');
ok(errs.length===0,label+': no page errors '+JSON.stringify(errs));await ctx.close()}
await b.close();console.log(bad?'FAILED':'all ok');process.exit(bad)})()

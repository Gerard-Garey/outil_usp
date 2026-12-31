const { chromium } = require('/opt/node22/lib/node_modules/playwright');
(async()=>{const b=await chromium.launch();for(const f of ['av/reserve2_inter','av/reserve2_v2111','ap/reserve2_inter'])for(const vw of [400,440,480,500,520,560,1000,1280,1920]){
const p=await (await b.newContext({viewport:{width:vw,height:900}})).newPage();await p.goto('file:///tmp/claude-0/s/806248881350/scratchpad/c25b/leg/'+f+'.html');await p.waitForTimeout(1500);
const m=()=>p.evaluate(()=>{const g=[...document.querySelectorAll('.js-plotly-plot')].find(x=>x.querySelector('g.legend')&&/facteurs|f_j/i.test(x.textContent));const L=g.querySelector('g.legend .bg').getBoundingClientRect();const x=[...g.querySelectorAll('.xtitle,.x2title')].filter(e=>e.textContent.trim()).map(e=>e.getBoundingClientRect());return [g._fullLayout.width,Math.round(L.top-Math.max(...x.map(z=>z.bottom)))]});
const a=await m();await p.setViewportSize({width:vw===1280?700:1280,height:900});await p.waitForTimeout(500);console.log(f,vw,a,'puis resize',await m());await p.close();}
await b.close();})()

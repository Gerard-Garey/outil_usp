const {chromium}=require('playwright');
const CAP='/tmp/claude-0/s/343136038069/scratchpad/etape7/I/captures/';
async function ouvrir(o={}){const b=await chromium.launch();const c=await b.newContext({viewport:o.vp||{width:1280,height:900},acceptDownloads:true});const p=await c.newPage();
 const errs=[];p.on('console',m=>{if(['error','warning'].includes(m.type()))errs.push(m.type()+': '+m.text().slice(0,300))});p.on('pageerror',e=>errs.push('pageerror: '+e.message.slice(0,300)));
 await p.goto(o.url||'http://127.0.0.1:17431/',{waitUntil:'load'});
 if(!o.url){await p.waitForFunction(()=>window.Shiny&&Shiny.shinyapp&&Shiny.shinyapp.isConnected(),null,{timeout:60000});await p.waitForSelector('#x_1, #c_0_0',{timeout:60000});await p.waitForTimeout(700);}
 return {b,c,p,errs};}
const idle=async(p,t=60000)=>{await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:t});await p.waitForTimeout(500);await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:t});};
const onglet=async(p,n)=>{await p.locator('ul.nav-tabs a',{hasText:n}).filter({visible:true}).first().click();await p.waitForTimeout(600);await idle(p);};
const radio=async(p,id,v)=>{await p.locator(`input[name="${id}"][value="${v}"]`).check();await p.waitForTimeout(150);};
const sel=async(p,id,v)=>{await p.evaluate(([i,x])=>{document.getElementById(i).selectize.setValue(x)},[id,v]);await p.waitForTimeout(500);await idle(p);};
const calc=async(p,t=300000)=>{await p.click('#go');await p.waitForTimeout(500);await idle(p,t);await p.waitForTimeout(400);};
module.exports={ouvrir,idle,onglet,radio,sel,calc,CAP};

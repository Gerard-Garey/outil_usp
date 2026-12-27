const {idle,onglet,radio,calc,CAP}=require('./aide.js');const {chromium}=require('playwright');const fs=require('fs');const {execSync}=require('child_process');
const v=process.argv[2];const jeu=process.argv[3]||'bord';
(async()=>{const b=await chromium.launch();const c=await b.newContext({viewport:{width:1280,height:900}});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 if(v==='2.11.1')await p.route('**/plotly-latest.min.js',r=>r.fulfill({path:'../plotlyjs2111/package/plotly.min.js',contentType:'application/javascript'}));
 await p.addInitScript(()=>{window.__ev=[];addEventListener('beforeprint',()=>{const g=document.querySelector('#g_surface');window.__ev.push(['beforeprint',g&&g.querySelector('.impr-gl')?g.querySelector('.impr-gl').className:'aucun bloc',g&&g.__impr&&g.__impr.pret])});addEventListener('afterprint',()=>{const g=document.querySelector('#g_surface');window.__ev.push(['afterprint',g&&!!g.querySelector('.impr-gl')])})});
 await p.goto('http://127.0.0.1:17431/');await p.waitForSelector('#x_1');await p.waitForTimeout(700);
 if(jeu==='int'){const X=[120,85,210,150,95,300,180,240];const Y=[88,70,150,101,80,190,140,165];}
 await radio(p,'nature_donnees','brutes');await p.fill('#date_reference','2026-12-31');await p.keyboard.press('Tab');await idle(p);
 await calc(p);await onglet(p,'Graphiques');await p.locator('#onglets_graphiques a',{hasText:'Surface objectif'}).click();await p.waitForSelector('#g_surface .gl-container canvas');
 const out={version:await p.evaluate(()=>Plotly.version),webgl:await p.evaluate(()=>{const c=document.createElement('canvas').getContext('webgl');return c&&c.getParameter(c.VERSION)})};
 const pdf=async(n,o={})=>{await p.pdf({path:`../sortie/${v}_${n}.pdf`,format:'A4',...o});execSync(`pdftoppm -r 60 -png ../sortie/${v}_${n}.pdf ${CAP}20_${v}_${n}`);return p.evaluate(()=>window.__ev.splice(0));};
 out.pdf_immediat=await pdf('impr_immediate');
 await p.waitForTimeout(3500);
 await p.locator('#g_surface').screenshot({path:CAP+`20_${v}_ecran_1280.png`});
 out.boite=await p.evaluate(()=>{const g=document.querySelector('#g_surface'),r=e=>{const q=e.getBoundingClientRect();return [q.left,q.top,q.width,q.height].map(x=>Math.round(x*10)/10)};return {fig:r(g),canvas:r(g.querySelector('.gl-container canvas')),titre:r(g.querySelector('.gtitle')),cb:r(g.querySelector('.colorbar')||g.querySelector('.infolayer')),trace:g.data.map(t=>t.type)}});
 out.pdf_pret=await pdf('impr_portrait');out.pdf_paysage=await pdf('impr_paysage',{landscape:true});
 await p.waitForTimeout(300);await p.locator('#g_surface').screenshot({path:CAP+`20_${v}_ecran_apres_impression.png`});
 // rotation relachee hors canevas
 const q=await p.locator('#g_surface .gl-container').boundingBox();const cam=()=>p.evaluate(()=>JSON.stringify(document.querySelector('#g_surface')._fullLayout.scene.camera.eye));
 out.cam0=await cam();await p.mouse.move(q.x+q.width/2,q.y+q.height/2);await p.mouse.down();await p.mouse.move(q.x+q.width/2+60,q.y+q.height/2+20,{steps:6});await p.mouse.move(q.x+q.width/2+160,q.y-60,{steps:6});
 out.pdf_pendant=await pdf('impr_pendant_geste');await p.mouse.up();out.cam1=await cam();await p.waitForTimeout(3000);
 await p.locator('#g_surface').screenshot({path:CAP+`20_${v}_ecran_rotation.png`});out.pdf_rot=await pdf('impr_apres_rotation');
 // autres graphiques R46 : legendes
 for(const [t,id] of [['Donnees','g_ratio'],["Incertitude d'estimation",'g_boot']]){await p.locator('#onglets_graphiques a',{hasText:t}).click();await p.waitForTimeout(1500);
  for(const w of [960,1280,1920]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(900);await p.locator('#'+id).screenshot({path:CAP+`21_${v}_${id}_${w}.png`});
  out[id+'_'+w]=await p.evaluate(i=>{const g=document.getElementById(i),r=e=>{if(!e)return null;const q=e.getBoundingClientRect(),G=g.getBoundingClientRect();return [q.left-G.left,q.top-G.top,q.width,q.height].map(Math.round)};return {fig:r(g),plot:r(g.querySelector('.plotly .nsewdrag')||g.querySelector('.nsewdrag')),leg:r(g.querySelector('.legend')),titre:r(g.querySelector('.gtitle')),xt:r(g.querySelector('.xtitle'))}},id);}
  await p.setViewportSize({width:1280,height:900});await p.waitForTimeout(800);out['pdf_'+id]=await pdf('impr_'+id);}
 out.errs=errs;console.log(JSON.stringify(out));await b.close();})().catch(e=>{console.error(e);process.exit(1)});

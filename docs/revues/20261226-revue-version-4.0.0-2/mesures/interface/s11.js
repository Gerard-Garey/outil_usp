const {idle,onglet,radio,sel,calc,CAP}=require('./aide.js');const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const c=await b.newContext({viewport:{width:1920,height:1000}});const p=await c.newPage();
 await p.route('**/plotly-latest.min.js',r=>r.fulfill({path:'../plotlyjs2111/package/plotly.min.js',contentType:'application/javascript'}));
 await p.goto('http://127.0.0.1:17431/');await p.waitForSelector('#x_1');await p.waitForTimeout(700);await sel(p,'methode','reserve2');await p.waitForSelector('#c_0_0');await p.fill('#date_reference','2026-12-31');await p.fill('#B','99');
 const mes=async n=>{const r=await p.evaluate(()=>{const g=document.getElementById('mw_fact');const q=e=>e.getBoundingClientRect();const x=[...g.querySelectorAll('text')].filter(t=>/annee de dev/.test(t.textContent)).map(q)[0];const ov=[];g.querySelectorAll('.legendtext').forEach(t=>{const r=q(t);const h=Math.min(x.bottom,r.bottom)-Math.max(x.top,r.top),l=Math.min(x.right,r.right)-Math.max(x.left,r.left);if(h>0&&l>0)ov.push([Math.round(l),Math.round(h)])});return [g.offsetWidth,ov]});console.log(n,JSON.stringify(r));await p.locator('#mw_fact').screenshot({path:CAP+`73_${n}.png`});};
 out:for(const [k,f] of [['trapeze','../copie/tests/donnees/triangle_mw_trapeze.csv'],['degenere','../donnees/trapeze_degenere.csv'],['carre','../copie/tests/donnees/triangle_mw.csv']]){
  await p.setViewportSize({width:1920,height:1000});await onglet(p,'Donnees');await p.setInputFiles('#fichier_import',f);await p.waitForTimeout(1200);await idle(p);await calc(p);await onglet(p,'Graphiques');await p.waitForSelector('#mw_fact .legend');await p.waitForTimeout(1500);await mes(k+'_1920_direct');
  for(const w of [1366,1920,1600,1920]){await p.setViewportSize({width:w,height:1000});await p.waitForTimeout(1300);await mes(k+'_'+w+'_apres_redim');}
  // changement d'onglet et retour
  await p.locator('#onglets_graphiques a',{hasText:'M2 - variance'}).click();await p.waitForTimeout(700);await p.locator('#onglets_graphiques a',{hasText:'Ajustement'}).click();await p.waitForTimeout(1200);await mes(k+'_1920_retour_onglet');}
 await b.close();})().catch(e=>{console.error(e);process.exit(1)});

const {idle,onglet,radio,sel,calc,CAP}=require('./aide.js');const {chromium}=require('playwright');const fs=require('fs');const {execSync}=require('child_process');
const v='2.11.1',cas=process.argv[2],fic=process.argv[3];
(async()=>{const b=await chromium.launch();const c=await b.newContext({viewport:{width:1280,height:900},acceptDownloads:true});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.route('**/plotly-latest.min.js',r=>r.fulfill({path:'../plotlyjs2111/package/plotly.min.js',contentType:'application/javascript'}));
 await p.goto('http://127.0.0.1:17431/');await p.waitForSelector('#x_1');await p.waitForTimeout(700);const out={cas};
 await sel(p,'methode','reserve2');await p.waitForSelector('#c_0_0');
 if(fic&&fic!=='-'){await p.setInputFiles('#fichier_import',fic);await p.waitForTimeout(1200);await idle(p);out.statut=await p.innerText('#import_statut');}
 await p.fill('#date_reference','2026-12-31');await p.keyboard.press('Tab');await idle(p);
 out.validation=await p.innerText('#validation_live');await p.screenshot({path:CAP+`40_${cas}_donnees.png`,fullPage:true});
 await p.click('#go');await p.waitForTimeout(400);await p.screenshot({path:CAP+`40_${cas}_progression.png`});out.prog=await p.evaluate(()=>{const n=document.querySelector('#shiny-notification-panel');return n&&n.innerText});
 await idle(p,300000);out.refus=await p.innerText('#bandeau_refus');out.etat=await p.innerText('#etat');out.avert=await p.evaluate(()=>document.querySelector('#bandeau_avertissements').textContent);
 await onglet(p,'Tests statistiques');await p.waitForSelector('#tests_par_hypothese table');await p.screenshot({path:CAP+`41_${cas}_tests.png`,fullPage:true});
 out.synth=await p.evaluate(()=>[...document.querySelectorAll('#tests_par_hypothese tbody tr')].map(r=>[...r.cells].map(c=>c.innerText.replace(/\n/g,' / ')).join(' | ')));
 out.regle=await p.locator('.repere-profondeur').allInnerTexts();
 await onglet(p,'Graphiques');await p.waitForTimeout(1500);
 const noms=await p.locator('#onglets_graphiques ul.nav-tabs a').allInnerTexts();
 for(let i=0;i<noms.length;i++){await p.locator('#onglets_graphiques ul.nav-tabs a').nth(i).click();await p.waitForTimeout(1800);await idle(p);await p.screenshot({path:CAP+`42_${cas}_g${i}.png`,fullPage:true});}
 await p.locator('#onglets_graphiques ul.nav-tabs a').first().click();
 for(const w of [960,1280,1920]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(1200);await p.locator('#mw_fact').screenshot({path:CAP+`43_${cas}_mw_fact_${w}.png`});
 out['leg'+w]=await p.evaluate(()=>{const g=document.getElementById('mw_fact'),G=g.getBoundingClientRect(),r=e=>{if(!e)return null;const q=e.getBoundingClientRect();return [q.left-G.left,q.top-G.top,q.width,q.height].map(Math.round)};return {fig:r(g),leg:r(g.querySelector('.legend')),xt:r(g.querySelector('.xtitle')),plots:[...g.querySelectorAll('.nsewdrag')].map(r),textes:[...g.querySelectorAll('.legendtext')].map(t=>[t.textContent,r(t)])}});}
 await p.setViewportSize({width:1280,height:900});await p.waitForTimeout(800);await p.pdf({path:`../sortie/${cas}_fact.pdf`,format:'A4'});execSync(`pdftoppm -r 90 -png ../sortie/${cas}_fact.pdf ${CAP}44_${cas}_fact_impr`);
 await onglet(p,'Calibration');await p.waitForTimeout(800);await p.screenshot({path:CAP+`45_${cas}_calibration.png`,fullPage:true});out.final=await p.innerText('#bloc_final');out.cal=await p.innerText('#tab_calibration');out.titre=await p.innerText('#titre_calibration');out.rob=await p.innerText('#tab_robustesse');out.param=await p.innerText('#tab_param_std');
 await onglet(p,'Descriptif');for(const [id,f] of [['dl_tests','tests'],['dl_rapport','rapport']]){const [d]=await Promise.all([p.waitForEvent('download',{timeout:90000}),p.click('#'+id)]);await d.saveAs(`../sortie/${cas}_${f}${f==='tests'?'.csv':'.html'}`);}
 out.errs=errs;fs.writeFileSync(`../sortie/${cas}.json`,JSON.stringify(out,null,1));console.log(JSON.stringify(out,null,1));await b.close();})().catch(e=>{console.error(e);process.exit(1)});

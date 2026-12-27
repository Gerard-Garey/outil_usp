const {idle,onglet,radio,sel,calc,CAP}=require('./aide.js');const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch();const c=await b.newContext({viewport:{width:1280,height:900},acceptDownloads:true});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.route('**/plotly-latest.min.js',r=>r.fulfill({path:'../plotlyjs2111/package/plotly.min.js',contentType:'application/javascript'}));
 await p.goto('http://127.0.0.1:17431/');await p.waitForSelector('#x_1');await p.waitForTimeout(700);const out={};
 await p.setInputFiles('#fichier_import','../copie/tests/donnees/donnees_ln_interieur.csv');await p.waitForTimeout(1200);await idle(p);out.statut=await p.innerText('#import_statut');
 await sel(p,'methode','reserve1');await p.fill('#date_reference','2026-12-31');await p.keyboard.press('Tab');await idle(p);
 await p.fill('#B','999');await p.keyboard.press('Tab');await calc(p);out.etat=await p.innerText('#etat');
 await onglet(p,'Tests statistiques');await p.waitForSelector('#tests_par_hypothese table');
 out.refs=await p.locator('#tests_par_hypothese .entete-carte').allInnerTexts();
 await p.check('input[name=vue_tests][value=detail]');await p.waitForTimeout(500);await idle(p);
 out.lc=await p.evaluate(()=>[...document.querySelectorAll('#tests_par_hypothese tbody tr')].filter(r=>/minP/.test(r.cells[0].innerText)).map(r=>r.cells[17].textContent));
 out.nbcol=await p.evaluate(()=>[...document.querySelectorAll('#tests_par_hypothese thead tr')].map(r=>r.cells.length));
 out.entetes=await p.evaluate(()=>[...document.querySelector('#tests_par_hypothese thead tr').cells].map(c=>c.innerText));
 for(const o of [['portrait',false],['paysage',true]])await p.pdf({path:`../sortie/detail_${o[0]}.pdf`,format:'A4',landscape:o[1]});
 await onglet(p,'Graphiques');
 for(const [t,ids] of [['H2 - variance',['g_spread','g_qq2']],['H3 - normalite',['g_qq']],['Surface objectif',['g_surface','g_profil']]]){await p.locator('#onglets_graphiques a',{hasText:t}).click();await p.waitForTimeout(1500);
  for(const w of [960,1280,1920]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(1300);for(const id of ids)await p.locator('#'+id).screenshot({path:CAP+`60_int_${id}_${w}.png`});}await p.setViewportSize({width:1280,height:900});}
 await onglet(p,'Calibration');await p.waitForTimeout(500);out.final=await p.innerText('#bloc_final');out.titre=await p.innerText('#titre_calibration');out.cal=await p.innerText('#tab_calibration');
 // triangle 15
 await onglet(p,'Donnees');await sel(p,'methode','reserve2');await p.fill('#profondeur','15');await p.keyboard.press('Tab');await p.click('#reinit');await p.waitForTimeout(1500);await idle(p);
 await p.screenshot({path:CAP+'61_grille_T15.png',fullPage:true});await p.fill('#B','99');await p.keyboard.press('Tab');await calc(p,300000);out.etat15=await p.innerText('#etat');out.refus15=await p.innerText('#bandeau_refus');
 await onglet(p,'Graphiques');await p.locator('#onglets_graphiques a',{hasText:'M1 - regressions'}).click();await p.waitForTimeout(2500);await p.screenshot({path:CAP+'62_M1_T15.png',fullPage:true});out.note15=await p.innerText('#note_m1');
 out.panneaux=await p.evaluate(()=>document.querySelector('#mw_reg').layout.annotations.map(a=>a.text));out.origine=await p.evaluate(()=>{const d=document.querySelector('#mw_orig').data;return d[d.length-1].x});
 await p.locator('#onglets_graphiques a',{hasText:'Ajustement'}).click();for(const w of [1280,1920]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(1300);await p.locator('#mw_fact').screenshot({path:CAP+`63_carre15_mw_fact_${w}.png`});}
 out.errs=errs;fs.writeFileSync('../sortie/s8.json',JSON.stringify(out,null,1));console.log(JSON.stringify(out,null,1));await b.close();})().catch(e=>{console.error(e);process.exit(1)});

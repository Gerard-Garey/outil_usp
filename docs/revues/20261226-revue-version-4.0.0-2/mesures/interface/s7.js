const {idle,onglet,radio,sel,calc,CAP}=require('./aide.js');const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch();const c=await b.newContext({viewport:{width:1280,height:900},acceptDownloads:true});const p=await c.newPage();const errs=[];p.on('pageerror',e=>errs.push(e.message));
 await p.route('**/plotly-latest.min.js',r=>r.fulfill({path:'../plotlyjs2111/package/plotly.min.js',contentType:'application/javascript'}));
 await p.goto('http://127.0.0.1:17431/');await p.waitForSelector('#x_1');await p.waitForTimeout(700);const out={};const vis=async i=>p.evaluate(x=>{const e=document.getElementById(x);return !!(e&&e.offsetParent)},i);
 // 1. perequation, XIV-1
 out.q_II=await vis('activite_perequation');
 await radio(p,'annexe','XIV');await idle(p);await p.waitForTimeout(600);out.q_XIV1=await vis('activite_perequation');
 out.choix=await p.evaluate(()=>[...document.querySelectorAll('input[name=activite_perequation]')].map(i=>[i.value,i.checked]));
 await radio(p,'nature_donnees','brutes');await p.fill('#date_reference','2026-12-31');await p.fill('#B','199');await p.keyboard.press('Tab');await idle(p);
 out.sans=await p.innerText('#validation_live');
 await p.screenshot({path:CAP+'50_XIV1_panneau.png',fullPage:true});
 await radio(p,'activite_perequation','en_partie');await calc(p);out.en_partie=await p.innerText('#bandeau_refus');
 for(const e of ['non','entierement']){await radio(p,'activite_perequation',e);await calc(p);const r={};r.etat=await p.innerText('#etat');r.bandeau=await p.evaluate(()=>document.querySelector('#bandeau_avertissements summary').textContent);
  await onglet(p,'Calibration');await p.waitForTimeout(500);r.final=await p.innerText('#bloc_final');r.param=await p.innerText('#tab_param_std');r.derog=await p.innerText('#derogations');r.cal=await p.innerText('#tab_calibration');out[e]=r;}
 await p.screenshot({path:CAP+'51_XIV1_entierement_calib.png',fullPage:true});
 await p.click('#bandeau_avertissements summary');await p.waitForTimeout(300);out.bandeau_deplie=await p.innerText('#bandeau_avertissements');await p.screenshot({path:CAP+'51_XIV1_bandeau_deplie.png'});
 await p.check('#sigma_manuel');await p.waitForTimeout(300);await calc(p);await p.waitForTimeout(500);out.sigma_saisi=await p.innerText('#derogations');out.sigma_saisi_param=await p.innerText('#tab_param_std');out.bandeau_saisi=await p.evaluate(()=>document.querySelector('#bandeau_avertissements summary').textContent);await p.uncheck('#sigma_manuel');
 // segment 2 puis retour II : question masquee
 await sel(p,'segment','2');out.q_XIV2=await vis('activite_perequation');await radio(p,'annexe','II');await idle(p);await p.waitForTimeout(600);out.q_II_b=await vis('activite_perequation');
 // 2. resultat perime : segment, date, donnees changes sans relancer
 await calc(p);out.sig_ref=await p.innerText('#etat');await onglet(p,'Donnees');await p.fill('#y_8','200');await p.keyboard.press('Tab');await sel(p,'segment','4');await p.fill('#date_reference','2027-06-30');await p.keyboard.press('Tab');await idle(p);
 out.perime_etat=await p.innerText('#etat');out.perime_bandeaux=(await p.innerText('#bandeau_refus'))+'|'+(await p.innerText('#bandeau_avertissements'));await onglet(p,'Calibration');out.perime_final=(await p.innerText('#bloc_final')).split('\n')[0];
 await p.fill('#alpha','0.05');await p.keyboard.press('Tab');await idle(p);out.perime_alpha=await p.innerText('#etat');await p.fill('#alpha','0.10');
 // 3. 2027 nettes segment 4
 await radio(p,'nature_donnees','nettes');await onglet(p,'Donnees');out.v2027=await p.innerText('#validation_live');await radio(p,'reassurance_np','non');await calc(p);out.e2027=await p.innerText('#etat');await onglet(p,'Calibration');out.p2027=await p.innerText('#tab_param_std');
 // 4. troncature T<n
 await p.fill('#profondeur','6');await p.keyboard.press('Tab');await calc(p);out.derogT=await p.innerText('#derogations');await onglet(p,'Descriptif');out.metaT=await p.innerText('#tab_meta');
 // 5. statut d'import et changement de methode
 await onglet(p,'Donnees');await sel(p,'methode','reserve2');await p.setInputFiles('#fichier_import','../copie/tests/donnees/triangle_mw_trapeze.csv');await p.waitForTimeout(1200);await idle(p);
 await sel(p,'methode','premium');await p.waitForTimeout(500);out.statut_apres_changement=await p.innerText('#import_statut');out.titre_donnees=await p.innerText('#titre_donnees');await p.screenshot({path:CAP+'52_statut_import_autre_methode.png'});
 out.errs=errs;fs.writeFileSync('../sortie/s7.json',JSON.stringify(out,null,1));console.log(JSON.stringify(out,null,1));await b.close();})().catch(e=>{console.error(e);process.exit(1)});

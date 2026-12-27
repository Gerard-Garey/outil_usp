const {ouvrir,idle,onglet,radio,sel,calc,CAP}=require('./aide.js');
(async()=>{const {b,p,errs}=await ouvrir();const out={};
 await radio(p,'nature_donnees','brutes');await p.fill('#date_reference','2026-12-31');await p.fill('#B','199');await p.keyboard.press('Tab');await idle(p);await calc(p);
 await onglet(p,'Tests statistiques');await p.waitForSelector('#tests_par_hypothese table');
 const noms=async()=>p.evaluate(()=>[...document.querySelectorAll('#tests_par_hypothese tbody tr')].map(r=>r.cells[1].innerText.split('\n')[0]));
 const n0=await noms();out.defaut=n0.length;
 await p.locator('ul.nav-tabs a',{hasText:'Personnalisation'}).click();await p.waitForTimeout(800);await idle(p);
 const ligne=t=>p.locator('#panneau_personnalisation .row').filter({hasText:t}).filter({has:p.locator('input[type=radio]')}).first();
 for(const [k,t] of [['DW',"(Durbin-Watson)"],['Bartels','Bartels'],['Grubbs','(Grubbs)']]){
  await ligne(t).locator('input[value=r]').check();await p.waitForTimeout(800);await idle(p);
  if(k==='DW')await p.locator('#panneau_personnalisation').screenshot({path:CAP+'30_perso_ratios.png'});
  await p.locator('ul.nav-tabs a',{hasText:'Resultats'}).click();await p.waitForTimeout(500);await idle(p);
  const n=await noms();out[k]={n:n.length,disparus:n0.filter(x=>!n.includes(x)),apparus:n.filter(x=>!n0.includes(x))};
  if(k==='DW')await p.locator('#tests_par_hypothese .bloc').nth(4).screenshot({path:CAP+'31_resultats_ratios.png'});
  await p.locator('ul.nav-tabs a',{hasText:'Personnalisation'}).click();await p.waitForTimeout(500);}
 await p.click('#sel_defaut');await p.waitForTimeout(800);await idle(p);await p.click('#sel_tout');await p.waitForTimeout(1000);await idle(p);
 out.cochees=await p.locator('#panneau_personnalisation input[type=checkbox]:checked').count();out.cases=await p.locator('#panneau_personnalisation input[type=checkbox]').count();
 await p.locator('ul.nav-tabs a',{hasText:'Resultats'}).click();await p.waitForTimeout(500);await idle(p);const n=await noms();out.tout={n:n.length,apparus:n.filter(x=>!n0.includes(x))};
 out.errs=errs.filter(x=>x.startsWith('page'));console.log(JSON.stringify(out,null,1));await b.close();})().catch(e=>{console.error(e);process.exit(1)});

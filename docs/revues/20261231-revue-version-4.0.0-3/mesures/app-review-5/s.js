const { chromium } = require('playwright');
const S='/tmp/claude-0/s/250433500012/scratchpad/app773/', D=S+'data/', M=S+'mes/';
(async () => {
  const mode=process.argv[2];
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1366, height: 900 }, locale: mode==='en'?'en-US':'fr-FR' });
  p.setDefaultTimeout(400000);
  const errs=[]; p.on('pageerror', e=>errs.push(e.message));
  await p.goto('http://127.0.0.1:7413'); await p.waitForSelector('#x_1',{state:'attached'});
  await p.locator('a[data-toggle="tab"]').filter({hasText:/^\s*Donn/}).first().click(); await p.waitForTimeout(4000);
  const txt=async s=>(await p.locator(s).count())?(await p.locator(s).innerText()).trim():'<absent>';
  const calme=async()=>{await p.waitForTimeout(2500);await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:400000});await p.waitForTimeout(2000)};
  const grille=()=>p.evaluate(()=>[...document.querySelectorAll('#grille_donnees input[type=number]')].map(e=>e.value).join(' '));
  const etat=async l=>{const e=await p.evaluate(()=>{const s=document.querySelector('#import_statut > div');return{cls:s&&s.className,bord:s&&getComputedStyle(s).borderLeftColor,motifs:s?(s.innerText.match(/Motif :/g)||[]).length:0,debord:document.documentElement.scrollWidth-document.documentElement.clientWidth,notif:[...document.querySelectorAll('.shiny-notification-content-text')].map(e=>e.textContent)}});
    console.log('\n['+l+'] '+JSON.stringify(e)+'\n  DEM: '+(await txt('#statut_demarrage'))+'\n  IMP: '+(await txt('#import_statut')).replace(/\n/g,'\n       '))};
  const imp=async f=>{await p.evaluate(()=>document.querySelectorAll('.shiny-notification').forEach(e=>e.remove()));const g0=await grille();await p.setInputFiles('#fichier_import',[]);await p.setInputFiles('#fichier_import',D+f);await calme();await etat('import '+f);console.log('  grille '+((await grille())===g0?'inchangee':'changee'))};
  const met=async v=>{await p.evaluate(v=>{const s=document.querySelector('#methode');if(s.selectize)s.selectize.setValue(v);else{s.value=v;$(s).trigger('change')}},v);await calme()};
  const params=async()=>{await p.fill('#date_reference','2026-12-31');await p.keyboard.press('Tab');await p.check('input[name="nature_donnees"][value="brutes"]');await p.check('input[name="reassurance_np"][value="non"]');await p.fill('#B','199');await calme()};
  const calcul=async()=>{await p.click('#go');await p.waitForTimeout(3000);await calme();console.log('  CALCUL refus='+(await txt('#bandeau_refus'))+' | etat='+(await txt('#etat')).replace(/\n/g,' / ')+' | perime='+(await txt('#bandeau_perime')))};
  const shot=async n=>p.screenshot({path:M+n+'.png',fullPage:false});
  if(mode==='fr'){
    await etat('demarrage sans fichier'); await params();
    await imp('sanscol.csv');
    await imp('total.csv'); await shot('1_accepte');
    await imp('sanscol.csv'); await shot('2_refus1');
    await imp('vide.csv'); await shot('3_refus2');
    await imp('quarante1.csv');
    await calcul(); await etat('apres calcul'); await shot('4_calcul');
    for(const w of [800,1024,1280,1920]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(1500);console.log('  largeur',w,'debord',await p.evaluate(()=>document.documentElement.scrollWidth-document.documentElement.clientWidth));await p.locator('#import_statut').scrollIntoViewIfNeeded();await shot('refus_'+w)}
    await p.setViewportSize({width:1366,height:900});
    await p.fill('#x_9','143');await p.fill('#y_9','105');await calme();await etat('ligne de total corrigee a la main');
    await imp('annee.csv'); await calcul();
    await imp('inv_t.csv'); await imp('sanscol.csv');
    await imp('t.csv'); await imp('sanscol.csv');
    await imp('total.csv'); await p.click('#reinit'); await calme(); await etat('reinitialisation'); await imp('sanscol.csv');
    await imp('total.csv'); await imp('sanscol.csv');
    await met('reserve2'); await etat('bascule triangle');
    await imp('mw_refus.csv'); await imp('mw_diag.csv'); await shot('5_tri_accepte'); await imp('mw_refus.csv'); await imp('vide.csv'); await shot('6_tri_refus2');
    await p.check('input[name="cdd_qualifiante"][value="non"]').catch(e=>console.log('cdd',e.message.slice(0,80))); await calcul(); await etat('triangle apres calcul');
    await imp('mw_ok.csv'); await imp('mw_refus.csv');
    await imp('mw_diag.csv'); await imp('mw_refus.csv'); await p.click('#reinit'); await calme(); await etat('reinit triangle'); await imp('mw_refus.csv');
    await met('reserve1'); await etat('retour series (reserve1)');
  } else if(mode==='en'){
    const vis=()=>p.evaluate(()=>{const h=[...document.querySelectorAll('.help-block')].filter(e=>/ne lit pas la virgule/.test(e.textContent));const s=document.querySelector('#sigma_std').getBoundingClientRect();return h.map(e=>{const r=e.getBoundingClientRect();return{t:e.innerText,sousSigma:!!e.closest('[data-display-if="input.sigma_manuel"]'),vis:r.height>0,w:Math.round(r.width),h:Math.round(r.height),ecart:Math.round(r.top-s.bottom),fs:getComputedStyle(e).fontSize,col:getComputedStyle(e).color,deb:e.scrollWidth-e.clientWidth}})});
    console.log('decochee',JSON.stringify(await vis()));
    await p.check('#sigma_manuel'); await p.waitForTimeout(2000); console.log('cochee',JSON.stringify(await vis()));
    for(const w of [800,1024,1280,1366,1920]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(1500);console.log(w,JSON.stringify((await vis()).filter(e=>e.sousSigma)),'debord',await p.evaluate(()=>document.documentElement.scrollWidth-document.documentElement.clientWidth));await p.locator('#sigma_std').evaluate(e=>e.scrollIntoView({block:'center'}));await shot('sigma_'+w)}
    await p.setViewportSize({width:1366,height:900});
    const tape=async v=>{const l=p.locator('#sigma_std');await l.click();await l.press('Control+A');await l.pressSequentially(v);return v+' -> '+await l.inputValue()};
    await params(); await imp('annee.csv');
    console.log(await tape('0,08')); await calme(); await calcul(); console.log(await tape('0.08')); await calme(); await calcul();
    await p.uncheck('#sigma_manuel'); await p.waitForTimeout(1500); console.log('redecochee',JSON.stringify(await vis()));
  } else {
    await etat('demarrage'); await shot('dem_'+mode); await imp('sanscol.csv'); await shot('dem_refus_'+mode); await imp('vide.csv');
    await params(); await calcul(); await imp('total.csv'); await imp('sanscol.csv'); await imp('t.csv');
    await met('reserve2'); await etat('demarrage triangle'); await shot('dem_tri'); await imp('mw_trou.csv'); await imp('mw_diag.csv'); await imp('mw_trou.csv'); await imp('mw_41.csv'); await p.click('#reinit'); await calme(); await etat('reinit');
  }
  console.log('ERREURS',JSON.stringify(errs),b.version()); await b.close();
})().catch(e=>{console.error(e);process.exit(1)});

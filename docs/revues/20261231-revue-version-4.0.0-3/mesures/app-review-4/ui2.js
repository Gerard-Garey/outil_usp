const { chromium } = require('playwright');
const S='/tmp/claude-0/s/250433500012/scratchpad/appfin/', D=S+'data/', M=S+'mes/';
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1366, height: 900 }, locale: 'en-US', acceptDownloads: true });
  p.setDefaultTimeout(240000); const errs=[]; p.on('pageerror', e => errs.push(e.message));
  await p.goto('http://127.0.0.1:7411'); await p.waitForSelector('#x_1', { state: 'attached' });
  const onglet = t => p.locator('a[data-toggle="tab"]').filter({ hasText: t }).first().click();
  await onglet(/^\s*Donn/); await p.waitForTimeout(3000);
  const calme = async () => { await p.waitForTimeout(1500); await p.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'), null, {timeout:300000}); await p.waitForTimeout(1200); };
  const txt = async s => (await p.locator(s).count()) ? (await p.locator(s).innerText()).trim() : '<absent>';
  console.log('champs nombre de la grille', await p.evaluate(() => [...document.querySelectorAll('#grille_donnees input[type=number]')].map(e => e.id).join(' ')));
  const tape = async (id, v) => { const l=p.locator('#'+id); await l.click(); await l.press('Control+A'); await l.pressSequentially(v); const r=await l.inputValue(); return v+' -> '+r; };
  console.log('x_3', await tape('x_3','110,5'), '|', await tape('x_3','110.5'));
  await p.check('#sigma_manuel'); await p.waitForTimeout(800);
  console.log('sigma_std', await tape('sigma_std','0,08')); console.log('theta', await tape('theta_equiv','0,05')); console.log('alpha', await tape('alpha','0,05'));
  await calme(); console.log('apercu', await txt('#validation_live'));
  await p.fill('#date_reference', '2026-12-31'); await p.check('input[name="nature_donnees"][value="brutes"]'); await p.check('input[name="reassurance_np"][value="non"]'); await p.fill('#B','199');
  await p.fill('#theta_equiv','0.1'); await p.fill('#alpha','0.1'); await calme();
  await p.click('#go'); await calme(); console.log('sigma_std=008 : refus=', await txt('#bandeau_refus'), '\n etat=', await txt('#etat'));
  await p.uncheck('#sigma_manuel'); await p.setInputFiles('#fichier_import', D+'annee.csv'); await calme();
  for (const w of [800,1280,1920]) { await p.setViewportSize({width:w,height:900}); await p.waitForTimeout(700);
    await p.setInputFiles('#fichier_import', []); await p.setInputFiles('#fichier_import', D+'f_toutes.xlsx'); await calme();
    console.log('largeur',w,'debord', await p.evaluate(()=>document.documentElement.scrollWidth-document.documentElement.clientWidth)); await p.screenshot({path:M+'refus_'+w+'.png',fullPage:true}); }
  await p.setViewportSize({width:1366,height:900});
  await p.click('#go'); await calme(); console.log('calcul apres import refuse, etat', (await txt('#etat')).split('\n').slice(-2).join(' | '), '| perime', await txt('#bandeau_perime'), '| statut', (await txt('#import_statut')).slice(0,60));
  await onglet(/^\s*Tests/); await p.waitForSelector('#tests_par_hypothese table'); await calme();
  await p.screenshot({path:M+'tests.png'});
  console.log('badges ecran', await p.evaluate(()=>{const c={};document.querySelectorAll('span[style*="print-color-adjust"]').forEach(s=>{const k=s.textContent+'|'+getComputedStyle(s).backgroundColor;c[k]=(c[k]||0)+1});return c}));
  await onglet(/Descriptif/); await p.waitForSelector('#dl_rapport',{state:'visible'});
  for (const inter of [true,false]) {
    if (!inter) { await p.uncheck('#rapport_interactif'); await calme(); }
    const [d] = await Promise.all([p.waitForEvent('download'), p.click('#dl_rapport')]); const n=inter?'rap_i':'rap_f'; await d.saveAs(M+n+'.html');
    const r = await b.newPage(); const req=[]; r.on('request',q=>{ if(!/^(file|data|blob):/.test(q.url())) req.push(q.url())}); r.on('pageerror',e=>errs.push(n+' '+e.message));
    await r.goto('file://'+M+n+'.html'); await r.waitForTimeout(7000);
    await r.pdf({path:M+n+'.pdf',format:'A4',printBackground:false});
    console.log(n,'requetes externes',req.length,'badges', await r.evaluate(()=>{const c={};document.querySelectorAll('span[style*="print-color-adjust"]').forEach(s=>{c[s.textContent]=(c[s.textContent]||0)+1});return c}), 'sigma', await r.evaluate(()=>(document.body.innerText.match(/sigma_USP[^\n]{0,60}/)||[])[0]), 'fonds non blancs imprimes sans propriete', await r.evaluate(()=>{const c={};document.querySelectorAll('*').forEach(e=>{const s=getComputedStyle(e);if(s.color==='rgb(255, 255, 255)'&&s.printColorAdjust!=='exact'&&e.innerText&&!e.closest('.js-plotly-plot')){c[e.tagName+'.'+e.className]=1}});return Object.keys(c)}));
    await r.close();
  }
  console.log('ERREURS',JSON.stringify(errs)); await b.close();
})().catch(e=>{console.error(e);process.exit(1)});

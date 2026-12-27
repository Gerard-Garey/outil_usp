const { chromium } = require('/opt/node-tools/node_modules/playwright');
const fs = require('fs');
const [port, D, journal] = process.argv.slice(2);
const sleep = ms => new Promise(r => setTimeout(r, ms));
const J = () => fs.readFileSync(journal,'utf8').split('\n').filter(l => /^(DEBUT|FIN)/.test(l));
(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--no-sandbox'] });
  const page = await browser.newPage({ viewport: { width: 1500, height: 1300 } });
  await page.goto(`http://127.0.0.1:${port}`);
  await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, {timeout: 120000});
  await sleep(4000);
  const txt = id => page.evaluate(id => ((document.getElementById(id)||{}).innerText||'').replace(/\s+/g,' ').slice(0,500), id);
  const g = () => page.evaluate(() => 'x='+$('input[id^=x_]').map((i,e)=>e.value===''?'(vide)':e.value).get().join(',')+' y_8='+($('#y_8').val()===undefined?'absent':($('#y_8').val()||'(vide)')));
  const calme = async () => { let t=Date.now(); await sleep(1500); while (Date.now()-t < 90000) { const l=J(); const occ=await page.evaluate(()=>document.documentElement.classList.contains('shiny-busy')); if (!occ && (l.length%2===0)) break; await sleep(300);} await sleep(1500); };
  await page.fill('#date_reference','2026-12-31'); await page.fill('#B','99'); await page.press('#B','Tab');
  await page.check('input[name=nature_donnees][value=brutes]'); await calme();
  for (const dt of [0, 50, 150, 300, 600]) {
    await page.click('#reinit'); await calme();
    await page.click('#retirer_annee'); await calme(); 
    console.log(`--- delai ${dt} ms entre "Ajouter une annee" et "Relancer" ; grille avant :`, await g());
    const n0 = J().length;
    await page.evaluate(dt => new Promise(r => { $('#ajouter_annee').click(); if (dt===0) { $('#go').click(); r(); } else setTimeout(()=>{ $('#go').click(); r(); }, dt); }), dt);
    await calme();
    console.log('    grille affichee :', await g()); console.log('    journal :', J().slice(n0).join('  ||  ')||'aucun appel');
    console.log('    bandeau :', (await txt('bandeau_refus')).slice(0,220), '| etat :', (await txt('etat')).slice(0,230));
    if (dt===50) await page.screenshot({path:`${D}/cap_annee_retiree.png`});
  }
  await browser.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

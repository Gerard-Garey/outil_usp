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
  const g = () => page.evaluate(() => 'x='+$('input[id^=x_]').map((i,e)=>e.value===''?'(vide)':e.value).get().join(','));
  const calme = async () => { let t=Date.now(); await sleep(1500); while (Date.now()-t < 90000) { const l=J(); const occ=await page.evaluate(()=>document.documentElement.classList.contains('shiny-busy')); if (!occ && (l.length%2===0)) break; await sleep(300);} await sleep(1500); };
  await page.fill('#date_reference','2026-12-31'); await page.fill('#B','99'); await page.press('#B','Tab');
  await page.check('input[name=nature_donnees][value=brutes]'); await calme();
  // (a) pendant un calcul en cours : clics espaces de 700 ms
  let n0 = J().length;
  await page.click('#go'); await sleep(600);
  await page.click('#retirer_annee'); await sleep(700); await page.click('#ajouter_annee'); await sleep(700); await page.click('#go');
  await calme(); await calme();
  console.log('(a) clics espaces de 700 ms pendant un calcul (Retirer, Ajouter, Relancer)'); console.log('    grille affichee :', await g()); console.log('    journal :', J().slice(n0).join('  ||  '));
  console.log('    bandeau :', (await txt('bandeau_refus')).slice(0,160), '| etat :', (await txt('etat')).slice(-60));
  await page.screenshot({path:`${D}/cap_annee_retiree.png`});
  // (b) double clic sur Ajouter
  await page.click('#reinit'); await calme(); await page.click('#retirer_annee'); await calme();
  console.log('(b) avant double clic :', await g()); await page.dblclick('#ajouter_annee', {delay: 40}); await calme(); console.log('    apres double clic sur "Ajouter une annee" :', await g());
  // (c) personnalisation
  await page.click('#reinit'); await calme(); await page.click('#go'); await calme();
  await page.click('text=Tests statistiques'); await sleep(1500); await page.click('text=Personnalisation'); await sleep(3000);
  const cases = () => page.evaluate(() => $('input[id^=g_test_]').map((i,e)=>e.checked?1:0).get().slice(0,4).join(''));
  const suite = async (dt, duree) => { await page.click('#sel_defaut'); await sleep(4000); const av=await cases();
    const m = await page.evaluate(([dt,duree]) => new Promise(r => { let m=[]; const t0=performance.now(); let et=[]; const c=()=>$('input[id^=g_test_]');
       const o=new MutationObserver(()=>{m.push(Math.round(performance.now()-t0)); et.push(c().slice(0,2).map((i,e)=>e.checked?1:0).get().join(''));}); o.observe(document.getElementById('panneau_personnalisation'),{childList:true});
       c()[0].click(); if (dt!==null) setTimeout(()=>c()[1].click(), dt); setTimeout(()=>{o.disconnect(); r({m,et});}, duree);}), [dt,duree]);
    console.log(`(c) ${dt===null?'un seul clic':'2 clics a '+dt+' ms'} : avant ${av}, apres ${await cases()} ; ${m.m.length} rendus en ${duree/1000} s, a (ms) ${m.m.slice(0,6).join(',')}...${m.m.slice(-2).join(',')} ; etats des deux cases : ${m.et.join(' ')}`); };
  await suite(null, 10000); await suite(1500, 10000); await suite(500, 45000);
  await browser.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

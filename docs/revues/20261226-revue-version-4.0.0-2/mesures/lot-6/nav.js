const { chromium } = require('/opt/node-tools/node_modules/playwright');
const fs = require('fs');
const [port, D, journal] = process.argv.slice(2);
const sleep = ms => new Promise(r => setTimeout(r, ms));
const runs = () => fs.readFileSync(journal, 'utf8').split('\n').filter(l => l.startsWith('RUN_ENGINE'));
(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--no-sandbox'] });
  const page = await browser.newPage({ viewport: { width: 1500, height: 1100 } });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto(`http://127.0.0.1:${port}`);
  await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, {timeout: 120000});
  await sleep(4000);
  const txt = id => page.evaluate(id => ((document.getElementById(id)||{}).innerText||'').replace(/\s+/g,' ').slice(0,400), id);
  const attendre = async (n0) => { const t = Date.now(); while (runs().length <= n0 && Date.now()-t < 120000) await sleep(200); await sleep(2500); };
  await page.fill('#date_reference','2026-12-31'); await page.fill('#B','99'); await page.press('#B','Tab');
  await page.check('input[name=nature_donnees][value=brutes]'); await sleep(800);
  // --- R1 : retirer / ajouter puis clic immediat : valeur retiree relue ?
  console.log('grille au depart :', await page.evaluate(() => $('[id^=x_]').filter('input').map((i,e)=>e.value).get().join(',')));
  await page.click('#retirer_annee'); await sleep(1500);
  console.log('apres retrait   :', await page.evaluate(() => $('[id^=x_]').filter('input').map((i,e)=>e.value).get().join(',')));
  let n0 = runs().length;
  await page.evaluate(() => { $('#ajouter_annee').click(); $('#go').click(); });
  await sleep(6000); if (runs().length > n0) await attendre(n0);
  console.log('ajout + clic immediat : grille =', await page.evaluate(() => $('[id^=x_]').filter('input').map((i,e)=>e.value).get().join(',')));
  console.log('   appels :', runs().slice(n0).join(' | ') || 'aucun', '\n   bandeau :', await txt('bandeau_refus'), '\n   etat :', await txt('etat'));
  // meme sequence avec un delai de 100 ms, 200 ms
  for (const dt of [50,150,300]) {
    await page.click('#retirer_annee'); await sleep(1500);
    // remettre une 8e annee renseignee
    await page.click('#ajouter_annee'); await sleep(1500);
    await page.fill('#x_8','131.22'); await page.fill('#y_8','117.37'); await page.press('#y_8','Tab'); await sleep(800);
    await page.click('#retirer_annee'); await sleep(1500);
    n0 = runs().length;
    await page.evaluate(dt => { $('#ajouter_annee').click(); setTimeout(()=>$('#go').click(), dt); }, dt);
    await sleep(6000); if (runs().length > n0) await attendre(n0);
    console.log(`delai ${dt} ms : grille =`, await page.evaluate(() => $('[id^=x_]').filter('input').map((i,e)=>e.value).get().join(',')), '| appels :', runs().slice(n0).join(' | ')||'aucun');
  }
  // --- R2 : personnalisation, deux cases rapprochees
  await page.click('#reinit'); await sleep(2000); n0 = runs().length; await page.click('#go'); await attendre(n0);
  await page.click('text=Tests statistiques'); await sleep(1500); await page.click('text=Personnalisation'); await sleep(3000);
  const cases = () => page.evaluate(() => $('input[id^=g_test_]').map((i,e)=>e.checked?1:0).get().join(''));
  for (const dt of [0, 60, 150, 300, 600]) {
    await page.click('#sel_defaut'); await sleep(3000);
    const av = await cases();
    const rel = page.evaluate(dt => new Promise(r => { let m=[]; const o=new MutationObserver(()=>m.push(Math.round(performance.now()))); 
       o.observe(document.getElementById('panneau_personnalisation'),{childList:true}); const t0=performance.now();
       const c=()=>$('input[id^=g_test_]'); c()[0].click(); setTimeout(()=>c()[1].click(), dt);
       setTimeout(()=>{o.disconnect(); r({rendus:m.length, dernier:m.length?Math.round(m[m.length-1]-t0):null});}, 12000);}), dt);
    const m = await rel; const ap = await cases();
    console.log(`personnalisation, 2 clics a ${dt} ms : avant ${av.slice(0,4)} apres ${ap.slice(0,4)} (attendu ${av[0]=='1'?0:1}${av[1]=='1'?0:1}) ; rendus en 12 s = ${m.rendus}, dernier a ${m.dernier} ms`);
  }
  console.log('erreurs JS :', errs.length, errs.slice(0,3));
  await browser.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

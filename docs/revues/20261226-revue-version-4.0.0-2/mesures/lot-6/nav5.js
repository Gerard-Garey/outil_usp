const { chromium } = require('/opt/node-tools/node_modules/playwright'); const fs = require('fs');
const [port, D, journal] = process.argv.slice(2); const sleep = ms => new Promise(r => setTimeout(r, ms));
const J = () => fs.readFileSync(journal,'utf8').split('\n').filter(l => /^(DEBUT|FIN)/.test(l));
(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--no-sandbox'] });
  const page = await browser.newPage({ viewport: { width: 1500, height: 1300 } });
  await page.goto(`http://127.0.0.1:${port}`);
  await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, {timeout: 120000}); await sleep(4000);
  const txt = id => page.evaluate(id => ((document.getElementById(id)||{}).innerText||'').replace(/\s+/g,' ').slice(0,500), id);
  const calme = async () => { let t=Date.now(); await sleep(1500); while (Date.now()-t < 90000) { const l=J(); const occ=await page.evaluate(()=>document.documentElement.classList.contains('shiny-busy')); if (!occ && (l.length%2===0)) break; await sleep(300);} await sleep(1500); };
  await page.fill('#date_reference','2026-12-31'); await page.fill('#B','99'); await page.press('#B','Tab');
  await page.check('input[name=nature_donnees][value=brutes]'); await page.evaluate(() => $('#segment')[0].selectize.setValue('3')); await calme();
  const seg = () => page.evaluate(() => $('input[name=annexe]:checked').val()+' / '+$('#segment option:selected').text());
  let n0=J().length; await page.click('#go'); await sleep(600);
  await page.check('input[name=annexe][value=XIV]'); await sleep(800); await page.click('#go'); await calme(); await calme();
  console.log('(d) pendant un calcul : annexe XIV puis Relancer 800 ms apres. panneau :', await seg()); console.log('    journal :', J().slice(n0).join(' || ')); console.log('    bandeau :', (await txt('bandeau_refus')).slice(0,150), '| etat :', (await txt('etat')).slice(-60));
  await page.screenshot({path:`${D}/cap_segment.png`});
  // hors calcul, clic a 0, 100 ms
  for (const dt of [0,100,250]) { await page.check('input[name=annexe][value=II]'); await calme(); await page.evaluate(() => $('#segment')[0].selectize.setValue('3')); await calme(); n0=J().length;
    await page.evaluate(dt => new Promise(r => { $('input[name=annexe][value=XIV]').click(); setTimeout(()=>{ $('#go').click(); r(); }, dt); }), dt); await calme();
    console.log(`    hors calcul, ${dt} ms : panneau ${await seg()} ; journal : ${J().slice(n0).join(' || ')} ; bandeau : ${(await txt('bandeau_refus')).slice(0,120)}`); }
  // personnalisation : boucle figee en quittant le sous-onglet
  await page.check('input[name=annexe][value=II]'); await calme(); await page.click('#go'); await calme();
  await page.click('text=Tests statistiques'); await sleep(1500); await page.click('text=Personnalisation'); await sleep(4000);
  for (const att of [2500, 3300]) { await page.click('#sel_defaut'); await sleep(4000);
  await page.evaluate(() => new Promise(r => { const c=()=>$('input[id^=g_test_]'); c()[0].click(); setTimeout(()=>{c()[1].click(); r();}, 500); }));
  await sleep(att); await page.click('a[data-value="Resultats"]'); await sleep(5000);
  await page.click('text=Personnalisation'); await sleep(100); console.log(`(e) deux cases decochees a 500 ms, sous-onglet quitte apres ${att} ms : etat des deux cases au retour`, await page.evaluate(() => $('input[id^=g_test_]').slice(0,2).map((i,e)=>e.checked?1:0).get().join('')), '(attendu 00)'); }
  await browser.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

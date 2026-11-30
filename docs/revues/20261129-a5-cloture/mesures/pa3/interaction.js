// Usage : node interaction.js <port> <dossier> <journal_serveur>
// Interaction declaration de perequation (#634) x garde de grille (#637) x
// import, methode du risque de primes, XIV-1, application reelle.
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
  await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, {timeout: 60000});
  await sleep(3000);
  const bandeau = async () => (await page.evaluate(() => (document.getElementById('bandeau_refus')||{}).innerText || '')).replace(/\s+/g,' ').slice(0, 260);
  const visible = async () => page.evaluate(() => { const e = document.querySelector('input[name=activite_perequation]'); return !!(e && e.offsetParent); });
  const coche = async () => page.evaluate(() => { const e = document.querySelector('input[name=activite_perequation]:checked'); return e ? e.value : null; });
  const armer = action => page.evaluate(action => new Promise(r => {
    const cible = document.getElementById('fichier_import_progress');
    const obs = new MutationObserver(() => { if (cible.innerText.indexOf('complete') >= 0) { obs.disconnect(); eval(action); r(); } });
    obs.observe(cible, {childList: true, subtree: true, characterData: true}); }), action);
  const attendreRun = async (n0) => { const t = Date.now(); while (runs().length <= n0 && Date.now() - t < 90000) await sleep(300); await sleep(1500); };
  await page.fill('#date_reference', '2026-12-31'); await page.fill('#B', '99'); await page.press('#B', 'Tab');
  await page.check('input[name=nature_donnees][value=brutes]'); await page.check('input[name=reassurance_np][value=non]');
  console.log('II-1 (demarrage) : question visible =', await visible(), '; coche =', await coche());
  await page.check('input[name=annexe][value=XIV]'); await sleep(1200);
  await page.evaluate(() => $('#segment')[0].selectize.setValue('1')); await sleep(1500);
  console.log('XIV-1 : question visible =', await visible(), '; coche =', await coche());
  await page.screenshot({ path: `${D}/xiv1_panneau.png` });
  await page.check('input[name=activite_perequation][value=oui]'); await sleep(600);
  // Import de 10 annees, clic a la fin du transfert, declaration "Oui".
  let n0 = runs().length;
  let p = armer("$('#go').click()"); await page.setInputFiles('#fichier_import', `${D}/series_10.csv`); await p; await sleep(3500);
  console.log('I1. XIV-1 "Oui", import 10 ans, clic a la fin du transfert : appels =', runs().length - n0, '; bandeau =', JSON.stringify(await bandeau()));
  await page.screenshot({ path: `${D}/grille_perimee_bandeau.png` });
  n0 = runs().length; await page.click('#go'); await sleep(4000);
  console.log('I2. clic apres liaison, "Oui" : appels =', runs().length - n0, runs().slice(n0).join(' | '), '; bandeau =', JSON.stringify(await bandeau()));
  await page.check('input[name=activite_perequation][value=non]'); await sleep(600);
  n0 = runs().length; await page.click('#go'); await attendreRun(n0);
  console.log('I3. "Non", clic : ', runs().slice(n0).join(' | '), '; bandeau =', JSON.stringify(await bandeau()));
  // Reinitialisation puis clic immediat (meme tour), "Non" garde.
  n0 = runs().length; await page.evaluate(() => { $('#reinit').click(); $('#go').click(); }); await sleep(3500);
  console.log('I4. reinitialisation et clic dans le meme tour : appels =', runs().length - n0, '; bandeau =', JSON.stringify(await bandeau()));
  // Ajouter une annee juste apres un import (meme tour que la fin du transfert).
  p = armer("$('#ajouter_annee').click()"); await page.setInputFiles('#fichier_import', `${D}/series_10.csv`); await p; await sleep(3000);
  const n = await page.evaluate(() => document.querySelectorAll('input[id^=x_]').length);
  const notifs = await page.evaluate(() => [...document.querySelectorAll('.shiny-notification-content')].map(n => n.innerText.replace(/\s+/g,' ')));
  console.log('I5. "Ajouter une annee" a la fin du transfert : lignes de la grille =', n, '(10 attendu : refus) ; notifications =', JSON.stringify(notifs));
  await page.evaluate(() => $('#segment')[0].selectize.setValue('2')); await sleep(1500);
  console.log('XIV-2 : question visible =', await visible(), '; coche (masque) =', await coche());
  console.log('erreurs navigateur :', JSON.stringify(errs));
  await browser.close();
})();

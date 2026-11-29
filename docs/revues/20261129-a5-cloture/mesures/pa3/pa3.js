// Usage : node pa3.js <port> <dossier> <journal_serveur>
// Mesure PA-3 (#637) au navigateur, application reelle : scenarios R2 (clic a
// la fin du transfert d'un import), H1 (changement de methode a la fin du
// transfert, retour a la reserve no 2 apres liaison) et H1-R (H1 puis retour a
// la reserve no 2 et clic immediat, sans attendre la liaison de la grille).
const { chromium } = require('/opt/node-tools/node_modules/playwright');
const fs = require('fs');
const [port, D, journal] = process.argv.slice(2);
const sleep = ms => new Promise(r => setTimeout(r, ms));
const runs = () => fs.readFileSync(journal, 'utf8').split('\n').filter(l => l.startsWith('RUN_ENGINE'));
(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--no-sandbox'] });
  const page = await browser.newPage({ viewport: { width: 1400, height: 1000 } });
  const errs = []; page.on('pageerror', e => errs.push(String(e)));
  await page.goto(`http://127.0.0.1:${port}`);
  await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, {timeout: 60000});
  await sleep(3000);
  const bandeau = async () => (await page.evaluate(() => (document.getElementById('bandeau_refus')||{}).innerText || '')).replace(/\s+/g,' ').slice(0, 400);
  const notifs = async () => page.evaluate(() => [...document.querySelectorAll('.shiny-notification-content')].map(n => n.innerText.replace(/\s+/g,' ')));
  const c01 = async () => page.evaluate(() => (document.getElementById('c_0_1')||{}).value);
  const etat = async () => page.evaluate(() => ({ version_srv_recue: Shiny.shinyapp.$inputValues['version_grille_liee'],
      version_dom: (document.getElementById('version_grille_liee')||{}).value, c_0_1_dom: (document.getElementById('c_0_1')||{}).value,
      c_0_1_envoye: Shiny.shinyapp.$inputValues['c_0_1'], methode: Shiny.shinyapp.$inputValues['methode'] }));
  const methode = async m => page.evaluate(m => { $('#methode')[0].selectize.setValue(m); }, m);
  const attendreRun = async (n0, ms = 90000) => { const t = Date.now(); while (runs().length <= n0 && Date.now() - t < ms) await sleep(300); await sleep(1500); };
  // A la fin du transfert (barre "Upload complete"), action immediate dans le navigateur.
  const armer = action => page.evaluate(action => new Promise(r => {
    const cible = document.getElementById('fichier_import_progress');
    const obs = new MutationObserver(() => { if (cible.innerText.indexOf('complete') >= 0) { obs.disconnect(); const t = performance.now(); eval(action); r(t); } });
    obs.observe(cible, {childList: true, subtree: true, characterData: true}); }), action);
  const log = (...a) => console.log(...a);

  await page.fill('#date_reference', '2026-12-31'); await page.fill('#B', '99'); await page.press('#B', 'Tab');
  await methode('reserve2'); await sleep(4000);
  let n0 = runs().length;
  await page.click('#go'); await attendreRun(n0);
  log('0. reserve no 2, grille liee, clic :', JSON.stringify(runs().slice(n0)), '| bandeau :', JSON.stringify(await bandeau()));

  // R2 : clic a la fin du transfert de l'import x1,3.
  n0 = runs().length;
  let p = armer("$('#go').click()"); await page.setInputFiles('#fichier_import', `${D}/tri_x13.csv`); await p; await sleep(4000);
  log('R2. import x1,3 puis clic a la fin du transfert : appels run_engine =', runs().length - n0, '| bandeau :', JSON.stringify(await bandeau()),
      '| notifications :', JSON.stringify(await notifs()), '| etat :', JSON.stringify(await etat()));
  n0 = runs().length; await page.click('#go'); await attendreRun(n0);
  log('R2b. clic apres liaison :', JSON.stringify(runs().slice(n0)), '| bandeau :', JSON.stringify(await bandeau()));

  // H1 : changement de methode a la fin du transfert de l'import x1,6.
  n0 = runs().length;
  p = armer("$('#methode')[0].selectize.setValue('premium')"); await page.setInputFiles('#fichier_import', `${D}/tri_x16.csv`); await p; await sleep(4000);
  log('H1. import x1,6 puis methode premium a la fin du transfert : appels =', runs().length - n0, '| etat :', JSON.stringify(await etat()));
  await methode('reserve2'); await sleep(4000);
  log('H1b. retour a la reserve no 2 apres liaison : etat :', JSON.stringify(await etat()), '(x1,6 attendu si import conserve)');
  n0 = runs().length; await page.click('#go'); await attendreRun(n0);
  log('H1c. clic :', JSON.stringify(runs().slice(n0)), '| bandeau :', JSON.stringify(await bandeau()));

  // H1-R : H1 (import x1,3), puis retour a la reserve no 2 et clic immediat.
  n0 = runs().length;
  p = armer("$('#methode')[0].selectize.setValue('premium')"); await page.setInputFiles('#fichier_import', `${D}/tri_x13.csv`); await p; await sleep(4000);
  log('H1-R. import x1,3 puis methode premium a la fin du transfert : etat :', JSON.stringify(await etat()));
  await page.evaluate(() => { $('#methode')[0].selectize.setValue('reserve2'); $('#go').click(); });
  await attendreRun(n0, 30000);
  log('H1-Rb. retour a la reserve no 2 et clic dans le meme tour :', JSON.stringify(runs().slice(n0)), '| bandeau :', JSON.stringify(await bandeau()),
      '| etat apres :', JSON.stringify(await etat()));

  // H1-R2 : H1 (import x1,6), retour a la reserve no 2 puis premium aussitot (recopie).
  p = armer("$('#methode')[0].selectize.setValue('premium')"); await page.setInputFiles('#fichier_import', `${D}/tri_x16.csv`); await p; await sleep(4000);
  await page.evaluate(() => { $('#methode')[0].selectize.setValue('reserve2'); setTimeout(() => $('#methode')[0].selectize.setValue('premium'), 0); });
  await sleep(3000); await methode('reserve2'); await sleep(4000);
  log('H1-R2. import x1,6, premium a la fin du transfert, reserve2 puis premium aussitot, retour : etat :', JSON.stringify(await etat()), '(x1,6 attendu si import conserve)');
  log('erreurs navigateur :', JSON.stringify(errs));
  await browser.close();
})();

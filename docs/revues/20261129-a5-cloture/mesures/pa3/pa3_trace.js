// Usage : node pa3_trace.js <port> <dossier> <journal_serveur> <repetitions>
// Repetition des scenarios R2 et H1 de PA-3 (#637) avec la trace, cote
// navigateur, des entrees envoyees (shiny:inputchanged) et des rendus de la
// grille recus (shiny:value), horodates par performance.now() : elle montre
// si l'action (clic ou changement de methode) part avant le champ cache de
// version de la nouvelle grille, c'est-a-dire dans la fenetre visee.
const { chromium } = require('/opt/node-tools/node_modules/playwright');
const fs = require('fs');
const [port, D, journal, rep] = process.argv.slice(2);
const sleep = ms => new Promise(r => setTimeout(r, ms));
const runs = () => fs.readFileSync(journal, 'utf8').split('\n').filter(l => l.startsWith('RUN_ENGINE'));
(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--no-sandbox'] });
  const page = await browser.newPage();
  await page.goto(`http://127.0.0.1:${port}`);
  await page.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, {timeout: 60000});
  await page.evaluate(() => { window.__tr = [];
    $(document).on('shiny:inputchanged', e => { if (/^(go|methode|version_grille_liee|c_0_1|fichier_import)$/.test(e.name))
      window.__tr.push([Math.round(performance.now()), 'envoi', e.name, typeof e.value === 'object' ? 'objet' : String(e.value)]); });
    $(document).on('shiny:value', e => { if (e.name === 'grille_donnees') { const m = String(e.value.html || e.value).match(/data-version="(\d+)"/);
      window.__tr.push([Math.round(performance.now()), 'rendu', 'grille_donnees', (m ? 'v' + m[1] : '?') + (/c_0_1/.test(String(e.value.html || e.value)) ? ' triangle' : ' series')]); } }); });
  await sleep(2500);
  const methode = async m => page.evaluate(m => { $('#methode')[0].selectize.setValue(m); }, m);
  const bandeau = async () => (await page.evaluate(() => (document.getElementById('bandeau_refus')||{}).innerText || '')).replace(/\s+/g,' ').slice(0, 75);
  const c01 = async () => page.evaluate(() => (document.getElementById('c_0_1')||{}).value);
  const armer = action => page.evaluate(action => new Promise(r => {
    const cible = document.getElementById('fichier_import_progress');
    const obs = new MutationObserver(() => { if (cible.innerText.indexOf('complete') >= 0) { obs.disconnect(); window.__tr.push([Math.round(performance.now()), 'ACTION', action, '']); eval(action); r(); } });
    obs.observe(cible, {childList: true, subtree: true, characterData: true}); }), action);
  const trace = async () => { const t = await page.evaluate(() => { const t = window.__tr; window.__tr = []; return t; });
    const t0 = t.length ? t[0][0] : 0; return t.map(x => `${x[0] - t0}ms ${x[1]} ${x[2]}=${x[3]}`).join(' ; '); };
  await page.fill('#date_reference', '2026-12-31'); await page.fill('#B', '99'); await page.press('#B', 'Tab');
  await methode('reserve2'); await sleep(4000); await trace();
  const fichiers = ['tri_x13.csv', 'tri_x16.csv'];
  for (let k = 0; k < Number(rep); k++) {
    const f = fichiers[k % 2];
    let n0 = runs().length;
    let p = armer("$('#go').click()"); await page.setInputFiles('#fichier_import', `${D}/${f}`); await p; await sleep(3500);
    console.log(`R2 #${k + 1} (${f}) : appels run_engine = ${runs().length - n0} ; bandeau = ${JSON.stringify(await bandeau())} ; c_0_1 affiche = ${await c01()}`);
    console.log('   trace : ' + await trace());
    const g = fichiers[(k + 1) % 2];
    n0 = runs().length;
    p = armer("$('#methode')[0].selectize.setValue('premium')"); await page.setInputFiles('#fichier_import', `${D}/${g}`); await p; await sleep(3500);
    const tr = await trace();
    await methode('reserve2'); await sleep(3500);
    console.log(`H1 #${k + 1} (${g}) : appels = ${runs().length - n0} ; retour a la reserve no 2, c_0_1 affiche = ${await c01()}`);
    console.log('   trace : ' + tr); await trace();
    n0 = runs().length; await page.click('#go');
    const t = Date.now(); while (runs().length <= n0 && Date.now() - t < 60000) await sleep(300);
    console.log('   clic apres liaison : ' + runs().slice(n0).join(' | ')); await sleep(1000); await trace();
  }
  await browser.close();
})();

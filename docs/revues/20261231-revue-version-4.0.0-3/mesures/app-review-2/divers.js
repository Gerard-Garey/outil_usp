// Apercu XIV-1, saisie decimale (en / fr), reinitialisation, statut d'import, grille perimee, personnalisation, exports de donnees relus, XSS.
const C = require('./commun.js'); const { ouvrir, texte, champ, radio, methode, segment, calme, calculer, notifs, pause, onglet, journal, minutage } = C; const fs = require('fs'); const { chromium } = require('playwright');
const CLS = process.env.CLS, S = process.env.SORTIES, DON = process.env.DON, CAP = process.env.CAP;
(async () => {
  const { nav, p } = await ouvrir({ l: 1366, h: 900 });
  await C.base(p, 99);
  await radio(p, 'annexe', 'XIV'); await pause(500); await calme(p); console.log('apercu XIV-1 :', (await texte(p, 'validation_live')).slice(0, 260)); await radio(p, 'annexe', 'II'); await calme(p); console.log('apercu II-1 :', (await texte(p, 'validation_live')).slice(0, 160));
  // Saisie clavier
  await p.click('#x_3', { clickCount: 3 }); await p.keyboard.type('110,5'); await p.keyboard.press('Tab'); await calme(p); console.log('saisie 110,5 (navigateur en) : champ', await p.inputValue('#x_3'), '| apercu', (await texte(p, 'validation_live')).slice(0, 110));
  await champ(p, 'x_3', '109.34'); await calme(p); await calculer(p); await notifs(p);
  // Import refuse, puis reinitialisation : nom de fichier restant
  await p.setInputFiles('#fichier_import', `${CLS}/ln_ligne.xlsx`); await pause(800); await calme(p); await p.click('#reinit'); await calme(p);
  console.log('apres reinit : statut', JSON.stringify(await texte(p, 'import_statut')), '| champ fichier :', await p.evaluate(() => { const c = document.querySelector('#fichier_import').closest('.shiny-input-container'); return c.querySelector('input[type=text]').value + ' / ' + c.querySelector('.progress-bar').innerText + ' visible=' + getComputedStyle(c.querySelector('.progress')).visibility; }));
  // Trait : ajout puis go ; retrait, ajout, go ; methode aller retour et go
  for (const [n, l] of [['retrait, ajout, go', [[0, '#retirer_annee'], [0, '#ajouter_annee'], [0, '#go']]], ['ajout, reserve2, premium, go', [[0, '#ajouter_annee'], [0, '@reserve2'], [30, '@premium'], [60, '#go']]], ['reserve1, go', [[0, '@reserve1'], [0, '#go']]], ['premium 100 ms go', [[0, '@premium'], [100, '#go']]]]) {
    await p.click('#reinit'); await calme(p); const c = await C.compte(p); await minutage(p, l); await C.ligne(p, n, c.n, c.k); }
  await methode(p, 'premium'); await p.click('#reinit'); await calme(p); await calculer(p); await notifs(p);
  // Personnalisation : case decochee, methode reserve1, retour
  await onglet(p, 'Tests statistiques'); await onglet(p, 'Personnalisation'); const cases = () => p.evaluate(() => { const c = [...document.querySelectorAll('#panneau_personnalisation input[type=checkbox]')]; return [c.length, c.filter(x => x.checked).length]; });
  console.log('cases', await cases()); await p.locator('#panneau_personnalisation input[type=checkbox]').nth(0).click(); await p.locator('#panneau_personnalisation input[type=checkbox]').nth(1).click(); await calme(p); console.log('deux decochees', await cases());
  await onglet(p, 'Resultats'); const nl = () => p.evaluate(() => document.querySelectorAll('#tests_par_hypothese tbody tr').length); console.log('lignes', await nl());
  await methode(p, 'reserve1'); await pause(500); await calme(p); await calculer(p); console.log('reserve1 lignes', await nl()); await onglet(p, 'Personnalisation'); console.log('cases', await cases());
  // Exports de donnees relus : identiques au bit
  await onglet(p, 'Donnees'); await p.setInputFiles('#fichier_import', `${DON}/donnees_ln_interieur.csv`); await pause(700); await calme(p); await champ(p, 'x_2', '61.123456789012345'); await calme(p);
  const av = await p.evaluate(() => window.lire()); for (const id of ['dl_donnees', 'dl_donnees_xlsx']) { const [d] = await Promise.all([p.waitForEvent('download'), p.click('#' + id)]); const f = `${S}/${d.suggestedFilename()}`; await d.saveAs(f); await p.click('#reinit'); await calme(p); await p.setInputFiles('#fichier_import', f); await pause(800); await calme(p); const ap = await p.evaluate(() => window.lire()); console.log('export relu', d.suggestedFilename(), JSON.stringify([ap.x, ap.y]) === JSON.stringify([av.x, av.y]), await texte(p, 'import_statut')); }
  // Statut et nom de fichier hostile
  fs.writeFileSync(`${S}/<img src=x onerror=alert(1)>.csv`, 't,xt\n1,2\n'); await p.setInputFiles('#fichier_import', `${S}/<img src=x onerror=alert(1)>.csv`); await pause(700); await calme(p); console.log('nom hostile :', await texte(p, 'import_statut'), '| img', await p.locator('#import_statut img').count());
  fs.writeFileSync(`${S}/vide.csv`, ''); await p.setInputFiles('#fichier_import', `${S}/vide.csv`); await pause(700); await calme(p); console.log('vide :', await texte(p, 'import_statut'));
  fs.writeFileSync(`${S}/pv.csv`, 't;xt;yt\n1;104,2;68,97\n2;102,25;76,76\n3;109,34;83,49\n4;114,64;95,38\n5;118,41;88,96\n'); await p.setInputFiles('#fichier_import', `${S}/pv.csv`); await pause(700); await calme(p); console.log('csv francais :', await texte(p, 'import_statut'));
  console.log('erreurs page', p.erreurs); await nav.close();
  // Navigateur en francais
  const n2 = await chromium.launch({ args: ['--lang=fr-FR'], env: { ...process.env, LANG: 'fr_FR.UTF-8', LANGUAGE: 'fr' } }); const q = await (await n2.newContext({ locale: 'fr-FR', viewport: { width: 1366, height: 900 } })).newPage(); await q.goto(process.env.URL); await q.waitForSelector('#x_1'); await calme(q);
  await q.click('#x_3', { clickCount: 3 }); await q.keyboard.type('110,5'); await q.keyboard.press('Tab'); await calme(q); console.log('saisie 110,5 (navigateur fr) : champ', await q.inputValue('#x_3'), await q.evaluate(() => navigator.language)); await q.locator('#grille_donnees').screenshot({ path: `${CAP}/grille_fr.png` }); await n2.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

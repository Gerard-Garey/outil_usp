// #686, export, non-regression : panneau, aides, calcul sur clic seul, rapport telecharge depuis
// l'application, impression des onglets et ecran inchange. general.js
const u = require('./commun.js'); const { execSync } = require('child_process'); const S = process.env.SORTIES, E = process.env.ETIQ;
(async () => { const { nav, p } = await u.ouvrir({ l: 1366, h: 900 });
  const aide = await p.evaluate(() => [...document.querySelectorAll('.help-block')].filter(e => /Methode risque de prime/.test(e.innerText)).map(e => { const r = e.getBoundingClientRect(); return { zone: e.closest('.zone-principale') ? 'zone principale' : 'panneau', texte: e.innerText, l: Math.round(r.width), h: Math.round(r.height), x: Math.round(r.left) }; }));
  console.log('aide', JSON.stringify(aide)); await p.screenshot({ path: `${S}/${E}_donnees.png` });
  await u.base(p, 99); let n = u.journal().length; await u.champ(p, 'x_1', 105); await u.champ(p, 'alpha', 0.05); await u.champ(p, 'seed', 7); await u.segment(p, 4); await u.calme(p); await u.pause(1500);
  console.log('lignes du journal apres cinq modifications :', u.journal().length - n);
  await u.calculer(p); console.log('apres le clic :', u.journal().length - n, '|', (await u.texte(p, 'etat')).slice(0, 400), '| journal', u.journal().slice(-1)[0]);
  const bp = await p.evaluate(() => { const g = document.getElementById('go').getBoundingClientRect(), z = document.querySelector('.zone-principale').getBoundingClientRect(); return `zone principale ${Math.round(z.left)}-${Math.round(z.right)} ; bouton a ${Math.round(g.left)}`; }); console.log(bp);
  for (const o of ['Tests statistiques', 'Calibration', 'Descriptif et journal', 'Donnees']) { await u.onglet(p, o); const e = await p.locator('.shiny-output-error').filter({ visible: true }).count(); console.log(o, 'sorties en erreur :', e);
    const b = p.locator('#bloc_export'); if (await b.count() && await b.isVisible()) { console.log('  export :', (await b.innerText()).replace(/\s+/g, ' ')); await b.screenshot({ path: `${S}/${E}_export.png` });
      const [d] = await Promise.all([p.waitForEvent('download', { timeout: 120000 }), p.click('#dl_rapport')]); await d.saveAs(`${S}/${E}_rapport.html`); console.log('  rapport', d.suggestedFilename()); await u.calme(p); } }
  await u.onglet(p, 'Graphiques');
  for (const o of ['H2', 'H3', 'Surface', 'Influence', 'Incertitude']) { await p.locator('#onglets_graphiques ul.nav-tabs a', { hasText: o }).first().click(); await u.calme(p); await u.pause(4000); await p.evaluate(() => scrollTo(0, 0));
    const a = await p.screenshot({ fullPage: true }); await p.pdf({ path: `${S}/${E}_app_${o}.pdf`, format: 'A4' }); await u.pause(2000); const c = await p.screenshot({ fullPage: true });
    console.log('impression', o, 'ecran', a.equals(c) ? 'identique' : 'DIFFERENT', 'restes', await p.evaluate(() => document.querySelectorAll('[data-impression],[data-impr-gl],.impr-gl,svg.main-svg[viewBox]').length)); execSync(`pdftoppm -r 60 -png ${S}/${E}_app_${o}.pdf ${S}/${E}_app_${o}`); }
  console.log('erreurs', JSON.stringify(p.erreurs)); await nav.close(); })().catch(e => { console.error('ECHEC', e); process.exit(1); });

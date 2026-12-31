// I m-3 : legende des facteurs. Ecart titre de l'axe j / legende (px, negatif = recouvrement) a l'ouverture,
// apres agrandissements, retour d'onglet et impression ; 6 m-1 : modes des traces d'influence.
// facteurs.js <csv|defaut|influence>
const u = require('./commun.js'); const path = require('path'); const { execSync } = require('child_process');
const S = process.env.SORTIES, E = process.env.ETIQ, D = path.resolve(__dirname, 'donnees'), f = process.argv[2], n = f.replace('.csv', '');
const MES = () => { const g = document.getElementById('mw_fact'), b = e => e.getBoundingClientRect(), t = b(g.querySelector('.g-xtitle')), l = b(g.querySelector('.legend')), o = b(g);
  return `largeur ${g.offsetWidth}, ecart titre-legende ${Math.round(l.top - t.bottom)}, legende dans la figure ${l.bottom <= o.bottom + .5 && l.right <= o.right + .5}`; };
(async () => {
  if (f === 'influence') { const { nav, p } = await u.ouvrir({ l: 1366, h: 900 }); const msg = []; p.on('console', m => msg.push(m.text().slice(0, 100)));
    await u.base(p, 99); await u.calculer(p); await u.onglet(p, 'Graphiques'); await p.locator('#onglets_graphiques ul.nav-tabs a', { hasText: 'Influence' }).first().click(); await u.calme(p); await u.pause(2500);
    for (const i of ['g_inf_cook', 'g_inf_sigma']) console.log(i, await p.evaluate(i => { const g = document.getElementById(i); return JSON.stringify(g._fullData.map(t => [t.type, t.mode || ''])) + ' ronds dessines : ' + g.querySelectorAll('.scatterlayer .points path').length; }, i));
    await p.locator('#onglets_graphiques').screenshot({ path: `${S}/${E}_influence.png` }); console.log('console', JSON.stringify(msg)); await nav.close(); return; }
  for (const w of [960, 1366, 1920]) { const { nav, p } = await u.ouvrir({ l: w, h: 900 });
    await u.methode(p, 'reserve2'); await u.calme(p); await u.champ(p, 'date_reference', '2026-12-31'); await u.champ(p, 'B', 99);
    if (f !== 'defaut') { await p.setInputFiles('#fichier_import', path.join(D, f)); await u.pause(1500); await u.calme(p); }
    await u.calculer(p); await u.onglet(p, 'Graphiques'); await u.pause(2000);
    const cap = async q => { console.log(n, w, q, ':', await p.evaluate(MES)); await p.locator('#mw_fact').screenshot({ path: `${S}/${E}_fact_${n}_${w}_${q}.png` }); };
    await cap('ouverture');
    if (w < 1920) { await p.setViewportSize({ width: 1920, height: 900 }); await u.pause(2500); await cap('vers1920');
      await p.setViewportSize({ width: 1280, height: 900 }); await u.pause(2500); await cap('retour1280');
      await p.pdf({ path: `${S}/${E}_fact_${n}_${w}.pdf`, format: 'A4' }); execSync(`pdftoppm -f 1 -l 1 -r 110 -png ${S}/${E}_fact_${n}_${w}.pdf ${S}/${E}_factimpr_${n}_${w}`); await u.pause(2500); await cap('apresimpr');
      await u.onglet(p, 'Donnees'); await u.onglet(p, 'Graphiques'); await u.pause(1500); await cap('retouronglet'); }
    await nav.close(); }
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

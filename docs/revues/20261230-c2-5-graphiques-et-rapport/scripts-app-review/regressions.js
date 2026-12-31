// #729 : graphique des regressions et note M1. regressions.js <largeurs> <csv|defaut> [...]
const u = require('./commun.js'); const path = require('path'); const S = process.env.SORTIES, E = process.env.ETIQ, D = path.resolve(__dirname, 'donnees');
(async () => { const L = process.argv[2].split(',');
  for (const f of process.argv.slice(3)) { const n = f.replace('.csv', ''); const { nav, p } = await u.ouvrir({ l: +L[0], h: 900 });
    await u.methode(p, 'reserve2'); await u.calme(p); await u.champ(p, 'date_reference', '2026-12-31'); await u.champ(p, 'B', 99);
    if (f !== 'defaut') { await p.setInputFiles('#fichier_import', path.join(D, f)); await u.pause(1500); await u.calme(p); }
    await u.calculer(p); await u.onglet(p, 'Graphiques'); await p.locator('#onglets_graphiques ul.nav-tabs a', { hasText: 'M1' }).first().click(); await u.calme(p);
    for (const w of L) { await p.setViewportSize({ width: +w, height: 900 }); await u.pause(2500); await p.locator('#mw_reg').screenshot({ path: `${S}/${E}_reg_${n}_${w}.png` }); await p.locator('#onglets_graphiques').screenshot({ path: `${S}/${E}_M1_${n}_${w}.png` }); }
    console.log(n, JSON.stringify(await p.evaluate(() => { const g = document.getElementById('mw_reg'), G = g.getBoundingClientRect(); return { panneaux: g.layout.annotations.map(a => a.text).filter(t => /^j =/.test(t)), titres: [...g.querySelectorAll('.infolayer [class$=title] text, .infolayer text[class$=title]')].map(t => { const b = t.getBoundingClientRect(); return t.textContent.replace(/\u200b/g, '').slice(0, 40) + ' @' + Math.round(b.left - G.left) + ',' + Math.round(b.top - G.top); }) }; })));
    console.log('  note :', (await u.texte(p, 'note_m1')).split('tests (combinaison')[1], '; origine', await p.evaluate(() => !!document.querySelector('#mw_orig .main-svg')), (await u.texte(p, 'etat')).match(/sigma_USP = [\d,]+/) + '', 'erreurs', p.erreurs.length);
    await nav.close(); } })().catch(e => { console.error('ECHEC', e); process.exit(1); });

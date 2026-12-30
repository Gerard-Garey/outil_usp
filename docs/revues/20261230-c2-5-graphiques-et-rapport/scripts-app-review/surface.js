// #728 : surface ouverte directement a chaque largeur (fenetre neuve), captures de l'ecran
// et de l'impression A4 portrait. surface.js <largeurs separees par des virgules>
const u = require('./commun.js'); const { execSync } = require('child_process');
const S = process.env.SORTIES, E = process.env.ETIQ;
(async () => {
  for (const w of process.argv[2].split(',')) {
    const { nav, p } = await u.ouvrir({ l: +w, h: 900 });
    await u.base(p, 99); await u.calculer(p); await u.onglet(p, 'Graphiques');
    await p.locator('#onglets_graphiques ul.nav-tabs a', { hasText: 'Surface objectif' }).first().click(); await u.calme(p); await u.pause(4000);
    await p.locator('#g_surface').screenshot({ path: `${S}/${E}_surf_${w}.png` });
    await p.screenshot({ path: `${S}/${E}_page_${w}.png`, fullPage: true });
    const pos = await p.evaluate(() => ['g_surface', 'g_coupe', 'g_profil'].map(i => { const r = document.getElementById(i).getBoundingClientRect(); return i + ' ' + [r.left, r.top, r.width, r.height].map(Math.round).join('/'); }).join(' ; ') + ' ; defilement horizontal ' + (document.documentElement.scrollWidth - innerWidth));
    await p.pdf({ path: `${S}/${E}_surf_${w}.pdf`, format: 'A4' });
    execSync(`rm -f ${S}/${E}_impr_${w}-*; pdftoppm -r 70 -png ${S}/${E}_surf_${w}.pdf ${S}/${E}_impr_${w}`);
    console.log(w, pos, 'plotly', await p.evaluate(() => Plotly.version), 'erreurs', p.erreurs.length);
    await nav.close();
  }
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

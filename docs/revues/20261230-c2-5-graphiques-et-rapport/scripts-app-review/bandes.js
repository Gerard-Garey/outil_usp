// #730 : texte sous H2 et H3 et graphiques, a l'ecran.
// bandes.js <largeur> puis, par cas : <methode> <csv|defaut> <B> <nom>
const u = require('./commun.js'); const path = require('path'); const S = process.env.SORTIES, E = process.env.ETIQ, D = path.resolve(__dirname, 'donnees');
(async () => { const a = process.argv.slice(3), w = +process.argv[2];
  for (let i = 0; i < a.length; i += 4) { const [m, f, B, nom] = a.slice(i, i + 4);
    const { nav, p } = await u.ouvrir({ l: w, h: 900 }); if (m !== 'premium') { await u.methode(p, m); await u.calme(p); await u.champ(p, 'date_reference', '2026-12-31'); await u.champ(p, 'B', B); } else await u.base(p, B);
    if (f !== 'defaut') { await p.setInputFiles('#fichier_import', path.join(D, f)); await u.pause(1500); await u.calme(p); }
    await u.calculer(p); await u.onglet(p, 'Graphiques');
    for (const [o, q, g] of [['H2', 'spread', 'g_spread'], ['H3', 'qq', 'g_qq']]) {
      await p.locator('#onglets_graphiques ul.nav-tabs a', { hasText: o }).first().click(); await u.calme(p); await u.pause(2000);
      const s = await p.evaluate(i => { const g = document.getElementById(i), o = g.getBoundingClientRect(), t = g.querySelector('.gtitle'), b = t.getBoundingClientRect(); return { titre: g.layout.title.text.replace(/<[^>]+>/g, '|'), debord: Math.round(Math.max(o.left - b.left, b.right - o.right, o.top - b.top)) }; }, g);
      console.log(`[${nom}] ${o} : ${await u.texte(p, 'note_bandes_' + q)}\n     titre (debord ${s.debord} px) : ${s.titre}`);
      await p.locator('#onglets_graphiques').screenshot({ path: `${S}/${E}_${nom}_${o}_${w}.png` }); }
    console.log(nom, 'sigma', String((await u.texte(p, 'etat')).match(/sigma_USP = [\d,]+/)), 'erreurs', p.erreurs.length); await nav.close(); }
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

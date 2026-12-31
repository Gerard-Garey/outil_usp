const u = require('./commun.js'); const S = process.env.SORTIES;
(async () => { for (const L of [1366, 390]) { const { nav, p } = await u.ouvrir({ l: L, h: 900 }); await u.base(p, 99); await u.calculer(p); await u.pause(500);
  console.log(L, await u.texte(p, 'bandeau_refus'), '| etat', await u.texte(p, 'etat'), '| page', await p.evaluate(() => document.documentElement.scrollWidth), JSON.stringify(p.erreurs)); await p.evaluate(() => scrollTo(0, 0)); await p.screenshot({ path: `${S}/refus-ts-${L}.png` }); await nav.close(); } })();

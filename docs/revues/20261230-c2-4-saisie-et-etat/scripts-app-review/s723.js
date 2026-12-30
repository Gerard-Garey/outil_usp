// #723 : segment et annexe. Usage : jouer.sh <etiq> <copie> s723.js <port> [repos|calcul]
const u = require('./commun.js'); const quoi = process.argv[2] || 'repos';
(async () => {
  const { nav, p } = await u.ouvrir();
  const partir = async (an, s) => { await u.radio(p, 'annexe', an); await u.calme(p); await u.segment(p, s); await u.calme(p); };
  const jouer = async (nom, actions, opt = {}) => { await partir(opt.an || 'II', 3); await u.notifs(p);
    const c = await u.compte(p); await actions(); const r = await u.ligne(p, nom, c.n, c.k, opt.i0 || 0);
    const nt = await u.notifs(p); if (opt.dire) { console.log('    bandeau :', r.refus); console.log('    etat :', r.etat.slice(0, 200)); console.log('    notifications :', nt.join(' // ')); } return r; };
  if (quoi === 'repos') {
    await u.base(p, 99);
    await jouer('repos : II-3, relance (temoin)', () => p.click('#go'));
    for (const d of [0, 30, 60, 100, 150, 250, 600]) await jouer(`repos : II-3 puis XIV, relance a ${d} ms`, () => u.minutage(p, [[0, '=XIV'], [d, '#go']]), { dire: d === 0 || d === 600 });
    for (const [a, b] of [[0, 0], [30, 0], [30, 30], [60, 30], [100, 0], [100, 50], [100, 100], [250, 0], [250, 60], [600, 0], [600, 60], [600, 600]])
      await jouer(`repos : II-3, XIV, II a ${a} ms, relance ${b} ms apres`, () => u.minutage(p, [[0, '=XIV'], [a, '=II'], [a + b, '#go']]));
    await jouer('repos : XIV-3 puis II, relance a 0 ms', () => u.minutage(p, [[0, '=II'], [0, '#go']]), { an: 'XIV' });
  } else {
    await u.base(p, 1999); const pas = 700;
    const suite = async l => { for (const a of l) { if (a[0] === '=') await u.radio(p, 'annexe', a.slice(1)); else await p.click(a); await u.pause(pas); } };
    await jouer('calcul : II-3 puis XIV, relance, tous les 700 ms', () => suite(['#go', '=XIV', '#go']), { i0: 1, dire: true });
    await p.screenshot({ path: `${u.SORTIES}/s723-calcul-${u.ETIQ}.png`, fullPage: true });
    const c = await u.compte(p); await p.click('#go'); await u.ligne(p, '... puis nouvelle relance, au repos', c.n, c.k);
    await jouer('calcul : II-3, XIV, II, relance, tous les 700 ms', () => suite(['#go', '=XIV', '=II', '#go']), { i0: 1, dire: true });
    await p.screenshot({ path: `${u.SORTIES}/s723-retour-${u.ETIQ}.png`, fullPage: true });
  }
  console.log('erreurs JavaScript :', p.erreurs.length, p.erreurs.slice(0, 2)); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

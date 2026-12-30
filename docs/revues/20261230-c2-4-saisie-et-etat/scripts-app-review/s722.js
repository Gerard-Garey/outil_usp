// #722 : annee retiree puis ajoutee. Usage : jouer.sh <etiq> <copie> s722.js <port> [repos|calcul]
const u = require('./commun.js'); const quoi = process.argv[2] || 'repos';
(async () => {
  const { nav, p } = await u.ouvrir();
  const jouer = async (nom, prepa, actions, opt = {}) => {
    if (await p.evaluate(() => document.getElementById('methode').value) !== 'premium') { await u.methode(p, 'premium'); await u.calme(p); }
    await p.click('#reinit'); await u.calme(p); if (prepa) await prepa();
    await u.notifs(p); const c = await u.compte(p); await actions(); 
    const r = await u.ligne(p, nom, c.n, c.k, opt.i0 || 0); const nt = await u.notifs(p); if (opt.dire) console.log('    notifications :', nt.join(' // ')); return r;
  };
  const retirer = async () => { await p.click('#retirer_annee'); await u.calme(p); };
  if (quoi === 'repos') {
    await u.base(p, 99);
    for (const d of [0, 50, 150, 300, 600]) await jouer(`repos : retrait, ajout, relance a ${d} ms`, retirer, () => u.minutage(p, [[0, '#ajouter_annee'], [d, '#go']]), { dire: d === 0 });
    for (const d of [0, 100]) await jouer(`repos : retrait, ajout, relance, tous les ${d} ms`, null, () => u.minutage(p, [[0, '#retirer_annee'], [d, '#ajouter_annee'], [2 * d, '#go']]), { dire: true });
    await jouer('repos : retrait, double clic sur Ajouter, relance 2 s apres', retirer, async () => { await p.dblclick('#ajouter_annee', { delay: 40 }); await u.calme(p); await p.click('#go'); }, { dire: true });
    for (const d of [0, 30, 60]) await jouer(`repos : retrait, deux clics sur Ajouter a ${d} ms, relance 2 s apres`, retirer, async () => { await u.minutage(p, [[0, '#ajouter_annee'], [d, '#ajouter_annee']]); await u.calme(p); await p.click('#go'); }, { dire: true });
    await jouer('repos : retrait, double clic sur Ajouter, relance immediate', retirer, async () => { await p.dblclick('#ajouter_annee', { delay: 40 }); await p.click('#go'); });
    for (const d of [0, 50, 150, 400]) await jouer(`repos : retrait, ajout, reserve2, retour, relance, tous les ${d} ms`, retirer, () => u.minutage(p, [[0, '#ajouter_annee'], [d, '@reserve2'], [2 * d, '@premium'], [3 * d, '#go']]));
    for (const e of [0, 20, 100]) for (const d of [0, 60, 150]) await jouer(`repos : retrait, ajout, reserve2 a ${e} ms, attente, retour, relance a ${d} ms`, retirer, async () => {
      await u.minutage(p, [[0, '#ajouter_annee'], [e, '@reserve2']]); await u.calme(p); await u.minutage(p, [[0, '@premium'], [d, '#go']]); });
    for (const e of [0, 100]) await jouer(`repos : retrait, ajout, reserve2 a ${e} ms, attente, retour, attente, relance`, retirer, async () => {
      await u.minutage(p, [[0, '#ajouter_annee'], [e, '@reserve2']]); await u.calme(p); await u.methode(p, 'premium'); await u.calme(p); await p.click('#go'); });
  } else {
    await u.base(p, 1999); const pas = 700;
    const suite = async l => { for (const a of l) { if (a[0] === '@') await u.methode(p, a.slice(1)); else await p.click(a); await u.pause(pas); } };
    let r = await jouer('calcul : retrait, ajout, relance, tous les 700 ms', null, () => suite(['#go', '#retirer_annee', '#ajouter_annee', '#go']), { i0: 1, dire: true });
    await p.screenshot({ path: `${u.SORTIES}/s722-calcul-${u.ETIQ}.png`, fullPage: true });
    const c = await u.compte(p); await p.click('#go'); await u.ligne(p, '... puis nouvelle relance, au repos', c.n, c.k);
    await jouer('calcul : retrait, double clic sur Ajouter, relance', null, async () => { await suite(['#go', '#retirer_annee']); await p.dblclick('#ajouter_annee', { delay: 40 }); await u.pause(pas); await p.click('#go'); }, { i0: 1, dire: true });
    // T = 7 et 7 lignes : le calcul en cours porte sur la grille sans l'annee retiree.
    await jouer('calcul (T = 7, annee 8 deja retiree) : ajout, relance', async () => { await retirer(); await u.champ(p, 'profondeur', 7); await u.calme(p); }, () => suite(['#go', '#ajouter_annee', '#go']), { i0: 1 });
    await jouer('calcul : retrait, ajout, reserve2, retour, relance, tous les 700 ms', null, () => suite(['#go', '#retirer_annee', '#ajouter_annee', '@reserve2', '@premium', '#go']), { i0: 1, dire: true });
    // Ajout et reserve2 dans le meme envoi, puis retour et relance pendant le calcul du triangle.
    for (const e of [0, 100]) await jouer(`calcul du triangle : (retrait, ajout, reserve2 a ${e} ms avant lui), retour, relance, tous les 700 ms`, async () => { await retirer(); await u.minutage(p, [[0, '#ajouter_annee'], [e, '@reserve2']]); await u.calme(p); },
      () => suite(['#go', '@premium', '#go']), { i0: 1 });
  }
  console.log('erreurs JavaScript :', p.erreurs.length, p.erreurs.slice(0, 2)); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

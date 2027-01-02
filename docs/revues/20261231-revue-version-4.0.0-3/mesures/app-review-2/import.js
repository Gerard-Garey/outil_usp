const C = require('./commun.js'); const { ouvrir, texte, champ, radio, methode, calme, calculer, notifs, pause, onglet, journal } = C;
const CLS = process.env.CLS, CAP = process.env.CAP;
(async () => {
  const { nav, p } = await ouvrir({ l: 1366, h: 768 });
  const imp = async f => { const n0 = journal().length; await p.setInputFiles('#fichier_import', `${CLS}/${f}`); await pause(700); await calme(p);
    const e = await p.evaluate(() => window.lire()), st = await p.evaluate(() => { const d = document.querySelector('#import_statut > div'); return d ? [d.className, getComputedStyle(d).borderLeftColor, d.getBoundingClientRect().top|0, d.getBoundingClientRect().bottom|0, d.innerText.replace(/\s+/g, ' ')] : null; });
    console.log(JSON.stringify({ f, statut: st, notif: await notifs(p), n: e.x.length, x1: e.x[0], tri: e.triangle, T: await p.inputValue('#profondeur'),
      apercu: await texte(p, 'validation_live'), etat: (await texte(p, 'etat')).match(/sigma_USP = [\d,]+/), perime: await texte(p, 'bandeau_perime'), calcul: journal().length - n0 }));
    await p.screenshot({ path: `${CAP}/imp_${f}.png` }); };
  await C.base(p, 199); await calculer(p); await onglet(p, 'Donnees'); await notifs(p);
  for (const f of ['ln_ok.xlsx','ln_ligne.xlsx','ln_ligne_2f.xlsx','ln_filtre.xlsx','ln_col_yt.xlsx','ln_col_t.xlsx','ln_col_notes.xlsx','ln_ok_2f.xlsx']) await imp(f);
  await calculer(p); console.log('calcul', await texte(p, 'etat'));
  await methode(p, 'reserve2'); await pause(800); await calme(p);
  console.log('statut sous reserve2 :', await texte(p, 'import_statut'), '| perime :', await texte(p, 'bandeau_perime'));
  for (const f of ['mw_ligne.xlsx','mw_col.xlsx','mw_col_i.xlsx','tz_lignes.xlsx','tz_ok_2f.xlsx','mw_ok.xlsx']) await imp(f);
  await calculer(p); console.log('calcul', await texte(p, 'etat'), await texte(p, 'bandeau_refus'));
  console.log('erreurs page', p.erreurs); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

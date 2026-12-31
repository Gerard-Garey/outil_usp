// Refus, resultat perime, segment et annexe, champs vides, declarations.
const C = require('./commun.js'); const { ouvrir, texte, champ, radio, methode, segment, calme, calculer, notifs, pause, onglet, journal, minutage } = C;
(async () => {
  const { nav, p } = await ouvrir({ l: 1366, h: 900 });
  const dire = async t => { console.log(`- ${t}\n    moteur : ${journal().slice(-2).join(' ; ').slice(0, 260)}\n    bandeau : ${await texte(p, 'bandeau_refus')}\n    etat : ${(await texte(p, 'etat')).slice(0, 330)}\n    perime : ${await texte(p, 'bandeau_perime')}\n    notif : ${JSON.stringify(await notifs(p))}`); };
  await calculer(p); await dire('clic sans rien declarer');
  await champ(p, 'date_reference', '31/12/2026'); await radio(p, 'nature_donnees', 'brutes'); await calme(p); await calculer(p); await dire('date mal formee');
  await C.base(p, 99); await calculer(p); await dire('calcul premium B = 99');
  // Vides et valeurs hors domaine, un par un, retablis ensuite
  for (const [id, v, r] of [['profondeur', '', '8'], ['B', '', '99'], ['B', '99.5', '99'], ['B', '10', '99'], ['alpha', '', '0.1'], ['alpha', '0.3', '0.1'], ['seed', '', '20260831'], ['seed', '1.5', '20260831'], ['theta_equiv', '', '0.1'], ['theta_equiv', '-1', '0.1'], ['x_3', '', '109.34'], ['x_3', '-4', '109.34'], ['profondeur', '12', '8'], ['profondeur', '4', '8']]) {
    await champ(p, id, v); await calme(p); const per = await texte(p, 'bandeau_perime'), ap = await texte(p, 'validation_live'), ab = await texte(p, 'avert_b_alpha'); await notifs(p); const n0 = journal().length;
    await calculer(p); console.log(`- ${id} = "${v}" | signal avant clic : ${per} | apercu : ${ap.slice(0, 160)} | B/alpha : ${ab.slice(0, 120)} | appels ${(journal().length - n0) / 2} | bandeau : ${(await texte(p, 'bandeau_refus')).slice(0, 420)} | etat : ${(await texte(p, 'etat')).match(/sigma_USP = [\d,]+|Calcul refuse[^.]*|Defaut[^.]*/)}`);
    await champ(p, id, r); await calme(p); await calculer(p); }
  await p.check('#sigma_manuel'); await champ(p, 'sigma_std', ''); await calme(p); await calculer(p); await dire('sigma manuel vide');
  await champ(p, 'sigma_std', '0.12'); await calme(p); await calculer(p); await dire('sigma manuel 0,12'); await onglet(p, 'Calibration'); console.log('derogations :', await texte(p, 'derogations')); await p.uncheck('#sigma_manuel'); await calme(p); console.log('perime :', await texte(p, 'bandeau_perime'));
  await p.check('#delta_apriori'); await champ(p, 'delta_equiv', ''); await calme(p); await calculer(p); await dire('Delta a priori vide'); await p.uncheck('#delta_apriori'); await calme(p);
  // Segment et annexe
  await segment(p, 3); await calme(p); console.log('segment change, perime :', await texte(p, 'bandeau_perime')); await calculer(p); await dire('II-3');
  await radio(p, 'annexe', 'XIV'); await pause(500); await calme(p); console.log('XIV : liste', JSON.stringify(await p.evaluate(() => window.lire())), '| perime :', await texte(p, 'bandeau_perime'), '| perequation affichee :', await p.locator('#activite_perequation').isVisible());
  console.log('apercu XIV-1 :', await texte(p, 'validation_live')); await calculer(p); await dire('XIV-1 sans declaration');
  for (const v of ['en_partie', 'entierement', 'non']) { await radio(p, 'activite_perequation', v); await calme(p); await calculer(p); await dire('XIV-1 ' + v); console.log('    avertissements :', await texte(p, 'bandeau_avertissements')); }
  await segment(p, 3); await calme(p); console.log('XIV-3 perequation affichee :', await p.locator('#activite_perequation').isVisible()); await calculer(p); await dire('XIV-3');
  await radio(p, 'annexe', 'II'); await pause(500); await calme(p);
  let c = await C.compte(p); await segment(p, 3); await calme(p); c = await C.compte(p);
  await minutage(p, [[0, '=XIV'], [0, '#go']]); await calme(p); await dire('II-3 puis XIV et clic d\'un trait'); 
  // 2027
  await radio(p, 'annexe', 'II'); await calme(p); await champ(p, 'date_reference', '2027-06-30'); await radio(p, 'nature_donnees', 'nettes'); await calme(p); await calculer(p); await dire('2027 nettes sans declaration NP');
  await radio(p, 'reassurance_np', 'oui'); await calme(p); await calculer(p); await dire('2027 nettes NP oui');
  await champ(p, 'date_reference', '2019-12-31'); await calme(p); await calculer(p); await dire('2019');
  console.log('erreurs page', p.erreurs); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

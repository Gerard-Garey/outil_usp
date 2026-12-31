// Refus et absence de calcul implicite : refus.js <largeur>
const u = require('./commun.js'); const S = process.env.SORTIES, L = +process.argv[2];
(async () => { const { nav, p } = await u.ouvrir({ l: L, h: 900 }); const c = []; p.on('console', m => { if (/error/.test(m.type())) c.push(m.text().slice(0, 160)); });
  const etat = async n => { await u.calme(p); await u.pause(400); const b = await p.evaluate(() => { const e = document.getElementById('bandeau_refus'), r = e.getBoundingClientRect(); const d = e.firstElementChild; return { l: Math.round(r.left), r: Math.round(r.right), coupe: d ? d.scrollWidth > d.clientWidth + 1 : null, page: document.documentElement.scrollWidth }; });
    console.log(`\n## ${n}\nbandeau : ${await u.texte(p, 'bandeau_refus')}\napercu : ${(await u.texte(p, 'validation_live')).slice(0, 500)}\nnotifs : ${JSON.stringify(await u.notifs(p))}\netat : ${(await u.texte(p, 'etat')).slice(0, 200)}\nboite : ${JSON.stringify(b)} journal : ${u.journal().length}`); await p.evaluate(() => scrollTo(0, 0)); await p.screenshot({ path: `${S}/refus-${L}-${n.replace(/\W+/g, '_')}.png` }); };
  await u.champ(p, 'B', 99); await u.calculer(p); await etat('1 sans date ni nature');
  await u.base(p, 99); await u.calculer(p); await etat('2 calcul valide'); let n = u.journal().length;
  await u.champ(p, 'x_3', -5); await u.champ(p, 'alpha', 0.05); await u.champ(p, 'seed', 3); await u.pause(1500); console.log('\ncalculs declenches par trois modifications :', u.journal().length - n, '| perime :', await u.texte(p, 'bandeau_perime'));
  await u.calculer(p); await etat('3 x negatif');
  await u.onglet(p, 'Descriptif et journal'); console.log('export apres refus :', (await u.texte(p, 'bloc_export')).slice(0, 120)); await u.onglet(p, 'Donnees');
  await u.champ(p, 'x_3', ''); await u.champ(p, 'y_5', 0); await u.calculer(p); await etat('4 vide et zero');
  await p.click('#reinit'); await u.calme(p); await u.champ(p, 'profondeur', 12); await u.calculer(p); await etat('5 T trop grand');
  await p.click('#reinit'); await u.calme(p); await u.champ(p, 'alpha', 0.10); await u.champ(p, 'x_1', 5); await u.calculer(p); await etat('6 amplitude 26'); await u.onglet(p, 'Donnees'); console.log('controle amplitude :', (await u.texte(p, 'tab_controles')).match(/Amplitude.{0,220}/)[0]); console.log('avertissements', (await u.texte(p, 'bandeau_avertissements')).slice(0, 100));
  await u.methode(p, 'reserve2'); await u.calme(p); await u.champ(p, 'c_2_3', ''); await u.calculer(p); await etat('7 triangle incomplet');
  console.log('erreurs', JSON.stringify(p.erreurs), JSON.stringify(c)); await nav.close(); })().catch(e => { console.error('ECHEC', e); process.exit(1); });

// Mineurs 6 m-8, 6 m-9 et I m-2 de #736. Usage : jouer.sh <etiq> <copie> s_mineurs.js <port>
const u = require('./commun.js');
(async () => {
  const { nav, p } = await u.ouvrir(); await u.base(p, 99);
  await u.champ(p, 'x_8', 1234567.89); await u.champ(p, 'y_8', 0.1234567891); await u.calme(p); await u.notifs(p); await p.click('#retirer_annee'); await u.calme(p); console.log('6 m-8, retrait :', (await u.notifs(p)).join(' // '));
  console.log('6 m-9, avant tout calcul :', await u.texte(p, 'etat')); await p.click('#go'); await u.calme(p); console.log('6 m-9, apres un refus :', await u.texte(p, 'etat'));
  await p.click('#reinit'); await u.calme(p); await u.notifs(p); await u.calculer(p); console.log('I m-2, progression :', (await u.notifs(p))[0]); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

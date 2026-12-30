// #726 : statut d'import. Usage : jouer.sh <etiq> <copie> s726.js <port> <dossier tests/donnees>
const u = require('./commun.js'); const don = process.argv[2];
(async () => {
  const { nav, p } = await u.ouvrir({ l: 1366, h: 900 });
  const st = async nom => { await u.calme(p); const s = await p.evaluate(() => { const f = i => { const e = document.querySelector('#' + i + ' > div'); return e ? `[${e.className === 'err' ? 'ROUGE' : (e.getAttribute('style') || '').includes('1E8449') || getComputedStyle(e).borderLeftColor === 'rgb(30, 132, 73)' ? 'vert' : 'orange'}] ${e.innerText.replace(/\s+/g, ' ').slice(0, 170)}` : 'absent'; }; return `statut : ${f('import_statut')} | apercu : ${f('validation_live')}`; });
    const e = await u.texte(p, 'etat'); console.log(`| ${nom} | ${s} | ${(e.match(/sigma_USP = [\d,]+/) || [e.slice(0, 60)])[0]} | notifications : ${(await u.notifs(p)).join(' // ') || 'aucune'} |`); };
  const imp = f => p.setInputFiles('#fichier_import', f.startsWith('/') ? f : `${don}/${f}`);
  await u.champ(p, 'date_reference', '2026-12-31'); await u.champ(p, 'B', 99); await u.calme(p);
  await imp('donnees_ln.csv'); await st('import avant declaration de la nature'); await u.radio(p, 'nature_donnees', 'brutes'); await st('nature declaree'); await u.calculer(p); await st('calcul abouti'); await p.screenshot({ path: `${u.SORTIES}/s726-calcul-${u.ETIQ}.png` });
  await u.methode(p, 'reserve1'); await st('reserve1'); await u.methode(p, 'reserve2'); await st('reserve2, avant tout import de triangle');
  await imp('triangle_mw.csv'); await st('import d\'un triangle'); await u.methode(p, 'premium'); await st('retour aux primes'); await p.screenshot({ path: `${u.SORTIES}/s726-retour-${u.ETIQ}.png` }); await u.methode(p, 'reserve2'); await st('retour au triangle');
  await u.methode(p, 'premium'); await u.calme(p); await imp('triangle_mw.csv'); await st('import refuse (triangle sous les primes)'); await p.click('#reinit'); await st('Reinitialiser');
  const fs = require('fs'), neg = `${u.SORTIES}/negatif-${u.ETIQ}.csv`; fs.writeFileSync(neg, 't,xt,yt\n1,-5,3\n2,102,70\n3,103,71\n4,99,60\n5,110,80\n6,111,70\n7,120,90\n8,125,80\n'); await imp(neg); await st('import de series lisibles avec x_1 = -5');
  console.log('erreurs JavaScript :', p.erreurs.length, p.erreurs.slice(0, 2)); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

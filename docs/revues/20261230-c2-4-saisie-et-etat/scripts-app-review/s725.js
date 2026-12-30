// #725 : resultat perime signale pour chaque entree ; noms et contenu des CSV.
// Usage : jouer.sh <etiq> <copie> s725.js <port>
const u = require('./commun.js'); const fs = require('fs'); const crypto = require('crypto');
(async () => {
  const { nav, p } = await u.ouvrir({ l: 1366, h: 900 });
  const etat = async () => ({ tete: await u.texte(p, 'bandeau_perime'), etat: (await p.evaluate(() => [...document.querySelectorAll('#etat .avert')].map(e => e.innerText).join(' '))).trim() });
  // Tout signal apparu, meme un instant, pendant et juste apres un calcul.
  const guet = () => p.evaluate(() => { window.vus = []; if (window.obs) window.obs.disconnect(); window.obs = new MutationObserver(() => { const t = [...document.querySelectorAll('#bandeau_perime .avert, #etat .avert')].map(e => e.innerText.slice(0, 130)); if (t.length) window.vus.push(t.join(' | ')); });
    ['bandeau_perime', 'etat'].forEach(i => { const e = document.getElementById(i); if (e) window.obs.observe(e, { childList: true, subtree: true }); }); });
  const calculer = async nom => { await u.calme(p); const avant = (await etat()).tete; await guet(); await u.calculer(p); const v = await p.evaluate(() => window.vus); const e = await etat();
    console.log(`| calcul : ${nom} | ${avant ? 'signal avant le clic' : 'aucun signal avant'} | signal vu pendant ou apres : ${v.filter(x => x !== avant && !x.includes('NEANT')).length ? v.join(' // ') : 'aucun'} ; au repos : ${e.tete || e.etat || 'aucun'} |`); };
  const essai = async (nom, changer, revenir) => { const a = await etat(); await changer(); await u.calme(p); await u.pause(400); const b = await etat(); await revenir(); await u.calme(p); await u.pause(400); const c = await etat();
    const par = s => (s.match(/\(([^)]*)\)/) || [, s])[1];
    console.log(`| ${nom} | ${b.tete ? par(b.tete) : 'AUCUN SIGNAL'} | tete = Etat : ${b.tete === b.etat ? 'oui' : `NON (Etat : ${b.etat || 'rien'})`} | leve au retour : ${!c.tete && !c.etat ? 'oui' : 'NON : ' + (c.tete || c.etat)} | depart ${a.tete ? 'NON VIERGE' : 'vierge'} |`); };
  const ch = (id, v) => () => u.champ(p, id, v), an = async (a, s) => { await u.radio(p, 'annexe', a); await u.calme(p); await u.segment(p, s); };
  await u.base(p, 99); await u.radio(p, 'reassurance_np', 'non'); await calculer('premium, II-1');
  const vis = async () => { for (const o of ['Donnees', 'Tests statistiques', 'Graphiques', 'Calibration', 'Descriptif']) { await u.onglet(p, o).catch(() => {}); console.log(`  onglet ${o} : signal visible = ${await p.evaluate(() => { const e = document.querySelector('#bandeau_perime .avert'); return !!e && e.offsetHeight > 0; })}`); } await u.onglet(p, 'Donnees'); };
  await essai('x_8', ch('x_8', 140), ch('x_8', 131.22)); await essai('y_1', ch('y_1', 70), ch('y_1', 68.97)); await essai('x_1 vide', ch('x_1', ''), ch('x_1', 104.2));
  await essai('methode', async () => { await u.methode(p, 'reserve1'); }, async () => { await u.methode(p, 'premium'); });
  await essai('methode (reserve2)', async () => { await u.methode(p, 'reserve2'); }, async () => { await u.methode(p, 'premium'); });
  await essai('segment', () => u.segment(p, 4), () => u.segment(p, 1)); await essai('perimetre', () => an('XIV', 2), () => an('II', 1));
  await essai('perimetre XIV-1', () => u.radio(p, 'annexe', 'XIV'), () => an('II', 1));
  await essai('date', ch('date_reference', '2027-02-01'), ch('date_reference', '2026-12-31')); await essai('reassurance NP', () => u.radio(p, 'reassurance_np', 'oui'), () => u.radio(p, 'reassurance_np', 'non'));
  await essai('nature', () => u.radio(p, 'nature_donnees', 'nettes'), () => u.radio(p, 'nature_donnees', 'brutes'));
  await essai('T', ch('profondeur', 7), ch('profondeur', 8)); await essai('T vide', ch('profondeur', ''), ch('profondeur', 8)); await essai('B', ch('B', 199), ch('B', 99)); await essai('alpha', ch('alpha', 0.05), ch('alpha', 0.1)); await essai('graine', ch('seed', 1), ch('seed', 20260831));
  await essai('marge theta', ch('theta_equiv', 0.2), ch('theta_equiv', 0.1)); await essai('marge Delta', () => p.check('#delta_apriori'), () => p.uncheck('#delta_apriori')); await essai('sigma manuel', () => p.check('#sigma_manuel'), () => p.uncheck('#sigma_manuel'));
  await essai('ajout puis retrait d\'une ligne', () => p.click('#ajouter_annee'), () => p.click('#retirer_annee'));
  await essai('retrait, puis Reinitialiser', () => p.click('#retirer_annee'), () => p.click('#reinit'));
  const csv = `${u.SORTIES}/dix-${u.ETIQ}.csv`; fs.writeFileSync(csv, 't,xt,yt\n' + [98, 101, 104.2, 102.25, 109.34, 114.64, 118.41, 121.28, 132.4, 131.22].map((x, i) => `${i + 1},${x},${(x * (0.6 + 0.03 * (i % 4))).toFixed(2)}`).join('\n') + '\n');
  await essai('import de 10 annees, puis Reinitialiser', async () => { await p.setInputFiles('#fichier_import', csv); }, () => p.click('#reinit'));
  await u.champ(p, 'x_8', 140); await u.calme(p); await vis(); await p.screenshot({ path: `${u.SORTIES}/s725-${u.ETIQ}.png` }); await calculer('apres x_8 modifie'); await u.champ(p, 'x_8', 131.22);
  await calculer('premium, II-1 (retour)');
  // Exports CSV
  const dl = async id => { const loc = p.locator('#' + id); if (!(await loc.isVisible())) for (const o of ['Calibration', 'Descriptif', 'Tests statistiques', 'Donnees']) { await u.onglet(p, o).catch(() => {}); if (await loc.isVisible()) break; }
    const [d] = await Promise.all([p.waitForEvent('download'), loc.click()]); const f = `${u.SORTIES}/${u.ETIQ}-${d.suggestedFilename()}`; await d.saveAs(f); const t = fs.readFileSync(f); console.log(`  ${id} : ${d.suggestedFilename()} ; colonnes ${t.toString().split('\n')[0].slice(0, 260)} ; md5 ${crypto.createHash('md5').update(t).digest('hex')}`); };
  for (const i of ['dl_tests', 'dl_calib']) await dl(i);
  await u.onglet(p, 'Donnees'); await u.methode(p, 'reserve1'); await u.calme(p); await p.check('input[name=cdd_qualifiante][value=non]'); await calculer('reserve1'); 
  await essai('couverture qualifiante', () => u.radio(p, 'cdd_qualifiante', 'oui'), () => u.radio(p, 'cdd_qualifiante', 'non'));
  await an('XIV', 1); await u.calme(p); await u.radio(p, 'activite_perequation', 'non'); await calculer('reserve1, XIV-1');
  await essai('perequation', () => u.radio(p, 'activite_perequation', 'entierement'), () => u.radio(p, 'activite_perequation', 'non'));
  await an('II', 2); await u.methode(p, 'reserve2'); await calculer('reserve2, II-2'); await essai('cellule du triangle', ch('c_0_1', 1000), ch('c_0_1', 962.71)); await essai('T sans effet sur le triangle', ch('profondeur', 9), ch('profondeur', 8));
  for (const i of ['dl_tests', 'dl_calib']) await dl(i);
  console.log('erreurs JavaScript :', p.erreurs.length, p.erreurs.slice(0, 2)); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

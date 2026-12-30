// Complement : champ T mis a jour par l'application (reinitialisation, import) puis relance immediate.
// L'appel du moteur doit porter le T et la grille montres. Usage : jouer.sh <etiq> <copie> s_profondeur.js <port>
const u = require('./commun.js'); const fs = require('fs');
(async () => {
  const { nav, p } = await u.ouvrir(); await u.base(p, 99);
  await p.evaluate(() => { window.T = []; document.addEventListener('click', e => { if (e.target.closest && e.target.closest('#go')) window.T.push([document.getElementById('profondeur').value, document.querySelectorAll('input[id^=x_]').length]); }, true); });
  const csv = `${u.SORTIES}/dix-ans-${u.ETIQ}.csv`; fs.writeFileSync(csv, 't,xt,yt\n' + [98, 101, 104.2, 102.25, 109.34, 114.64, 118.41, 121.28, 132.4, 131.22].map((x, i) => `${i + 1},${x},${(x * (0.6 + 0.03 * (i % 4))).toFixed(2)}`).join('\n') + '\n');
  const jouer = async (nom, prepa, agir) => { await prepa(); await u.calme(p); const n = u.journal().length; await agir(); await u.calme(p);
    const l = u.journal().slice(n).filter(x => x.startsWith('DEBUT')).map(x => x.split('|')).map(f => `${f[5].split(' ')[0]} ${f[6]}`);
    const [t, x] = await p.evaluate(() => window.T[window.T.length - 1]); console.log(`| ${nom} | ecran au clic : T = ${t}, ${x} lignes | moteur : ${l.join(' ; ') || 'non appele'} | ecran final : T = ${await p.inputValue('#profondeur')}, ${await p.evaluate(() => document.querySelectorAll('input[id^=x_]').length)} lignes | ${((await u.texte(p, 'etat')).match(/sigma_USP = [\d,]+/) || ['refus'])[0]} |`); };
  const t7 = () => u.champ(p, 'profondeur', 7);
  for (const d of [0, 20, 40, 60, 80, 100, 150]) await jouer(`T = 7, Reinitialiser, relance a ${d} ms`, t7, () => u.minutage(p, [[0, '#reinit'], [d, '#go']]));
  for (const d of [0, 40, 80, 120, 160, 200, 300]) await jouer(`import de 10 annees (T de 8 a 10), relance a ${d} ms`, async () => { await p.click('#reinit'); }, async () => { await p.setInputFiles('#fichier_import', csv); await p.waitForTimeout(d); await p.evaluate(() => $('#go').click()); });
  await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

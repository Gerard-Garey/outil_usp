// Graphiques et tables : memes donnees tracees et memes tables avant et apres. Usage : jouer.sh <etiq> <copie> graphiques.js <port>
const u = require('./commun.js'); const crypto = require('crypto'); const md5 = s => crypto.createHash('md5').update(s).digest('hex').slice(0, 10);
(async () => {
  const { nav, p } = await u.ouvrir({ l: 1366, h: 900 }); await u.base(p, 99); let version = null;
  for (const m of ['premium', 'reserve2']) {
    await u.methode(p, m); await u.calme(p); await u.calculer(p); await u.onglet(p, 'Graphiques'); await u.pause(1000);
    const noms = await p.evaluate(() => [...document.querySelectorAll('#onglets_graphiques ul.nav-tabs a')].map(a => a.innerText.trim()));
    for (const n of noms) {
      await p.locator('#onglets_graphiques ul.nav-tabs a', { hasText: n }).first().click(); await u.calme(p); await u.pause(1500);
      const g = await p.evaluate(() => [...document.querySelectorAll('#onglets_graphiques .js-plotly-plot')].filter(e => e.offsetHeight > 0).map(e => ({ id: e.id, d: JSON.stringify(e.data.map(t => { const { uid, ...r } = t; return r; })), v: window.Plotly && Plotly.version })));
      g.forEach(x => { version = x.v; console.log(`${m} | ${n} | ${x.id} | ${md5(x.d)}`); });
    }
    for (const [o, sel] of [['Tests statistiques', '#tests_par_hypothese'], ['Calibration', '.tab-pane.active']]) { await u.onglet(p, o); console.log(`${m} | ${o} | ${md5(await p.evaluate(s => [...document.querySelectorAll(s)].filter(e => e.offsetHeight > 0).map(e => [...e.querySelectorAll('table')].map(t => t.innerText).join('')).join(''), sel))}`); }
    await u.onglet(p, 'Donnees');
  }
  console.log('plotly.js', version, '; erreurs JavaScript :', p.erreurs.length, p.erreurs.slice(0, 2)); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

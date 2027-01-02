// Trois methodes : verdicts et p de l'ecran contre le CSV exporte, calibration, noms de fichiers, textes d'aide, captures des graphiques.
const C = require('./commun.js'); const { ouvrir, texte, champ, radio, methode, calme, calculer, notifs, pause, onglet, journal } = C; const fs = require('fs');
const CAP = process.env.CAP, S = process.env.SORTIES, DON = process.env.DON, L = +(process.env.LARG || 1366);
function csv(t) { const r = []; let l = [], c = '', q = false; for (let i = 0; i < t.length; i++) { const x = t[i]; if (q) { if (x === '"') { if (t[i + 1] === '"') { c += '"'; i++; } else q = false; } else c += x; } else if (x === '"') q = true; else if (x === ',') { l.push(c); c = ''; } else if (x === '\n') { l.push(c); r.push(l); l = []; c = ''; } else c += x; } const h = r.shift(); return r.map(v => Object.fromEntries(h.map((k, i) => [k, v[i]]))); }
const telecharger = async (p, id, dir) => { const [d] = await Promise.all([p.waitForEvent('download', { timeout: 180000 }), p.click('#' + id)]); const f = `${S}/${dir}_${d.suggestedFilename()}`; await d.saveAs(f); return [d.suggestedFilename(), f]; };
const deborde = p => p.evaluate(() => { const r = []; document.querySelectorAll('.js-plotly-plot').forEach(g => { const b = g.getBoundingClientRect(); if (!b.width) return;
  g.querySelectorAll('.gtitle, .xtitle, .ytitle, .legend, .annotation, .g-xtitle, .g-ytitle').forEach(e => { const c = e.getBoundingClientRect(); if (!c.width) return; if (c.left < b.left - 1 || c.right > b.right + 1 || c.top < b.top - 1 || c.bottom > b.bottom + 1) r.push(`${g.id} ${e.getAttribute('class')} [${Math.round(c.left - b.left)},${Math.round(c.right - b.right)},${Math.round(c.top - b.top)},${Math.round(c.bottom - b.bottom)}]`); }); }); return { deb: r, page: document.documentElement.scrollWidth - innerWidth }; });
(async () => {
  const { nav, p } = await ouvrir({ l: L, h: 900 });
  await champ(p, 'date_reference', '2026-12-31'); await champ(p, 'B', 499);
  const cas = [['premium', null], ['reserve1', 'donnees_ln_interieur.csv'], ['reserve2', null], ['trapeze', 'triangle_mw_trapeze.csv']];
  for (const [nom, fich] of cas) {
    const m = nom === 'trapeze' ? 'reserve2' : nom; await methode(p, m); await pause(500); await calme(p);
    if (m === 'premium') await radio(p, 'nature_donnees', 'brutes'); 
    await onglet(p, 'Donnees'); if (fich) { await p.setInputFiles('#fichier_import', `${DON}/${fich}`); await pause(700); await calme(p); }
    console.log(`\n== ${nom} | aide : ${await texte(p, 'aide_donnees')}`);
    await p.screenshot({ path: `${CAP}/par${L}_${nom}_donnees.png`, fullPage: true });
    await calculer(p); console.log('etat :', await texte(p, 'etat'), '| refus :', await texte(p, 'bandeau_refus'), '| avert :', (await texte(p, 'bandeau_avertissements')).slice(0, 100));
    await onglet(p, 'Tests statistiques'); await onglet(p, 'Personnalisation'); await p.click('#sel_tout'); await calme(p); await onglet(p, 'Resultats');
    await radio(p, 'vue_tests', 'detail'); await calme(p);
    const T = await p.evaluate(() => [...document.querySelectorAll('#tests_par_hypothese table')].flatMap(t => { const h = [...t.querySelectorAll('th')].map(x => x.innerText.trim()); return [...t.querySelectorAll('tbody tr')].map(r => Object.fromEntries([...r.children].map((c, i) => [h[i], c.textContent.replace(/\s+/g, ' ').trim()]))); }));
    await p.screenshot({ path: `${CAP}/par${L}_${nom}_tests.png` });
    await radio(p, 'vue_tests', 'synth'); await calme(p); await p.screenshot({ path: `${CAP}/par${L}_${nom}_synth.png`, fullPage: true });
    await onglet(p, 'Descriptif et journal'); console.log('journal :\n' + await p.evaluate(() => document.getElementById('tab_meta').innerText));
    const [n1, f1] = await telecharger(p, 'dl_tests', nom), [n2, f2] = await telecharger(p, 'dl_calib', nom); console.log('fichiers :', n1, n2);
    const X = csv(fs.readFileSync(f1, 'utf8')); let ec = 0; const fmt = v => v === 'NA' ? null : +v;
    const lu = s => s === '–' ? null : +s.replace(',', '.');
    const ordre = X.slice();  // appariement par nom de test
    for (const x of X) { const t = T.filter(r => r.Test.startsWith(x.test) ); const ok = t.some(r => r.Verdict === x.verdict && [['p retenue', 'p_retenue'], ['p exacte', 'p_exacte'], ['p asympt.', 'p_asymptotique'], ['p Monte-Carlo', 'p_monte_carlo']].every(([a, b]) => { const u = lu(r[a]), w = fmt(x[b]); return (u === null) === (w === null) && (u === null || Math.abs(u - w) <= Math.max(5.1e-5, 0)); }) && (r.Sens === '–' ? 'NA' : r.Sens) === x.sens_du_test);
      if (!ok) { ec++; console.log('ECART', x.test, x.verdict, x.p_retenue, JSON.stringify(t.map(r => [r.Verdict, r['p retenue'], r.Sens]))); } }
    console.log(`tests : ecran ${T.length}, CSV ${X.length}, ecarts ${ec}`);
    await onglet(p, 'Calibration'); await p.screenshot({ path: `${CAP}/par${L}_${nom}_calib.png`, fullPage: true });
    const cal = csv(fs.readFileSync(f2, 'utf8')), ecal = await p.evaluate(() => [...document.querySelectorAll('#tab_calibration tbody tr')].map(r => [...r.children].map(c => c.textContent.trim())));
    console.log('calibration : ecarts', cal.filter((c, i) => c.etape.trim() !== ecal[i][0] || (c.valeur !== 'NA' && Math.abs(+c.valeur - +ecal[i][1].replace(',', '.')) > 5.1e-6)).length, '/', cal.length, '|', await texte(p, 'bloc_final'), '|', await texte(p, 'tab_candidats'), '|', await texte(p, 'titre_calibration'));
    await onglet(p, 'Graphiques'); const og = await p.evaluate(() => [...document.querySelectorAll('#onglets_graphiques ul.nav-tabs a')].map(a => a.innerText));
    for (let i = 0; i < og.length; i++) { await p.locator('#onglets_graphiques ul.nav-tabs a').nth(i).click(); await pause(1500); await calme(p); await pause(600); const d = await deborde(p); console.log('graph', og[i], JSON.stringify(d)); await p.screenshot({ path: `${CAP}/par${L}_${nom}_g${i}.png`, fullPage: true }); }
    const err = await p.evaluate(() => [...document.querySelectorAll('.shiny-output-error')].map(e => e.id + ':' + e.innerText)); console.log('sorties en erreur :', JSON.stringify(err), '| notifs', JSON.stringify(await notifs(p)));
  }
  console.log('erreurs page', p.erreurs); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

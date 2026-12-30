// #724 : personnalisation des tests, puis rapport fige apres une selection modifiee.
// Usage : jouer.sh <etiq> <copie> s724.js <port> <dossier tests/donnees>
// La partie "rapport" n'a de sens que sans bouton de base (apres #724) : elle est sautee sinon.
const u = require('./commun.js'); const fs = require('fs');
(async () => {
  const { nav, p } = await u.ouvrir({ l: 1366, h: 900 });
  await u.base(p, 99); await u.calculer(p);
  await u.onglet(p, 'Tests statistiques'); await u.onglet(p, 'Personnalisation'); await u.pause(1500);
  const cases = () => p.evaluate(() => $('input[id^=g_test_]').map((i, e) => e.checked ? 1 : 0).get().join(''));
  const suite = async (dt, duree) => {
    await p.click('#sel_defaut'); await u.calme(p); await u.pause(800); const av = await cases();
    const m = await p.evaluate(([dt, duree]) => new Promise(r => { let n = 0, d = null; const t0 = performance.now(), c = () => $('input[id^=g_test_]');
      const o = new MutationObserver(() => { n++; d = Math.round(performance.now() - t0); }); o.observe(document.getElementById('panneau_personnalisation'), { childList: true });
      c()[0].click(); setTimeout(() => c()[1].click(), dt); setTimeout(() => { o.disconnect(); r({ n, d }); }, duree); }), [dt, duree]);
    const ap = await cases(); await u.onglet(p, 'Resultats'); const lignes = await p.evaluate(() => $('#tests_par_hypothese tbody tr').length); await u.onglet(p, 'Personnalisation');
    const att = av.replace(/^../, s => [...s].map(x => 1 - x).join(''));
    console.log(`| deux clics a ${dt} ms, releve ${duree / 1000} s | dessins du panneau : ${m.n}${m.d ? `, dernier a ${m.d} ms` : ''} | cases ${ap === att ? 'conformes' : `NON CONFORMES (${ap.slice(0, 4)}, attendu ${att.slice(0, 4)})`} | ${[...av].filter(x => x === '1').length} cochees au depart, ${[...ap].filter(x => x === '1').length} a la fin, ${lignes} lignes affichees |`);
  };
  for (const dt of [0, 60, 300, 500]) await suite(dt, 12000);
  const lire = async () => { const c = await cases(); await u.onglet(p, 'Resultats'); const n = await p.evaluate(() => $('#tests_par_hypothese tbody tr').length); await u.onglet(p, 'Personnalisation'); return `${[...c].filter(x => x === '1').length} cochees sur ${c.length}, ${n} lignes affichees`; };
  console.log('boutons de base (radio) :', await p.evaluate(() => $('input[type=radio][name^=b_test]').length));
  for (const [id, n] of [['sel_defaut', 'Retablir'], ['sel_tout', 'Tout conserver'], ['sel_rien', 'Tout retirer']]) { await p.click('#' + id); await u.calme(p); await u.pause(800); console.log(`${n} : ${await lire()}`); }
  console.log('aide :', await p.evaluate(() => $('#sel_defaut').closest('.bloc').find('.help-block').first().text().replace(/\s+/g, ' ').trim()));
  await p.click('#sel_defaut'); await u.calme(p); await p.screenshot({ path: `${u.SORTIES}/s724-${u.ETIQ}.png` });
  // Delta estime interieur (reserve no 1) : les lignes sur ratios bruts portent un verdict.
  const interieur = async () => { await u.onglet(p, 'Donnees'); await u.methode(p, 'reserve1'); await u.calme(p); await p.setInputFiles('#fichier_import', process.argv[2] + '/donnees_ln_interieur.csv'); await u.calme(p); await u.calculer(p);
    await u.onglet(p, 'Tests statistiques'); await u.onglet(p, 'Personnalisation'); await p.click('#sel_tout'); await u.calme(p); await u.pause(800); console.log('reserve1, delta interieur, Tout conserver :', await lire()); await u.onglet(p, 'Resultats');
    console.log('  lignes sur ratios bruts :', (await p.evaluate(() => $('#tests_par_hypothese tbody tr').get().map(r => r.innerText.replace(/\s+/g, ' ')).filter(t => /ratios bruts/.test(t)).map(t => (t.match(/OK|ALERTE|ECHEC|INFO/) || ['?'])[0]))).join(', ') || 'aucune'); };
  if (await p.evaluate(() => $('input[type=radio][name^=b_test]').length)) { await interieur(); await nav.close(); return; }
  // Selection modifiee : premiere ligne sur ratios bruts cochee, son homologue sur z decochee ; relance ; rapport.
  const lib = await p.evaluate(() => { const l = $('#panneau_personnalisation .row').get().map(r => ({ id: $(r).find('input[type=checkbox]').attr('id'), t: r.innerText.replace(/\s+/g, ' ').trim() }));
    const r = l.findIndex(x => /ratios$/.test(x.t)); const z = r < 0 ? 0 : l.findIndex(x => x.t.split(' ')[0] === l[r].t.split(' ')[0] && !/ratios$/.test(x.t));
    if (r >= 0) document.getElementById(l[r].id).click(); document.getElementById(l[z].id).click(); return { coche: r < 0 ? null : l[r].t, decoche: l[z].t }; });
  await u.calme(p); console.log('selection modifiee :', JSON.stringify(lib), await lire());
  await u.calculer(p); await u.pause(800); console.log('apres une nouvelle relance :', await lire());
  await u.onglet(p, 'Resultats'); const ecran = await p.evaluate(() => $('#tests_par_hypothese tbody tr').get().map(r => r.cells[0].innerText.replace(/\s+/g, ' ').trim()));
  await u.onglet(p, 'Donnees'); await u.onglet(p, 'Descriptif').catch(() => {}); 
  const oter = await p.evaluate(() => { const c = document.getElementById('rapport_interactif'); return c && c.checked; }); if (oter) await p.uncheck('#rapport_interactif'); await u.calme(p);
  const [d] = await Promise.all([p.waitForEvent('download', { timeout: 120000 }), p.click('#dl_rapport')]);
  const f = `${u.SORTIES}/rapport-${u.ETIQ}.html`; await d.saveAs(f); console.log('rapport :', d.suggestedFilename(), fs.statSync(f).size, 'octets');
  const q = await nav.newPage(); await q.goto('file://' + f);
  const t = await q.evaluate(() => [...document.querySelectorAll('table')].map(t => ({ titre: (() => { let e = t; while (e && !/^H[1-4]$/.test(e.tagName)) e = e.previousElementSibling || e.parentElement; return e ? e.innerText : ''; })(), n: t.querySelectorAll('tbody tr').length, l: [...t.querySelectorAll('tbody tr')].map(r => r.innerText.replace(/\s+/g, ' ').trim()) })));
  fs.writeFileSync(`${u.SORTIES}/rapport-${u.ETIQ}-tables.json`, JSON.stringify({ ecran, t }, null, 1));
  console.log('ecran :', ecran.length, 'lignes ; tables du rapport :', t.map(x => `${x.titre.slice(0, 40)} (${x.n})`).join(' ; '));
  console.log('annexe, lignes des deux tests :', t.filter(x => /exclu/i.test(x.titre)).flatMap(x => x.l).filter(l => l.includes(lib.decoche.split(' ')[0])).join(' // '));
  await interieur();
  console.log('erreurs JavaScript :', p.erreurs.length, p.erreurs.slice(0, 2)); await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

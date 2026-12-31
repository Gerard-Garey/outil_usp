// Parcours d'une methode a une largeur : parcours.js <methode> <largeur> <fichier a importer | -> <B>
const u = require('./commun.js'); const fs = require('fs'); const S = process.env.SORTIES;
const [M, L, F, B] = [process.argv[2], +process.argv[3], process.argv[4], process.argv[5] || 999];
const nom = `${M}${F && F !== '-' ? '-' + require('path').basename(F, '.csv') : ''}-${L}`;
const cap = (p, s, full = true) => p.screenshot({ path: `${S}/${nom}-${s}.png`, fullPage: full });
const debord = p => p.evaluate(() => {
  const vis = e => e.offsetParent !== null; const out = [];
  const defile = e => { for (let a = e; a && a !== document.body; a = a.parentElement) { const o = getComputedStyle(a).overflowX; if (/auto|scroll/.test(o) && a.scrollWidth > a.clientWidth + 1) return a; } return null; };
  const W = innerWidth;
  document.querySelectorAll('td,th,h4,p,li,div,span,label').forEach(e => { if (!vis(e)) return; const r = e.getBoundingClientRect(); if (!r.width) return;
    if (r.right > W + 1 && !defile(e)) out.push('hors ecran ' + e.tagName + '.' + e.className + ' ' + (e.innerText || '').slice(0, 50));
    const cs = getComputedStyle(e); if (/hidden|clip/.test(cs.overflowX) && e.scrollWidth > e.clientWidth + 1 && !e.closest('.js-plotly-plot,.plotly') ) out.push('tronque ' + e.tagName + '.' + e.className + ' ' + (e.innerText || '').slice(0, 50)); });
  return { page: document.documentElement.scrollWidth, ecran: W, cas: [...new Set(out)].slice(0, 12) }; });
const lignes = p => p.evaluate(() => [...document.querySelectorAll('#tests_par_hypothese .bloc')].filter(b => b.querySelector('.entete-carte')).map(b => ({ titre: b.querySelector('h4').innerText, entete: b.querySelector('.entete-carte').innerText,
  colonnes: [...b.querySelectorAll('thead th, table tr:first-child th')].map(t => t.innerText.trim()),
  lignes: [...b.querySelectorAll('tbody tr')].map(t => [...t.querySelectorAll('td')].map(d => d.textContent.trim())) })));
const texteTrouve = (p, m) => p.evaluate(m => { const w = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT); const r = []; while (w.nextNode()) if (w.currentNode.data.includes(m)) { const e = w.currentNode.parentElement; r.push([!!e.offsetParent, w.currentNode.data.trim().slice(0, 420)]); } return r; }, m);
const empr = f => { const h = fs.readFileSync(f, 'utf8'); return ['Données du calcul', 'Résultat du moteur', 'Code du moteur (R/engine.R)', 'Chargeur du moteur (R/charger_moteur.R)'].map(t => { const i = h.lastIndexOf(t + '</td>'); return (h.slice(i, i + 400).match(/<code>([0-9a-f]{32})<\/code>/) || [])[1]; }); };
(async () => {
  const { nav, p } = await u.ouvrir({ l: L, h: 900 }); p.console = []; p.reseau = [];
  p.on('console', m => { if (/error|warning/.test(m.type())) p.console.push(m.type() + ' ' + m.text().slice(0, 200)); });
  p.on('requestfailed', r => p.reseau.push(r.url())); p.on('response', r => { if (r.status() >= 400) p.reseau.push(r.status() + ' ' + r.url()); });
  await u.base(p, B); if (M !== 'premium') { await u.methode(p, M); await u.calme(p); }
  if (F && F !== '-') { await p.setInputFiles('#fichier_import', F); await u.calme(p); console.log('import', await u.texte(p, 'import_statut')); }
  const n0 = u.journal().length; await u.pause(1000); await u.calculer(p); console.log('journal', u.journal().slice(n0).join('\n  '));
  console.log('ETAT', await u.texte(p, 'etat')); console.log('REFUS', await u.texte(p, 'bandeau_refus'));
  const rapport = async (k, inter = true) => { await u.onglet(p, 'Descriptif et journal'); if (!inter) await p.uncheck('#rapport_interactif');
    const [d] = await Promise.all([p.waitForEvent('download', { timeout: 200000 }), p.click('#dl_rapport')]); const f = `${S}/${nom}-rapport${k}.html`; await d.saveAs(f); await u.calme(p); console.log('rapport', k, d.suggestedFilename(), fs.statSync(f).size, JSON.stringify(empr(f))); };
  await u.onglet(p, 'Donnees'); console.log('CONTROLES', (await u.texte(p, 'tab_controles')).slice(0, 2500)); console.log('debord Donnees', JSON.stringify(await debord(p))); await cap(p, 'donnees');
  await rapport(1);                                  // avant tout affichage d'un graphique
  await u.onglet(p, 'Graphiques'); console.log('plotly.js', await p.evaluate(() => window.Plotly && Plotly.version));
  const sous = await p.locator('#onglets_graphiques ul.nav-tabs a').allInnerTexts();
  for (const s of sous) { await p.locator('#onglets_graphiques ul.nav-tabs a').filter({ hasText: s }).first().click(); await u.calme(p); await u.pause(1500);
    const g = await p.evaluate(() => ({ g: [...document.querySelectorAll('#onglets_graphiques .js-plotly-plot')].filter(e => e.offsetParent).map(e => { const t = e.querySelector('.gtitle'); const a = t && t.getBoundingClientRect(), b = e.getBoundingClientRect(); return [(t ? t.textContent : '(sans titre)').slice(0, 70), e.querySelectorAll('.main-svg').length > 0, a ? a.left < b.left - 1 || a.right > b.right + 1 : null]; }), err: [...document.querySelectorAll('.shiny-output-error')].filter(e => e.offsetParent).map(e => e.innerText) }));
    console.log('GRAPH', s, JSON.stringify(g), 'debord', JSON.stringify((await debord(p)).cas)); await cap(p, 'g-' + s.replace(/[^\w]+/g, '_').slice(0, 14)); }
  await rapport(2);                                  // apres consultation des graphiques
  await u.onglet(p, 'Tests statistiques'); await u.onglet(p, 'Personnalisation');
  const pers = await u.texte(p, 'panneau_personnalisation'); console.log('PERSO H4', (pers.match(/H4.{0,200}/) || [''])[0]); console.log('debord perso', JSON.stringify(await debord(p)));
  await p.click('#sel_tout'); await u.calme(p); await u.onglet(p, 'Resultats'); await u.pause(1000);
  const syn = await lignes(p); console.log('GROUPES', JSON.stringify(syn.map(b => [b.titre, b.entete.replace(/\s+/g, ' ').slice(0, 330), b.lignes.length]))); console.log('debord synthese', JSON.stringify(await debord(p))); await cap(p, 'synthese');
  await u.radio(p, 'vue_tests', 'detail'); await u.calme(p); await u.pause(800); const det = await lignes(p); console.log('debord detail', JSON.stringify(await debord(p))); await cap(p, 'detail');
  fs.writeFileSync(`${S}/${nom}-tests.json`, JSON.stringify({ syn, det }));
  for (const m of ['independance (lecture', 'Un ECHEC ou une ALERTE signale une cellule aberrante', 'pi_t constant : r_t i.i.d.', 'constante detectee seulement si', 'peut signaler une rupture']) console.log('TEXTE', m, JSON.stringify(await texteTrouve(p, m)));
  const cible = p.locator('#tests_par_hypothese tr', { hasText: M === 'reserve2' ? 'plus petit' : 'Nullite' });
  const cel = p.locator('#tests_par_hypothese tr', { hasText: M === 'reserve2' ? 'cellule (i =' : 'constante detectee seulement' }).first();
  if (await cel.count()) { const dt = cel.locator('details'); for (let i = 0; i < await dt.count(); i++) await dt.nth(i).evaluate(e => e.open = true); await cel.scrollIntoViewIfNeeded(); await cel.locator('td').nth(17).scrollIntoViewIfNeeded().catch(() => {}); await p.waitForTimeout(400); await p.screenshot({ path: `${S}/${nom}-ligne.png` }); }
  await u.onglet(p, 'Calibration'); await u.pause(1500); console.log('CALIB', (await p.evaluate(() => { const t = document.querySelector('.tab-pane.active #bloc_final'); return t.closest('.tab-pane').innerText.replace(/\s+/g, ' '); })).slice(0, 3500)); console.log('debord calib', JSON.stringify(await debord(p))); await cap(p, 'calibration');
  await u.calculer(p); console.log('second calcul', u.journal().slice(-1)[0]); await rapport(3); await rapport(4, false);
  console.log('ERREURS page', JSON.stringify(p.erreurs), 'console', JSON.stringify([...new Set(p.console)]), 'reseau', JSON.stringify([...new Set(p.reseau)]));
  await nav.close(); })().catch(e => { console.error('ECHEC', e); process.exit(1); });

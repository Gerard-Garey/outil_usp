// Outils communs des scenarios (lances par jouer.sh, qui fixe URL, JOURNAL, SORTIES, ETIQ).
const { chromium } = require('playwright');
const fs = require('fs');
const { URL: ADR, JOURNAL, SORTIES, ETIQ, PLOTLYJS } = process.env;
const pause = ms => new Promise(r => setTimeout(r, ms));
const journal = () => fs.readFileSync(JOURNAL, 'utf8').split('\n').filter(l => /^(DEBUT|FIN)\|/.test(l));

// Etat visible du panneau et de la grille ; execute dans la page.
const LIRE = () => {
  const val = s => [...document.querySelectorAll(s)].filter(e => /_\d+$/.test(e.id)).map(e => e.value === '' ? '(vide)' : e.value);
  const x = val('input[id^=x_]'), y = val('input[id^=y_]');
  const seg = document.querySelector('#choix_segment .selectize-input .item');
  const an = document.querySelector('input[name=annexe]:checked');
  const lib = document.querySelector('#choix_segment label');   // "Segment (annexe II)" : annexe de la liste montree
  return { methode: document.getElementById('methode').value, annexe: an && an.value,
           segment: seg ? seg.innerText.split(' - ')[0].trim() : '(vide)',
           liste: lib ? (lib.innerText.match(/annexe (\w+)/) || [])[1] : null, x, y,
           triangle: document.querySelectorAll('input[id^=c_]').length,
           occupe: document.documentElement.classList.contains('shiny-busy') };
};
async function ouvrir(o = {}) {
  const nav = await chromium.launch();
  const ctx = await nav.newContext({ viewport: { width: o.l || 1366, height: o.h || 900 }, acceptDownloads: true });
  const p = await ctx.newPage(); p.erreurs = [];
  p.on('pageerror', e => p.erreurs.push(String(e).slice(0, 200)));
  if (PLOTLYJS) await p.route('**/plotly-latest.min.js', r => r.fulfill({ path: PLOTLYJS, contentType: 'application/javascript' }));
  // Releve de l'ecran a l'instant de chaque clic sur "Relancer les calculs", avant Shiny ;
  // releve de toutes les notifications affichees.
  await p.addInitScript(lire => {
    window.lire = eval('(' + lire + ')'); window.clics = []; window.notifs = [];
    document.addEventListener('click', e => { if (e.target.closest && e.target.closest('#go')) window.clics.push(window.lire()); }, true);
    new MutationObserver(ms => ms.forEach(m => m.addedNodes.forEach(n => {
      if (n.nodeType === 1 && n.classList.contains('shiny-notification')) window.notifs.push(n);
    }))).observe(document, { childList: true, subtree: true });
  }, LIRE.toString());
  await p.goto(ADR);
  await p.waitForFunction(() => window.Shiny && Shiny.shinyapp && Shiny.shinyapp.isConnected(), null, { timeout: 120000 });
  await p.waitForSelector('#x_1', { state: 'attached' }); await calme(p);
  return { nav, p };
}
// Serveur au repos : plus de calcul ouvert au journal ni de page occupee, deux fois de suite.
async function calme(p, max = 400000) {
  const t = Date.now(); let ok = 0;
  while (ok < 4) {
    await pause(300);
    const libre = journal().length % 2 === 0 && !(await p.evaluate(() => document.documentElement.classList.contains('shiny-busy')));
    ok = libre ? ok + 1 : 0;
    if (Date.now() - t > max) throw new Error('serveur jamais au repos');
  }
}
const texte = (p, id) => p.evaluate(i => ((document.getElementById(i) || {}).innerText || '').replace(/\s+/g, ' ').trim(), id);
const radio = async (p, n, v) => { await p.check(`input[name="${n}"][value="${v}"]`); };
const champ = async (p, id, v) => { await p.fill('#' + id, String(v)); await p.press('#' + id, 'Tab'); };
// Segment par numero, quelle que soit la forme des valeurs ("3" ou "II-3").
const segment = (p, num) => p.evaluate(n => { const s = document.getElementById('segment').selectize;
  s.setValue(Object.keys(s.options).find(k => k === n || k.endsWith('-' + n))); }, String(num));
const methode = (p, m) => p.evaluate(v => document.getElementById('methode').selectize.setValue(v), m);
const onglet = async (p, nom) => { await p.locator('ul.nav-tabs a', { hasText: nom }).filter({ visible: true }).first().click(); await pause(500); await calme(p); };
const base = async (p, B) => { await champ(p, 'date_reference', '2026-12-31'); await champ(p, 'B', B); await radio(p, 'nature_donnees', 'brutes'); await calme(p); };
const calculer = async p => { await p.click('#go'); await calme(p); };
const seg = e => e.annexe === e.liste ? `${e.annexe}-${e.segment}` : `perimetre ${e.annexe}, liste de ${e.liste} sur ${e.segment}`;
const dit = e => e.triangle ? `${e.methode}, ${seg(e)}, triangle (${e.triangle} champs)`
  : `${e.methode}, ${seg(e)}, ${e.x.length} lignes, derniere ${e.x.slice(-1)} / ${e.y.slice(-1)}`;
// Appels du moteur depuis la ligne n0 du journal : chaque appel avec son issue.
const appels = n0 => { const l = journal().slice(n0), r = []; let c = null;
  for (const s of l) { const f = s.split('|');
    if (f[0] === 'DEBUT') { const d = f[5].split(' '); c = { methode: f[2].slice(8), annexe: f[3].slice(7), segment: f[4].slice(8), n: f[5],
        x: d[1] && d[1].startsWith('x=') ? d[1].slice(2).split(',') : null, y: d[2] ? d[2].slice(2).split(',') : null, t0: f[1] }; r.push(c); }
    else Object.assign(c, { t1: f[1], issue: f[3] === undefined ? '' : f.slice(3).join('|') }); }
  return r; };
const num = a => (a || []).map(v => v === '(vide)' || v === 'NA' ? 'NA' : String(Number(v))).join(',');
// L'appel porte-t-il ce que montre l'ecran e ?
const fidele = (a, e) => a.methode === e.methode && a.annexe === e.annexe && e.annexe === e.liste && a.segment === e.segment &&
  (e.triangle > 0 ? a.x === null : num(a.x) === num(e.x) && num(a.y) === num(e.y));
// Une ligne du releve : scenario | ecran au clic | recu par run_engine() | rendu | ecran final | constat.
async function ligne(p, nom, n0, k0, i0 = 0) {
  await calme(p);
  const cl = (await p.evaluate(() => window.clics)).slice(k0), fin = await p.evaluate(() => window.lire());
  const ap = appels(n0).slice(i0), a = ap[ap.length - 1], e = cl[cl.length - 1];
  const etat = await texte(p, 'etat'), perime = await texte(p, 'bandeau_perime'), refus = await texte(p, 'bandeau_refus');
  const sig = (etat.match(/sigma_USP = ([\d,]+)/) || [])[1];
  const recu = a ? `${a.methode}, ${a.annexe}-${a.segment}` + (a.x ? `, ${a.x.length} lignes, derniere ${a.x.slice(-1)} / ${a.y.slice(-1)}` : ', triangle') : 'moteur non appele';
  const rendu = sig ? `sigma_USP = ${sig}` + (perime ? ` + signal (${(perime.match(/\(([^)]*)\)/) || [])[1]})` : '') : `REFUS : ${refus.slice(0, 95)}`;
  const juste = !a ? 'refus, rien de faux' : !sig ? 'refus du moteur' : fidele(a, e) ? (fidele(a, fin) ? 'fidele' : 'fidele au clic, ecran final different') :
    fidele(a, fin) ? 'FAUX au clic, conforme a l\'ecran final' : 'FAUX';
  const L = `| ${nom} | ${dit(e)} | ${recu} | ${rendu} | ${dit(fin)} | ${juste} |`;
  console.log(L); return { a, e, fin, sig, refus, etat, juste };
}
const compte = async p => ({ n: journal().length, k: await p.evaluate(() => window.clics.length) });
const notifs = (p, vider = true) => p.evaluate(v => { const r = window.notifs.map(n => n.innerText.replace(/\s+/g, ' ').replace('×', '').trim()); if (v) window.notifs = []; return r; }, vider);
// Actions dans la page, a des instants fixes (ms) : [[0,'#ajouter_annee'],[50,'#go']] ;
// '@reserve2' change la methode, '=XIV' le perimetre.
const minutage = (p, l) => p.evaluate(l => new Promise(r => {
  const fin = Math.max(...l.map(a => a[0]));
  const agir = c => c[0] === '@' ? document.getElementById('methode').selectize.setValue(c.slice(1))
    : c[0] === '=' ? document.querySelector(`input[name=annexe][value=${c.slice(1)}]`).click() : document.querySelector(c).click();
  l.forEach(([t, c]) => t === 0 ? agir(c) : setTimeout(() => agir(c), t)); setTimeout(r, fin + 5);
}), l);
module.exports = { ligne, compte, notifs, minutage, ouvrir, calme, pause, journal, texte, radio, champ, segment, methode, onglet, base, calculer, dit, appels, fidele, SORTIES, ETIQ };

// Liste des segments, bandeau et bloc Etat aux trois largeurs. Usage : jouer.sh <etiq> <copie> largeurs.js <port>
const u = require('./commun.js');
(async () => {
  const { nav, p } = await u.ouvrir({ l: 1280, h: 900 }); await u.base(p, 99); await u.segment(p, 4); await u.calme(p); await u.calculer(p); await u.radio(p, 'annexe', 'XIV'); await u.calme(p);
  for (const l of [1280, 1366, 1920]) for (const a of ['II', 'XIV']) {
    await p.setViewportSize({ width: l, height: 900 }); await u.radio(p, 'annexe', a); await u.calme(p); await u.pause(500);
    const long = await p.evaluate(() => { const s = document.getElementById('segment').selectize; let m = ['', '']; Object.values(s.options).forEach(o => { if (o.label.length > m[1].length) m = [o.value, o.label]; }); s.setValue(m[0]); return m; });
    await u.calme(p); await p.evaluate(() => document.getElementById('segment').selectize.open()); await u.pause(400);
    const r = await p.evaluate(() => { const deb = e => e.scrollWidth > e.clientWidth + 1, h = e => Math.round(e.getBoundingClientRect().height);
      const it = document.querySelector('#choix_segment .selectize-input'), d = document.querySelector('.selectize-dropdown.single:not([style*="display: none"])') || document.querySelector('#choix_segment .selectize-dropdown'), b = document.querySelector('#bandeau_perime .avert'), e = document.querySelector('#etat');
      return { panneau: Math.round(document.getElementById('choix_segment').clientWidth), champ: { h: h(it), deborde: deb(it), texte: it.innerText.trim().slice(0, 200) }, liste: d && { h: h(d), deborde: deb(d), options: d.querySelectorAll('.option').length, max: Math.max(...[...d.querySelectorAll('.option')].map(h)), coupees: [...d.querySelectorAll('.option')].filter(deb).length },
        bandeau: b && { l: Math.round(b.getBoundingClientRect().width), h: h(b), deborde: deb(b), texte: b.innerText }, etat: { deborde: deb(e), h: h(e) }, page: document.documentElement.scrollWidth > window.innerWidth }; });
    console.log(l, a, `plus long libelle : ${long[1].length} caracteres`, JSON.stringify(r));
    await p.locator('#choix_segment').scrollIntoViewIfNeeded(); await p.screenshot({ path: `${u.SORTIES}/largeur-${l}-${a}-${u.ETIQ}.png`, clip: undefined });
    await p.evaluate(() => { document.getElementById('segment').selectize.close(); window.scrollTo(0, 0); });
    if (a === 'XIV') await p.screenshot({ path: `${u.SORTIES}/bandeau-${l}-${u.ETIQ}.png` });
  }
  await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

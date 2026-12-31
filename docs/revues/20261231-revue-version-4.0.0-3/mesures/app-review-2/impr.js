// impr.js <html> <sortie sans extension> [rep] [delai ms avant impression ; "0" = aussitot au load]
// Imprime en PDF A4 portrait (page.pdf), releve beforeprint, l'etat de la surface
// a l'impression, et l'ecran avant / apres.
const { chromium } = require('playwright'); const fs = require('fs'); const { execSync } = require('child_process');
(async () => {
  const [f, out, rep = '1', delai = '4000'] = process.argv.slice(2);
  const nav = await chromium.launch();
  for (let k = 1; k <= +rep; k++) {
    const p = await (await nav.newContext({ viewport: { width: +(process.env.LARGEUR || 1280), height: 900 } })).newPage();
    const err = []; p.on('pageerror', e => err.push(String(e).slice(0, 120)));
    await p.addInitScript(() => {
      window.__bp = 0; window.__ap = 0; window.__gl = [];
      document.addEventListener('DOMContentLoaded', () => {
        window.addEventListener('beforeprint', () => { window.__bp++; window.__gl = [...document.querySelectorAll('.js-plotly-plot')].filter(g => g.querySelector('.gl-container canvas')).map(g => { const b = g.querySelector('.impr-gl'); return b ? (b.querySelector('img') ? 'image' : 'mention') : 'rien'; }); });
        window.addEventListener('afterprint', () => window.__ap++);
      });
    });
    await p.goto('file://' + f, { waitUntil: delai === '0' ? 'domcontentloaded' : 'load' });
    if (+delai) await p.waitForTimeout(+delai);
    // Ecran : haut des graphiques de la surface, avant et apres impression.
    const releve = () => p.evaluate(() => ({ plots: [...document.querySelectorAll('.js-plotly-plot')].map(g => [g.offsetWidth, g.offsetHeight, g.getAttribute('data-impression'), g.getAttribute('data-impr-gl'), g.querySelectorAll('.impr-gl').length, g.querySelectorAll('svg.main-svg[viewBox]').length].join('/')), h: document.body.scrollHeight }));
    const e0 = +delai ? await releve() : null;
    const s0 = +delai ? await p.screenshot({ fullPage: true }) : null;
    await p.pdf({ path: `${out}_${k}.pdf`, format: 'A4' });
    const bp = await p.evaluate(() => [window.__bp, window.__ap, window.__gl, window.Plotly ? Plotly.version : null]);
    let ecran = '';
    if (+delai) {
      await p.waitForTimeout(1500);
      const e1 = await releve(), s1 = await p.screenshot({ fullPage: true });
      ecran = JSON.stringify(e0) === JSON.stringify(e1) ? 'attributs identiques' : 'ATTRIBUTS DIFFERENTS ' + JSON.stringify([e0, e1]);
      ecran += s0.equals(s1) ? ', capture identique' : ', capture DIFFERENTE';
      if (!s0.equals(s1)) { fs.writeFileSync(`${out}_${k}_ecran0.png`, s0); fs.writeFileSync(`${out}_${k}_ecran1.png`, s1); }
    }
    const mot = execSync(`pdftotext -f 1 -l 1 -bbox ${out}_${k}.pdf - | grep -m1 '>Rapport<'`).toString().match(/xMin="([\d.]+)".*xMax="([\d.]+)"/);
    const echelle = mot ? ((mot[2] - mot[1]) / 64.515).toFixed(3) : '?';
    const pages = +execSync(`pdfinfo ${out}_${k}.pdf | awk '/^Pages/{print $2}'`).toString();
    const images = execSync(`pdfimages -list ${out}_${k}.pdf | tail -n +3 | awk '$3=="image"{print $4"x"$5":"$15}' | tr '\\n' ' '`).toString().trim();
    console.log(`${out.split('/').pop()} #${k} pages=${pages} echelle=${echelle} beforeprint=${bp[0]} afterprint=${bp[1]} surface=${JSON.stringify(bp[2])} plotly=${bp[3]} images=[${images}] ${ecran} erreurs=${err.length}${err.length ? ' ' + err[0] : ''}`);
    await p.context().close();
  }
  await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

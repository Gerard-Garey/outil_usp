// Impression du rapport sans capture d'ecran prealable (une capture pleine page redimensionne la
// fenetre et relance la prise d'image) : etat de la surface et echelle, selon le delai.
// delais.js <html> <repetitions> <delais ms apres load, virgules>
const { chromium } = require('playwright'); const { execSync } = require('child_process'); const os = require('os'), path = require('path');
(async () => { const [f, rep, ds] = process.argv.slice(2), nav = await chromium.launch(), t = path.join(os.tmpdir(), 'delais_' + process.pid + '.pdf');
  for (const d of ds.split(',')) { const r = {};
    for (let k = 0; k < +rep; k++) { const p = await (await nav.newContext({ viewport: { width: 1280, height: 900 } })).newPage();
      await p.addInitScript(() => document.addEventListener('DOMContentLoaded', () => addEventListener('beforeprint', () => { window.__e = [...document.querySelectorAll('.impr-gl')].map(b => b.querySelector('img') ? 'image' : 'mention').join(); })));
      await p.goto('file://' + f, { waitUntil: d === 'dcl' ? 'domcontentloaded' : 'load' }); if (d !== 'dcl') await p.waitForTimeout(+d);
      await p.pdf({ path: t, format: 'A4' }); const e = (await p.evaluate(() => window.__e)) + ' / ' + execSync(`pdfinfo ${t} | awk '/^Pages/{print $2}'`).toString().trim() + ' pages'; r[e] = (r[e] || 0) + 1; await p.context().close(); }
    console.log(d, JSON.stringify(r)); }
  execSync('rm -f ' + t); await nav.close(); })();

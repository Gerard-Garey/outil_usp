// Rapports : requetes emises hors file:/data:/blob: a l'ouverture, au rendu et a l'impression ;
// instant ou l'image de la surface est prete. reseau.js <html...>
const { chromium } = require('playwright');
(async () => { const nav = await chromium.launch();
  for (const f of process.argv.slice(2)) { const p = await (await nav.newContext({ viewport: { width: 1280, height: 900 } })).newPage(); const r = [], e = [];
    p.on('request', q => { if (!/^(data|blob):/.test(q.url())) r.push(q.url().replace(/.*\//, '')); }); p.on('pageerror', x => e.push(String(x).slice(0, 80)));
    const t = Date.now(); await p.goto('file://' + f, { waitUntil: 'load' }); const l = Date.now() - t;
    const pret = await p.waitForFunction(() => { const g = [...document.querySelectorAll('.js-plotly-plot')].filter(g => g.querySelector('.gl-container canvas')); return g.length === 0 ? 'sans surface' : g.every(x => x.__impr && x.__impr.pret); }, null, { timeout: 20000, polling: 50 }).then(async h => await h.jsonValue() === true ? (Date.now() - t) + ' ms' : 'sans surface', () => 'jamais');
    await p.pdf({ format: 'A4' });
    console.log(f.split('/').slice(-2).join('/'), 'load', l, 'ms ; image prete :', pret, '; requetes :', JSON.stringify(r), '; erreurs :', JSON.stringify(e)); await p.context().close(); }
  await nav.close(); })();

const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  for (const [nom, url] of [['appli', 'http://127.0.0.1:7391'], ['rapport', 'file:///tmp/claude-0/s/692414190370/scratchpad/appA/mes/rapport.html']]) {
    const p = await b.newPage();
    await p.goto(url); await p.waitForTimeout(5000);
    await p.evaluate(() => { const s = document.createElement('span'); s.id = 'sonde'; s.setAttribute('style', 'background:#922B21;color:#fff;-webkit-print-color-adjust:exact;print-color-adjust:exact'); s.textContent = 'ECHEC'; document.body.appendChild(s); });
    for (const m of ['screen', 'print']) {
      await p.emulateMedia({ media: m });
      console.log(nom, m, JSON.stringify(await p.evaluate(() => { const c = getComputedStyle(document.getElementById('sonde')); return [c.color, c.backgroundColor, c.printColorAdjust]; })));
    }
    console.log(nom, 'regles print sur background', JSON.stringify(await p.evaluate(() => { const out = []; for (const sh of document.styleSheets) { let r; try { r = sh.cssRules; } catch (e) { continue; } for (const x of r) if (x.media && /print/.test(x.media.mediaText)) for (const y of x.cssRules) if (/transparent/.test(y.cssText)) out.push((sh.href || 'inline').replace(/.*\//, '') + ' : ' + y.cssText.slice(0, 200)); } return out; })));
  }
  await b.close();
})();

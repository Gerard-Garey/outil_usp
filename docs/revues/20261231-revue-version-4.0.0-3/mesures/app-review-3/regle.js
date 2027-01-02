const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage();
  await p.goto('http://127.0.0.1:7391'); await p.waitForTimeout(5000);
  console.log(JSON.stringify(await p.evaluate(() => { const out = []; const voir = (r, src, dansPrint) => { for (const x of r) { const pr = dansPrint || (x.media && /print/.test(x.media.mediaText)); if (x.cssRules && x.cssRules.length) voir(x.cssRules, src, pr); else if (pr && x.selectorText && /(^|,\s*)\*/.test(x.selectorText)) out.push(src + ' : ' + x.cssText); } }; for (const s of document.styleSheets) { let r; try { r = s.cssRules; } catch (e) { continue; } const src = (s.href || 'inline'); voir(r, src, /print/.test(s.media.mediaText)); } return out; })));
  await b.close();
})();

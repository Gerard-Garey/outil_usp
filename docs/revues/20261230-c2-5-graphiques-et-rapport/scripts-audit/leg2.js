const { chromium } = require('/opt/node22/lib/node_modules/playwright');
(async () => {
  const b = await chromium.launch();
  for (const f of ['reserve2_inter','reserve2_v2111','trapeze_inter','trapeze_v2111']) {
    const p = await (await b.newContext({ viewport:{width:1280,height:900} })).newPage();
    await p.goto('file:///tmp/claude-0/s/806248881350/scratchpad/c25b/leg/'+(process.env.D||'ap')+'/'+f+'.html'); await p.waitForTimeout(3000);
    const mes = () => p.evaluate(() => { const g=[...document.querySelectorAll('.js-plotly-plot')].find(x=>x.querySelectorAll('g.legend').length && /facteurs|f_j/i.test(x.textContent));
      const r=e=>e.getBoundingClientRect(); const L=r(g.querySelector('g.legend .bg')||g.querySelector('g.legend')); const x=[...g.querySelectorAll('.xtitle,.x2title')].filter(e=>e.textContent.trim()).map(r);
      const G=r(g); const pl=[...g.querySelectorAll('.bglayer rect.bg, .plot')].map(e=>Math.round(r(e).height));
      const c=g._fullLayout; return {lw:c.width,w:Math.round(G.width),H:Math.round(G.height),ecart:Math.round(L.top-Math.max(...x.map(z=>z.bottom))),basLeg:Math.round(G.bottom-L.bottom),droite:Math.round(G.right-L.right),pan:[c.yaxis._length,c.yaxis2._length].map(Math.round),v:window.Plotly.version}});
    for (const w of [null,458,'pdf']) {
      if (w==='pdf'){ await p.reload(); await p.waitForTimeout(2500); await p.pdf({format:'A4'}); await p.waitForTimeout(500);} else if (w) await p.evaluate(w=>{const g=[...document.querySelectorAll('.js-plotly-plot')].find(x=>/facteurs|f_j/i.test(x.textContent)&&x.querySelector('g.legend')); g.style.width=w+'px'; return Plotly.relayout(g,{autosize:true,width:w})},w);
      await p.waitForTimeout(200); console.log(f,w,JSON.stringify(await mes())); }
    await p.close(); }
  await b.close(); })();

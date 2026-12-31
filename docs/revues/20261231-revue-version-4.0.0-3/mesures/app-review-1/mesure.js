const { chromium } = require('/opt/node22/lib/node_modules/playwright');
const base = '/tmp/claude-0/s/133555905580/scratchpad/app755';
const tailles = [[1920,1080],[1366,768],[1280,900],[1024,768],[768,1024],[390,844]];
(async () => {
  const nav = await chromium.launch();
  const sortie = [];
  for (const [nom, port] of [['avant',47552],['apres',47551]]) {
    for (const [w,h] of tailles) {
      const ctx = await nav.newContext({viewport:{width:w,height:h}, deviceScaleFactor:1});
      const p = await ctx.newPage();
      const erreurs = [];
      p.on('pageerror', e => erreurs.push(e.message));
      p.on('console', m => { if (m.type()==='error') erreurs.push(m.text()); });
      await p.goto(`http://127.0.0.1:${port}/`);
      await p.waitForSelector('#aide_donnees .help-block', {timeout:60000});
      const attendre = async () => { await p.waitForTimeout(1500); await p.waitForFunction(() => !document.documentElement.classList.contains('shiny-busy'), null, {timeout:60000}); };
      const mesurer = async (cas) => {
        await p.evaluate(() => window.scrollTo(0,0));
        const m = await p.evaluate(() => {
          const r = s => { const e=document.querySelector(s); if(!e) return null; const b=e.getBoundingClientRect(); return b.height ? {haut:Math.round(b.top), bas:Math.round(b.bottom), l:Math.round(b.width), ht:Math.round(b.height)} : null; };
          const hb = document.querySelector('#aide_donnees .help-block');
          const rg = document.createRange(); rg.selectNodeContents(hb);
          const hauts = [...new Set([...rg.getClientRects()].map(c => Math.round(c.top/6)))];
          const lh = parseFloat(getComputedStyle(hb).lineHeight);
          return { aide:r('#aide_donnees .help-block'), lignes: Math.round(hb.getBoundingClientRect().height/lh), reinit:r('#reinit'),
                   statut:r('#import_statut'), validation:r('#validation_live'), grille:r('#grille_donnees'),
                   debord: document.documentElement.scrollWidth - document.documentElement.clientWidth,
                   debordAide: hb.scrollWidth - hb.clientWidth,
                   police: getComputedStyle(hb).fontSize, couleur: getComputedStyle(hb).color,
                   texte: hb.innerText };
        });
        sortie.push({app:nom, w, h, cas, ...m, erreurs:[...erreurs]});
        await p.screenshot({path:`${base}/captures/${nom}_${w}_${cas}.png`});
      };
      for (const meth of ['premium','reserve1','reserve2']) {
        await p.evaluate(v => document.querySelector('#methode').selectize.setValue(v), meth);
        await attendre();
        await mesurer(meth);
      }
      await p.setInputFiles('#fichier_import', `${base}/depot/tests/donnees/triangle_mw_trapeze.csv`);
      await attendre(); await p.waitForTimeout(1500);
      await mesurer('reserve2_trapeze');
      await ctx.close();
    }
  }
  require('fs').writeFileSync(`${base}/mesures.json`, JSON.stringify(sortie,null,1));
  await nav.close();
})();

// node virgule.js URL : saisit "110,5" puis "110.5" dans x_3, navigateur en-US puis fr-FR
const { chromium } = require('playwright');
(async () => {
  const url = process.argv[2];
  for (const langue of ['en-US', 'fr-FR']) {
    const b = await chromium.launch({ args: ['--lang=' + langue], env: { ...process.env, LANG: langue.replace('-', '_') + '.UTF-8', LANGUAGE: langue } });
    const p = await b.newPage({ locale: langue });
    await p.goto(url);
    await p.waitForSelector('#x_3', { state: 'attached', timeout: 60000 });
    await p.getByText('Donn', { exact: false }).first().click().catch(() => {});
    for (const [saisi, id] of [['110,5', 'x_3'], ['110.5', 'x_4']]) {
      await p.evaluate(id => { const e = document.getElementById(id); e.scrollIntoView(); e.focus(); e.select(); }, id);
      await p.keyboard.type(saisi, { delay: 80 });
      await p.keyboard.press('Tab');
      await p.waitForTimeout(1500);
      const r = await p.evaluate(id => ({ champ: document.getElementById(id).value,
        shiny: Object.entries(Shiny.shinyapp.$inputValues).filter(([k]) => k.split(':')[0] === id).map(([k, v]) => v)[0] }), id);
      console.log(langue, 'navigator.language=' + await p.evaluate(() => navigator.language), 'saisi', saisi, '-> champ', JSON.stringify(r.champ), ', valeur transmise a Shiny', r.shiny);
    }
    await b.close();
  }
})();

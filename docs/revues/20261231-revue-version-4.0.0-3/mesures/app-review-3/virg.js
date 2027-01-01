const { chromium } = require('playwright');
(async () => {
  for (const langue of ['en-US', 'fr-FR']) {
    const b = await chromium.launch({ args: ['--lang=' + langue], env: { ...process.env, LANG: langue.replace('-', '_') + '.UTF-8', LANGUAGE: langue } });
    const p = await b.newPage({ locale: langue });
    await p.goto('http://127.0.0.1:7391');
    await p.waitForSelector('#x_3', { state: 'attached', timeout: 60000 });
    await p.locator('a[data-toggle="tab"], a[data-bs-toggle="tab"]').filter({ hasText: /^\s*Donn/ }).first().click();
    await p.waitForTimeout(1500);
    const taper = async (id, t) => {
      await p.click('#' + id); await p.keyboard.press('Control+A'); await p.keyboard.type(t, { delay: 80 }); await p.keyboard.press('Tab'); await p.waitForTimeout(1500);
      console.log(langue, id, 'saisi', t, '-> champ', JSON.stringify(await p.inputValue('#' + id)), 'Shiny', await p.evaluate(id => Object.entries(Shiny.shinyapp.$inputValues).filter(([k]) => k.split(':')[0] === id)[0]?.[1], id));
    };
    await taper('x_3', '110,5'); await taper('x_4', '110.5');
    await p.evaluate(() => document.querySelector('#methode').selectize.setValue('reserve2'));
    await p.waitForSelector('#tri_0_0, table.triangle input', { timeout: 30000 }); await p.waitForTimeout(1500);
    const id = await p.evaluate(() => document.querySelectorAll('table.triangle input[type=number]')[1].id);
    await taper(id, '110,5');
    await b.close();
  }
})();

const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage();
  await p.goto(process.argv[2]);
  await p.waitForSelector('#aide_donnees .help-block', { state: 'attached', timeout: 60000 });
  console.log(await p.evaluate(() => document.querySelector('#aide_donnees').textContent.replace(/\s+/g, ' ')));
  await b.close();
})();

const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1366, height: 900 } });
  await p.goto('http://127.0.0.1:7391'); await p.waitForSelector('#x_1', { state: 'attached', timeout: 60000 });
  await p.locator('a[data-toggle="tab"], a[data-bs-toggle="tab"]').filter({ hasText: /^\s*Donn/ }).first().click(); await p.waitForTimeout(2000);
  const t = async s => (await p.locator(s).innerText().catch(() => '<absent>')).trim();
  console.log('demarrage:', JSON.stringify(await t('#statut_demarrage')));
  await p.screenshot({ path: '/tmp/claude-0/s/692414190370/scratchpad/appA/mes/demarrage.png' });
  await p.setInputFiles('#fichier_import', '/tmp/claude-0/s/692414190370/scratchpad/appA/data/t.csv'); await p.waitForTimeout(3500);
  console.log('apres import t: demarrage', JSON.stringify(await t('#statut_demarrage')), 'import', JSON.stringify(await t('#import_statut')));
  await b.close();
})();

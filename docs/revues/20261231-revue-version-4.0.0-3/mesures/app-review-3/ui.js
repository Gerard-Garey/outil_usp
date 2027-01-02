const { chromium } = require('playwright');
const path = require('path');
const D = '/tmp/claude-0/s/692414190370/scratchpad/appA/data/';
const M = '/tmp/claude-0/s/692414190370/scratchpad/appA/mes/';
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 1366, height: 900 }, locale: 'fr-FR', acceptDownloads: true });
  const errs = []; p.on('pageerror', e => errs.push(e.message)); p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
  await p.goto('http://127.0.0.1:7391');
  await p.waitForSelector('#x_1', { state: 'attached', timeout: 60000 });
  await p.locator('a[data-toggle="tab"], a[data-bs-toggle="tab"]').filter({ hasText: /^\s*Donn/ }).first().click();
  await p.waitForTimeout(1500);
  const txt = async s => (await p.locator(s).count()) ? (await p.locator(s).innerText()).trim() : '<absent>';
  const etat = async () => p.evaluate(() => {
    const s = document.querySelector('#import_statut > div');
    const g = document.querySelector('#x_1');
    const a = document.querySelector('#aide_donnees');
    return { cls: s && s.className, bord: s && getComputedStyle(s).borderLeftColor, html: s && s.innerHTML.slice(0, 900),
      y_statut: s && Math.round(s.getBoundingClientRect().top + scrollY), y_grille: g && Math.round(g.getBoundingClientRect().top + scrollY),
      y_aide: a && Math.round(a.getBoundingClientRect().top + scrollY),
      notif: [...document.querySelectorAll('.shiny-notification-content-text')].map(e => e.textContent),
      debord: document.documentElement.scrollWidth - document.documentElement.clientWidth };
  });
  console.log('AIDE LN:', await txt('#aide_donnees'));
  await p.screenshot({ path: M + 'donnees_ln.png', fullPage: true });
  const importe = async f => {
    await p.evaluate(() => document.querySelectorAll('.shiny-notification').forEach(e => e.remove()));
    const avant = await txt('#import_statut');
    await p.setInputFiles('#fichier_import', D + f);
    await p.waitForFunction(([av, f]) => { const t = document.querySelector('#import_statut').innerText.trim(); return t !== av && t.includes(f); }, [avant, f], { timeout: 30000 }).catch(() => console.log('  (statut inchange)'));
    await p.waitForTimeout(2500);
    const e = await etat();
    console.log('== ' + f + '\n  statut:', JSON.stringify(await txt('#import_statut')), '\n  classe', e.cls, 'bord', e.bord, 'y statut/grille', e.y_statut, e.y_grille, 'debord', e.debord, '\n  notif', JSON.stringify(e.notif), '\n  apercu:', JSON.stringify((await txt('#validation_live')).slice(0, 300)));
    if (f === 'exotique.csv') console.log('  html', e.html);
  };
  await importe('annee.csv');
  await p.screenshot({ path: M + 'annee.png', fullPage: true });
  await importe('t.csv');
  await importe('total.csv');
  await importe('xtyt.csv');
  await importe('exotique.csv');
  await p.screenshot({ path: M + 'exotique.png', fullPage: true });
  await importe('tnote.csv');
  await importe('annee_vide.csv');
  // information puis import refuse, changement de methode, reinitialisation
  await importe('annee.csv');
  for (const w of [800, 1920]) { await p.setViewportSize({ width: w, height: 900 }); await p.waitForTimeout(800); const e = await etat(); console.log('largeur', w, 'debord', e.debord); await p.screenshot({ path: M + 'annee_' + w + '.png', fullPage: true }); }
  await p.setViewportSize({ width: 1366, height: 900 });
  const methode = async v => { await p.evaluate(v => { const s = document.querySelector('#methode'); if (s.selectize) s.selectize.setValue(v); else { s.value = v; $(s).trigger('change'); } }, v); await p.waitForTimeout(3000); };
  await methode('reserve1'); console.log('reserve1 statut:', (await txt('#import_statut')).slice(0, 80), '| aide virgule', (await txt('#aide_donnees')).includes('110,5'));
  await methode('reserve2'); console.log('reserve2 statut:', JSON.stringify(await txt('#import_statut')), '\nAIDE MW:', await txt('#aide_donnees'));
  await p.screenshot({ path: M + 'donnees_mw.png', fullPage: true });
  await methode('premium'); console.log('retour premium statut:', (await txt('#import_statut')).slice(0, 80));
  await p.click('#reinit'); await p.waitForTimeout(2500); console.log('apres reinit statut:', JSON.stringify(await txt('#import_statut')));
  console.log('erreurs page', JSON.stringify(errs));
  await b.close();
})();

// Reimport du MEME fichier corrige, par le protocole du navigateur (DOM.setFileInputFiles seul, sans evenement ajoute par Playwright)
const C = require('./commun.js'); const { ouvrir, texte, methode, calme, notifs, pause } = C; const fs = require('fs');
const CLS = process.env.CLS, S = process.env.SORTIES;
(async () => {
  const { nav, p } = await ouvrir({ l: 1366, h: 768 });
  const f = `${S}/donnees.xlsx`; const cdp = await p.context().newCDPSession(p);
  await p.evaluate(() => { window.ev = []; const e = document.querySelector('#fichier_import'); ['change', 'cancel', 'input'].forEach(n => e.addEventListener(n, () => window.ev.push(n))); });
  const poser = async src => { fs.copyFileSync(src, f); await pause(1100);
    const { root } = await cdp.send('DOM.getDocument'); const { nodeId } = await cdp.send('DOM.querySelector', { nodeId: root.nodeId, selector: '#fichier_import' });
    await cdp.send('DOM.setFileInputFiles', { files: [f], nodeId }); await pause(1500); await calme(p);
    console.log(src.split('/').pop(), '| evenements', JSON.stringify(await p.evaluate(() => { const e = window.ev; window.ev = []; return e; })), '| valeur du champ', await p.evaluate(() => document.querySelector('#fichier_import').value), '| statut :', (await texte(p, 'import_statut')).slice(0, 130), '| notif', JSON.stringify(await notifs(p))); };
  await poser(`${CLS}/ln_ligne.xlsx`); await poser(`${CLS}/ln_ok.xlsx`); await poser(`${CLS}/ln_ok.xlsx`);
  await nav.close();
})().catch(e => { console.error('ECHEC', e); process.exit(1); });

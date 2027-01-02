// node pdf769.js entree.html sortie.pdf : PDF A4, fonds NON imprimes (reglage par defaut du navigateur)
const { chromium } = require('playwright');
(async () => {
  const [src, out] = process.argv.slice(2);
  const b = await chromium.launch();
  const p = await b.newPage();
  await p.goto('file://' + src, { waitUntil: 'load' });
  await p.pdf({ path: out, format: 'A4', printBackground: false });
  console.log('chromium', b.version(), out);
  await b.close();
})();

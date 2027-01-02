const { chromium } = require('playwright'); const D='/tmp/claude-0/s/250433500012/scratchpad/appfin/data/';
(async()=>{const b=await chromium.launch(); const p=await b.newPage({viewport:{width:1366,height:900},locale:'fr-FR'}); p.setDefaultTimeout(240000);
await p.goto('http://127.0.0.1:7411'); await p.waitForSelector('#x_1',{state:'attached'}); await p.locator('a[data-toggle="tab"]').filter({hasText:/^\s*Donn/}).first().click(); await p.waitForTimeout(3000);
const t=async s=>(await p.locator(s).count())?(await p.locator(s).innerText()).trim():'<absent>'; const c=async()=>{await p.waitForTimeout(1500); await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:300000}); await p.waitForTimeout(1200)};
const et=async l=>console.log('['+l+']\n  DEM: '+await t('#statut_demarrage')+'\n  IMP: '+await t('#import_statut')); const imp=async f=>{await p.setInputFiles('#fichier_import',[]);await p.setInputFiles('#fichier_import',D+f);await c()};
await et('demarrage LN');
if(process.argv[2]==='1'){ await imp('f_derniere.xlsx'); await et('demarrage total.csv puis import refuse');
 await imp('total.csv'); await et('import total.csv'); await imp('f_derniere.xlsx'); await et('puis import refuse');
 await p.fill('#date_reference','2026-12-31'); await p.check('input[name="nature_donnees"][value="brutes"]'); await p.check('input[name="reassurance_np"][value="non"]'); await p.fill('#B','199'); await c(); await p.click('#go'); await c();
 console.log('champs x', await p.evaluate(()=>document.querySelectorAll('input[id^=x_]').length), 'etat', (await t('#etat')).match(/T = .*|sigma_USP.*/g), 'bandeau', await t('#bandeau_avertissements'), '\napercu', await t('#validation_live')); await et('apres calcul');
} else { await p.evaluate(()=>{const s=document.querySelector('#methode'); if(s.selectize)s.selectize.setValue('reserve2'); else {s.value='reserve2';$(s).trigger('change')}}); await c(); await et('demarrage MW'); }
await b.close()})().catch(e=>{console.error(e);process.exit(1)})

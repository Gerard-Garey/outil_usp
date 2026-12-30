const {chromium}=require('playwright');const E='/tmp/claude-0/s/743482382977/scratchpad/revue-app-essais/';
(async()=>{const b=await chromium.launch();const errs=[];
const open=async port=>{const p=await b.newPage({viewport:{width:1280,height:900}});p.on('pageerror',e=>errs.push(port+' '+e));await p.goto('http://127.0.0.1:'+port);await p.waitForSelector('#x_1');return p};
const idle=async p=>{await p.waitForTimeout(500);await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:120000});await p.waitForTimeout(900)};
const sig=async p=>{await p.click('a[data-value="Calibration"]');await idle(p);const s=await p.evaluate(()=>document.querySelector('#bloc_final').innerText.slice(0,160));await p.click('a[data-value="Donnees"]');await idle(p);return s};
const imp=async(p,f)=>{await p.setInputFiles('#fichier_import',E+'fichiers/'+f);await idle(p)};
const go=async p=>{await p.click('#go');await idle(p)};
const st=p=>p.evaluate(()=>document.querySelector('#import_statut').innerText);
const mw=async p=>{await p.evaluate(()=>$('#methode')[0].selectize.setValue('reserve2'));await idle(p)};
let p=await open(7743);await p.fill('#date_reference','2025-12-31');await p.check('input[name=nature_donnees][value=brutes]');await p.check('input[name=reassurance_np][value=non]');await idle(p);
console.log('avant clic',await sig(p));await go(p);console.log('defaut',await sig(p));
await imp(p,'s1_sain.csv');console.log('import s1, sans clic',await sig(p));await go(p);console.log('s1 apres clic',await sig(p));
await p.fill('#x_1','99.5');await p.dispatchEvent('#x_1','change');await idle(p);
for(const f of ['s2_guillemet.csv','x9_altere.xlsx','x2_masquee.xlsx']){await imp(p,f);console.log(f,'x_1 saisi garde :',await p.inputValue('#x_1'),'| sigma affiche',await sig(p))}
await go(p);console.log('saisie 99.5 apres clic',await sig(p));
await imp(p,'l1_libreoffice_note.xlsx');await go(p);console.log('l1',await sig(p));
await mw(p);console.log('statut apres changement de methode :',await st(p));
for(const f of ['t1_sain.csv','t4_millesimes.csv','t5_transpose.csv','t6_sain_trapeze.csv']){await imp(p,f);await go(p);console.log(f,await sig(p))}
// clic calibration capture
await p.click('a[data-value="Calibration"]');await idle(p);await p.screenshot({path:E+'captures/calibration.png'});
await p.close();
p=await open(7751);await p.fill('#date_reference','2025-12-31');await p.check('input[name=nature_donnees][value=brutes]');await p.check('input[name=reassurance_np][value=non]');await go(p);console.log('MAIN defaut',await sig(p));
for(const f of ['s1_sain.csv','s2_guillemet.csv','x2_masquee.xlsx','l1_libreoffice_note.xlsx']){await imp(p,f);console.log('MAIN',f,await st(p))}
await mw(p);console.log('MAIN statut apres methode',await st(p));await p.close();
for(const [q,n] of [[7752,'masquee'],[7753,'deux'],[7754,'csvko']]){p=await open(q);await idle(p);const d=()=>p.evaluate(()=>[document.querySelector('#statut_demarrage').innerText,document.querySelector('#x_1')?.value]);console.log('DEMARRAGE',n,await d());await p.screenshot({path:E+'captures/dem_'+n+'.png'});if(n=='csvko'){await mw(p);console.log('  MW',await d());await p.screenshot({path:E+'captures/dem_mw.png'})}await p.close()}
console.log('ERR',errs);await b.close()})().catch(e=>{console.log('ECHEC',e);process.exit(1)});

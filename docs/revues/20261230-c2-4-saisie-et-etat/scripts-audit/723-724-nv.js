const { chromium } = require('/opt/node-tools/node_modules/playwright');
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{
 const b=await chromium.launch({args:['--no-sandbox']}); const p=await b.newPage({viewport:{width:1500,height:1300}});
 await p.goto('http://127.0.0.1:7461'); await p.waitForFunction(()=>window.Shiny&&Shiny.shinyapp&&Shiny.shinyapp.isConnected(),null,{timeout:120000}); await sleep(5000);
 await p.evaluate(()=>{window.nd=0;$(document).on('shiny:value',e=>{if(e.name==='panneau_personnalisation')window.nd++;})});
 const calme=async()=>{let n=0;for(let i=0;i<600&&n<5;i++){await sleep(300);n=await p.evaluate(()=>document.documentElement.classList.contains('shiny-busy'))?0:n+1;}};
 const t=id=>p.evaluate(id=>((document.getElementById(id)||{}).innerText||'').replace(/\s+/g,' '),id);
 const pan=()=>p.evaluate(()=>$('input[name=annexe]:checked').val()+' / '+$('#segment option:selected').text());
 const dit=async l=>console.log(l,'| panneau',await pan(),'| etat',(await t('etat')).slice(0,150),'| sigma',((await t('etat')).match(/sigma_USP = \S+/)||[''])[0],'| bandeau',(await t('bandeau_refus')).slice(0,110));
 const seg=v=>p.evaluate(v=>$('#segment')[0].selectize.setValue(v),v);
 const ann=(v)=>p.evaluate(v=>$(`input[name=annexe][value=${v}]`).click(),v);
 await dit('depart');
 await p.fill('#date_reference','2026-12-31'); await p.fill('#B','99'); await p.press('#B','Tab');
 await p.check('input[name=nature_donnees][value=brutes]'); await seg('II-3'); await calme(); await p.click('#go'); await calme(); await dit('II-3');
 for(const dt of [0,50,100,250,600]){ await ann('II'); await calme(); await seg('II-3'); await calme();
  await p.evaluate(dt=>new Promise(r=>{$('input[name=annexe][value=XIV]').click();setTimeout(()=>{$('#go').click();r();},dt)}),dt); await calme(); await dit('II-3>XIV '+dt); }
 for(const [d1,d2] of [[0,0],[50,0],[50,50],[150,0],[150,100],[300,50],[300,200]]){ await ann('II'); await calme(); await seg('II-3'); await calme();
  const vu=await p.evaluate(([d1,d2])=>new Promise(r=>{$('input[name=annexe][value=XIV]').click();setTimeout(()=>{$('input[name=annexe][value=II]').click();setTimeout(()=>{const v=$('#segment option:selected').text();$('#go').click();r(v)},d2)},d1)}),[d1,d2]); await calme(); await dit(`II-3>XIV>II ${d1}/${d2} vu au clic [${vu}]`); }
 // pendant un calcul
 await ann('II'); await calme(); await seg('II-3'); await calme(); await p.click('#go'); await sleep(500); await ann('XIV'); await sleep(500); await p.click('#go'); await calme(); await calme(); await dit('XIV pendant calcul');
 // sigma manuel
 await ann('II'); await calme(); await seg('II-3'); await calme(); await p.check('#sigma_manuel'); await sleep(300); await p.fill('#sigma_std','0.2'); await p.press('#sigma_std','Tab'); await ann('XIV'); await calme(); await seg('XIV-3'); await calme(); await p.click('#go'); await calme(); await dit('sigma manuel XIV-3'); await p.uncheck('#sigma_manuel');
 await ann('II'); await calme(); await p.click('#go'); await calme(); await dit('II');
 // personnalisation
 await p.click('text=Tests statistiques'); await sleep(1500); await p.click('text=Personnalisation'); await calme();
 const et=()=>p.evaluate(()=>{const c=$('input[id^=g_test_]');return c.slice(0,3).map((i,e)=>e.checked?1:0).get().join('')+' coches '+c.filter(':checked').length+'/'+c.length+' dessins '+window.nd});
 const lignes=async()=>{await p.click('a[data-value="Resultats"]');await calme();const n=await p.evaluate(()=>$('#tests_par_hypothese tbody tr').length);await p.click('text=Personnalisation');await calme();return n};
 console.log('init',await et(),'lignes',await lignes());
 for(const dt of [0,60,150,300,500,600]){ await p.click('#sel_defaut'); await calme(); await p.evaluate(()=>{window.nd=0}); await p.evaluate(dt=>new Promise(r=>{const c=()=>$('input[id^=g_test_]');c()[0].click();setTimeout(()=>{c()[1].click();r()},dt)}),dt); await sleep(6000); console.log('2 clics',dt,await et(),'lignes',await lignes()); }
 for(const btn of ['sel_tout','sel_rien','sel_defaut']) for(const [ordre,dt] of [['case>btn',0],['case>btn',60],['btn>case',0],['btn>case',60],['btn>case',300]]){
  await p.click('#sel_defaut'); await calme();
  await p.evaluate(([btn,o,dt])=>new Promise(r=>{const c=()=>$('input[id^=g_test_]')[0].click(),k=()=>$('#'+btn).click();const [a,b]=o==='case>btn'?[c,k]:[k,c];a();setTimeout(()=>{b();r()},dt)}),[btn,ordre,dt]); await calme(); console.log(btn,ordre,dt,await et(),'lignes',await lignes()); }
 // case pendant recalcul
 await p.click('#sel_defaut'); await calme(); await p.click('#go'); await sleep(400); await p.evaluate(()=>$('input[id^=g_test_]')[0].click()); await calme(); console.log('case pendant recalcul',await et(),'lignes',await lignes());
 await p.click('#sel_defaut'); await calme(); await p.evaluate(()=>{$('input[id^=g_test_]')[0].click();$('#go').click()}); await calme(); console.log('case puis recalcul immediat',await et(),'lignes',await lignes());
 await p.click('#sel_tout'); await calme();
 await p.evaluate(()=>$('#methode')[0].selectize.setValue('reserve2')); await calme(); await p.click('#go'); await calme(); await dit('MW'); console.log('MW apres tout',await et(),'lignes',await lignes());
 await p.evaluate(()=>$('#methode')[0].selectize.setValue('premium')); await calme(); await p.click('#go'); await calme(); console.log('retour premium',await et(),'lignes',await lignes());
 console.log('erreurs shiny',await p.evaluate(()=>$('.shiny-output-error').map((i,e)=>e.id+':'+e.innerText).get().join('|')));
 await b.close();
})().catch(e=>{console.error('ECHEC',e);process.exit(1)});

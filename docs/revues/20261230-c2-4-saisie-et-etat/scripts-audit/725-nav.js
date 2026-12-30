const {chromium}=require('/opt/node22/lib/node_modules/playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage();p.setDefaultTimeout(60000);
await p.goto('http://127.0.0.1:7391');await p.waitForSelector('#x_8',{state:'attached'});await p.waitForTimeout(1500);
const sig=async()=>p.evaluate(()=>{const o=document.querySelector('#bandeau_perime').innerText.trim();const e=document.querySelector('#etat').innerText;const s=(e.match(/sigma_?USP[^\n]*/i)||[''])[0];return {onglets:(o.match(/\(([^)]*)\)\./)||[o,o])[1]||'-',etat:(e.match(/perime[^(]*\(([^)]*)\)/)||[0,'-'])[1],s, refus:document.querySelector('#bandeau_refus').innerText.slice(0,90)}});
const idle=async(ms=1200)=>{await p.waitForTimeout(400);await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:240000});await p.waitForTimeout(ms)};
const log=async t=>console.log(t.padEnd(62),JSON.stringify(await sig()));
const set=async(id,v)=>p.evaluate(([i,v])=>{const e=document.getElementById(i);const s=e.selectize;if(s){s.setValue(v);return}
 if(e.classList.contains('shiny-input-radiogroup')){const r=e.querySelector(`input[value="${v}"]`);r.checked=true;r.dispatchEvent(new Event('change',{bubbles:true}));return}
 if(e.type=='checkbox'){e.checked=v}else e.value=v;e.dispatchEvent(new Event('input',{bubbles:true}));e.dispatchEvent(new Event('change',{bubbles:true}))},[id,v]);
const go=async()=>{await p.evaluate(()=>document.getElementById('go').click())};
// journal de tous les signaux apparus
await p.evaluate(()=>{window.vus=[];new MutationObserver(()=>{const t=document.querySelector('#bandeau_perime').innerText.trim();const l=window.vus;if(l[l.length-1]!==t)l.push(t)}).observe(document.querySelector('#bandeau_perime'),{childList:true,subtree:true,characterData:true})});
const vus=async t=>{console.log('   signaux vus ('+t+'):',JSON.stringify(await p.evaluate(()=>{const v=window.vus.map(x=>(x.match(/\(([^)]*)\)\./)||[0,x])[1]);window.vus=[];return v})))};
await set('date_reference','2025-12-31');await set('nature_donnees','brutes');await set('B','99');await idle();
await go();await idle();await log('premium calcul');await vus('calcul');
await set('methode','reserve2');await idle();await log('-> reserve2');
await set('methode','premium');await idle();await log('-> premium');await vus('aller-retour');
await p.evaluate(()=>0);await set('methode','reserve2');await p.waitForTimeout(40);await set('methode','reserve1');await p.waitForTimeout(40);await set('methode','premium');await idle();await log('3 changements a 40 ms');await vus('rapides');
await go();await idle();await log('clic');await vus('clic');
await set('profondeur','');await idle();await log('T vide');await set('profondeur','8');await idle();await log('T=8');
await set('annexe','XIV');await idle();await log('annexe XIV');await set('annexe','II');await idle();await log('annexe II');await vus('annexe');
await p.setInputFiles('#fichier_import',process.argv[2]);await idle();await log('import 10');await vus('import');
console.log('   statut',await p.evaluate(()=>document.querySelector('#import_statut').innerText.slice(0,150)), await p.evaluate(()=>document.getElementById('profondeur').value));
await go();await idle();await log('calcul apres import');await vus('calcul');
await set('profondeur','7');await idle();await log('T 7 apres import');await set('profondeur','10');await idle();await log('T 10');
await set('methode','reserve1');await idle();await set('methode','premium');await idle();await log('aller-retour apres import (decimales longues)');await vus('ar');
await set('B','4999');await idle();await go();await p.waitForTimeout(700);await set('x_1','222');await p.waitForTimeout(100);await vus('pendant');await log('pendant calcul');await idle();await log('x_1 modifie pendant le calcul');await vus('apres');
await set('B','99');await set('x_1','103.12');await idle();
await set('sigma_manuel',true);await set('sigma_std','0.08');await idle();await go();await idle();await log('sigma manuel calcul');
await set('sigma_manuel',false);await idle();await log('sigma decoche');
await set('methode','reserve2');await idle();await go();await idle();await log('reserve2 calcul');await vus('r2');
await set('c_0_0','301.5');await idle();await log('cellule');
await go();await idle();await p.evaluate(()=>document.getElementById('reinit').click());await idle();await log('reinit r2 apres calcul');
await set('methode','reserve1');await idle();await go();await idle();await log('reserve1 calcul');await set('methode','premium');await p.waitForTimeout(20);await go();await idle();await log('methode puis clic immediat');
await b.close()})().catch(e=>{console.error(e);process.exit(1)});

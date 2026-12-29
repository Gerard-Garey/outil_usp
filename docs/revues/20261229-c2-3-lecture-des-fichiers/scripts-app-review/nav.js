const {chromium}=require('playwright');const E='/tmp/claude-0/s/743482382977/scratchpad/revue-app-essais/';
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1280,height:900}});
const errs=[];p.on('dialog',d=>{errs.push('DIALOG '+d.message());d.dismiss()});p.on('pageerror',e=>errs.push(''+e));
p.on('console',m=>{if(m.type()=='error')errs.push('console '+m.text())});
await p.goto('http://127.0.0.1:7743');await p.waitForSelector('#x_1');
const idle=async()=>{await p.waitForTimeout(400);await p.waitForFunction(()=>!document.documentElement.classList.contains('shiny-busy'),null,{timeout:120000});await p.waitForTimeout(700)};
const grille=()=>p.evaluate(()=>[...document.querySelectorAll('#grille_donnees input[type=number]')].map(i=>i.value).join(','));
const stat=()=>p.evaluate(()=>{const s=document.querySelector('#import_statut'),d=s.firstElementChild;if(!d)return null;const r=d.getBoundingClientRect();
 return {classe:d.className,texte:d.innerText,html:d.innerHTML.slice(0,160),h:Math.round(r.height),w:Math.round(r.width),debord:d.scrollWidth-d.clientWidth,pageDebord:document.documentElement.scrollWidth-innerWidth,img:s.querySelectorAll('img,b').length,police:getComputedStyle(d).fontSize}});
const notifs=()=>p.evaluate(()=>[...document.querySelectorAll('.shiny-notification')].map(n=>n.innerText.replace(/\s+/g,' ')));
async function imp(f,larg){await p.evaluate(()=>document.querySelectorAll('.shiny-notification-close').forEach(x=>x.click()));await p.waitForTimeout(500);
 const g0=await grille(),s0=await p.evaluate(()=>document.querySelector('#import_statut').innerText);await p.setInputFiles('#fichier_import',E+'fichiers/'+f);await idle();const n=await notifs(),g1=await grille(),s=await stat();
 console.log('\n== '+f+' | grille '+(g0==g1?'INCHANGEE':'CHANGEE -> '+g1.slice(0,60))+' | T='+await p.inputValue('#profondeur')+'\n  notif('+n.length+') '+JSON.stringify(n)+'\n  statut '+JSON.stringify(s));
 for(const w of larg||[1280]){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(350);const t=await stat();if(w!=1280)console.log('   @'+w+' h='+t.h+' w='+t.w+' debord='+t.debord+' page='+t.pageDebord);
  await p.evaluate(()=>document.querySelector('#import_statut').scrollIntoView({block:'center'}));await p.screenshot({path:E+'captures/'+f.replace(/\W/g,'_')+'_'+w+'.png'});}
 await p.setViewportSize({width:1280,height:900});}
const calc=async nom=>{await p.click('#go');await idle();const t=await p.evaluate(()=>{const o=[...document.querySelectorAll('.tab-pane')].map(x=>x.id);return document.querySelector('#bandeau_refus').innerText});
 await p.click('a[data-value="Calibration"]').catch(()=>{});await idle();const c=await p.evaluate(()=>[...document.querySelectorAll('.tab-content>.active')].map(x=>x.innerText).join('\n'));
 console.log('\n** calcul '+nom+' bandeau='+JSON.stringify(t.slice(0,200))+'\n'+c.slice(0,900));await p.screenshot({path:E+'captures/calcul_'+nom+'.png'});await p.click('a[data-value="Donnees"]');await idle();};
await p.fill('#date_reference','2025-12-31');await p.check('input[name=nature_donnees][value=brutes]');await p.check('input[name=reassurance_np][value=non]').catch(()=>{});await idle();
const L=[960,1280,1600];
await imp('s1_sain.csv',L);await calc('s1');
await imp('s2_guillemet.csv',L);
console.log('apres refus, calcul encore affiche ?');
for(const f of ['s3_pointvirgule.csv','s4_virgule_decimale.csv','s5_vide.csv','s6_utf16.csv','s7_note_deux_lignes.csv','x9_altere.xlsx','x10_tronque.xlsx','x2_masquee.xlsx','x5_hostile_masquee.xlsx','x7_nom_100_refus.xlsx','x8_mauvaise_feuille.xlsx'])await imp(f,/x2|x7|s3|x5|x9/.test(f)?L:[1280]);
await p.click('#reinit');await idle();console.log('reinit',await grille());
for(const f of ['x3_deux_feuilles.xlsx','x4_hostile.xlsx','x6_nom_31.xlsx','x1_une_feuille.xlsx','l1_libreoffice_note.xlsx'])await imp(f,/x4|x6/.test(f)?L:[1280]);
await calc('l1');
await p.selectOption('#methode','reserve2').catch(async()=>{await p.evaluate(()=>{$('#methode')[0].selectize.setValue('reserve2')})});await idle();
await p.check('input[name=cdd_qualifiante][value=non]').catch(()=>{});
for(const w of L){await p.setViewportSize({width:w,height:900});await p.waitForTimeout(400);await p.evaluate(()=>scrollTo(0,0));const r=await p.evaluate(()=>{const a=document.querySelector('#aide_donnees').getBoundingClientRect(),i=document.querySelector('#fichier_import').closest('.form-group').getBoundingClientRect();const h=document.querySelector('#aide_donnees .help-block')||document.querySelector('#aide_donnees').firstElementChild;const c=getComputedStyle(h);return {aide:[a.top,a.height,a.width],import:i.top,police:c.fontSize,couleur:c.color,lh:c.lineHeight,texte:h.innerText}});console.log('aide @'+w,JSON.stringify(r));await p.screenshot({path:E+'captures/aide_'+w+'.png'});}
await p.setViewportSize({width:1280,height:900});
await imp('t1_sain.csv');await calc('t1');
for(const f of ['t2_sans_entete.csv','t3_annee.csv','x3_deux_feuilles.xlsx','x9_altere.xlsx','x2_masquee.xlsx','s2_guillemet.csv'])await imp(f,/t2|t3/.test(f)?L:[1280]);
for(const f of ['t4_millesimes.csv','t5_transpose.csv','t6_sain_trapeze.csv'])await imp(f,[1280]);
await p.screenshot({path:E+'captures/fin.png',fullPage:true});
console.log('ERREURS NAVIGATEUR',errs);await b.close()})().catch(e=>{console.log('ECHEC',e);process.exit(1)});

const {ouvrir,idle,onglet,radio,sel,calc,CAP}=require('./aide.js');const fs=require('fs');
(async()=>{const {b,p,errs}=await ouvrir();const out={};
 await radio(p,'nature_donnees','brutes');await p.fill('#date_reference','2026-12-31');await p.keyboard.press('Tab');await idle(p);
 out.goY=await p.evaluate(()=>document.querySelector('#go').getBoundingClientRect().top+scrollY);
 await p.locator('#go').scrollIntoViewIfNeeded();
 await p.click('#go');
 await p.waitForTimeout(700);await p.screenshot({path:CAP+'10_progression_lognormal.png'});
 out.prog=await p.evaluate(()=>{const q=document.querySelector('.shiny-progress-notification, .progress');const n=document.querySelector('#shiny-notification-panel');return {txt:n&&n.innerText,rect:n&&JSON.stringify(n.getBoundingClientRect())}});
 await idle(p);out.scrollApres=await p.evaluate(()=>scrollY);
 out.etat=await p.innerText('#etat');out.bandeau=await p.innerText('#bandeau_avertissements');
 await p.screenshot({path:CAP+'11_donnees_apres_calcul.png',fullPage:true});
 out.controles=await p.innerText('#tab_controles');
 await onglet(p,'Tests statistiques');await p.waitForSelector('#tests_par_hypothese table');
 await p.screenshot({path:CAP+'12_tests_synthese.png',fullPage:true});
 const tab=async()=>p.evaluate(()=>[...document.querySelectorAll('#tests_par_hypothese table')].map(t=>[...t.rows].map(r=>[...r.cells].map(c=>c.innerText))));
 out.synth=await tab();out.entetes=await p.locator('#tests_par_hypothese .entete-carte').allInnerTexts();
 out.regle=await p.locator('.regle-verdicts, .repere-profondeur').allInnerTexts();
 await p.check('input[name=vue_tests][value=detail]');await p.waitForTimeout(500);await idle(p);
 out.detail=await tab();await p.screenshot({path:CAP+'13_tests_detail.png',fullPage:true});
 await p.locator('ul.nav-tabs a',{hasText:'Personnalisation'}).click();await p.waitForTimeout(800);await idle(p);
 await p.screenshot({path:CAP+'14_personnalisation.png',fullPage:true});
 await onglet(p,'Graphiques');await p.waitForTimeout(1500);
 out.graph={};
 const noms=await p.locator('#onglets_graphiques ul.nav-tabs a').allInnerTexts();
 for(let i=0;i<noms.length;i++){await p.locator('#onglets_graphiques ul.nav-tabs a').nth(i).click();await p.waitForTimeout(2500);await idle(p);await p.screenshot({path:CAP+`15_graph_LN_${i}.png`,fullPage:true});
  out.graph[noms[i]]=await p.evaluate(()=>[...document.querySelectorAll('.js-plotly-plot')].filter(g=>g.offsetParent).map(g=>({id:g.id,titre:g.layout.title&&g.layout.title.text,x:g.layout.xaxis&&g.layout.xaxis.title&&g.layout.xaxis.title.text,y:g.layout.yaxis&&g.layout.yaxis.title&&g.layout.yaxis.title.text,ntr:g.data.length})));}
 out.notesurf=await p.evaluate(()=>['note_surface','note_influence'].map(i=>document.getElementById(i)&&document.getElementById(i).textContent));
 await onglet(p,'Calibration');await p.waitForTimeout(1500);await p.screenshot({path:CAP+'16_calibration_LN.png',fullPage:true});
 out.final=await p.innerText('#bloc_final');for(const i of ['tab_param_std','tab_calibration','tab_candidats','tab_robustesse','titre_calibration'])out[i]=await p.innerText('#'+i);
 await onglet(p,'Descriptif');await p.waitForTimeout(500);await p.screenshot({path:CAP+'17_descriptif_LN.png',fullPage:true});out.desc=await p.innerText('#tab_desc');out.meta=await p.innerText('#tab_meta');
 for(const [id,f] of [['dl_tests','tests.csv'],['dl_calib','calib.csv'],['dl_rapport','rapport_LN_interactif.html']]){const [d]=await Promise.all([p.waitForEvent('download',{timeout:90000}),p.click('#'+id)]);await d.saveAs('../sortie/'+f);out['nom_'+id]=d.suggestedFilename();}
 await p.uncheck('#rapport_interactif');await p.waitForTimeout(300);{const [d]=await Promise.all([p.waitForEvent('download',{timeout:90000}),p.click('#dl_rapport')]);await d.saveAs('../sortie/rapport_LN_png.html');}
 out.version=await p.evaluate(()=>window.Plotly&&Plotly.version);out.errs=errs;
 fs.writeFileSync('../sortie/s2.json',JSON.stringify(out,null,1));const {synth,detail,...r}=out;console.log(JSON.stringify(r,null,1));await b.close();})().catch(e=>{console.error(e);process.exit(1)});

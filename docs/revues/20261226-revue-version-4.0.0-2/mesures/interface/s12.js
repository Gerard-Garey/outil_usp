const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const b=await chromium.launch();
 for(const [n,f] of [['inter','rapport_LN_interactif.html'],['png','rapport_LN_png.html'],['mw','rapport_tz.html']]){const p=await b.newPage({viewport:{width:1280,height:900}});await p.goto('file://'+require('path').resolve('../sortie/'+f));await p.waitForTimeout(3500);
  // version imposee 2.11.1 : verifiee a part dans l'app
  console.log(n,await p.evaluate(()=>[window.Plotly&&Plotly.version,document.querySelectorAll('.js-plotly-plot').length,document.querySelectorAll('img.graphe').length]));
  for(const l of [false,true])await p.pdf({path:`../sortie/print_${n}_${l?'pay':'por'}.pdf`,format:'A4',landscape:l});
  await p.close();}
 // meme rapport avec plotly.js 2.11.1
 const h=fs.readFileSync('../sortie/rapport_LN_interactif.html','utf8');const i=h.indexOf('* plotly.js v2.28.0');const s=h.lastIndexOf('<script',i);const e=h.indexOf('</script>',i);const h2=h.slice(0,s)+'<script>'+fs.readFileSync('../plotlyjs2111/package/plotly.min.js','utf8')+h.slice(e);fs.writeFileSync('../sortie/rapport_LN_2111.html',h2);
 const p=await b.newPage({viewport:{width:1280,height:900}});await p.goto('file://'+require('path').resolve('../sortie/rapport_LN_2111.html'));await p.waitForTimeout(3500);console.log(await p.evaluate(()=>Plotly.version));await p.pdf({path:'../sortie/print_2111_por.pdf',format:'A4'});
 await b.close();})().catch(e=>{console.error(e);process.exit(1)});

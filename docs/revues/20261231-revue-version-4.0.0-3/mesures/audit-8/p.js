const { chromium } = require('playwright');(async()=>{
for(const l of ['en-US','fr-FR']){const b=await chromium.launch({args:['--lang='+l],env:{...process.env,LANG:l.replace('-','_')+'.UTF-8',LANGUAGE:l}});const p=await b.newPage({locale:l});
for(const f of ['a','b']){await p.goto('file://'+process.cwd()+'/'+f+'.html'); if(l=='en-US')await p.pdf({path:f+'.pdf',printBackground:false});}
await p.focus('#x');await p.keyboard.type('110,5');console.log(l,'110,5 ->',await p.evaluate(()=>document.getElementById('x').value));await b.close();}})();

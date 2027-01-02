const { chromium } = require('playwright'); const M='/tmp/claude-0/s/250433500012/scratchpad/appfin/mes/';
(async()=>{ const b=await chromium.launch(); const r=await b.newPage(); const req=[],errs=[]; r.on('request',q=>{if(!/^(file|data|blob):/.test(q.url()))req.push(q.url())}); r.on('pageerror',e=>errs.push(e.message));
await r.goto('file://'+M+'rapport.html'); await r.waitForTimeout(9000); await r.pdf({path:M+'rapport_i.pdf',format:'A4',printBackground:false});
const t=await r.evaluate(()=>{const c={};document.querySelectorAll('span[style*="print-color-adjust"]').forEach(s=>{c[s.textContent]=(c[s.textContent]||0)+1});const s2=document.body.innerText;return [c,(s2.match(/sigma_USP = [^\n]{0,20}/)||[])[0],s2.includes('Aucune colonne t')]});
console.log(JSON.stringify(t),'ext',req.length,errs);
await r.evaluate(()=>document.querySelectorAll('span[style*="print-color-adjust"]').forEach(s=>{s.style.removeProperty('print-color-adjust');s.style.removeProperty('-webkit-print-color-adjust')}));
await r.pdf({path:M+'rapport_sans.pdf',format:'A4',printBackground:false}); await b.close()})()

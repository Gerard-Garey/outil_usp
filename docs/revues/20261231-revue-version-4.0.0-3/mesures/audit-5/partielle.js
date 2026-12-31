const fs=require('fs');const s=fs.readFileSync('/home/user/outil_usp/.claude/workflows/circuit-technique.js','utf8');
const g=(n)=>{const i=s.indexOf('function '+n+'(');let d=0,j=s.indexOf('{',i);const k=j;for(;j<s.length;j++){if(s[j]=='{')d++;if(s[j]=='}'){d--;if(!d)break}}return s.slice(i,j+1)};
const CONCORDANCE='tests/concordance_doc_moteur.R';const BATTERIES=['tests/test_unitaires.R --parallele','tests/test_reproductibilite.R',CONCORDANCE+' --strict'];
eval(g('estPartielle')+g('batteriesManquantes')+';globalThis.bm=batteriesManquantes');
const T=['Rscript tests/test_unitaires.R --parallele','Rscript tests/test_unitaires.R --parallele --lot=1/3','Rscript tests/test_unitaires.R --parallele --fichiers=a','Rscript tests/test_unitaires.R --parallele | head','for l in 1 2 3; do Rscript tests/test_unitaires.R --parallele --lot=$l/3; done','Rscript tests/test_unitaires.R --lot=1/3 --parallele && Rscript tests/test_unitaires.R --parallele'];
for(const c of T)console.log(JSON.stringify(c),bm({batteries:[{commande:c},{commande:'Rscript tests/test_reproductibilite.R'},{commande:'Rscript '+BATTERIES[2]}]}));

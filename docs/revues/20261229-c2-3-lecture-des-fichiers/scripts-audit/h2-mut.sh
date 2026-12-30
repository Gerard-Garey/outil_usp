export LC_ALL=C.UTF-8
run(){ python3 - "$2" "$3" <<'P'
import sys;p='R/engine.R';s=open(p,encoding='utf8').read();a,b=sys.argv[1:3]
i=s.index('.motif_colonne_en_plus <- function');assert a in s[i:],a
s=s[:i]+s[i:].replace(a,b,1);open(p,'w',encoding='utf8').write(s)
P
Rscript tests/unitaires/test_entetes_triangle.R > o.log 2>&1; echo "$1 : exit $? ; $(grep -c -i 'ECHEC\|\[KO\]' o.log) lignes d'echec ; $(tail -1 o.log)"; git checkout -q R/engine.R; }
Rscript tests/unitaires/test_entetes_triangle.R > o.log 2>&1; echo "temoin exit $? $(tail -2 o.log)"
run "5->4" "length(x) >= 5L" "length(x) >= 4L"
run "5->6" "length(x) >= 5L" "length(x) >= 6L"
run "sans anyNA" "&& !anyNA(x)" ""
run "titre ignore" "which(sans_chiffre & pleine)" "which(pleine)"
run "plein ignore" "which(sans_chiffre & pleine)" "which(sans_chiffre)"
run "sans all()" "|| all(sans_chiffre) " ""
run "sum<2 -> <1" "sum(pleine) < 2L" "sum(pleine) < 1L"
run "sum<2 -> <3" "sum(pleine) < 2L" "sum(pleine) < 3L"
run "positions[k]->k" "positions[k])" "k)"
run "appel retire" "if (length(mp)) return(refus(mp))" ""
run "mot du motif" "la premiere\"" "la premier\""

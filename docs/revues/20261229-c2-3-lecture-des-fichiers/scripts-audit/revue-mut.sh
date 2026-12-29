export LC_ALL=C.UTF-8
cd /tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais
rm -rf mu; git clone -q ../revue-audit mu; cd mu
m(){ git checkout -q -- R/engine.R; python3 -I - "$2" "$3" <<'P'
import sys
p="R/engine.R"; s=open(p,encoding="utf-8").read(); a,b=sys.argv[1:3]
assert s.count(a)==1,(s.count(a),a); open(p,"w",encoding="utf-8").write(s.replace(a,b))
P
[ $? = 0 ] || { echo "$1 NON POSE"; return; }
Rscript tests/test_unitaires.R --parallele=4 --fichiers=test_controles_entree,test_lecture_csv,test_entetes_triangle,test_integrite_classeur > ../mu.log 2>&1; echo "$1 code $? : $(grep -E '[1-9][0-9]* echec\(s\),' ../mu.log | tail -1)"; }
m temoin "## 7. LECTURE D'UN JEU DE DONNEES" "## 7. LECTURE  D'UN JEU DE DONNEES"
m impaires 'if (length(impaires) %% 2 == 1)' 'if (FALSE)'
m longueur 'autres <- pleines[nc[pleines] != n]' 'autres <- pleines[nc[pleines] > n]'
m octetnul 'if (!is.na(nul))' 'if (FALSE)'
m annees_seuil 'length(x) >= 5L && !any(.valeurs' 'length(x) >= 9L && !any(.valeurs'
m annees_transpose 'le triangle est",' 'le triangle  est",'
m ordre_annees 'if (length(ent$motif)) return(refus(ent$motif))' 'if (FALSE) return(refus(ent$motif))'
m avert_ok 'avertissements = c(v$avertissements, if (v$ok) ent$avertissement)' 'avertissements = v$avertissements'
m crc_feuille '.xlsx_controler_integrite(d, feuille$partie, central)' 'invisible(NULL)'
m doublon 'if (length(doublon))' 'if (FALSE)'
m masque 'if (etat != "visible")' 'if (etat == "hidden")'
m rang_state 'noms <- sub("[[:space:]]*=.*$", "", .xlsx_paires(entieres[rang]))' 'noms <- sub("[[:space:]]*=.*$", "", .xlsx_paires(entieres[1L]))'
m lf 'admis <- code %in% c(9, 10) &' 'admis <- code %in% c(9, 10, 13) &'

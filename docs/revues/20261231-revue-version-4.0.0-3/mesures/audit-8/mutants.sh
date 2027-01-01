T=test_controles_entree.R
bash mut.sh "770 condition valeur retiree" R/engine.R "autres <- autres[vapply(autres, function(j) !all(.cellules_vides(.cellules_nettoyees(df[[j]]))), NA)]" "" $T
bash mut.sh "770 position apres retrait" R/engine.R "      k <- lv\$gardees[autres]" "      k <- autres" $T
bash mut.sh "770 emise malgre refus" R/engine.R "if (length(err)) character(0) else avert_lecture" "avert_lecture" $T
# garde
rm -rf mu; cp -r depot mu; (cd mu; sed -i 's/OT\$garde_ecrasement(OPT_SORTIE/identity(OPT_SORTIE/' tests/tableau_levee_mw04.R; printf 'SORTIE <- "--sortie"\n' > tests/tableau_nouveau.R; echo "## garde retiree de tableau_levee_mw04 + script non inscrit"; Rscript tests/unitaires/test_garde_ecrasement.R 2>&1 | grep -aE "ECHEC|assertions :" | cut -c1-260)
# app : virgule et B(2)(e) retirees, avertissement non affiche
rm -rf mu; cp -r depot mu; (cd mu; python3 - <<'P'
s=open('app.R',encoding='utf8').read()
i=s.index('AIDE_VIRGULE)))'); s=s[:i]+'"")))'+s[i+len('AIDE_VIRGULE)))'):]
a='"B(2)(e)) ; l\'outil ne le verifie pas.",'; assert a in s; s=s.replace(a,'"B(2)(e)).",')
open('app.R','w',encoding='utf8').write(s)
e=open('R/engine.R',encoding='utf8').read(); a='    if (length(autres)) {\n      k <- lv'; assert a in e
open('R/engine.R','w',encoding='utf8').write(e.replace(a,'    if (FALSE) {\n      k <- lv'))
P
echo "## app : virgule triangle, B(2)(e), information eteinte"; Rscript tests/unitaires/test_application_partie_2.R 2>&1 | grep -aE "ECHEC|assertions :|Error" | cut -c1-260)
echo "## etat final application_partie_2"; (cd depot; Rscript tests/unitaires/test_application_partie_2.R 2>&1 | tail -4; git status --short)
echo FIN

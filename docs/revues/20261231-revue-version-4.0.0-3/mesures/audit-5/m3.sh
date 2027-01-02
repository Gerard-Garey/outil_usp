#!/usr/bin/env bash
# Essais courts des scripts de mesure a la tete, puis ecrasement d'un tableau vise, puis reference en trop (D-193), puis README modifie.
A=/tmp/claude-0/s/250433500012/scratchpad/aud7c/_audit
export LC_ALL=C.UTF-8
while pgrep -f "_audit/chaine.sh|/m6.sh" > /dev/null; do sleep 3; done
cd $A/c2
e(){ nom=$1; shift; s=$(date +%s); timeout 300 Rscript "$@" > $A/essai-$nom.txt 2>&1; rc=$?; echo "$nom rc=$rc $(( $(date +%s)-s ))s :: $(grep -E 'INTEGRITE|ECHEC|REFUS|Error|incoheren' $A/essai-$nom.txt | tail -2 | cut -c1-260 | tr '\n' '|')"; }
{
e db tests/double_bootstrap_mw.R --essai --R 2
e civ tests/couverture_ic_sigma_t8.R --essai --R 1
e pf tests/puissance_t8.R --familles --essai --n 1
e tf tests/taux_franchissement_reperes.R --essai --jeu J1
e cal tests/mesure_calendaire_t8.R --essai --travail $A/trav --R 2
e cor tests/mesure_correlation_cvm_ad_t8.R --essai
e dw tests/mesure_dw_rho_negatif_t8.R --essai
e env tests/mesure_enveloppe_qq_t8.R --essai
e bd tests/mesure_b_dossier_t8.R --essai
e imb tests/couverture_ic_sigma_mw_imbrique_t8.R --essai
e mw tests/couverture_ic_sigma_mw_t8.R --essai
e prev tests/p_conditionnelle_regime_t8.R --prevol --jeu J1 --R 20
echo "--- tableau vise : sans --remplacer, garde en place"
T=docs/tableaux/20261231-issue749-lignes-colonnes-masquees.md
e t749g tests/tableau_lecture_fichiers.R --issue 749 --sortie $T; md5sum $T
sed -i 's/^  invisible(OT\$garde_ecrasement(SORTIE.*$//' tests/tableau_lecture_fichiers.R
e t749s tests/tableau_lecture_fichiers.R --issue 749 --sortie $T; md5sum $T; git diff --stat -- $T | cat; git diff -U0 -- $T | grep '^[-+]' | cut -c1-200
git checkout -q -- tests docs
echo "--- D-193 : une reference de plus"
cp tests/reference/reserve2.rds tests/reference/cas_en_trop.rds
for t in test_inoperance test_p_famille test_verdict_sensible_mc; do e d193-$t tests/unitaires/$t.R; done
rm tests/reference/cas_en_trop.rds
echo "--- README : exemple casse"
python3 -I - <<'P'
f='README.md'; s=open(f,encoding='utf-8').read(); n=s.count('engine_lire_csv('); s=s.replace('engine_lire_csv(','read.csv('); open(f,'w',encoding='utf-8').write(s); print('remplacements', n)
P
git diff --stat | cat
timeout 900 Rscript tests/unitaires/test_application.R > $A/essai-readme.txt 2>&1; echo "test_application rc=$? :: $(grep -E '\[ECHEC\]|TOTAL' $A/essai-readme.txt | cut -c1-250 | tr '\n' '|')"
git checkout -q -- README.md
} > $A/m3.out 2>&1

S=/tmp/claude-0/s/250433500012/scratchpad; cd $S/clone-audit; export LC_ALL=C.UTF-8
for f in test_rapport_html test_application test_application_partie_2; do echo "## $f"; Rscript tests/unitaires/$f.R > $S/audit-fin/$f.log 2>&1; echo "rc=$?"; tail -3 $S/audit-fin/$f.log; grep -i "ECHEC  \|saute\|non installe" $S/audit-fin/$f.log | head -5; done
echo "## concordance"; Rscript tests/concordance_doc_moteur.R --strict 2>&1 | tail -6
# tests nouveaux contre l'ancien code (48e7114e)
rm -rf $S/clone-mut; git clone -q . $S/clone-mut; cd $S/clone-mut; git checkout -q d422abbb 2>/dev/null || git fetch -q /home/user/outil_usp d422abbb
git show 48e7114e:R/engine.R > R/engine.R; git show 48e7114e:R/display_helpers.R > R/display_helpers.R; md5sum R/engine.R
for f in test_controles_entree test_controles_entree_partie_2 test_series_ts test_rapport_html; do echo "## ancien code : $f"; Rscript tests/unitaires/$f.R > $S/audit-fin/mut_$f.log 2>&1; echo "rc=$?"; tail -3 $S/audit-fin/mut_$f.log; done
echo FIN

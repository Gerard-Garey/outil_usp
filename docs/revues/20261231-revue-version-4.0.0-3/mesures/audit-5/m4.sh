#!/usr/bin/env bash
A=/tmp/claude-0/s/250433500012/scratchpad/aud7c/_audit
export LC_ALL=C.UTF-8
while pgrep -f "_audit/chaine.sh|/m3.sh" > /dev/null; do sleep 3; done
cd $A/c2; git status --short > $A/m4.out
s=$(date +%s); Rscript tests/test_unitaires.R --fichiers=test_entetes_triangle,test_integrite_classeur,test_juger_batterie_windows,test_lecture_csv,test_outdec,test_rapport_html,test_series_ts,test_statistiques,test_tables_mw,test_textes_inconditionnels,test_transmission_arguments,test_verdict_sensible_mc,test_volumes_constants > $A/sequentiel.txt 2>&1
echo "sequentiel rc=$? $(( $(date +%s)-s ))s"  >> $A/m4.out; grep -E '^TOTAL|ECHEC|XPASS|saute' $A/sequentiel.txt | cut -c1-250 >> $A/m4.out

#!/usr/bin/env bash
A=/tmp/claude-0/s/250433500012/scratchpad/aud7c/_audit
export LC_ALL=C.UTF-8
while pgrep -f "_audit/chaine.sh|/m3.sh|/m4.sh" > /dev/null; do sleep 3; done
cd $A/c2; : > $A/m5.out
for t in tableau_levee_mw04 tableau_refus_xiv1; do s=$(date +%s); timeout 600 Rscript tests/$t.R > $A/$t.txt 2>&1; echo "$t rc=$? $(( $(date +%s)-s ))s $(tail -1 $A/$t.txt)" >> $A/m5.out; done

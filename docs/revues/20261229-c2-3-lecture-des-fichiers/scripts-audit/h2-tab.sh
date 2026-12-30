export LC_ALL=C.UTF-8; cd /tmp/claude-0/s/458166311886/scratchpad/audit-h2
for n in 718-colonne-en-plus 717 718 719 720 721; do Rscript tests/tableau_lecture_fichiers.R --issue $n > ../audit-h2-log/t-$n.md 2> ../audit-h2-log/t-$n.err; echo "$n EXIT $?" >> ../audit-h2-log/tab.log; done; echo FINI >> ../audit-h2-log/tab.log

# Rejeu de la replication 96 de J1 a quatre etats du moteur (commande executee, clone du depot dans cl/)
run(){ c=$1; n=$2; git clone -q cl rep_$n && git -C rep_$n checkout -q $c && (cd rep_$n && LC_ALL=C.UTF-8 Rscript tests/calibration_mc_t8.R --jeu J1 --R 2000 --tranche 96/2000 --sortie-tranche ../rejeu_$n.txt > ../rejeu_$n.log 2>&1; echo "$n $c $? $(md5sum < R/engine.R)"); }
run 66502cac anc & run 74543865~1 av712 & run 74543865 ap712 & run HEAD tete & wait

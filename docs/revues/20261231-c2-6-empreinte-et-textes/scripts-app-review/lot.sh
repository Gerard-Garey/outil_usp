W=/tmp/claude-0/s/943210696692/scratchpad/app-review; cd $W/js; D=$W/head/tests/donnees
j() { export OBJETS=$W/obj/$1; rm -rf $OBJETS; mkdir -p $OBJETS; shift; bash jouer.sh "$@" > /dev/null 2>&1; }
( j p1366 p1366 $W/head parcours.js 17521 premium 1366 - 999; j p390 p390 $W/head parcours.js 17522 premium 390 - 999 ) &
( j r21366 r21366 $W/head parcours.js 17523 reserve2 1366 - 999; j r2390 r2390 $W/head parcours.js 17524 reserve2 390 - 999 ) &
( j r11366 r11366 $W/head parcours.js 17525 reserve1 1366 - 999; j pi1366 pi1366 $W/head parcours.js 17526 premium 1366 $D/donnees_ln_interieur.csv 999; j r2t r2t $W/head parcours.js 17527 reserve2 1366 $D/triangle_mw_trapeze.csv 999 ) &
wait; echo FINI

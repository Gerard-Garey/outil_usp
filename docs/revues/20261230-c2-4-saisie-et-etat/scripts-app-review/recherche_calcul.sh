#!/usr/bin/env bash
# "Aucun calcul hors du moteur" : lignes ajoutees d'app.R et de R/display_helpers.R qui appellent une fonction quantitative.
#   recherche_calcul.sh <copie du depot> <base> <tete>
git -C "$1" diff -U0 "$2" "$3" -- app.R R/display_helpers.R | grep '^+' | grep -v '^+ *#' |
  grep -nE '\b(mean|var|sd|sum|sqrt|exp|log|quantile|median|p(norm|t|f|chisq)|q(norm|t|f|chisq)|runif|rnorm|sample|optim|lm|round|cumsum|tapply|rowSums|colSums)\(|0[.,]05|0[.,]10|\*|/ ' || echo "aucune"

source("R/charger_moteur.R"); charger_moteur()
seuil_S <- function(T, a) { d <- .mk_loi_exacte(T); ss <- sort(unique(abs(d$S)))
  p <- vapply(ss, function(s) sum(d$prob[abs(d$S) >= s]), 0); max(p[p < a]) }
for (T in 8:15) cat(T, sprintf("%.5f %.5f", seuil_S(T,.10), seuil_S(T,.05)), "\n")

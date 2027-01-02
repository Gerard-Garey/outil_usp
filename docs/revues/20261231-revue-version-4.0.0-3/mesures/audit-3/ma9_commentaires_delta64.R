# MA-9 : (a) chiffres des commentaires relus (engine.R:4697-4708, 8165-8172) ; (b) T et delta_equiv integer64 au moteur courant et a celui de 4c5423d2
.libPaths(c("/tmp/claude-0/s/250433500012/scratchpad/aud7a-lib", .libPaths()))
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv"); f <- usp_ajuster(d$xt, d$yt)
cat("(a) mean(z)", mean(f$z), " somme(z^2)-T", sum(f$z^2)-8, " relatif", (sum(f$z^2)-8)/8, "\n")
b <- usp_bootstrap(f, B=999, progres=FALSE); del <- b$delta_boot; mz <- if (!is.null(b$stats_boot) && "MeanZ" %in% colnames(b$stats_boot)) b$stats_boot[,"MeanZ"] else rowMeans(b$z_boot)
cat("    delta*=1 :", sum(del==1), " delta*=0 :", sum(del==0), " interieur :", sum(del>0&del<1), " sd moyenne z* a 1 :", sd(mz[del==1]), " a 0 :", sd(mz[del==0]), "\n")
for (e in c(1e-7,5e-7,9e-7)) { k <- usp_noyau(d$xt, d$yt, 1-e, f$gamma); cat("    1-delta =", e, " mean(z) =", mean(k$z), "\n") }
suppressMessages(loadNamespace("bit64"))
di <- read.csv("tests/donnees/donnees_ln_interieur.csv")
anc <- new.env(parent=globalenv()); charger_moteur("/tmp/claude-0/s/250433500012/scratchpad/aud7a-mes/engine_4c5423d2.R", dans=anc)
TO <- "Equivalence de la constante a zero (TOST)"
g <- function(m, ...) { r <- suppressWarnings(m$run_engine(di$xt, di$yt, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31", ...)); if (!r$ok) return(cat("REFUS", substr(r$validation$erreurs,1,200), "\n")); l <- Filter(function(l) identical(l$test, TO), r$tests)[[1]]; cat(sprintf("sigma %.10f T %s ; TOST %s stat %s p %s %s\n", r$parametre_final$sigma_usp, format(unclass(r$metadata$T)), l$type, format(l$stat), format(l$p_retenue), l$verdict)) }
cour <- globalenv(); i64 <- bit64::as.integer64
for (nm in c("courant","4c5423d2")) { m <- if (nm=="courant") cour else anc; cat("(b)", nm, "\n")
 cat("  T=6 double     : "); g(m, T=6); cat("  T=6 integer64  : "); g(m, T=i64(6))
 for (de in c(9, 12, 15, 20)) { cat("  Delta =", de, "double    : "); g(m, delta_equiv=de); cat("  Delta =", de, "integer64 : "); g(m, delta_equiv=i64(de)) } }

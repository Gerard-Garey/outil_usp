# MA-3 : arguments scalaires integer64 (bit64 reel ou non charge)
.libPaths(c("/tmp/claude-0/s/250433500012/scratchpad/aud7a-lib", .libPaths()))
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv"); X <- d$xt; Y <- d$yt
ln <- function(...) { l <- modifyList(list(xt=X, yt=Y, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31"), list(...)); suppressWarnings(tryCatch(do.call(run_engine, l), error=function(e) list(ok=FALSE, validation=list(erreurs=paste("ERREUR R", conditionMessage(e)))))) }
lig <- function(r, n) Filter(function(l) identical(l$test, n), r$tests)[[1]]
TO <- "Equivalence de la constante a zero (TOST)"
voir <- function(nom, r) if (isTRUE(r$ok)) { l <- lig(r, TO); cat(sprintf("%-46s T metadata %s, length(xt) retenue %d, premiere annee %.2f, sigma_USP %.10f ; TOST %s p %.4g %s\n   %s\n", nom, format(unclass(r$metadata$T)), length(r$donnees$xt), r$donnees$xt[1], r$parametre_final$sigma_usp, l$type, l$p_retenue, l$verdict, substr(l$detail, 1, 170))) } else cat(nom, "REFUS", substr(r$validation$erreurs, 1, 260), "\n")
i64 <- function(v) { source("tests/outils_classes_simulees.R", local=TRUE); simuler_integer64(v) }
cat("--- bit64 non charge\n")
voir("T = 6 (double)", ln(T=6)); voir("T = 6 integer64", ln(T=i64(6)))
voir("delta_equiv = 40 (double)", ln(delta_equiv=40)); voir("delta_equiv = 40 integer64", ln(delta_equiv=i64(40)))
suppressMessages(loadNamespace("bit64")); 
cat("--- bit64 charge\n")
voir("T = 6 integer64", ln(T=bit64::as.integer64(6)))
voir("T = 5 integer64", ln(T=bit64::as.integer64(5)))
voir("T = 8 integer64", ln(T=bit64::as.integer64(8)))
voir("delta_equiv = 40 integer64", ln(delta_equiv=bit64::as.integer64(40)))
voir("delta_equiv = 200 (double)", ln(delta_equiv=200)); voir("delta_equiv = 200 integer64", ln(delta_equiv=bit64::as.integer64(200)))
cat("--- entree : app.R transmet-elle un integer64 ? non (numericInput rend un double ou un entier R)\n")

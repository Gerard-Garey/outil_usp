S <- "/tmp/claude-0/s/384839443229/scratchpad"; setwd(file.path(S,"audit721"))
source("R/charger_moteur.R"); charger_moteur()
D <- file.path(S,"actuary721")
sg <- function(v) tryCatch(run_engine(methode="premium", nature_donnees="brutes", xt=v$xt, yt=v$yt, segment=1, annexe="II", B=99, seed=20260831, date_reference="2026-12-31")$parametre_final$sigma_usp, error=function(e) conditionMessage(e))
li <- function(f) { r <- tryCatch(engine_lire_xlsx(f), error=function(e) conditionMessage(e))
 if (is.data.frame(r)) { v <- engine_lire_donnees_csv(r); cat(basename(dirname(f)), basename(f), "lu", v$ok, encodeString(names(r)[ncol(r)]), encodeString(as.character(r[[ncol(r)]][1])), if (v$ok) format(sg(v),digits=10) else v$erreurs, "\n") } else cat(basename(dirname(f)), basename(f), "REFUS", regmatches(r, regexpr("\\([^()]*\\)", r)), "\n") }

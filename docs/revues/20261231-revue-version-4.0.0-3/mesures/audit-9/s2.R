setwd("/tmp/claude-0/s/250433500012/scratchpad/clone-audit")
source("R/charger_moteur.R"); m <- new.env(parent=globalenv()); charger_moteur("R/engine.R", dans=m)
for (f in list.files("/tmp/claude-0/s/250433500012/scratchpad/audit-fin/x", full.names=TRUE)) {
 cat("==", basename(f), "\n"); r <- tryCatch(m$engine_lire_xlsx(f), error=function(e) e)
 if (inherits(r,"error")) { cat("  ", class(r)[1], substr(conditionMessage(r),1,260), "\n"); next }
 q <- m$engine_lire_donnees_csv(r); cat(sprintf("  %s n=%s err=%s\n  av=%s\n", q$ok, q$n, substr(paste(q$erreurs,collapse="|"),1,300), substr(paste(q$avertissements_lecture,collapse="|"),1,170))) }

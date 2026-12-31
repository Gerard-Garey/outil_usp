S <- "/tmp/claude-0/s/250433500012/scratchpad/act3/"; source(paste0(S,"depot/R/charger_moteur.R")); av <- charger_moteur(paste0(S,"depot/R/engine.R"),NULL); ap <- charger_moteur(paste0(S,"proto/R/engine.R"),NULL)
f <- list.files(paste0(S,"depot/tests/donnees"),"xlsx$",recursive=TRUE,full.names=TRUE)
g <- function(m,x) tryCatch({d <- m$engine_lire_xlsx(x); list(d, if (any(c("j0","i") %in% names(d))) m$engine_lire_triangle(d) else m$engine_lire_donnees_csv(d))}, error=function(e) conditionMessage(e))
r <- vapply(f,function(x) identical(g(av,x),g(ap,x)),NA); cat(length(f),"classeurs, identiques :",sum(r),"\n"); print(basename(f[!r]))

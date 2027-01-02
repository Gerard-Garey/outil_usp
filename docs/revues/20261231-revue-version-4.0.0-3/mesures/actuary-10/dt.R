setwd("/home/user/outil_usp"); source("R/charger_moteur.R")
for (f in c("../../../tmp/claude-0/s/692414190370/scratchpad/lotA/mes/engine_avant.R")) { e<-new.env(); charger_moteur(normalizePath(f),e)
 d<-read.csv("tests/donnees/donnees_ln.csv"); for (dt in list(data.table::data.table(xt=d$xt,yt=d$yt), data.table::data.table(z=1:8,xt=d$xt,yt=d$yt))) print(tryCatch(e$engine_lire_donnees_csv(dt)$ok,error=conditionMessage)) }

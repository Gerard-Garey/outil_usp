setwd("/tmp/claude-0/s/384839443229/scratchpad/audit720"); source("R/charger_moteur.R"); charger_moteur()
E <- "/tmp/claude-0/s/384839443229/scratchpad/audit720-essais"
# locale C
r<-engine_lire_xlsx(file.path(E,"w/opx_visible2.xlsx")); x<-attr(r,"feuille_lue"); print(Encoding(x)); print(charToRaw(x)[1:12]); print(identical(x,readRDS(file.path(E,"nom.rds"))))

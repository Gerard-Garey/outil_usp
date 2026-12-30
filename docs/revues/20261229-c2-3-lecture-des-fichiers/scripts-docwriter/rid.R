setwd("/tmp/claude-0/s/384839443229/scratchpad/regen"); source("R/charger_moteur.R"); charger_moteur("/tmp/claude-0/s/743482382977/scratchpad/doc/engine_main.R")
for (f in c("rid","rel_coup2")) print(engine_lire_xlsx(sprintf("/tmp/claude-0/s/743482382977/scratchpad/doc/m/%s.xlsx", f))$xt[1])

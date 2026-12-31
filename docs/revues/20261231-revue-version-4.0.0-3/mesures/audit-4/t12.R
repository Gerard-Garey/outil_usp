source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R"); setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/s")
for (f in c("deux","rel_absente","type_inattendu","type_strict","type_dialogue")) { serie(paste0(f,".xlsx")); cat("   feuille lue :", tryCatch(attr(engine_lire_xlsx(paste0(f,".xlsx")),"feuille_lue"), error=conditionMessage), "\n") }

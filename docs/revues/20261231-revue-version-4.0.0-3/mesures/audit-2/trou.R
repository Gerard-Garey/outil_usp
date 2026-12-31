setwd("/tmp/claude-0/s/133555905580/scratchpad/aud749/depot"); source("R/charger_moteur.R")
x<-'<worksheet><cols><col min="1" max="1" width="9"/></cols><sheetData><row r="1"><c r="A1"><v>1</v></c></row><row r="5" hidden="1"><c r="A5"><v>2</v></c></row><row r="7"><c r="A7"><v>2</v></c></row></sheetData></worksheet>'
for(p in c("../avant.R","R/engine.R","../mut_f/R/engine.R")[-1]){b<-new.env();charger_moteur(p,b);e<-environment(b$run_engine)
print(tryCatch(e$.xlsx_controler_masquage(x,character(0),e$.xlsx_cellules(x)),error=function(z)substr(conditionMessage(z),1,135)))}

R <- "/tmp/claude-0/s/384839443229/scratchpad/audit721-essais/av"
source(file.path(R,"R/charger_moteur.R")); M <- new.env(); charger_moteur(file.path(R,"R/engine.R"), M)
for(f in c(Sys.glob("*.xlsx"),Sys.glob("re/*.xlsx"))){d<-tryCatch(M$engine_lire_xlsx(f),error=conditionMessage);if(is.data.frame(d)){v<-M$engine_lire_donnees_csv(d);cat(f,"lu ok=",v$ok,v$xt[1:2],encodeString(names(d)),encodeString(d$note[1]),v$erreurs,"\n")}else cat(f,substr(d,1,170),"\n")}

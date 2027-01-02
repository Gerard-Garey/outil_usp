setwd("/tmp/claude-0/s/692414190370/scratchpad/actA/d764"); source("R/charger_moteur.R"); charger_moteur()
for (p in commandArgs(TRUE)) { r <- tryCatch(engine_lire_donnees_csv(engine_lire_xlsx(p)),error=function(e) list(ok=FALSE,erreurs=conditionMessage(e)))
 s <- if(isTRUE(r$ok)) run_engine(r$xt,r$yt,methode="premium",annexe="II",segment=1,date_reference="2026-12-31",B=99,nature_donnees="brutes")
 cat(basename(p),": ok=",r$ok," n=",r$n," ",if(isTRUE(s$ok)) sprintf("sigma=%.10f",s$parametre$sigma_usp) else if(!is.null(s)) paste("calcul refuse:",substr(s$validation$erreurs[1],1,160)) else substr(r$erreurs[1],1,200)," avert:",r$avertissements_lecture,"\n",sep="") }

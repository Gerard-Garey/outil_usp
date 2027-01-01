setwd("c"); source("R/charger_moteur.R"); charger_moteur()
l<-engine_lire_donnees_csv(engine_lire_csv("../lo/f.csv")); r<-run_engine(xt=l$xt,yt=l$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99); cat(l$ok,l$n,sprintf("%.10f",r$parametre_final$sigma_usp),"|",l$avertissements_lecture,"\n")
print(tryCatch(engine_lire_xlsx("../lo/f.xlsx"),error=function(e) c(class(e)[1],substr(conditionMessage(e),1,170))))
d<-data.frame(t=1:8,xt=1:8,yt=1:8); attr(d,"colonnes_masquees")<-3L; print(attr(d[,c("t","xt","yt")],"colonnes_masquees")); print(engine_lire_donnees_csv(d)$ok)

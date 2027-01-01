setwd("c"); source("R/charger_moteur.R"); charger_moteur()
d<-read.csv("tests/donnees/donnees_ln.csv"); d<-rbind(data.frame(t=c(-1,0),xt=c(95,99),yt=c(85,60)),d); engine_ecrire_xlsx(d,"../lo/src.xlsx")

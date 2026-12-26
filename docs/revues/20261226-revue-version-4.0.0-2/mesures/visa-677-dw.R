setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
f <- usp_ajuster(c(50,80,120,200,300,150,90,60),c(29.92,56.9,101.25,123.06,207.23,105.91,68.59,40.05))
Y <- engine_sous_graine(20260927, t(vapply(1:2000,function(b) usp_simuler(f),numeric(8))))
E <- sweep(sweep(log(Y),2,log(f$beta*f$x)-1/(2*f$pi)),2,sqrt(f$pi),"*")
p <- apply(E,1,dw_p_exacte); br <- read.delim("docs/tableaux/20261226-issue297-calibration-famille-ln-brut.tsv",check.names=FALSE)
for (j in c("J1","J2")) { b<-br[br$jeu==j,]; b<-b[order(b$b),]; q<-b[["p_retenue:Autocorrelation d'ordre 1 (Durbin-Watson)"]]
 for (a in c(.1,.05)) { D<-(q<a-1e-12)-(p<a); cat(j,a,"ideal",sum(p<a),"retenue",sum(q<a-1e-12),"corrige",round(a+mean(D),4),"se",round(sd(D)/sqrt(2000),4),"\n") } }

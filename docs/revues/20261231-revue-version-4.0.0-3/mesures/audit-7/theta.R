source("depot/R/charger_moteur.R"); source("depot/tests/outils_classes_simulees.R"); i64<-simuler_integer64
ch <- function(f){e<-new.env(parent=globalenv());charger_moteur(f,dans=e);e}
AV<-ch("mes/engine_avant.R"); AP<-ch("depot/R/engine.R")
for(j in c("donnees_ln.csv","donnees_ln_interieur.csv")){d<-read.csv(file.path("depot/tests/donnees",j))
for(m in c("AV","AP")) for(th in list(0.1,1,i64(1))){z<-get(m)$run_engine(d$xt,d$yt,methode="premium",segment=1,B=99,nature_donnees="brutes",date_reference="2026-12-31",theta_equiv=th)
cat(j,m,class(th),if(z$ok){l<-Filter(function(l)grepl("TOST",l$test),z$tests)[[1]];paste("p",signif(unclass(l$p_asymptotique),5),l$verdict)}else substr(z$validation$erreurs,1,110),"\n")}}

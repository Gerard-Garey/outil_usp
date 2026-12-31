options(width=200)
a <- commandArgs(TRUE); setwd(a[1])
source("R/charger_moteur.R"); e<-charger_moteur(); source("R/display_helpers.R")
ln<-read.csv("tests/donnees/donnees_ln.csv"); li<-read.csv("tests/donnees/donnees_ln_interieur.csv")
tri<-as.matrix(read.csv("tests/donnees/triangle_mw.csv")[,-1]); dimnames(tri)<-NULL
trap<-as.matrix(read.csv("tests/donnees/triangle_mw_trapeze.csv")[,-1]); dimnames(trap)<-NULL
R <- list(
 premium=run_engine(ln$xt,ln$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=999,seed=20260831),
 reserve1=run_engine(ln$xt,ln$yt,methode="reserve1",segment=1,annexe="II",date_reference="2026-12-31",B=999,seed=20260831),
 interieur=run_engine(li$xt,li$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=999,seed=20260831),
 reserve2=run_engine(methode="reserve2",triangle=tri,segment=1,annexe="II",date_reference="2026-12-31",B=999,seed=20260831),
 trapeze=run_engine(methode="reserve2",triangle=trap,segment=1,annexe="II",date_reference="2026-12-31",B=999,seed=20260831))
saveRDS(R, a[2])
for(n in names(R)) cat(n, R[[n]]$ok, sprintf("%.10f",R[[n]]$parametre_final$sigma_usp), engine_empreinte(R[[n]])$resultat, engine_empreinte(R[[n]])$donnees,"\n")

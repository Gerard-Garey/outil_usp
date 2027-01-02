setwd("/tmp/claude-0/s/133555905580/scratchpad/aud749/depot"); source("R/charger_moteur.R");b<-new.env();charger_moteur("R/engine.R",b)
d<-b$engine_lire_xlsx("../x/xw_col0.xlsx"); s<-function(d){r<-b$engine_lire_donnees_csv(d); if(!r$ok) return("refus"); z<-b$run_engine(methode="premium",nature_donnees="brutes",xt=r$xt,yt=r$yt,segment=1,annexe="II",B=99,seed=1,date_reference="2026-12-31"); z$parametre_final$sigma_usp}
print(s(d)); d$t<-NULL; print(s(d),digits=10)

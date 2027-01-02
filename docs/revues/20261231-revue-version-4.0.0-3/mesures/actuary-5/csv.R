W<-getwd(); setwd("depot"); source("R/charger_moteur.R"); charger_moteur()
for(f in c("LO_filtre","LO_plan","L01_h1_defaut","T01_j67_defaut")){ d<-engine_lire_csv(file.path(W,"csv",paste0(f,".csv"))); tri<-startsWith(f,"T"); r<-if(tri) engine_lire_triangle(d) else engine_lire_donnees_csv(d)
z<-if(tri) run_engine(triangle=r$triangle,methode="reserve2",segment=1,annexe="II",date_reference="2026-12-31",B=99) else run_engine(xt=r$xt,yt=r$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99)
cat(f,r$ok,if(tri) dim(r$triangle) else r$n,sprintf("%.10f",z$parametre_final$sigma_usp),length(r$avertissements_lecture),"\n")}

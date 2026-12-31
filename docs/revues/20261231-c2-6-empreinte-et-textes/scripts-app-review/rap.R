a<-commandArgs(TRUE); setwd(a[1]); library(plotly,warn.conflicts=FALSE); source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
H<-readRDS(a[2]); for(n in names(H)){ res<-H[[n]]; e0<-engine_empreinte(res)$resultat; tb<-engine_table_tests(res); s<-selection_defaut(tb); s$garde<-TRUE
 r<-rapport_html(res,s,sprintf("%s/s/%s-%s.html",a[3],a[4],n)); cat(n,r$mode,r$n_retenus,r$empreintes$resultat, identical(e0,engine_empreinte(res)$resultat),"\n")
 utils::write.csv(tb,sprintf("%s/s/%s-%s.csv",a[3],a[4],n),row.names=FALSE)}

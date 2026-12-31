a<-commandArgs(TRUE); setwd(a[1]); source("R/charger_moteur.R"); charger_moteur()
for (f in sort(list.files(a[2],"xlsx$",full.names=TRUE))) { n<-sub(".xlsx","",basename(f)); tri<-startsWith(n,"T")
 r<-tryCatch({d<-engine_lire_xlsx(f); if(tri) engine_lire_triangle(d) else engine_lire_donnees_csv(d)},error=function(e) list(ok=FALSE,erreurs=conditionMessage(e)))
 if(isTRUE(r$ok)){ z<-if(tri) run_engine(triangle=r$triangle,methode="reserve2",segment=1,annexe="II",date_reference="2026-12-31",B=99) else run_engine(xt=r$xt,yt=r$yt,methode=if(length(a)>2) a[3] else "premium",segment=1,annexe="II",nature_donnees=if(length(a)>2) NULL else "brutes",date_reference="2026-12-31",B=99)
  cat(sprintf("%-26s n=%s %s sigma=%s\n",n,if(tri) paste(dim(r$triangle),collapse="x") else r$n, if(isTRUE(z$ok)) "ok" else "REFUS", format(z$parametre_final$sigma_usp,digits=10)))
 } else cat(sprintf("%-26s REFUS %s\n",n,substr(paste(r$erreurs,collapse=" | "),1,170)))}

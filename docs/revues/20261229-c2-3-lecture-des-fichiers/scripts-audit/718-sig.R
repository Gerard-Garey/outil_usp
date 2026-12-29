S <- "/tmp/claude-0/s/743482382977/scratchpad"
TRA <- readLines(file.path(S,"audit718b/tests/donnees/triangle_mw_trapeze.csv")); h<-sub("^[^,]*,","",TRA); p<-sub(",.*$","",TRA)
cas <- list(ref=TRA, annee18=paste(c("annee",1:8),h,sep=","), annee2017=paste(c("annee",2017:2024),h,sep=","), fin=paste(h,c("annee",2017:2024),sep=","), j0=paste(p,c("j0",10:17),sub("^[^,]*,","",h),sep=","), dev=paste(p,c("dev",10:17),sub("^[^,]*,","",h),sep=","))
for (d in c("audit718b_essais/av","audit718b")) { setwd(file.path(S,d)); source("R/charger_moteur.R"); charger_moteur()
 for(n in names(cas)){f<-tempfile();writeLines(cas[[n]],f);r<-engine_lire_triangle(engine_lire_csv(f))
  if(!r$ok){cat(d,n,"REFUS",substr(r$erreurs[1],1,70),"\n");next}
  x<-suppressWarnings(run_engine(methode="reserve2",triangle=r$triangle,segment=1,annexe="II",B=99,seed=20260831,date_reference="2026-12-31"))
  cat(d,n,if(x$ok)format(x$parametre_final$sigma_usp,digits=10) else x$validation$erreurs,"\n")}}
# motif mot pour mot
a<-readLines(file.path(S,"rapports/actuary-3-questions-audit-718.md")); a<-sub("^> `(.*)`$","\\1",grep("^> `Colonne %d",a,value=TRUE))
b<-all.names; g<-body(get(".motif_colonne_annees",envir=environment(run_engine))); t<-eval(g[[length(g)]][[2]])
cat("motif identique a l'avis :",identical(a,t),nchar(a),"\n")

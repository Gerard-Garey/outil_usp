# part des p-values qui changent entre comptage exact et a la tolerance, chaque statistique, 24 graines
source("R/charger_moteur.R"); charger_moteur(); E<-environment(run_engine)
OT<-new.env(); sys.source("tests/outils_tests.R",OT); CAT<-get("MW_CATALOGUE_MC",E)
q<-vapply(CAT,function(e) e$queue,""); print(q)
p<-function(v,q){N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max"); switch(q,haute=u/N,haut=u/N,basse=d/N,bas=d/N,deux=pmin(2*pmin(u,d),N)/N,stop(q))}
o<-parallel::mclapply(c(101:112,201:212),function(s){z<-suppressWarnings(run_engine(methode="reserve2",triangle=OT$.tri,segment=1,annexe="II",B=999,seed=s,date_reference="2026-12-31"));b<-z$bootstrap
 vapply(names(CAT),function(k){v<-c(b$stats_obs[[k]],b$stats_boot[,k]);mean(p(v,q[[k]])!=p(E$engine_aplatir_ex_aequo(v),q[[k]]))},0)},mc.cores=4)
m<-simplify2array(o); print(round(cbind(moy=rowMeans(m),max=apply(m,1,max)),4))

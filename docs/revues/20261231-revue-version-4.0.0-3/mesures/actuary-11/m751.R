source("R/charger_moteur.R"); charger_moteur(); E<-environment(run_engine)
OT<-new.env(); sys.source("tests/outils_tests.R",OT)
p<-function(v){N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max");pmin(2*pmin(u,d),N)/N}
o<-parallel::mclapply(c(101:112,201:212),function(s){z<-suppressWarnings(run_engine(methode="reserve2",triangle=OT$.tri,segment=1,annexe="II",B=999,seed=s,date_reference="2026-12-31"));b<-z$bootstrap
 v<-c(b$stats_obs$CorrDev,b$stats_boot[,"CorrDev"]);a<-p(v);w<-p(E$engine_aplatir_ex_aequo(v));c(ch=mean(a!=w),d10=mean(w<.1)-mean(a<.1),d05=mean(w<.05)-mean(a<.05))},mc.cores=4)
m<-t(simplify2array(o)); print(colMeans(m)); print(apply(m,2,range))

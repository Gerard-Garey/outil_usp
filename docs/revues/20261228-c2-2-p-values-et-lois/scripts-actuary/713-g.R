source("charger_moteur.R"); M<-list(avant=charger_moteur("e713.R",NULL),apres=charger_moteur("e714.R",NULL)); m<-M$apres
XV <- 100*c(1,1.3,.9,1.6,1.2,2.1,1.5,2.4,1.9,2.8,2.2,3.1,2.6)
for(s in 1:60){ set.seed(s); r<-round(exp(rnorm(13,-.35-.012*(1:13),.12)),4); f<-m$usp_ajuster(XV,XV*r); if(f$delta==1&&!m$engine_ex_aequo(r)){p<-m$mk_p_exacte(r); if(p<.13&&p>.03) break}}
cat("graine",s,"delta",f$delta,"p",p,"\n")
for(n in names(M)){a<-suppressWarnings(M[[n]]$run_engine(xt=XV,yt=XV*r,methode="premium",segment=1,annexe="II",nature_donnees="brutes",B=999,seed=20260831,date_reference="2026-12-31"))
 l<-Filter(function(l) identical(l$mc_nom,"MK"),a$tests)[[1]]; g<-vapply(Filter(function(l) identical(l$fonction,"engine_p_famille"),a$tests),function(l) l$p_mc,0)
 cat(n,format(a$parametre_final$sigma_usp,digits=10),l$estim,l$p_exacte,l$p_mc,l$p_retenue,l$nature_p,l$verdict,"| conj",g,"\n  ",substr(l$detail,1,170),"\n")}

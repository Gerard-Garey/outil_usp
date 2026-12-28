suppressMessages(library(parallel)); source("charger_moteur.R")
M <- list(e0=charger_moteur("e0.R",NULL), e713=charger_moteur("e713.R",NULL), e714=charger_moteur("e714.R",NULL))
run <- function(m,x,r,B=999,seed=20260831,alpha=NULL) { a<-list(xt=x,yt=x*r,methode="premium",segment=1,annexe="II",nature_donnees="brutes",B=B,seed=seed,date_reference="2026-12-31"); if(!is.null(alpha)) a$alpha<-alpha; suppressWarnings(do.call(m$run_engine,a)) }
x8<-c(50,80,120,200,300,150,90,60); r8<-c(.52,.80,.70,.66,.83,.62,.70,.93)
r12<-c(.55,.80,.60,.83,.62,.70,.86,.64,.90,.70,.66,.95)
x12<-c(50,80,120,200,300,150,90,60,240,110,70,180)
x12b<-x12; x12b[10]<-x12b[6]
# Cox-Stuart : T=14 volumes constants, une paire a egalite (m = 6), les six autres croissantes
r14<-c(.55,.57,.59,.61,.63,.65,.67, .55,.70,.72,.74,.76,.78,.80)
cas<-list("jeu"=list("e0",x8,r8),"jeu'"=list("e713",x8,r8),"T12cst"=list("e0",rep(100,12),r12),"T12cst'"=list("e713",rep(100,12),r12),
 "T12var"=list("e0",x12,r12),"T12var'"=list("e713",x12,r12),"T12dup"=list("e0",x12b,r12),"T12dup'"=list("e713",x12b,r12),
 "CS14"=list("e0",rep(100,14),r14),"CS14'"=list("e713",rep(100,14),r14))
o<-mclapply(cas,function(k) run(M[[k[[1]]]],k[[2]],k[[3]]),mc.cores=3)
saveRDS(o,"b.rds")
f<-function(v) if(is.null(v)||is.na(v)) "NA" else if(is.numeric(v)) format(v,digits=4) else v
for(n in names(o)){ r<-o[[n]]; cat("\n##",n,"ok",r$ok,"sig",format(r$parametre_final$sigma_usp,digits=10),"delta",format(r$fit$delta),"\n")
 for(l in r$tests) if(isTRUE(l$mc_nom%in%c("Runs","Runsr","CoxStuart"))||identical(l$fonction,"engine_p_famille")&&grepl("^(B|E|LC)",l$famille))
  cat(sprintf("%-10s %-12s ex=%s mc=%s pmin=%s ret=%s %s inop=%s k=%s stat=%s\n",f(l$mc_nom),l$type,f(l$p_exacte),f(l$p_mc),f(l$p_min),f(l$p_retenue),l$verdict,l$inoperant,f(l$estim),f(l$stat)),
   if(isTRUE(l$mc_nom%in%c("Runs","Runsr","CoxStuart"))&&grepl("'",n)) paste0("   loi: ",l$loi,"\n   det: ",substr(l$detail,1,420),"\n")) }

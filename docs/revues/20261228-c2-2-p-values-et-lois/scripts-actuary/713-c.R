suppressMessages(library(parallel)); source("charger_moteur.R"); m<-charger_moteur("e714.R",NULL)
o<-readRDS("b.rds")
# 1. contrefactuel : p de famille/globale si la ligne entrait par sa p exacte (T12cst)
cf<-function(r,p0,fam=NULL){ L<-r$tests; memb<-Filter(function(l) l$type=="test"&&l$variante=="principale"&&identical(l$sens,"ne pas rejeter")&&!is.na(l$mc_nom)&&is.finite(l$p_mc)&&(is.null(fam)||startsWith(l$famille,fam)),L)
 cl<-unique(vapply(memb,`[[`,"","mc_nom")); S<-r$bootstrap$stats_boot[,cl,drop=FALSE]; S<-S[rowSums(!is.finite(S))==0,,drop=FALSE]
 A<-rbind(unlist(r$bootstrap$stats_obs[cl]),S); q<-vapply(cl,function(c) m$USP_CATALOGUE_MC[[c]]$queue,"")
 N<-nrow(A); num<-sapply(seq_along(cl),function(j){u<-rank(-A[,j],ties="max");d<-rank(A[,j],ties="max"); switch(q[j],haut=u,bas=d,deux=pmin(2*pmin(u,d),N))})
 a<-sum(apply(num,1,min)<=min(num[1,]))/N; num[1,match("Runs",cl)]<-p0*N; if("Runsr"%in%cl) num[1,match("Runsr",cl)]<-p0*N
 c(k=length(cl),publie=a,avec_p_corrigee=(1+sum(apply(num[-1,],1,min)<=min(num[1,])))/N)}
cat("T12cst H4 :",cf(o$T12cst,4/252,"E."),"\nT12cst globale :",cf(o$T12cst,4/252),"\n")
# 2. DW etc. dans les cas
for(n in c("jeu'","T12cst'","T12var'","T12dup'")) for(l in o[[n]]$tests) if(l$type=="test"&&startsWith(l$famille,"E.")) cat(n,l$mc_nom,format(l$p_retenue,digits=3),l$verdict,"\n")
cat("\n verdict jeu -> jeu':\n"); 
# 3. egalite reproduite dans les simulations, modele ajuste (ratios bruts, sans condition de regime)
sim<-function(r,Rn=20000){ f<-r$fit; x<-f$x; if(is.null(x)) x<-r$donnees$xt; print(names(f)[1:12]); TT<-length(x)
 set.seed(3); d<-f$delta;g<-f$gamma; pi<-1/log1p(((1-d)*mean(x)/x+d)*exp(2*g)); Z<-replicate(Rn,{v<-rnorm(TT)/sqrt(pi)-1/(2*pi); s<-sign(v-median(v)); k<-rank(v); full<-1+sum(diff(s)!=0); s2<-s[!(k%in%c(TT/2,TT/2+1))]; c(full,1+sum(diff(s2)!=0))}); Z}
for(n in c("jeu'","T12var'")){ r<-o[[n]]; Z<-sim(r); TT<-length(r$donnees$xt); n0<-TT/2-1; z<-function(R,a) m$.runs_z(R,a,a)
 u<-r$donnees$yt/r$donnees$xt; tt<-m$test_runs(u-mean(u),plancher=max(u)); zz<-z(Z[2,],n0); zf<-z(Z[1,],TT/2)
 cat(n,"delta",r$fit$delta,"R",tt$runs,"Z",tt$stat," p comme avant:",2*min(mean(zf>=tt$stat-1e-9),mean(zf<=tt$stat+1e-9))," p egalite reproduite:",2*min(mean(zz>=tt$stat-1e-9),mean(zz<=tt$stat+1e-9)),"\n")}

source("R/charger_moteur.R"); charger_moteur()
yy <- c(68.97,76.76,83.49,95.38,88.96,70.22,78.89,10)
for (a in list(list(1.05e-6,10),list(1e-2,10),list(1.05e-6,88))) { y<-yy; y[8]<-a[[2]]; f<-usp_ajuster(100*(1+a[[1]]*(0:7)/7),y); l<-usp_lr_delta(f,B=999); b<-l[sapply(l,is.list)]; if(length(b)==1)b<-b[[1]]; cat(unlist(a),"LR",sapply(b,`[[`,"lr"),"p",sapply(b,`[[`,"p_mc"),"\n")}
# 712 : comptage independant par arrondi a 1e-9 relatif
cpt<-function(sim,obs,q){s<-sim[is.finite(sim)]; t<-1e-10*pmax(1,abs(obs),abs(s)); h<-(1+sum(s>obs|abs(s-obs)<=t))/(length(s)+1); b<-(1+sum(s<obs|abs(s-obs)<=t))/(length(s)+1); min(1,switch(q,haut=h,bas=b,deux=2*min(h,b)))}
bit<-function(s,o,q){s<-s[is.finite(s)];h<-(1+sum(s>=o))/(length(s)+1);b<-(1+sum(s<=o))/(length(s)+1);min(1,switch(q,haut=h,bas=b,deux=2*min(h,b)))}
tri<-unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1]))
for (k in 8:5) for (sd in c(12,20260831)) { t<-tri[1:k,1:k]; t[row(t)+col(t)>k+1]<-NA; a<-mw_ajuster(t); b<-mw_bootstrap(a,B=999,seed=sd); q<-sapply(MW_CATALOGUE_MC,`[[`,"queue")
 n<-colnames(b$stats_boot); pn<-sapply(n,function(j) if(is.finite(b$stats_obs[[j]])&&is.finite(b$p_mc[[j]])) cpt(b$stats_boot[,j],b$stats_obs[[j]],q[[j]]) else NA)
 pb<-sapply(n,function(j) if(is.finite(b$stats_obs[[j]])&&is.finite(b$p_mc[[j]])) bit(b$stats_boot[,j],b$stats_obs[[j]],q[[j]]) else NA)
 e<-max(abs(pn-unlist(b$p_mc[n])),na.rm=TRUE); ch<-n[which(pn!=pb)]; cat(k,sd,"ecart moteur/indep",e," changees vs bit:",paste(ch,signif(pb[ch],3),"->",signif(pn[ch],3)),"\n") }

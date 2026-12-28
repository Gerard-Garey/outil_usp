suppressMessages(library(parallel)); source("charger_moteur.R"); m<-charger_moteur("e714.R",NULL)
ratios <- function(n, S) { inv <- (n*(n-1)/2-S)/2; L<-integer(n); v<-integer(0); for(i in n:1){L[i]<-min(inv,i-1);inv<-inv-L[i]}; for(i in seq_len(n)) v<-append(v,i,after=length(v)-L[i]); .6+.4*v/n }
g<-expand.grid(k=1:2,s=c(20260831,1:3)); C<-list(c(15,-37),c(20,54))
res<-mclapply(seq_len(nrow(g)),function(i){ n<-C[[g$k[i]]][1];r<-ratios(n,C[[g$k[i]]][2]); a<-suppressWarnings(m$run_engine(xt=rep(100,n),yt=100*r,methode="premium",segment=1,annexe="II",nature_donnees="brutes",B=999,seed=g$s[i],date_reference="2026-12-31")); l<-Filter(function(l) identical(l$mc_nom,"MK"),a$tests)[[1]]; c(n,g$s[i],l$p_exacte,l$p_mc,l$p_retenue)},mc.cores=4)
print(do.call(rbind,res),digits=5)

source("R/charger_moteur.R"); charger_moteur()
S<-read.csv("tests/donnees/donnees_ln.csv"); print(names(S))
g<-function(df){l<-engine_lire_donnees_csv(df); cat(l$ok,l$n,substr(paste(l$erreurs,l$avertissements_lecture),1,160),"\n")}
g(data.frame(t=c(1:7,0),xt=S$xt,yt=S$yt)); g(data.frame(t=c(2015:2021,0),xt=S$xt,yt=S$yt))
# verdicts MK
d<-.mk_loi_exacte(13); ss<-sort(unique(abs(d$S))); p<-vapply(ss,function(s)sum(d$prob[abs(d$S)>=s]),0); print(round(rbind(ss,p)[,p<.2],5))
d<-.mk_loi_exacte(8); ss<-sort(unique(abs(d$S))); p<-vapply(ss,function(s)sum(d$prob[abs(d$S)>=s]),0); print(round(rbind(ss,p)[,p<.2],5))

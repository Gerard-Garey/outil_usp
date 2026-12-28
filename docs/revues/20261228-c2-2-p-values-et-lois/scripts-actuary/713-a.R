source("charger_moteur.R"); m <- charger_moteur("e714.R", NULL)
d <- read.table("mk_exact.tsv"); names(d) <- c("n","s","p")
r <- do.call(rbind, lapply(split(d, d$n), function(g){ l<-m$.mk_loi_exacte(g$n[1])
 p<-vapply(g$s,function(s) sum(l$prob[abs(l$S)>=abs(s)-1e-9]),0); data.frame(n=g$n[1],err=max(abs(pmin(p,1)/g$p-1)),
  size10=max(g$p[g$p<.10],0),size05=max(g$p[g$p<.05],0))}))
print(r[r$n%in%c(8,12:20,25,30,40,49),],digits=3); cat("max err rel, n=2..49:",max(r$err),"\n")
# probabilite, sous H0 et pi constant, que le verdict differe entre p exacte et p MC (B=999)
set.seed(1); v<-function(p) ifelse(p<.05,2,ifelse(p<.10,1,0))
for(n in c(13,15,20,30,49)){ l<-m$.mk_loi_exacte(n); R<-20000; B<-999
 s<-sample(l$S,R,TRUE,l$prob); k<-match(s,l$S); cdf<-rev(cumsum(rev(l$prob))) # P(S<=S_k): S decroissant
 F_le<-cdf[k]; F_ge<-cumsum(l$prob)[k]; # conjoint : tirage multinomial
 P3<-cbind(F_le-l$prob[k], l$prob[k], F_ge-l$prob[k]); P3[P3<0]<-0
 lo<-rbinom(R,B,P3[,1]); eq<-rbinom(R,B-lo,pmin(1,P3[,2]/(1-P3[,1])));
 cp<-1+B-lo; cm<-1+lo+eq; pmc<-pmin(1,2*pmin(cp,cm)/(B+1))
 pex<-pmin(1,vapply(abs(s),function(a) sum(l$prob[abs(l$S)>=a-1e-9]),0))
 cat(n,"verdict differe:",mean(v(pmc)!=v(pex)),"plus severe apres:",mean(v(pex)>v(pmc)),"moins:",mean(v(pex)<v(pmc)),"rejet10 mc/ex:",mean(pmc<.1),mean(pex<.1),"\n")}

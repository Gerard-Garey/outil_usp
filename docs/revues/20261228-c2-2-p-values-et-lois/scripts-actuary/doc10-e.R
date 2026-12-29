source("R/charger_moteur.R"); charger_moteur()
perms<-function(n) if(n==1) matrix(1L) else {p<-perms(n-1);do.call(rbind,lapply(1:n,function(i) cbind(i,ifelse(p>=i,p+1L,p))))}
P<-perms(8)
cas<-list("aucun"=1:8,"une paire"=c(1,2,3,4,4,6,7,8),"deux paires"=c(1,1,3,4,5,5,7,8),"trois paires"=c(1,1,3,3,5,5,7,8),"un triplet"=c(1,2,3,3,3,6,7,8),"paire extreme"=c(1,1,3:8))
prs<-combn(8,2)
Zmk<-function(r){S<-numeric(nrow(P));for(k in 1:28)S<-S+sign(r[P[,prs[2,k]]]-r[P[,prs[1,k]]]);tt<-table(r);t<-sum(tt*(tt-1)*(2*tt+5));V<-(8*7*21-t)/18;ifelse(S>0,(S-1)/sqrt(V),ifelse(S<0,(S+1)/sqrt(V),0))}
Ssp<-function(r){rk<-rank(r);M<-matrix(rk[P],ncol=8);x<-1:8;rho<-as.vector(M%*%(x-4.5))/sqrt(sum((x-4.5)^2)*sum((rk-4.5)^2));(8^3-8)*(1-rho)/6}
Dsm<-function(r){cb<-combn(8,4);apply(cb,2,function(i){v<-sort(unique(r));max(abs(sapply(v,function(q) mean(r[i]<=q)-mean(r[-i]<=q))))})}
# controle : fonctions du moteur sur 200 permutations
set.seed(3);for(nm in names(cas)){r<-cas[[nm]]+0;id<-sample(nrow(P),200);z<-Zmk(r);s<-Ssp(r)
 e1<-max(abs(sapply(id,function(i) test_mann_kendall(r[P[i,]],0)$stat)-z[id])); e2<-max(abs(sapply(id,function(i) .usp_spearman_S(r[P[i,]],1:8))-s[id])); stopifnot(e1<1e-9,e2<1e-9)}
tail2<-function(o,s){s<-sort(round(s,9));o<-round(o,9);n<-length(s);lo<-findInterval(o,s)/n;hi<-1-findInterval(o,s,left.open=TRUE)/n;pmin(1,2*pmin(lo,hi))}
th<-function(o,s){s<-sort(round(s,9));1-findInterval(round(o,9),s,left.open=TRUE)/length(s)}
z0<-Zmk(cas[[1]]+0);s0<-Ssp(cas[[1]]+0);d0<-Dsm(cas[[1]]+0)
f<-function(p) sprintf("%.4f/%.4f",mean(p<.1-1e-12),mean(p<.05-1e-12))
# toutes les positions : une paire (7), deux paires (15), un triplet (6)
g<-expand.grid(rep(list(0:1),7)); g<-g[rowSums(g)%in%1:2,]   # 1 = egal au precedent
res<-t(apply(g,1,function(e){r<-cumsum(c(1,1-e))+0; pm<-tail2(Zmk(r),z0);ps<-tail2(Ssp(r),s0); c(k=max(table(r)),n=sum(e),mk10=mean(pm<.1-1e-12),mk05=mean(pm<.05-1e-12),sp10=mean(ps<.1-1e-12),sp05=mean(ps<.05-1e-12))}))
res<-as.data.frame(res);res$type<-ifelse(res$k==3,"triplet",ifelse(res$n==1,"une paire","deux paires"))
for(t in unique(res$type)){q<-res[res$type==t,];cat(t,nrow(q),"MK10",range(q$mk10),"MK05",range(q$mk05),"Sp10",range(q$sp10),"Sp05",range(q$sp05),"\n")}

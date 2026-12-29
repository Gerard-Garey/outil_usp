source("R/charger_moteur.R"); charger_moteur()
perms<-function(n) if(n==1) matrix(1L) else {p<-perms(n-1);do.call(rbind,lapply(1:n,function(i) cbind(i,ifelse(p>=i,p+1L,p))))}
P<-perms(8)
Z<-function(r){m<-median(r);k<-r!=m;v<-r[k]>m;n1<-sum(v);n2<-sum(!v);n<-n1+n2
 M<-matrix(r[P],ncol=8);R<-apply(M,1,function(a){a<-a[a!=m]>m;1+sum(diff(a)!=0)})
 (R-(2*n1*n2/n+1))/sqrt(2*n1*n2*(2*n1*n2-n)/(n^2*(n-1)))}
z0<-Z(1:8);id<-seq(1,40320,by=997)
for(r in list(1:8,c(1,2,3,4,4,6,7,8),c(1,1,3,4,4,6,7,8),c(1,2,2,4,4,6,7,8),c(1,1,3,4,5,6,7,8),c(1,2,3,3,3,6,7,8),c(1,2,3,4,4,4,7,8))){z<-Z(r+0)
 stopifnot(max(abs(sapply(id,function(i) test_runs((r+0)[P[i,]])$stat)-z[id]))<1e-9)
 u<-sort(unique(z));p<-sapply(u,function(q) min(1,2*min(mean(z0<=q+1e-9),mean(z0>=q-1e-9))));pp<-p[match(z,u)]
 cat(paste(r,collapse=" "),"rejet 0,10:",mean(pp<.1)," 0,05:",mean(pp<.05),"\n")}
for(f in c("premium","premium_interieur")){o<-readRDS(paste0("tests/reference/",f,".rds"));cat(f,"T=",length(o$donnees$xt),length(o$ajustement$z),"\n");print(names(o))}
r<-c(1,1,3,4,5,6,7,8)+0;x<-c(50,80,120,200,300,150,90,60)

source("R/charger_moteur.R"); charger_moteur()
perms<-function(n) if(n==1) matrix(1L) else {p<-perms(n-1);do.call(rbind,lapply(1:n,function(i) cbind(i,ifelse(p>=i,p+1L,p))))}
P<-perms(8);s<-as.vector(P%*%(1:8));u<-sort(unique(s));p<-sapply(u,function(q) min(1,2*min(mean(s<=q),mean(s>=q))))[match(s,u)];cat(mean(p<.1-1e-12),"\n")
for(f in c("premium","premium_interieur")){m<-readRDS(paste0("tests/reference/",f,".rds"))$bootstrap$stats_boot;k<-0
 for(j in colnames(m)){v<-m[,j];v<-v[is.finite(v)];if(length(v)<50)next
  o<-sort(v);w<-o;g<-cumsum(c(TRUE,diff(o)>1e-11*pmax(1,abs(o[-1]))));w<-o[!duplicated(g)][g]
  if(any(rank(o,ties.method="max")!=rank(w,ties.method="max"))||any(rank(-o,ties.method="max")!=rank(-w,ties.method="max"))){k<-k+1;cat(f,j,"\n")}}
 cat(f,"colonnes",ncol(m),"changees",k,"\n")}

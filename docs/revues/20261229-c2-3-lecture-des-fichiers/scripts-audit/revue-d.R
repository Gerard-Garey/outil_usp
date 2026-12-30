source("/tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais/t/com.R")
f<-tempfile(tmpdir=T0,fileext=".csv")
for(n in c("triangle_mw_trapeze","triangle_mw","triangle_mw_volatil"))for(h in c("Total","Primes","Ultime","")){r<-read.csv(don(paste0(n,".csv")));k<-ncol(r)-1
 r$Z<-switch(h,Total=rowSums(r[,-1],na.rm=TRUE),Primes=2600+37*(1:8)%%5*20,Ultime=apply(r[,-1],1,max,na.rm=TRUE)*1.02,apply(r[,-1],1,max,na.rm=TRUE));names(r)[ncol(r)]<-h
 d<-as.data.frame(lapply(r,function(x)ifelse(is.na(x),"",formatC(x,digits=15,format="g"))),check.names=FALSE);names(d)<-names(r)
 v<-tri(ap,d);va<-tri(av,d);cat(n,"+",h,": dims",v$I,v$J,"| apres",substr(sig(ap,v,TRUE),1,160),"| avant",substr(sig(av,va,TRUE),1,30),"| avert",substr(paste(v$avertissements_lecture,collapse=" "),1,90),"\n")}

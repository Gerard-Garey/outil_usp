source(textConnection(readLines("/tmp/claude-0/s/784234532199/scratchpad/actuary712/ana.R")[c(1:4,10:11)]))
Q<-P$MW_CATALOGUE_MC
u<-lapply(R,function(r){m<-P$fk_membres(r$res$tests,FAM)$membres;lapply(m[c("M1","M2","M3","LC")],function(m){A<-rbind(unlist(r$boot$stats_obs[m]),unname(r$boot$stats_boot[,m]));A<-A[rowSums(!is.finite(A))==0,]
 g<-function(ap){n<-sapply(seq_along(m),function(j){v<-A[,j];if(ap)v<-P$engine_aplatir_ex_aequo(v);N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max");switch(Q[[m[j]]]$queue,haut=u,bas=d,deux=pmin(2*pmin(u,d),N))});mm<-apply(n,1,min);rank(mm,ties.method="max")/length(mm)}
 a<-g(FALSE);b<-g(TRUE);c(change=mean(a!=b),hausse_max=max(b-a),baisse_max=min(b-a),moy=mean(b-a),d10=mean(b<.1)-mean(a<.1),d05=mean(b<.05)-mean(a<.05),bascule10=mean((a<.1)!=(b<.1)))})})
for(f in c("M1","M2","M3","LC")){x<-sapply(u,`[[`,f);cat(f,"\n");print(rbind(moyenne=rowMeans(x),min=apply(x,1,min),max=apply(x,1,max)),digits=3)}

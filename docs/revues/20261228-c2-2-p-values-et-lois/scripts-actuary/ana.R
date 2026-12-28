W<-"/tmp/claude-0/s/784234532199/scratchpad/wtvisa";S<-"/tmp/claude-0/s/784234532199/scratchpad/actuary712/"
setwd(W);source("R/charger_moteur.R");P<-new.env(parent=globalenv());charger_moteur("R/engine.R",dans=P)
fx<-as.list(parse("tests/calibration_mc_mw_t8.R",keep.source=FALSE))
for(x in fx) if(is.call(x)&&identical(x[[1]],quote(`<-`))&&is.name(x[[2]])&&grepl("^fk_|^m_rejet_oracle$",as.character(x[[2]]))) eval(x,P)
# variante independante a la tolerance
tx<-deparse(P$fk_recalcul)
t2<-sub("bas <- findInterval(v, tri)","tol <- 1e-12*pmax(1,abs(v)); bas <- findInterval(v+tol, tri)",tx,fixed=TRUE)
t2<-sub("haut <- N - findInterval(v, tri, left.open = TRUE)","haut <- N - findInterval(v-tol, tri, left.open = TRUE)",t2,fixed=TRUE)
stopifnot(sum(tx!=t2)==2);P$fk_tol<-eval(parse(text=t2),P)
FAM<-c("M1","M2","M3","M4","LC")
R<-unlist(lapply(commandArgs(TRUE),function(f)readRDS(paste0(S,f))),FALSE)
fk<-t(vapply(R,function(r)c(n=r$n,exact=P$fk_recalcul(r$res$tests,r$boot,P$MW_CATALOGUE_MC,FAM)$ok,tol=P$fk_tol(r$res$tests,r$boot,P$MW_CATALOGUE_MC,FAM)$ok),c(n=0,exact=0,tol=0)))
cat("K-F3 : nombre de calculs OK (exact au bit / tolerance independante)\n");print(aggregate(cbind(exact,tol,total=1)~n,as.data.frame(fk),sum))
# ecritures multiples par colonne, et effet sur la p de chaque item pris comme observe
ap<-function(v)P$engine_aplatir_ex_aequo(v)
pn<-function(v,q){N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max");switch(q,haut=u,bas=d,deux=pmin(2*pmin(u,d),N))/N}
o<-do.call(rbind,lapply(R,function(r)do.call(rbind,lapply(colnames(r$boot$stats_boot),function(k){v<-c(r$boot$stats_obs[[k]],r$boot$stats_boot[,k]);v<-v[is.finite(v)];if(length(v)<100)return(NULL)
 w<-ap(v);q<-P$MW_CATALOGUE_MC[[k]]$queue;a<-pn(v,q);b<-pn(w,q);us<-sort(unique(w))
 mo<-P$m_rejet_oracle(v,q,.1);mt<-P$m_rejet_oracle(w,q,.1);mo5<-P$m_rejet_oracle(v,q,.05);mt5<-P$m_rejet_oracle(w,q,.05)
 data.frame(n=r$n,k=k,val=length(us),ecrit=length(unique(v)),ecartmin=if(length(us)>1)min(diff(us))else NA,med=median(abs(v)),mini=min(v),dp=mean(b-a),dpmax=max(b-a),bais=any(b<a),r10a=mean(a<.1),r10b=mean(b<.1),r05a=mean(a<.05),r05b=mean(b<.05),m10=mo-mt,m05=mo5-mt5)}))))
op<-options(width=220,digits=4)
print(do.call(rbind,lapply(split(o,list(o$k,o$n),drop=TRUE),function(d)data.frame(n=d$n[1],k=d$k[1],cas=nrow(d),val=round(mean(d$val)),ecrit=round(mean(d$ecrit)),ecartmin=min(d$ecartmin,na.rm=TRUE),med=mean(d$med),mini=min(d$mini),dp=mean(d$dp),dpmax=max(d$dpmax),baisse=any(d$bais),r10=mean(d$r10a),dr10=mean(d$r10b-d$r10a),r05=mean(d$r05a),dr05=mean(d$r05b-d$r05a),m10=mean(d$m10),m05=mean(d$m05)))),row.names=FALSE)
# p globale : effet moyen sur le niveau, tous membres du catalogue

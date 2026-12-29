setwd("/tmp/claude-0/s/784234532199/scratchpad/wtdoc"); source("R/charger_moteur.R"); charger_moteur()
E <- environment(run_engine)
f <- function(ref, CAT) { r <- readRDS(file.path("tests/reference",ref)); r <- if(!is.null(r$bootstrap)) r else r[[1]]
 S <- r$bootstrap$stats_boot; o <- r$bootstrap$stats_obs
 for (nm in colnames(S)) { v <- c(o[[nm]], S[,nm]); v <- v[is.finite(v)]; if(length(v)<100) next
  p <- function(v){N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max");switch(CAT[[nm]]$queue,haut=u,bas=d,deux=pmin(2*pmin(u,d),N))/N}
  a<-p(v); b<-p(E$engine_aplatir_ex_aequo(v)); if(any(a!=b)) cat(sprintf("%s %s change=%.4f max=%.4f d10=%.4f d05=%.4f min=%.4f\n",ref,nm,mean(a!=b),max(b-a),mean(b<.1)-mean(a<.1),mean(b<.05)-mean(a<.05),min(b-a)))}
 cat(ref, "fini\n")}
for (x in c("premium.rds","premium_interieur.rds","reserve1.rds")) f(x, E$USP_CATALOGUE_MC)
for (x in c("reserve2.rds","reserve2_trapeze.rds")) f(x, E$MW_CATALOGUE_MC)
# LR
y <- c(68.97,76.76,83.49,95.38,88.96,70.22,78.89,10)
lr <- function(e,y,B=1){x<-100*(1+e*(0:7)/7); ft<-E$usp_ajuster(x,y); a<-E$usp_ajuster_contraint(x,y,0,ft$gamma); c(e=e,delta=ft$delta,brut=a$obj-ft$obj_min,ratio=(a$obj-ft$obj_min)/e)}
print(t(sapply(c(3.4e-7,9e-7,1.05e-6,1e-5,1e-4,1e-3,1e-2),lr,y=y)))
for(e in c(1.05e-6,1e-2)){x<-100*(1+e*(0:7)/7);l<-E$usp_lr_delta(E$usp_ajuster(x,y),B=999)$borne0;print(c(e,l$lr,l$p_mc))}
y2<-y;y2[8]<-88;x<-100*(1+1.05e-6*(0:7)/7);l<-E$usp_lr_delta(E$usp_ajuster(x,y2),B=999);print(c(l$borne0$lr,l$borne0$p_mc,l$borne1$lr,l$borne1$p_mc));for(e in c(1e-4,1e-2)){x<-100*(1+e*(0:7)/7);l<-E$usp_lr_delta(E$usp_ajuster(x,y2),B=199);print(c(l$borne0$lr,l$borne0$p_mc,l$borne1$lr,l$borne1$p_mc))}

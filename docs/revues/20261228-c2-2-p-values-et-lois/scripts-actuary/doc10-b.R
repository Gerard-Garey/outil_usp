source("R/charger_moteur.R"); charger_moteur()
L <- function(x,y,...) run_engine(xt=x,yt=y,methode="premium",segment=1,annexe="II",nature_donnees="brutes",seed=20260831,date_reference="2026-12-28",...)
lig <- function(res,pat) Filter(function(l) grepl(pat,l$test,fixed=TRUE),res$tests)
mt <- function(l) cat(sprintf("  [%s | %s] stat=%.5g pex=%.4g pmc=%.4g pas=%.4g pmin=%.4g ret=%.4g %s inop=%s\n    loi: %s\n    ref: %s\n    %s\n",l$test,l$type,l$stat,l$p_exacte,l$p_mc,l$p_asymptotique,l$p_min,l$p_retenue,l$verdict,l$inoperant,l$loi,l$reference,l$detail))
yy <- c(68.97,76.76,83.49,95.38,88.96,70.22,78.89,10)
cat("== LR\n")
r <- L(100*(1+9e-7*(0:7)/7),yy,B=199); for(l in lig(r,"apport de vraisemblance")) mt(l); cat("au_bord",r$plots_data$surface$au_bord,"\n")
source("R/display_helpers.R"); print(note_surface(r$plots_data)$html)
r <- L(100*(1+1.05e-6*(0:7)/7),yy,B=199); for(l in lig(r,"apport de vraisemblance")) mt(l)
cat("== MK T=13..50\n")
set.seed(4); mkf <- function(T,tie=FALSE,cst=TRUE){x<-if(cst) rep(100,T) else 50*(1:T); q<-.7+.15*rnorm(T)*sqrt(50/x+.2)+.004*(1:T); q<-pmax(q,.2); if(tie){q[3]<-q[2];}; list(x=x,y=x*q)}
for (a in list(list(13),list(20,TRUE),list(49),list(50),list(20,FALSE,FALSE),list(50,TRUE,FALSE))) { d<-do.call(mkf,a); r<-L(d$x,d$y,B=199); cat("T,tie,cst:",unlist(a)," ok",r$ok," delta",r$ajustement$delta,"\n"); if(isTRUE(r$ok)) mt(lig(r,"Tendance monotone")[[1]]) else print(r$validation) }

cat("== suites\n")
x<-c(50,80,120,200,300,150,90,60); rr<-c(0.52,0.80,0.70,0.66,0.83,0.62,0.70,0.93)
mk<-function(x,r,...) {r<-L(x,x*r,B=199,...); cat("delta",r$ajustement$delta,"\n"); for(l in lig(r,"Test des suites")) mt(l); g<-lig(r,"globale"); if(length(g)) mt(g[[1]])}
mk(x,rr); mk(rep(100,8),rr); mk(x,rr,alpha=0.25)
mk(c(50,80,120,200,300,150,120,60),rr)
mk(rep(100,12), c(0.55, 0.80, 0.60, 0.83, 0.62, 0.70, 0.86, 0.64, 0.90, 0.70, 0.66, 0.95))
mk(rep(100,12)*(1+1e-7*(1:12)/12), c(0.55, 0.80, 0.60, 0.83, 0.62, 0.70, 0.86, 0.64, 0.90, 0.70, 0.66, 0.95))

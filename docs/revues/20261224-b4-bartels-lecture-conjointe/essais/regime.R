# Essai chronometre (hors depot) : calibration par regime des huit lignes a p exacte
root <- "/tmp/claude-0/s/114697251838/scratchpad/w"; setwd(root)
source("R/charger_moteur.R"); m <- charger_moteur("R/engine.R", dans=NULL)
library(parallel)
d <- read.csv("tests/donnees/donnees_ln.csv"); di <- read.csv("tests/donnees/donnees_ln_interieur.csv")
f1 <- m$usp_ajuster(d$xt,d$yt); f2 <- m$usp_ajuster(di$xt,di$yt)
pi_de <- function(dl,g,x) 1/log1p(exp(2*g)*(dl+(1-dl)*mean(x)/x))
P <- list(P1=list(x=f1$x,b=f1$beta,pi=f1$pi), P2=list(x=f2$x,b=f2$beta,pi=f2$pi), P3=list(x=f2$x,b=f2$beta,pi=pi_de(1,f2$gamma,f2$x)), P4=list(x=f2$x,b=f2$beta,pi=pi_de(0,f2$gamma,f2$x)))
cat(sprintf("J1 delta %.4f gamma %.4f ; J2 delta %.4f gamma %.4f beta %.4f\n", f1$delta,f1$gamma,f2$delta,f2$gamma,f2$beta))
R <- as.integer(commandArgs(TRUE)[1]); NC <- 4
spear <- function(a,b) suppressWarnings(stats::cor.test(a,b,method="spearman",exact=TRUE)$p.value)
une <- function(pl,eps) { x<-pl$x; y <- exp(log(pl$b*x)-1/(2*pl$pi)+eps/sqrt(pl$pi)); r <- y/x
  f <- tryCatch(m$usp_ajuster(x,y),error=function(e) NULL); if (is.null(f)) return(rep(NA_real_,14))
  z <- f$z; g <- x>median(x); rg <- m$usp_regime(f$delta,f$x)
  c(pic=as.numeric(isTRUE(rg$pi_constant)), delta=f$delta, DW=m$dw_p_exacte(z), Runs=m$runs_p_exacte(z), Bartels=m$bartels_p_exacte(z), Smirnov=suppressWarnings(ks.test(z[g],z[!g])$p.value),
    SpearVol=spear(r,x), SpearTps=spear(r,seq_along(r)), MK=m$mk_p_exacte(r,plancher=0), CoxStuart=m$test_cox_stuart(r,plancher=0)$p,
    iDW=m$dw_p_exacte(eps), iRuns=m$runs_p_exacte(eps), iBartels=m$bartels_p_exacte(eps), iSmirnov=suppressWarnings(ks.test(eps[g],eps[!g])$p.value)) }
T <- cbind(c(DW=.1,Runs=4/70,Bartels=3876/40320,Smirnov=2/70), c(.05,0,1896/40320,2/70))
res <- list()
for (i in seq_along(P)) { E <- m$engine_sous_graine(41000000+i, matrix(stats::rnorm(R*8),R,8,byrow=TRUE)); t0<-Sys.time()
  M <- do.call(rbind, mclapply(seq_len(R), function(b) une(P[[i]],E[b,]), mc.cores=NC)); dt <- as.numeric(difftime(Sys.time(),t0,units="secs"))
  b1 <- M[,"pic"]%in%1; cat(sprintf("\n== %s R=%d pi cst=%d bord0=%d echecs=%d : %.1f s (%d proc), %.4f s/jeu/proc\n",names(P)[i],R,sum(b1),sum(M[,"delta"]<=1e-6,na.rm=TRUE),sum(is.na(M[,1])),dt,NC,dt*NC/R))
  for (s in c("DW","Runs","Bartels","Smirnov","SpearVol","SpearTps","MK","CoxStuart")) for (a in if (s=="CoxStuart") c(.125+1e-9,.10) else c(.10,.05)) { k<-sum(M[b1,s]<a); n<-sum(b1); ci<-binom.test(k,n)$conf.int
   cat(sprintf("%-9s a=%.3f cst %d/%d=%.4f [%.4f;%.4f] | var %.4f | tous %.4f | ideale tous %s cst %s\n",s,a,k,n,k/n,ci[1],ci[2],mean(M[!b1,s]<a,na.rm=TRUE),mean(M[,s]<a,na.rm=TRUE), if (paste0("i",s)%in%colnames(M)) sprintf("%.4f",mean(M[,paste0("i",s)]<a)) else "-", if (paste0("i",s)%in%colnames(M)) sprintf("%.4f",mean(M[b1,paste0("i",s)]<a)) else "-")) }
  res[[i]] <- M }
saveRDS(res, "../regime.rds")

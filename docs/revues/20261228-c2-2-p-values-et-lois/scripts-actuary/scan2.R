W<-"/tmp/claude-0/s/784234532199/scratchpad/wtvisa";setwd(W);source("R/charger_moteur.R")
P<-new.env(parent=globalenv());charger_moteur("R/engine.R",dans=P);OT<-new.env();sys.source("tests/outils_tests.R",OT)
a<-commandArgs(TRUE);g<-expand.grid(g=eval(parse(text=a[1])),n=eval(parse(text=a[2])))
f<-function(g,n){t<-OT$.tri[1:n,1:n];t[row(t)+col(t)>n+1]<-NA
 z<-suppressWarnings(P$run_engine(methode="reserve2",triangle=t,segment=1,annexe="II",B=999,seed=g,date_reference="2026-12-31"))
 list(boot=z$bootstrap[c("stats_boot","stats_obs")],res=z["tests"],n=n,g=g)}
t0<-Sys.time();r<-parallel::mclapply(seq_len(nrow(g)),function(i)f(g$g[i],g$n[i]),mc.cores=4);saveRDS(r,a[3]);print(Sys.time()-t0)

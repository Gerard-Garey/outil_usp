`%||%`<-function(a,b) if(is.null(a)) b else a
source("R/charger_moteur.R"); charger_moteur(); d<-read.csv("tests/donnees/donnees_ln.csv"); x<-d$xt
l<-readLines("tests/unitaires/test_controles_numeriques.R"); a<-grep("^sim_audit|^sim_.*local",l); i<-which(grepl("k %in% c(176, 187)",l,fixed=TRUE)); deb<-max(a[a<i]); fin<-i; while(!grepl("^}\\)",l[fin])) fin<-fin+1
eval(parse(text=l[deb:fin])); s<-get(sub(" *<-.*","",l[deb]))
for (k in names(s)) { f<-usp_ajuster(s[[k]]$x,s[[k]]$y); cat(k,f$delta,"conv retenu",f$convergence,"n_opt",f$n_starts_optimum,"code0",f$n_starts_optimum_code0,"verdict",Filter(function(z) grepl("demarrages",z$controle %||% z$test %||% ""),usp_controles_numeriques(f))[[1]]$verdict,"\n") }
E<-environment(usp_ajuster)
for (k in names(s)) { x<-s[[k]]$x; y<-s[[k]]$y; st<-expand.grid(d=seq(0,1,length.out=9),g=log(c(0.01,0.03,0.06,0.10,0.20,0.40))); r<-t(apply(st,1,function(p){f<-optim(p,E$usp_objectif,E$usp_gradient_optim,x=x,y=y,xbar=mean(x),method="L-BFGS-B",lower=c(0,BORNES_GAMMA[1]),upper=c(1,BORNES_GAMMA[2]),control=list(factr=1e2,maxit=500)); c(f$value,f$convergence)})); cat(k,"etendue objectif",diff(range(r[,1])),"codes",table(r[,2]),"premier",r[1,2],"rang 52",which(r[,2]!=0),"\n") }

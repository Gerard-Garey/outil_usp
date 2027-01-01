source("R/charger_moteur.R"); charger_moteur(); d<-read.csv("tests/donnees/donnees_ln.csv"); x<-d$xt
set.seed(20260924); out<-list()
for (k in 1:1051) { xs <- if (k %% 2) x else x*exp(rnorm(8,0,.5)); dd<-runif(1); s<-runif(1,.05,.3); sd2<-log(1+s^2*(dd+(1-dd)*mean(xs)/xs)); ys<-.7*xs*exp(rnorm(8,-sd2/2,sqrt(sd2))); out[[k]]<-list(xs,ys) }
for (k in c(324,1051,176,187)) { f<-usp_ajuster(out[[k]][[1]],out[[k]][[2]]); cat(k,f$delta,"eps_sigma retenu",f$erreur_sigma,"pg",f$gradient_projete,"kkt",f$kkt_au_moins_un,"conv retenu",f$convergence,"n_opt",f$n_starts_optimum,"code0",f$n_starts_optimum_code0,"\n") }

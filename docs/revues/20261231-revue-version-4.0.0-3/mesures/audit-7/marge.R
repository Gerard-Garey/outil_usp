source("depot/R/charger_moteur.R"); source("depot/tests/outils_classes_simulees.R"); i64<-simuler_integer64
AV<-new.env(parent=globalenv()); charger_moteur("mes/engine_avant.R",dans=AV)
for(j in c("donnees_ln.csv","donnees_ln_interieur.csv")){d<-read.csv(file.path("depot/tests/donnees",j)); a<-AV$usp_ajuster(d$xt,d$yt)
 f<-function(D) AV$test_tost_intercept(d$xt,d$yt,a$pi,delta_abs=D)
 m<-lm(d$yt~d$xt,weights=NULL)
 show<-function(n,z) cat(j,n,"p",z$p,"delta",if(inherits(z$delta,"integer64")) paste("i64",lire_integer64(z$delta)) else z$delta,"\n")
 show("ordinaire 9",f(9)); show("marge 1e-300",f(1e-300)); show("i64(9) non charge",f(i64(9)))
 avec_methodes(METHODES_INTEGER64,show("i64(9) charge",f(i64(9))))
 str(f(9))}

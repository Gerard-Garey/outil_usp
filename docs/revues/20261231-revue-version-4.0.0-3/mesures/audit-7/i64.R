source("depot/R/charger_moteur.R"); source("depot/tests/outils_classes_simulees.R")
charger_moteur("depot/R/engine.R"); i64<-simuler_integer64
d<-read.csv("depot/tests/donnees/donnees_ln.csv")
go<-function(...) {z<-tryCatch(run_engine(d$xt,d$yt,methode="premium",segment=1,B=99,nature_donnees="brutes",date_reference="2026-12-31",...),error=identity)
 if(inherits(z,"error"))return(paste("ERREUR",substr(conditionMessage(z),1,140)))
 if(!z$ok)return(paste("REFUS",substr(paste(z$validation$erreurs,collapse="|"),1,200)))
 l<-Filter(function(l)grepl("TOST",l$test),z$tests)[[1]]
 sprintf("sigma %.10f T %d p %.4g %s",z$parametre_final$sigma_usp,z$metadata$T,unclass(l$p_asymptotique),l$verdict)}
cat("ref",go(),"\n")
cas<-list(T=list(T=i64(6)),T_sous=list(T=structure(i64(6),class=c("x","integer64"))),T_liste=list(T=list(i64(6))),T_df=list(T=data.frame(n=i64(6))),
 delta=list(delta_equiv=i64(9)),theta1=list(theta_equiv=i64(1)),theta5=list(theta_equiv=i64(5)),theta0=list(theta_equiv=i64(0)),
 theta1_delta=list(theta_equiv=i64(1),delta_equiv=9),B=list(B=i64(99)),seed=list(seed=i64(5)),alpha=list(alpha=i64(1)),sst=list(sigma_standard=i64(1)),
 T_theta=list(T=6,theta_equiv=i64(3)), T_difft=list(T=as.difftime(6,units="days")))
for(n in names(cas)) {if(n=="B") next; a<-cas[[n]]; cat(sprintf("%-12s non charge: %s\n%12s     charge: %s\n",n,do.call(go,a),"",avec_methodes(METHODES_INTEGER64,do.call(go,a))))}
a<-usp_ajuster(d$xt,d$yt)
cat("tost direct theta i64:\n"); str(test_tost_intercept(d$xt,d$yt,a$pi,theta=i64(1))[c("p","delta","non_applicable")])

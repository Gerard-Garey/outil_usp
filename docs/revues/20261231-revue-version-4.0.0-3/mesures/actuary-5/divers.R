setwd(commandArgs(TRUE)[1]); source("R/charger_moteur.R"); charger_moteur()
s<-read.csv("tests/donnees/donnees_ln.csv")
r1<-function(x,y){z<-run_engine(xt=x,yt=y,methode="reserve1",segment=1,annexe="II",date_reference="2026-12-31",B=99); if(isTRUE(z$ok)) sprintf("%.10f",z$parametre_final$sigma_usp) else paste("REFUS",paste(z$validation$erreurs,collapse="|"))}
cat("reserve1 brut",r1(s$xt,s$yt)," quote-part 30 %",r1(.7*s$xt,.7*s$yt)," tranche fixe de 30 epuisee",r1(s$xt-30,s$yt-30),"\n")
tr<-read.csv("tests/donnees/triangle_mw_trapeze.csv")
f<-function(d){l<-engine_lire_triangle(d); if(!l$ok) return(l$erreurs); z<-run_engine(triangle=l$triangle,methode="reserve2",segment=1,annexe="II",date_reference="2026-12-31",B=99); sprintf("%dx%d %.10f",nrow(l$triangle),ncol(l$triangle),z$parametre_final$sigma_usp)}
cat("trapeze",f(tr)," sans ses 2 premieres lignes",f(tr[-(1:2),]),"\n")
z<-run_engine(xt=s$xt,yt=s$yt,methode="reserve1",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99); print(z$validation$erreurs)

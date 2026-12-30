source("R/charger_moteur.R"); a<-new.env(); charger_moteur("../avant.R",dans=a); e<-new.env(); charger_moteur("R/engine.R",dans=e)
wr<-function(l){f<-tempfile();writeLines(l,f);f}
s<-function(x,y){r<-suppressWarnings(e$run_engine(methode="premium",segment=1,annexe="II",nature_donnees="brutes",xt=x,yt=y,B=99,seed=20260831,date_reference="2026-12-31"));cat("ok",r$ok,"T",length(x),"sigma",format(r$parametre_final$sigma_usp,digits=10),substr(paste(r$validation$erreurs,collapse=" "),1,200),"\n")}
X<-c("104,2","102,25","109,34","114,64","118,41");Y<-c("68,97","76,76","83,49","95,38","88,96")
for(m in list(a,e)){v<-suppressWarnings(m$usp_charger(wr(paste(X,collapse=",")),wr(paste(Y,collapse=","))));cat("N=5 en ligne, virgule decimale: ");s(v$x,v$y)}
v<-e$usp_charger(wr(paste(X,collapse=";")),wr(paste(Y,collapse=";")),sep=";",dec=",");cat("voulu ");s(v$x,v$y)
d<-readLines("tests/donnees/donnees_ln.csv");n<-paste0(d,c(",note",rep(",n",8)));n[6]<-"5,118,41,88.96"
l<-e$engine_lire_donnees_csv(e$engine_lire_csv(wr(n)));cat("virgule decimale + note omise ligne 6: ",l$ok,l$erreurs,"xt6",l$xt[5],l$yt[5],"\n");s(l$xt,l$yt)
l<-e$engine_lire_donnees_csv(e$engine_lire_csv(wr(d)));s(l$xt,l$yt)

`%||%`<-function(a,b) if(is.null(a)) b else a
source("R/charger_moteur.R"); charger_moteur()
l<-readLines("tests/unitaires/test_regimes_p_exactes.R"); i<-grep("c\\([0-9. ,]+\\)",l); cat(l[i][1:25],sep="\n")
d<-read.csv("tests/donnees/donnees_ln.csv"); x<-d$xt; y<-d$yt
for(k in list(c(1,3),c(6,3),c(2,10),c(3,3),c(5,3),c(8,3))){x2<-x;x2[k[1]]<-x[k[1]]*k[2]
z<-suppressWarnings(run_engine(xt=x2,yt=y,methode="premium",segment=1,annexe="II",nature_donnees="brutes",B=99,date_reference="2026-12-31"))
for(t in z$tests) if(!is.null(t$p_exacte)&&grepl("Pitman",t$reference %||% "")&&identical(t$type,"test")) cat(k,t$verdict,t$p_retenue,substr(t$test %||% "",1,60),"\n")}

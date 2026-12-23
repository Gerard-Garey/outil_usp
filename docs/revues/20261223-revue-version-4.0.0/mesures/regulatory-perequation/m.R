setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); invisible(charger_moteur())
d <- read.csv("tests/donnees/donnees_ln.csv"); tri <- {df<-read.csv("tests/donnees/triangle_mw.csv"); m<-as.matrix(df[,setdiff(names(df),"i")]); storage.mode(m)<-"double"; unname(m)}
f <- function(...) { r <- run_engine(..., B=99); if(!isTRUE(r$ok)) {cat("REFUS:", r$validation$erreurs, "\n"); return(NA)}; c(r$parametre_final$sigma_usp, r$parametre_final$c %||% NA)}
`%||%` <- function(a,b) if (is.null(a)) b else a
for (dt in c("2026-12-31","2027-01-30")) for (n in c("brutes","nettes")) { a<-f(xt=d$xt,yt=d$yt,methode="premium",segment=1,annexe="XIV",nature_donnees=n,date_reference=dt,activite_perequation=FALSE)
 b<-f(xt=d$xt,yt=d$yt,methode="premium",segment=1,annexe="XIV",nature_donnees=n,date_reference=dt,activite_perequation=FALSE,sigma_standard=.027)
 e<-f(xt=d$xt,yt=d$yt,methode="premium",segment=NULL,annexe="XIV",nature_donnees=n,date_reference=dt,sigma_standard=.027)
 cat(dt,n,format(a[1],digits=10),format(b[1],digits=10),"ecart",format(a[1]-b[1],digits=6)," P-6 (sans segment, 2.7%)",format(e[1],digits=10),identical(b[1],e[1]),"\n")}
for (dt in c("2026-12-31","2027-01-30")) for (m in c("reserve1","reserve2")) { g<-function(...) if(m=="reserve1") f(xt=d$xt,yt=d$yt,methode=m,date_reference=dt,cdd_qualifiante=FALSE,...) else f(triangle=tri,methode=m,date_reference=dt,cdd_qualifiante=FALSE,...)
 a<-g(segment=1,annexe="XIV",activite_perequation=FALSE); b<-g(segment=1,annexe="XIV",activite_perequation=FALSE,sigma_standard=.05); cat(dt,m,format(a[1],digits=10),format(b[1],digits=10),"ecart",format(a[1]-b[1],digits=6),"\n")}
cat("\n-- TRUE --\n"); invisible(f(xt=d$xt,yt=d$yt,methode="premium",segment=1,annexe="XIV",nature_donnees="brutes",date_reference="2026-12-31",activite_perequation=TRUE,sigma_standard=.027))
cat("\n-- absente --\n"); invisible(f(xt=d$xt,yt=d$yt,methode="premium",segment=1,annexe="XIV",nature_donnees="brutes",date_reference="2026-12-31"))
cat("\n-- TRUE en XIV-2 --\n"); r<-run_engine(xt=d$xt,yt=d$yt,methode="premium",segment=2,annexe="XIV",nature_donnees="brutes",date_reference="2026-12-31",activite_perequation=TRUE,B=99); p<-engine_parametre_standard(r); print(p[grepl("perequation",p$grandeur),])
print(ANNEXE_XIV); print(ANNEXE_II[,1:6])

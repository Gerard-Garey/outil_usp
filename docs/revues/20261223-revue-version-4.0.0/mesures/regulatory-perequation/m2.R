setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); invisible(charger_moteur())
d <- read.csv("tests/donnees/donnees_ln.csv")
f <- function(...) { r <- run_engine(xt=d$xt,yt=d$yt,methode="premium", B=99, ...); if(!isTRUE(r$ok)) stop(r$validation$erreurs); r}
s <- function(...) format(f(...)$parametre_final$sigma_usp, digits=7)
cat("II-1 brutes",s(segment=1,nature_donnees="brutes",date_reference="2026-12-31"),"| court",s(segment=1,nature_donnees="brutes",date_reference="2026-12-31",bareme="court"),"\n")
cat("II-2",s(segment=2,nature_donnees="brutes",date_reference="2026-12-31"),"| long",s(segment=2,nature_donnees="brutes",date_reference="2026-12-31",bareme="long"),"\n")
cat("II-1 nettes 2026",s(segment=1,nature_donnees="nettes",date_reference="2026-12-31"),"| 269 NP oui",s(segment=1,nature_donnees="nettes",date_reference="2027-01-30",reassurance_np=TRUE),"| non",s(segment=1,nature_donnees="nettes",date_reference="2027-01-30",reassurance_np=FALSE),"\n")
r<-f(segment=1,nature_donnees="brutes",date_reference="2026-12-31"); str(r$parametre_final)
for (dt in c("2026-12-31","2027-01-30")) {r<-f(segment=1,nature_donnees="nettes",date_reference=dt,sigma_standard=.10,reassurance_np=FALSE); print(engine_derogations(r)[,1:4])}
r<-f(segment=1,nature_donnees="nettes",date_reference="2026-12-31",sigma_standard=.08); print(engine_derogations(r)[,1:4])
print(0.8*0.10-0.08); print(ANNEXE_II)

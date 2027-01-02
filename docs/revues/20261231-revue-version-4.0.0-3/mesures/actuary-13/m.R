source("R/charger_moteur.R"); charger_moteur()
d <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw.csv")); str(d, max.level=1)
r <- run_engine(triangle=d$triangle, methode="reserve2", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99)
print(r$ok); t <- r$tests; print(names(t)); print(t[, intersect(c("famille","test","nature","type","nature_p","p_retenue","verdict","inoperant"), names(t))])
b <- engine_lire_csv("tests/donnees/donnees_ln.csv")
for (tt in list(c(1:7,0), c(2015:2021,0), c(0:6,0))) { x<-b; x$t<-tt; l<-engine_lire_donnees_csv(x); cat(l$ok, unlist(l$erreurs), unlist(l$avertissements_lecture), "\n") }

source("R/charger_moteur.R"); charger_moteur()
d <- engine_lire_donnees_csv(engine_lire_csv(file.path(Sys.getenv("D"),"annee.csv")))
f <- function(...) run_engine(methode="premium", annexe="II", segment=1, xt=d$xt, yt=d$yt, date_reference="2026-12-31", nature_donnees="brutes", reassurance_np=FALSE, B=199, alpha=0.1, seed=20260831, T=8, ...)
r <- f(); print(names(r)); print(unlist(r$parametre[c("sigma_usp","sigma_standard")]), digits=10); print(table(engine_table_tests(r$tests)$verdict))
s <- f(sigma_standard=8); print(unlist(s$parametre["sigma_usp"])); print(s$validation$ok); print(s$validation$avertissements)
i8 <- structure(c(4e-323), class="integer64")
v <- function(...) engine_valider_serie_retenue(d$xt, d$yt, methode="premium", nature_donnees="brutes", segment=1, annexe="II", ...)$validation$erreurs
print(v(T=i8)); print(v(T=8, delta_equiv=i8)); print(v(T=8, theta_equiv=i8))
tb <- engine_table_tests(r); print(table(tb$verdict)); print(dim(tb))

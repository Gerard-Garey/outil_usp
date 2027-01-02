source("R/charger_moteur.R"); charger_moteur()
d <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw.csv"))
r <- run_engine(triangle=d$triangle, methode="reserve2", segment=1, annexe="II", nature_donnees="nettes", date_reference="2026-12-31", B=99)
for (z in r$tests) if (grepl("^M[123]", z$famille)) cat(substr(z$famille,1,3), z$type, "|", z$test, "|", z$verdict, "\n")

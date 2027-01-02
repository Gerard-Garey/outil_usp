source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
d <- engine_lire_donnees_csv(engine_lire_csv(file.path(Sys.getenv("D"),"annee.csv")))
r <- run_engine(methode="premium", annexe="II", segment=1, xt=d$xt, yt=d$yt, date_reference="2026-12-31", nature_donnees="brutes", reassurance_np=FALSE, B=199, alpha=0.1, seed=20260831, T=8)
tb <- engine_table_tests(r); s <- selection_defaut(tb); print(sum(s$garde)); print(table(tb$verdict[s$garde])); print(table(tb$verdict[!s$garde]))

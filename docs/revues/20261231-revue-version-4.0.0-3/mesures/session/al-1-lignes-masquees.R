source("R/charger_moteur.R"); charger_moteur()
x <- file.path(commandArgs(TRUE)[1])
for (f in c("temoin.xlsx","masque_lignes.xlsx","masque_filtre.xlsx")) {
  d <- engine_lire_donnees_csv(engine_lire_xlsx(file.path(x,f)))
  r <- run_engine(xt=d$xt, yt=d$yt, methode="premium", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99)
  cat(f, "n=", length(d$xt), "avert_lecture=", length(d$avertissements_lecture), "ok=", r$ok, "sigma=", sprintf("%.10f", r$parametre_final$sigma_usp), "\n")
  if (!isTRUE(r$ok)) print(r$validation)
}

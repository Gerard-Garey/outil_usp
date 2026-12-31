setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
D <- "/tmp/claude-0/s/250433500012/scratchpad/al/x"
for (f in c("h_hauteur_nulle.xlsx", "h_plan_replie.xlsx", "h_zeroheight.xlsx", "h_colonne_note.xlsx", "h_largeur_nulle_yt.xlsx")) {
  lu <- tryCatch(engine_lire_donnees_csv(engine_lire_xlsx(file.path(D, f))), error = function(e) conditionMessage(e))
  if (is.character(lu)) cat(sprintf("%-26s refus de lecture : %s\n", f, substr(lu, 1, 120)))
  else cat(sprintf("%-26s ok = %s ; annees lues = %d ; erreurs = %d ; avert. lecture = %d\n", f, lu$ok, lu$n, length(lu$erreurs), length(lu$avertissements_lecture)))
}

setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
D <- "/tmp/claude-0/s/250433500012/scratchpad/al/x"
mw <- function(m) run_engine(methode = "reserve2", triangle = m, segment = 1, annexe = "II", date_reference = "2026-12-31", B = 99)
lu <- engine_lire_triangle(engine_lire_xlsx(file.path(D, "tri_colonnes_masquees.xlsx")))
cat("classeur, colonnes j6 et j7 masquees : ok =", lu$ok, "; dim lue =", dim(lu$triangle), "; erreurs =", length(lu$erreurs),
    "; avert. lecture =", length(lu$avertissements_lecture), "\n")
r <- mw(lu$triangle); cat("  sigma_usp calcule =", sprintf("%.10f", r$parametre_final$sigma_usp), "\n")
vis <- lu$triangle[, 1:6]; r2 <- mw(vis)
cat("partie visible (8 x 6) : ok =", r2$ok, "; sigma_usp =", if (isTRUE(r2$ok)) sprintf("%.10f", r2$parametre_final$sigma_usp) else paste(r2$validation$erreurs, collapse = " | "), "\n")
tr <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw_trapeze.csv"))
cat("triangle_mw_trapeze.csv : dim =", dim(tr$triangle), "; egal a la partie visible :", isTRUE(all.equal(unname(tr$triangle), unname(vis))), "\n")

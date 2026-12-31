setwd("/home/user/outil_usp")
source("R/charger_moteur.R")
A <- "/tmp/claude-0/s/250433500012/scratchpad/al/"
d <- utils::read.csv("tests/donnees/donnees_ln.csv")
ecrire <- function(v, f) writeLines(c(rep("   ", 6), paste(2017:2024, collapse = ","), paste(v, collapse = ",")), f)
fx <- paste0(A, "x/vx.csv"); fy <- paste0(A, "x/vy.csv"); ecrire(d$xt, fx); ecrire(d$yt, fy)
cat("fichier x :\n"); cat(sprintf("[%s]", readLines(fx)), sep = "\n")
for (nm in c("engine_v400.R", "R/engine.R")) {
  e <- new.env(); charger_moteur(fichier = if (nm == "R/engine.R") nm else paste0(A, nm), dans = e)
  ch <- tryCatch(e$usp_charger(fx, fy), error = function(err) conditionMessage(err))
  if (is.character(ch)) { cat(nm, ": refus de lecture :", substr(ch, 1, 200), "\n"); next }
  r <- suppressWarnings(e$run_engine(xt = ch$x, yt = ch$y, methode = "premium", segment = 1, annexe = "II",
                    nature_donnees = "brutes", date_reference = "2026-12-31", B = 99))
  cat(sprintf("%-14s n lu = %d ; ok = %s ; sigma_usp = %s ; avertissements : %d\n", nm, length(ch$x), r$ok,
              if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else "-", length(r$validation$avertissements)))
  for (a in r$validation$avertissements) cat("    ", substr(a, 1, 110), "\n")
}

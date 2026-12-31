source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/R/charger_moteur.R"); invisible(charger_moteur("/tmp/claude-0/s/250433500012/scratchpad/aud7b/R/engine.R"))
D <- "/tmp/claude-0/s/250433500012/scratchpad/aud7b/tests/donnees/"
sig <- function(xt, yt) { r <- run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, nature_donnees = "brutes", date_reference = "2026-12-31", B = 99)
  if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else paste("REFUS moteur:", paste(r$validation$erreurs, collapse = " | ")) }
sigt <- function(tri) { r <- run_engine(triangle = tri, methode = "reserve2", segment = 1, date_reference = "2026-12-31", B = 99)
  if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else paste("REFUS moteur:", paste(r$validation$erreurs, collapse = " | ")) }
court <- function(s, n = 170) if (nchar(s) > n) paste0(substr(s, 1, n), "...") else s
lire <- function(f) if (grepl("xlsx$", f)) engine_lire_xlsx(f) else engine_lire_csv(f)
serie <- function(f, nom = basename(f), calcul = TRUE) {
  r <- tryCatch({ d <- lire(f); l <- engine_lire_donnees_csv(d)
    if (!l$ok) paste("refus:", court(paste(l$erreurs, collapse = " | ")))
    else paste0("LU n=", l$n, " xt=", paste(format(l$xt, digits = 8, trim = TRUE), collapse = ","), if (calcul) paste0(" sigma=", sig(l$xt, l$yt)),
                if (length(l$avertissements_lecture)) paste(" AVERT:", court(l$avertissements_lecture, 80))) },
    error = function(e) paste0("ERREUR[", class(e)[1], "] ", court(conditionMessage(e))))
  cat(sprintf("%-34s : %s\n", nom, r)) }
tri <- function(f, nom = basename(f), calcul = TRUE) {
  r <- tryCatch({ d <- lire(f); l <- engine_lire_triangle(d)
    if (!l$ok) paste("refus:", court(paste(l$erreurs, collapse = " | ")))
    else paste0("LU ", nrow(l$triangle), "x", ncol(l$triangle), if (calcul) paste0(" sigma=", sigt(l$triangle)),
                if (length(l$avertissements_lecture)) paste(" AVERT:", paste(vapply(l$avertissements_lecture, court, "", n = 90), collapse = " || "))) },
    error = function(e) paste0("ERREUR[", class(e)[1], "] ", court(conditionMessage(e))))
  cat(sprintf("%-34s : %s\n", nom, r)) }

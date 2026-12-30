# Rscript rapports_cas.R <copie> <dossier donnees> <sortie> : rapports interactifs et PNG des cas
# de #729 et #730 ; presence des notes dans les deux modes
a <- commandArgs(TRUE); a <- normalizePath(a); setwd(a[1]); source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
ln <- function(f, B) { d <- read.csv(file.path(a[2], f)); list(methode = "premium", xt = d$xt, yt = d$yt, nature_donnees = "brutes", B = B) }
tr <- function(f) list(methode = "reserve2", B = 99, triangle = engine_lire_triangle(read.csv(file.path(a[2], f), colClasses = "character", check.names = FALSE))$triangle)
cas <- list(int999 = ln("donnees_ln_interieur.csv", 999), int300 = ln("donnees_ln_interieur.csv", 300), bord999 = ln("donnees_ln.csv", 999), bord300 = ln("donnees_ln.csv", 300), vc999 = ln("vc.csv", 999),
            tri15 = tr("tri15.csv"), tri8const = tr("tri8const.csv"), tri6 = tr("tri6.csv"))
for (n in names(cas)) { r <- do.call(run_engine, c(cas[[n]], list(segment = 1L, annexe = "II", date_reference = "2026-12-31"))); stopifnot(r$ok)
  for (m in c("inter", "png")) { f <- file.path(a[3], paste0(n, "_", m, ".html")); rapport_html(r, NULL, f, interactif = m == "inter"); s <- paste(readLines(f, warn = FALSE), collapse = "\n")
    notes <- Filter(Negate(is.null), list(note_bandes(r$plots_data, "spread"), note_bandes(r$plots_data, "qq"), .note_colonnes_non_tracees(r$plots_data)))
    cat(n, m, r$plots_data$enveloppes_regime$variante, ": notes", length(notes), "presentes", sum(vapply(notes, grepl, NA, x = s, fixed = TRUE)), "; indisponible :", lengths(regmatches(s, gregexpr("Graphique indisponible", s))), "\n") } }

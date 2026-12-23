# Mesure avant / apres de #634 (lecture seule) : moteur de 46d4972 contre moteur de la tete.
args <- commandArgs(TRUE); racine <- args[1]; avant <- args[2]
ln <- utils::read.csv(file.path(racine, "tests", "donnees", "donnees_ln.csv"))
tri <- local({ df <- utils::read.csv(file.path(racine, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m) })
source(file.path(racine, "R", "charger_moteur.R"))
appel <- function(re, methode, ...) {
  base <- switch(methode,
    premium  = list(xt = ln$xt, yt = ln$yt, methode = "premium", nature_donnees = "brutes", B = 99),
    reserve1 = list(xt = ln$xt, yt = ln$yt, methode = "reserve1", B = 99),
    reserve2 = list(methode = "reserve2", triangle = tri, B = 99))
  r <- tryCatch(do.call(re, c(base, list(segment = 1, annexe = "XIV", date_reference = "2026-12-31"), list(...))),
                error = function(e) e)
  if (inherits(r, "error")) return(sprintf("ERREUR R : %s", conditionMessage(r)))
  s <- tryCatch(r$parametre$sigma_usp, error = function(e) NULL)
  if (isTRUE(r$ok)) sprintf("ok ; sigma_USP = %.15g", if (is.null(s)) NA_real_ else s) else
    sprintf("REFUS : %s", substr(paste(unlist(r$validation$erreurs), collapse = " | "), 1, 150))
}
e_av <- new.env(); m_av <- charger_moteur(fichier = avant, dans = e_av)
re_av <- get("run_engine", envir = e_av)
e_ap <- new.env(); m_ap <- charger_moteur(fichier = file.path(racine, "R", "engine.R"), dans = e_ap)
re_ap <- get("run_engine", envir = e_ap)
for (m in c("premium", "reserve1", "reserve2")) {
  cat(sprintf("%-9s | avant (46d4972), sans declaration   : %s\n", m, appel(re_av, m)))
  cat(sprintf("%-9s | apres (tete), sans declaration      : %s\n", m, appel(re_ap, m)))
  cat(sprintf("%-9s | apres (tete), declaration FALSE     : %s\n", m, appel(re_ap, m, activite_perequation = FALSE)))
  cat(sprintf("%-9s | apres (tete), declaration TRUE      : %s\n", m, appel(re_ap, m, activite_perequation = TRUE)))
}

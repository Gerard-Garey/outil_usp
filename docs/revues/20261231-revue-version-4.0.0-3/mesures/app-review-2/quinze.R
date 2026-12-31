# Ce que le champ de saisie de shiny ecrit d'un nombre lu dans un fichier, et l'empreinte qui en resulte
source("R/charger_moteur.R"); charger_moteur()
d <- engine_lire_csv("tests/donnees/donnees_ln.csv"); r <- engine_lire_donnees_csv(d)
xt <- r$xt / 3; yt <- r$yt / 3                       # montants issus d'une division, 17 chiffres
f <- tempfile(fileext = ".xlsx"); engine_ecrire_xlsx(data.frame(t = 1:8, xt = xt, yt = yt), f, feuille = "Donnees")
v <- engine_lire_donnees_csv(engine_lire_xlsx(f)); cat("fichier relu au bit :", identical(v$xt, xt), "\n")
champ <- function(x) as.numeric(vapply(x, function(u) as.character(htmltools::tagGetAttribute(shiny::numericInput("a", NULL, u)$children[[2]], "value")), ""))
g <- list(x = champ(v$xt), y = champ(v$yt)); cat("champ de la grille :", identical(g$x, xt), "; ecart relatif max", max(abs(g$x / xt - 1)), "\n")
calc <- function(x, y) run_engine(methode = "premium", xt = x, yt = y, nature_donnees = "brutes", segment = 1L, annexe = "II", date_reference = "2026-12-31", B = 99, seed = 20260831)
a <- calc(v$xt, v$yt); b <- calc(g$x, g$y)
cat("empreinte donnees  direct", engine_empreinte(a)$donnees, " application", engine_empreinte(b)$donnees, "\n")
cat("ecart sigma_USP", abs(a$parametre_final$sigma_usp - b$parametre_final$sigma_usp), "; verdicts identiques", identical(engine_table_tests(a)$verdict, engine_table_tests(b)$verdict), "\n")
print(range(engine_table_tests(a)$p_retenue - engine_table_tests(b)$p_retenue, na.rm = TRUE))

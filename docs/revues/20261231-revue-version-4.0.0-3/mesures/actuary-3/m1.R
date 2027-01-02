setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
D <- "/tmp/claude-0/s/250433500012/scratchpad/al/x"
appel <- function(xt, yt, ...) run_engine(xt = xt, yt = yt, methode = "premium", segment = 1,
  annexe = "II", nature_donnees = "brutes", date_reference = "2026-12-31", B = 99, ...)
montrer <- function(nom, res) {
  cat("\n##", nom, ": ok =", res$ok)
  if (isTRUE(res$ok)) cat(" ; n =", length(res$donnees$xt), "; T =", res$metadata$T,
      "; sigma_usp =", sprintf("%.10f", res$parametre_final$sigma_usp))
  cat("\n")
  for (a in res$validation$erreurs) cat("  ERREUR :", substr(a, 1, 230), "\n")
  for (a in res$validation$avertissements) cat("  avert. :", substr(a, 1, 150), "\n")
}
lire <- function(f) {
  lu <- engine_lire_donnees_csv(engine_lire_xlsx(file.path(D, f)))
  cat("\n--", f, ": champs", paste(names(lu), collapse = ","), "; n lu =", length(lu$xt),
      "; erreurs =", length(lu$erreurs), "; avert. lecture =", length(lu$avertissements_lecture), "\n")
  for (a in c(lu$erreurs, lu$avertissements_lecture)) cat("   ", substr(a, 1, 200), "\n")
  lu
}
cat("==== H. lignes masquees\n")
tm <- lire("temoin.xlsx");       montrer("temoin (8 annees visibles)", appel(tm$xt, tm$yt))
ml <- lire("masque_lignes.xlsx"); montrer("2 lignes masquees + 8 visibles", appel(ml$xt, ml$yt))
mf <- lire("masque_filtre.xlsx"); montrer("filtre : 8 lignes masquees + 8 visibles", appel(mf$xt, mf$yt))
cat("\n==== V. vecteur en ligne a virgules decimales (usp_charger)\n")
fx <- file.path(D, "x.csv"); fy <- file.path(D, "y.csv")
writeLines("104,2,102,25,109,34,114,64,118,41", fx); writeLines("68,97,76,76,83,49,95,38,88,96", fy)
ch <- tryCatch(usp_charger(fx, fy), error = function(e) conditionMessage(e))
if (is.character(ch)) cat("refus :", ch, "\n") else {
  cat("champs", paste(names(ch), collapse = ","), "; xt lu =", paste(ch$xt, collapse = " "), "\n")
  montrer("vecteur en ligne, virgules decimales", appel(ch$xt, ch$yt)) }
montrer("les cinq vraies valeurs", appel(c(104.2,102.25,109.34,114.64,118.41), c(68.97,76.76,83.49,95.38,88.96)))
cat("\n==== P. T = 5, montants x 1e8 (signalement 2 d'actuary-1b)\n")
d <- utils::read.csv("tests/donnees/donnees_ln.csv")
r5 <- appel(d$xt * 1e8, d$yt * 1e8, T = 5); montrer("vecteurs x 1e8, T = 5", r5)
tt <- engine_table_tests(r5); k <- grep("Pitman", tt[[grep("^(test|nom|libelle)", names(tt))[1]]])
cat("colonnes :", paste(names(tt), collapse = ","), "\n"); print(tt[k, intersect(names(tt), c("test","nom","type","verdict","p_retenue","nature_p","p_min"))])
print(table(tt$verdict))

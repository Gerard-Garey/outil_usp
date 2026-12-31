setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
D <- "/tmp/claude-0/s/250433500012/scratchpad/al/x"
appel <- function(xt, yt, ...) run_engine(xt = xt, yt = yt, methode = "premium", segment = 1,
  annexe = "II", nature_donnees = "brutes", date_reference = "2026-12-31", B = 99, ...)
montrer <- function(nom, res) {
  cat("\n##", nom, ": ok =", res$ok)
  if (isTRUE(res$ok)) cat(" ; T =", res$metadata$T, "; sigma_usp =", sprintf("%.10f", res$parametre_final$sigma_usp))
  cat("\n")
  for (a in res$validation$erreurs) cat("  ERREUR :", substr(a, 1, 230), "\n")
  for (a in res$validation$avertissements) cat("  avert. :", substr(a, 1, 170), "\n")
}
cat("==== V. vecteur en ligne a virgules decimales (usp_charger)\n")
fx <- file.path(D, "x.csv"); fy <- file.path(D, "y.csv")
writeLines("104,2,102,25,109,34,114,64,118,41", fx); writeLines("68,97,76,76,83,49,95,38,88,96", fy)
ch <- tryCatch(usp_charger(fx, fy), error = function(e) conditionMessage(e))
if (is.character(ch)) cat("refus :", ch, "\n") else {
  cat("x lu =", paste(ch$x, collapse = " "), "\ny lu =", paste(ch$y, collapse = " "), "\n")
  montrer("vecteur en ligne, virgules decimales", appel(ch$x, ch$y)) }
cat("\n==== T. triangle carre de controle transpose, en-tetes j0..j7\n")
lu <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw.csv"))
cat("champs :", paste(names(lu), collapse = ","), "\n")
tri <- lu$triangle; tt <- t(tri); colnames(tt) <- paste0("j", 0:7)
ft <- file.path(D, "transpose.csv"); utils::write.csv(tt, ft, na = "", row.names = FALSE)
lt <- engine_lire_triangle(engine_lire_csv(ft))
cat("transpose : erreurs =", length(lt$erreurs), "; avertissements de lecture =", length(lt$avertissements_lecture), "\n")
mw <- function(m) run_engine(methode = "reserve2", triangle = m, segment = 1, annexe = "II", date_reference = "2026-12-31", B = 99)
montrer("triangle droit", mw(tri)); montrer("triangle transpose", mw(lt$triangle))
reculs <- function(m) c(le_long_des_lignes = sum(t(apply(m, 1, diff)) < 0, na.rm = TRUE),
                        le_long_des_colonnes = sum(apply(m, 2, diff) < 0, na.rm = TRUE))
cat("reculs, triangle droit    :", paste(names(reculs(tri)), reculs(tri), collapse = " ; "), "\n")
cat("reculs, triangle transpose:", paste(names(reculs(lt$triangle)), reculs(lt$triangle), collapse = " ; "), "\n")
vol <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw_volatil.csv"))$triangle
cat("dim volatil :", dim(vol), "; reculs droit :", reculs(vol), "; transpose :", reculs(t(vol)), "\n")
if (nrow(vol) == ncol(vol)) { montrer("volatil droit", mw(vol)); v2 <- t(vol); dimnames(v2) <- NULL; montrer("volatil transpose", mw(v2)) }

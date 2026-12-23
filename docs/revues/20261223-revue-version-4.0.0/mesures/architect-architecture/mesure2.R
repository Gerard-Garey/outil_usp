source("R/charger_moteur.R"); charger_moteur()
df <- utils::read.csv("tests/donnees/donnees_ln.csv")
r <- run_engine(xt = df$xt, yt = df$yt, methode = "reserve1", segment = 1, T = 8, B = 99, seed = 20260831, date_reference = "2026-12-31")
cat("reserve1 seg 1 B=99 sigma_usp =", format(r$parametre_final$sigma_usp, digits = 10), "\n")
src <- function(f) { e <- new.env(); for (x in parse(f, keep.source = FALSE)) if (is.call(x) && as.character(x[[1]])[1] == "<-" && is.name(x[[2]]) && grepl("^fk_", as.character(x[[2]]))) assign(as.character(x[[2]]), x[[3]], envir = e); e }
fs <- c("tests/calibration_mc_t8.R", "tests/calibration_mc_mw_t8.R", "tests/puissance_t8.R", "tests/puissance_mw_t8.R")
es <- lapply(fs, src); noms <- c("fk_champ", "fk_num", "fk_membres", "fk_etats", "fk_etats_ok", "fk_recalcul")
for (i in 2:4) cat(fs[i], "identique a", fs[1], ":", all(vapply(noms, function(n) identical(get(n, es[[i]]), get(n, es[[1]])), logical(1))), "\n")
cat("lignes deparse des six fonctions :", sum(vapply(noms, function(n) length(deparse(get(n, es[[1]]))), integer(1))), "\n")

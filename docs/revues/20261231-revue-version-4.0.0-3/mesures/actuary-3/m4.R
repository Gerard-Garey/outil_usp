setwd("/home/user/outil_usp")
.libPaths(c("/tmp/claude-0/s/250433500012/scratchpad/al/lib", .libPaths()))
source("R/charger_moteur.R"); loadNamespace("bit64")
A <- "/tmp/claude-0/s/250433500012/scratchpad/al/"
moteurs <- list("v4.0.0 (393cfe9d)" = paste0(A, "engine_v400.R"), "5bdf406c (e2b23f07)" = paste0(A, "engine_5bdf.R"), "f6c08ce5 (62876914)" = "R/engine.R")
d <- utils::read.csv("tests/donnees/donnees_ln.csv"); X <- d$xt; Y <- d$yt
XI <- round(X); YI <- round(Y); YD <- Y + 0.37
appel <- function(env, xt, yt, ...) suppressWarnings(tryCatch(env$run_engine(xt = xt, yt = yt, methode = "premium", segment = 1,
  annexe = "II", nature_donnees = "brutes", date_reference = "2026-12-31", B = 99, ...), error = function(e) conditionMessage(e)))
s <- function(r) if (is.character(r)) paste("erreur R :", substr(r, 1, 60)) else if (!isTRUE(r$ok)) "refus" else sprintf("%.10f", r$parametre_final$sigma_usp)
for (nm in names(moteurs)) { e <- new.env(); charger_moteur(fichier = moteurs[[nm]], dans = e)
  cat(sprintf("%-22s xt integer64 (reel), yt = Y + 0.37 : %s | doubles XI, YD : %s | doubles XI, YI : %s | doubles XI, trunc(YD) : %s\n", nm,
      s(appel(e, bit64::as.integer64(XI), YD)), s(appel(e, XI, YD)), s(appel(e, XI, YI)), s(appel(e, XI, trunc(YD))))) }

# T, delta_equiv, theta_equiv et autres arguments en integer64, bit64 charge (methodes simulees) ou non
options(warn=1); source("R/charger_moteur.R"); .libPaths(c("../lib",.libPaths())); loadNamespace("bit64"); avec_methodes <- function(m, e) e; METHODES_INTEGER64 <- NULL
m <- new.env(parent=globalenv()); charger_moteur(commandArgs(TRUE)[1], dans=m); i <- bit64::as.integer64
d <- utils::read.csv("tests/donnees/donnees_ln.csv")
go <- function(...) { a <- utils::modifyList(list(xt=d$xt,yt=d$yt,methode="premium",segment=1,B=99,date_reference="2026-12-31",nature_donnees="brutes"), list(...))
  r <- tryCatch(suppressWarnings(do.call(m$run_engine, a)), error=function(e) list(ok=NA, msg=conditionMessage(e)))
  if (is.na(r$ok)) return(paste("erreur :", substr(r$msg,1,140))); if (!r$ok) return(paste("refus :", substr(paste(r$validation$erreurs,collapse=" | "),1,260)))
  to <- Filter(function(l) grepl("TOST", l$test), r$tests)[[1]]
  sprintf("T=%s sigma=%.10f TOST p=%.4f Delta=%s %s", format(r$metadata$T), r$parametre_final$sigma_usp, to$p_asymptotique, format(unclass(to$estim)), to$verdict) }
essai <- function(nom, ...) { cat(sprintf("%-26s non charge : %s\n", nom, go(...))); cat(sprintf("%-26s charge     : %s\n", "", avec_methodes(METHODES_INTEGER64, go(...)))) }
cat("reference T=6        :", go(T=6), "\nreference delta=9    :", go(delta_equiv=9), "\nreference            :", go(), "\n")
essai("T", T=i(6)); essai("delta_equiv", delta_equiv=i(9)); essai("theta_equiv", theta_equiv=i(1)); essai("theta_equiv (0)", theta_equiv=i(0))
for (a in list(list(B=i(99)), list(seed=i(5)), list(segment=i(1)), list(sigma_standard=i(1)))) do.call(essai, c(list(names(a)), a))
f <- tempfile(c("x","y"), fileext=".csv"); writeLines(as.character(d$xt), f[1]); writeLines(as.character(d$yt), f[2])
ch <- function(T) tryCatch({ r <- m$usp_charger(f[1], f[2], T=T); paste(length(r$x), "annees, T =", format(unclass(r$T))) }, error=function(e) paste("erreur :", conditionMessage(e)))
cat("usp_charger T=6          :", ch(6), "\n  int64 non charge       :", ch(i(6)), "\n  int64 charge           :", avec_methodes(METHODES_INTEGER64, ch(i(6))), "\n")

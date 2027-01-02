# MA-6 : l'objet et son empreinte selon les options et la locale de la session
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
d <- read.csv("tests/donnees/donnees_ln_interieur.csv"); X <- d$xt; Y <- d$yt
T0 <- unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1]))
nu <- function(r) { r$metadata[c("horodatage","duree_sec")] <- NULL; r }
f <- function() list(ln = nu(suppressWarnings(run_engine(X, Y, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31"))),
  mw = nu(suppressWarnings(run_engine(methode="reserve2", triangle=T0, segment=1, B=99, date_reference="2026-12-31"))))
ref <- f(); er <- lapply(ref, function(r) engine_empreinte(r)$resultat); print(er)
essai <- function(nom, opt) { a <- options(opt); on.exit(options(a)); r <- tryCatch(f(), error=function(e) { cat(nom, "ERREUR", conditionMessage(e), "\n"); NULL }); if (is.null(r)) return(invisible())
  cat(sprintf("%-40s ln %s mw %s ; empreinte ln %s mw %s\n", nom, identical(r$ln, ref$ln), identical(r$mw, ref$mw), identical(engine_empreinte(r$ln)$resultat, er$ln), identical(engine_empreinte(r$mw)$resultat, er$mw)))
  if (!identical(r, ref)) { fe <- function(o, ch="") if (is.list(o)) unlist(lapply(seq_along(o), function(i) fe(o[[i]], paste0(ch, "$", if (is.null(names(o))) i else names(o)[i]))), recursive=FALSE) else setNames(list(o), ch)
    a1 <- fe(r); b1 <- fe(ref); if (length(a1)==length(b1)) { k <- which(!mapply(identical, a1, b1)); cat("   feuilles :", length(k), head(names(b1)[k], 6), "\n") } } }
essai("contrasts = sum", list(contrasts=c(unordered="contr.sum", ordered="contr.poly")))
essai("contrasts = SAS", list(contrasts=c(unordered="contr.SAS", ordered="contr.poly")))
essai("na.action = na.fail", list(na.action="na.fail"))
essai("na.action = na.exclude", list(na.action="na.exclude"))
essai("warn = 2", list(warn=2))
essai("scipen 999, digits 15, OutDec ,", list(scipen=999, digits=15, OutDec=","))
essai("digits.secs = 6", list(digits.secs=6))
essai("stringsAsFactors, encoding latin1", list(encoding="latin1"))
essai("ts.eps = 10", list(ts.eps=10))
essai("max.print, width 20", list(width=20, max.print=10))
essai("deparse / useFancyQuotes", list(useFancyQuotes=TRUE, keep.source=TRUE))
for (l in c("C", "fr_FR.UTF-8", "en_US.UTF-8", "POSIX")) { s <- suppressWarnings(Sys.setlocale("LC_ALL", l)); if (nzchar(s)) essai(paste("locale", l), list()) else cat("locale", l, "absente\n") }
Sys.setlocale("LC_ALL", "C.UTF-8"); RNGkind("Wichmann-Hill"); essai("RNGkind Wichmann-Hill", list()); RNGkind("default")
g <- tempfile(fileext=".rds"); saveRDS(ref, g); u <- readRDS(g); cat("aller-retour rds :", identical(engine_empreinte(u$ln)$resultat, er$ln), identical(engine_empreinte(u$mw)$resultat, er$mw), "\n")
saveRDS(ref, g, ascii=TRUE); u <- readRDS(g); cat("aller-retour rds ascii :", identical(engine_empreinte(u$ln)$resultat, er$ln), identical(engine_empreinte(u$mw)$resultat, er$mw), "\n")

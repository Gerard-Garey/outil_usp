# MA-13 : marge du TOST portant un attribut (nom, ts) : feuilles qui different
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a"); source("R/charger_moteur.R"); charger_moteur()
d <- read.csv("tests/donnees/donnees_ln_interieur.csv"); X <- d$xt; Y <- d$yt
ln <- function(...) { r <- suppressWarnings(run_engine(X, Y, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31", ...)); r$metadata[c("horodatage","duree_sec")] <- NULL; r }
fe <- function(o, ch="") if (is.list(o)) unlist(lapply(seq_along(o), function(i) fe(o[[i]], paste0(ch, "$", if (is.null(names(o))) i else names(o)[i]))), recursive=FALSE) else setNames(list(o), ch)
cmp <- function(n, a, b) { u <- fe(a); v <- fe(b); k <- which(!mapply(identical, u, v)); val <- which(!mapply(function(p, q) isTRUE(all.equal(as.vector(p), as.vector(q), tolerance=0)), u, v)); cat(n, ": feuilles non identical", length(k), "; valeurs differentes", length(val), "\n   ", head(names(u)[k], 8), "\n") }
cmp("delta_equiv nomme", ln(delta_equiv=c(a=12)), ln(delta_equiv=12)); cmp("theta_equiv en ts", ln(theta_equiv=ts(.2)), ln(theta_equiv=.2)); cmp("theta_equiv matrix", ln(theta_equiv=matrix(.2)), ln(theta_equiv=.2))

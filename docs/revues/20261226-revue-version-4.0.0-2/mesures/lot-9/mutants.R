W <- "/tmp/claude-0/s/343136038069/scratchpad/etape7/9"; nett <- function(r) { r$metadata[c("horodatage","duree_sec","version_R","n_fournies")] <- NULL; r }
source(file.path(W, "clone/R/charger_moteur.R")); d <- read.csv(file.path(W, "clone/tests/donnees/donnees_ln.csv"))
A <- function(m, ...) m$run_engine(d$xt, d$yt, methode = "premium", nature_donnees = "brutes", B = 99, date_reference = "2026-12-31", ...)
ok <- charger_moteur(file.path(W, "clone/R/engine.R"), dans = NULL); mu <- function(n) charger_moteur(file.path(W, paste0("mut_", n), "R/engine.R"), dans = NULL)
s <- function(r) sprintf("%.6f", r$parametre_final$sigma_usp)
a <- A(ok, segment = 1, plus_recent_en_dernier = FALSE); b <- ok$run_engine(rev(d$xt), rev(d$yt), methode = "premium", segment = 1, nature_donnees = "brutes", B = 99, date_reference = "2026-12-31")
cat("moteur livre : plus_recent_en_dernier = FALSE == series renversees :", identical(nett(a), nett(b)), "; sigma_USP", s(a), "\n mutant inverse_y : sigma_USP", s(A(mu("inverse_y"), segment = 1, plus_recent_en_dernier = FALSE)), "\n")
li <- function(r) { t <- r$tests[[which(vapply(r$tests, function(l) grepl("TOST", l$test), NA))[1]]]; sprintf("%s %s p=%.4g", t$type, t$verdict, t$p_retenue) }
cat("TOST a theta_equiv = 0,9 : livre", li(A(ok, segment = 1, theta_equiv = .9)), "; mutant theta", li(A(mu("theta"), segment = 1, theta_equiv = .9)), "\n")
j <- function(r) { t <- r$tests[[which(vapply(r$tests, function(l) grepl("ackknife", l$test), NA))[1]]]; sprintf("%.6f", t$estim) }
cat("jackknife, segment II-2 (bareme court) : livre", j(A(ok, segment = 2)), "; mutant jack_sigma", j(A(mu("jack_sigma"), segment = 2)), "\n")
lr <- function(r) r$tests[[which(vapply(r$tests, function(l) grepl("apport de vraisemblance", l$test) && is.finite(l$p_mc), NA))[1]]]$p_mc
z <- tryCatch(cat("p du rapport de vraisemblance, seed = 7 : livre", lr(A(ok, segment = 1, seed = 7)), "; mutant graine_lr", lr(A(mu("graine_lr"), segment = 1, seed = 7)), "\n"), error = function(e) { x <- A(ok, segment = 1, seed = 7)$lr_delta; y <- A(mu("graine_lr"), segment = 1, seed = 7)$lr_delta; cat("lr_delta, seed = 7 : livre = mutant ?", identical(x, y), "\n"); str(x, 1) })

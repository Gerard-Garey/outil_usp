# Marge en integer64 : Delta et constante lus dans test_tost_intercept(), moteur d'avant.
source("R/charger_moteur.R"); m <- new.env(parent = globalenv()); charger_moteur(commandArgs(TRUE)[1], dans = m)
.libPaths(c("../lib", .libPaths())); d64 <- 9
bits <- structure(readBin(writeBin(c(9L, 0L), raw()), "double"), class = "integer64")
f <- function(x) if (inherits(x, "integer64")) sprintf("integer64 %s", if (isNamespaceLoaded("bit64")) bit64::as.character.integer64(x) else format(unclass(x))) else format(x, digits = 10)
voir <- function(etat) for (j in c("donnees_ln.csv", "donnees_ln_interieur.csv")) {
  d <- utils::read.csv(file.path("tests/donnees", j)); a <- m$usp_ajuster(d$xt, d$yt)
  for (k in list(list("9", 9), list("integer64(9)", bits))) { r <- m$test_tost_intercept(d$xt, d$yt, a$pi, delta_abs = k[[2]])
    cat(sprintf("%-10s %-25s %-13s a=%.6f se=%.5f a+Delta=%s a-Delta=%s p_bas=%.6f p_haut=%.6f p=%.6f\n", etat, j, k[[1]], r$a, r$se, f(r$a + k[[2]]), f(r$a - k[[2]]), r$p_bas, r$p_haut, r$p))
    if (k[[1]] != "9") { v <- function(D, a0) { s <- length(d$xt) - 2; max(pt((a0 + D)/r$se, s, lower.tail = FALSE), pt((a0 - D)/r$se, s)) }
      cat(sprintf("%-10s   recalcul : p(Delta=9, a tronquee)=%.6f ; p(Delta=0, a)=%.6f\n", etat, v(9, trunc(r$a)), v(0, r$a))) } } }
voir("non charge"); loadNamespace("bit64"); cat("as.double, bit64 charge :", as.double(bits), "\n"); voir("charge")

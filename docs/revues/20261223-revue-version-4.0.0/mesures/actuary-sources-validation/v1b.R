source("R/charger_moteur.R"); m <- charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv"); x <- d$xt
u0 <- log(d$yt / d$xt); u0 <- (u0 - mean(u0)); u0 <- u0 / sqrt(mean(u0^2))
par_starts <- function(x, y) {
  xbar <- mean(x)
  st <- expand.grid(delta = seq(0, 1, length.out = 9), gamma = log(c(0.01, 0.03, 0.06, 0.10, 0.20, 0.40)))
  out <- t(vapply(seq_len(nrow(st)), function(i) {
    f <- try(stats::optim(c(st$delta[i], st$gamma[i]), m$usp_objectif, m$usp_gradient_optim,
             x = x, y = y, xbar = xbar, method = "L-BFGS-B",
             lower = c(0, m$BORNES_GAMMA[1]), upper = c(1, m$BORNES_GAMMA[2]),
             control = list(factr = 1e2, maxit = 500)), silent = TRUE)
    if (inherits(f, "try-error")) return(rep(NA_real_, 4))
    c(f$par, f$value, f$convergence) }, numeric(4)))
  colnames(out) <- c("delta", "gamma", "val", "code"); out
}
detail <- function(x, y, etiq) {
  fit <- m$usp_ajuster(x, y); ok <- m$usp_valider_ajustement(fit, "premium")$ok
  b <- m$usp_gamma_bord(fit$gamma)
  v1 <- isTRUE(ok) && !is.na(b) && isTRUE(fit$kkt_au_moins_un)
  if (!v1) return(invisible(FALSE))
  ps <- par_starts(x, y); xbar <- mean(x)
  opt <- which(abs(ps[, "val"] - min(ps[, "val"], na.rm = TRUE)) < m$TOL_OPTIMUM)
  kk <- vapply(opt, function(i) m$usp_kkt_satisfaite(m$usp_condition_premier_ordre(ps[i, 1], ps[i, 2], x, y, xbar), ps[i, 2], volumes_constants = FALSE), logical(1))
  sig <- vapply(opt, function(i) m$usp_noyau(ps[i, 1], ps[i, 2], x, y, xbar)$sigma, numeric(1))
  nb <- sum(!is.na(vapply(opt, function(i) m$usp_gamma_bord(ps[i, 2]), character(1))))
  cat(sprintf("%s : V1. gamma retenu = %.9f (borne %s), delta = %.4f ; %d demarrages a l'optimum, %d sur la borne, %d KKT ; etendue des gamma a l'optimum = %.3e ; etendue des objectifs = %.3e\n   sigma retenu = %.12g ; sigma des demarrages KKT dans [%.12g ; %.12g] ; ecart relatif maximal au retenu = %.3e\n",
      etiq, fit$gamma, b, fit$delta, length(opt), nb, sum(kk), diff(range(ps[opt, "gamma"])), diff(range(ps[opt, "val"])),
      fit$sigma, min(sig[kk]), max(sig[kk]), max(abs(sig[kk] / fit$sigma - 1))))
  r <- m$run_engine(xt = x, yt = y, methode = "premium", segment = 1, annexe = "II", nature_donnees = "brutes",
                    date_reference = "2026-12-31", T = 8, B = 99)
  cat("   run_engine : ok =", r$ok, "; sigma_usp =", format(r$parametre_final$sigma_usp, digits = 12),
      "; avertissements :", length(r$validation$avertissements), "\n")
  if (length(r$validation$avertissements)) cat("   ", substr(r$validation$avertissements[1], 1, 220), "\n")
  invisible(TRUE)
}
n1 <- 0
cat("--- borne haute, balayage fin ---\n")
for (s in seq(-4e-6, -1.2e-6, by = 2e-7)) {
  sdl <- sqrt(log1p(exp(2 * (3 + s)))); y <- x * 0.7 * exp(sdl * u0)
  if (isTRUE(tryCatch(detail(x, y, sprintf("haute, s = %.2e", s)), error = function(e) FALSE))) n1 <- n1 + 1
}
cat("cas V1 a la borne haute :", n1, "sur", length(seq(-4e-6, -1.2e-6, by = 2e-7)), "\n")
n2 <- 0
cat("--- borne basse, balayage fin autour de -12 + 1e-6 ---\n")
gr <- seq(9.75e-7, 1.0005e-6, by = 5e-10)
for (s in gr) {
  y <- x * 0.7 * exp(exp(-12 + s) * u0)
  if (isTRUE(tryCatch(detail(x, y, sprintf("basse, s = %.4e", s)), error = function(e) FALSE))) n2 <- n2 + 1
}
cat("cas V1 a la borne basse :", n2, "sur", length(gr), "\n")

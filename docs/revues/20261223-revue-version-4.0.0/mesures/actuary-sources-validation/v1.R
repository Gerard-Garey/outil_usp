# Recherche numerique courte d'un cas de la vigilance V1 :
# demarrage retenu a gamma sur une borne, autre demarrage a l'optimum satisfaisant KKT.
source("R/charger_moteur.R"); m <- charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv"); x <- d$xt
u0 <- log(d$yt / d$xt); u0 <- (u0 - mean(u0)); u0 <- u0 / sqrt(mean(u0^2))  # ecart-type (1/T) = 1
par_starts <- function(x, y) {            # rejoue la grille d'usp_ajuster() pour lire chaque demarrage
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
essai <- function(cible, borne = c("basse", "haute"), u = u0) {
  borne <- match.arg(borne)
  y <- x * 0.7 * exp(exp(cible) * u)
  fit <- try(m$usp_ajuster(x, y), silent = TRUE)
  if (inherits(fit, "try-error")) return(NULL)
  bord_ret <- m$usp_gamma_bord(fit$gamma)
  val <- m$usp_valider_ajustement(fit, "premium")
  list(cible = cible, gamma = fit$gamma, delta = fit$delta, sigma = fit$sigma, bord_retenu = bord_ret,
       kkt1 = fit$kkt_au_moins_un, gb1 = fit$gamma_bord_au_moins_un, accepte = val$ok, x = x, y = y)
}
cat(sprintf("%-14s %-16s %-7s %-6s %-6s %-6s %-8s\n", "gamma cible+12", "gamma retenu+12", "bord", "kkt>=1", "gb>=1", "accepte", "V1"))
v1 <- list()
for (s in c(-2e-6, 0, 5e-7, 9e-7, seq(9.5e-7, 1.3e-6, by = 2.5e-8), 1.5e-6, 2e-6, 5e-6, 1e-4)) {
  e <- essai(-12 + s, "basse"); if (is.null(e)) { cat(s, "erreur\n"); next }
  estv1 <- isTRUE(e$accepte) && !is.na(e$bord_retenu) && isTRUE(e$kkt1)
  cat(sprintf("%-14.3e %-16.6e %-7s %-6s %-6s %-6s %-8s\n", s, e$gamma + 12, as.character(e$bord_retenu), e$kkt1, e$gb1, e$accepte, estv1))
  if (estv1) v1[[length(v1) + 1]] <- e
}
cat("\nNombre de cas V1 trouves (borne basse) :", length(v1), "\n")
if (length(v1)) for (e in v1) {
  ps <- par_starts(e$x, e$y); opt <- which(abs(ps[, "val"] - min(ps[, "val"], na.rm = TRUE)) < m$TOL_OPTIMUM)
  xbar <- mean(e$x)
  kk <- vapply(opt, function(i) m$usp_kkt_satisfaite(m$usp_condition_premier_ordre(ps[i, 1], ps[i, 2], e$x, e$y, xbar), ps[i, 2], volumes_constants = FALSE), logical(1))
  sig <- vapply(opt, function(i) m$usp_noyau(ps[i, 1], ps[i, 2], e$x, e$y, xbar)$sigma, numeric(1))
  cat(sprintf("cible+12 = %.3e : %d demarrages a l'optimum, %d sur la borne, %d KKT ; sigma retenu = %.10e ; sigma des demarrages KKT : min %.10e max %.10e ; ecart relatif max = %.3e\n",
      e$cible + 12, length(opt), sum(!is.na(vapply(opt, function(i) m$usp_gamma_bord(ps[i, 2]), character(1)))), sum(kk),
      e$sigma, min(sig[kk]), max(sig[kk]), max(abs(sig[kk] / e$sigma - 1))))
  r <- m$run_engine(xt = e$x, yt = e$y, methode = "premium", segment = 1, annexe = "II", nature_donnees = "brutes",
                    date_reference = "2026-12-31", T = 8, B = 99)
  cat("   run_engine ok =", r$ok, "; sigma_usp =", format(r$parametre_final$sigma_usp, digits = 12), "; sigma_estime_brut =", format(r$parametre_final$sigma_estime_brut, digits = 6), "\n")
}
# borne haute : gamma cible voisin de 3 (dispersion extreme)
cat("\nBorne haute :\n")
for (s in c(-1e-4, -2e-6, -1.2e-6, -1.05e-6, -1e-6, -9.5e-7, 0, 1e-3)) {
  y <- NULL; e <- tryCatch({
    # variance de ln(y/x) = ln(1 + e^{2 gamma}) a delta = 1 : on vise gamma par l'ecart-type des ratios log
    sdl <- sqrt(log1p(exp(2 * (3 + s)))); y <- x * 0.7 * exp(sdl * u0)
    fit <- m$usp_ajuster(x, y); list(g = fit$gamma, d = fit$delta, b = m$usp_gamma_bord(fit$gamma), k = fit$kkt_au_moins_un,
         gb = fit$gamma_bord_au_moins_un, ok = m$usp_valider_ajustement(fit, "premium")$ok, sig = fit$sigma) }, error = function(z) NULL)
  if (is.null(e)) { cat(s, "erreur\n"); next }
  cat(sprintf("cible-3 = %-10.3e gamma-3 = %-12.5e delta = %.4f bord = %-6s kkt>=1 = %-5s gb>=1 = %-5s accepte = %-5s sigma = %.4f\n", s, e$g - 3, e$d, as.character(e$b), e$k, e$gb, e$ok, e$sig))
}

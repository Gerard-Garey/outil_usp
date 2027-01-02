tz_avec <- function(nom, f, expr) {
  e <- environment(run_engine)
  o <- get(nom, envir = e, inherits = FALSE)
  environment(f) <- list2env(list(orig = o), parent = environment(f))
  on.exit(assign(nom, o, envir = e))
  assign(nom, f, envir = e)
  expr
}
# Rend les deux ajustements et bootstraps, et ok, vecteur de booleens nomme.
# garde : la comparaison porte sur quelque chose (13 statistiques du catalogue,
# B replications, valeurs finies, Alpha > 0) ; seam : substitution retablie.
tz_reduction <- function(tri, figes = NULL, B = 99L, seed = 20260831, tol = 1e-11) {
  e <- environment(run_engine); nom <- ".mw_simuler_triangle_etat"
  a <- mw_ajuster(tri); n_der <- a$I - a$J + 1L
  at <- mw_ajuster(tri[, seq_len(a$J), drop = FALSE])
  b <- mw_bootstrap(a, B = B, seed = seed, figes = figes)
  orig_etat <- get(nom, envir = e, inherits = FALSE)
  bt <- tz_avec(nom, function(aj, res_pool) {
    r <- orig(aj, res_pool)
    if (isTRUE(r$complet)) sample(res_pool, n_der, replace = TRUE)
    r
  }, mw_bootstrap(at, B = B, seed = seed))
  cles <- names(MW_CATALOGUE_MC); k <- setdiff(cles, "Alpha")
  nj <- a$I - 0:(a$J - 1L); nj <- nj[nj >= 3L]
  fact <- (sum(nj) - if (n_der >= 3L) n_der else 0) / sum(nj)
  pres <- function(x, y) length(x) > 0L && all(abs(x / (fact * y) - 1) <= tol)
  o <- unlist(b$stats_obs); ot <- unlist(bt$stats_obs)
  complet <- function(s) identical(dim(s), c(as.integer(B), 13L)) && identical(colnames(s), cles) &&
    all(is.finite(s))
  list(a = a, at = at, b = b, bt = bt,
       ok = c(garde = length(cles) == 13L && length(k) == 12L && complet(b$stats_boot) &&
                complet(bt$stats_boot) && identical(names(o), cles) && identical(names(ot), cles) &&
                all(is.finite(c(o, ot))) && all(b$stats_boot[, "Alpha"] > 0),
              seam = identical(get(nom, envir = e, inherits = FALSE), orig_etat),
              observe_12 = identical(o[k], ot[k]),
              repliques_12 = identical(b$stats_boot[, k], bt$stats_boot[, k]),
              Alpha_observe = pres(o[["Alpha"]], ot[["Alpha"]]),
              Alpha_repliques = pres(b$stats_boot[, "Alpha"], bt$stats_boot[, "Alpha"]),
              p_mc = identical(b$p_mc, bt$p_mc) && length(b$p_mc) == 13L &&
                all(is.finite(unlist(b$p_mc)))))
}

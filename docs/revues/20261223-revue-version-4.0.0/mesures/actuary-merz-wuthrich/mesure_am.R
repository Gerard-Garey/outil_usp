# Mesures courtes de la relecture AM (revue de version 4.0.0, etape 4). Hors depot.
# Lancer depuis la racine du depot : LC_ALL=C.UTF-8 Rscript <ce fichier>
source("R/charger_moteur.R")
m <- charger_moteur("R/engine.R", dans = NULL)
cat("md5 R/engine.R :", tools::md5sum("R/engine.R"), "\n")
cat("git HEAD :", system("git rev-parse --short HEAD", intern = TRUE), "\n")
B <- 999L; GRAINE <- 20260831L
lire <- function(f) { df <- utils::read.csv(file.path("tests", "donnees", f))
  x <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(x) <- "double"; unname(x) }
degenerer_derniere <- function(tri, delta = NULL) {
  aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J
  n <- I - J + 1
  if (is.null(delta)) delta <- rep(0, n)
  for (i in 0:(I - J)) tri[i + 1, J + 1] <- tri[i + 1, J] * aj$f[J] * (1 + delta[i + 1])
  tri
}
tri_trap <- lire("triangle_mw_trapeze.csv"); tri_mw <- lire("triangle_mw.csv")
T1 <- degenerer_derniere(tri_trap)          # 8 x 6, colonne J-1 = 4, 3 facteurs
T2 <- degenerer_derniere(tri_mw[, 1:5])     # 8 x 5, colonne J-1 = 3, 4 facteurs

## ---- Mesure A : reduction au trapeze prive de sa derniere colonne ----------
cat("\n==== MESURE A : trapeze a colonne J-1 exactement degeneree contre le meme trapeze prive de sa derniere colonne ====\n")
orig_sim <- get(".mw_simuler_triangle_etat", envir = m, inherits = FALSE)
mesure_A <- function(nom, tri) {
  aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J; n_der <- I - J + 1
  trt <- tri[, seq_len(J), drop = FALSE]     # derniere colonne retiree
  ajt <- m$mw_ajuster(trt)
  cat(sprintf("\n-- %s : I = %d, J = %d ; colonne J-1 degeneree : %s ; cas : %s ; regle = %.6g ; direct = %.6g ; tronque : J = %d\n",
              nom, I, J, m$.mw_colonne_degeneree(aj, J - 1L), m$.mw_cas_sigma_direct(aj),
              aj$sigma2[J], aj$sigma2_Jm1_direct, ajt$J))
  b1 <- m$mw_bootstrap(aj, B = B, seed = GRAINE)
  # Alignement du flux : le trapeze tronque tire, par triangle, un sample() de moins
  # (celui de la colonne retiree, de longueur n_der) ; on le consomme sans l'employer.
  enrobe <- function(aj, res_pool) {
    r <- orig_sim(aj, res_pool)
    if (isTRUE(r$complet)) invisible(sample(res_pool, n_der, replace = TRUE))
    r
  }
  assign(".mw_simuler_triangle_etat", enrobe, envir = m)
  b2 <- tryCatch(m$mw_bootstrap(ajt, B = B, seed = GRAINE),
                 finally = assign(".mw_simuler_triangle_etat", orig_sim, envir = m))
  stopifnot(identical(get(".mw_simuler_triangle_etat", envir = m, inherits = FALSE), orig_sim))
  cat("   triangles retires :", b1$cumuls_retires, b2$cumuls_retires, "; B effectif identiques :",
      identical(b1$B_effectif, b2$B_effectif), "\n")
  cles <- colnames(b1$stats_boot); autres <- setdiff(cles, "Alpha")
  sn <- sum(vapply(0:(J - 1), function(j) if (I - j >= 3) I - j else 0, numeric(1)))
  snp <- sn - if (n_der >= 3) n_der else 0
  rap <- snp / sn
  o1 <- unlist(b1$stats_obs)[cles]; o2 <- unlist(b2$stats_obs)[cles]
  cat(sprintf("   stats_obs, 12 autres cles : identical = %s ; ecart relatif max = %.3g\n",
              identical(o1[autres], o2[autres]), max(abs(o1[autres] - o2[autres]) / pmax(abs(o2[autres]), 1e-300), na.rm = TRUE)))
  cat(sprintf("   Alpha observee : %.10g (complet) ; %.10g (tronque) ; rapport = %.12f ; Sigma'n/Sigma n = %d/%d = %.12f\n",
              o1["Alpha"], o2["Alpha"], o1["Alpha"] / o2["Alpha"], snp, sn, rap))
  s1 <- b1$stats_boot; s2 <- b2$stats_boot
  ecarts <- vapply(autres, function(k) { d <- abs(s1[, k] - s2[, k]) / pmax(abs(s2[, k]), 1e-300)
    max(d, na.rm = TRUE) }, numeric(1))
  ident <- vapply(autres, function(k) identical(s1[, k], s2[, k]), logical(1))
  cat(sprintf("   stats_boot, 12 autres cles : colonnes identical() : %d sur 12 ; ecart relatif max sur les 999 replications : %.3g (cle %s)\n",
              sum(ident), max(ecarts), names(which.max(ecarts))))
  da <- abs(s1[, "Alpha"] - rap * s2[, "Alpha"]) / (rap * s2[, "Alpha"])
  cat(sprintf("   stats_boot, Alpha(complet) contre (Sigma'n/Sigma n) x Alpha(tronque) : ecart relatif max = %.3g\n", max(da)))
  p1 <- unlist(b1$p_mc)[cles]; p2 <- unlist(b2$p_mc)[cles]
  cat("   p_mc identiques sur les 13 cles :", isTRUE(all.equal(unname(p1), unname(p2), tolerance = 0)), "\n")
  print(round(rbind(complet = p1, tronque = p2), 3))
  sb1 <- b1$sigma_boot; sb2 <- b2$sigma_boot
  cat(sprintf("   sigma_boot (complet ; tronque) : mediane %.6f ; %.6f (attendu different : la MSEP du complet garde la regle sur la colonne J-1)\n",
              median(sb1), median(sb2)))
  invisible(NULL)
}
mesure_A("T1 (8 x 6)", T1)
mesure_A("T2 (8 x 5)", T2)

## ---- Mesure B : colonne J-1 degeneree sans etre exactement constante ---------
cat("\n==== MESURE B : colonne J-1 degeneree a la tolerance (estimateur direct non nul) : p d'Alpha avec et sans la colonne ====\n")
orig_alpha <- get("mw_famille_alpha", envir = m, inherits = FALSE)
mesure_B <- function(nom, tri) {
  aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J
  e <- m$.mw_ecart_facteurs(aj, J - 1L)
  cat(sprintf("\n-- %s : ecart relatif max a f = %.3g ; premier volet : %s ; predicat : %s ; cas : %s ; regle = %.6g ; direct = %.6g\n",
              nom, e$ecart, e$ecart <= 1e-12, m$.mw_colonne_degeneree(aj, J - 1L),
              m$.mw_cas_sigma_direct(aj), aj$sigma2[J], aj$sigma2_Jm1_direct))
  journal <- list()
  enrobe <- function(aj) {
    r <- orig_alpha(aj); d <- r$detail; jd <- aj$J - 1L
    hors <- d$j != jd
    journal[[length(journal) + 1L]] <<- c(A = r$stat,
      A_sans = sum(d$n[hors] * d$amplitude[hors]) / sum(d$n[hors]),
      amp_d = d$amplitude[d$j == jd], deg = as.numeric(m$.mw_colonne_degeneree(aj, jd)))
    r
  }
  assign("mw_famille_alpha", enrobe, envir = m)
  b <- tryCatch(m$mw_bootstrap(aj, B = B, seed = GRAINE),
                finally = assign("mw_famille_alpha", orig_alpha, envir = m))
  stopifnot(identical(get("mw_famille_alpha", envir = m, inherits = FALSE), orig_alpha))
  jo <- do.call(rbind, journal)
  cat("   appels journalises :", nrow(jo), "(attendu B + 1 =", B + 1L, ")\n")
  obs <- jo[1, ]; rp <- jo[-1, , drop = FALSE]
  stopifnot(isTRUE(all.equal(unname(obs["A"]), unname(unlist(b$stats_obs)["Alpha"]), tolerance = 0)),
            isTRUE(all.equal(unname(rp[, "A"]), unname(b$stats_boot[, "Alpha"]), tolerance = 0)))
  p_avec <- m$engine_p_mc(rp[, "A"], obs["A"], "haut"); p_sans <- m$engine_p_mc(rp[, "A_sans"], obs["A_sans"], "haut")
  pa <- if (is.list(p_avec)) p_avec$p else p_avec; ps <- if (is.list(p_sans)) p_sans$p else p_sans
  cat(sprintf("   colonne J-1 degeneree (predicat) dans %d replications sur %d\n", sum(rp[, "deg"] == 1), nrow(rp)))
  cat(sprintf("   amplitude de la colonne J-1 : observee %.3g ; replications : max %.3g, mediane %.3g\n",
              obs["amp_d"], max(rp[, "amp_d"]), median(rp[, "amp_d"])))
  cat(sprintf("   A observee = %.10g ; A sans la colonne = %.10g\n", obs["A"], obs["A_sans"]))
  cat(sprintf("   p MC d'Alpha (moteur) = %.4f ; p MC de A sans la colonne = %.4f ; p_mc du bootstrap = %.4f\n",
              pa, ps, unlist(b$p_mc)["Alpha"]))
  disc <- sum((rp[, "A"] >= obs["A"]) != (rp[, "A_sans"] >= obs["A_sans"]))
  cat("   replications discordantes (indicateur A* >= A_obs) :", disc, "\n")
  cat("   rangs de (obs, replications) identiques avec et sans la colonne :",
      identical(rank(jo[, "A"]), rank(jo[, "A_sans"])), "\n")
  dmin <- min(abs(rp[, "A_sans"] - obs["A_sans"]) / obs["A_sans"])
  cat(sprintf("   plus petit ecart relatif |A_sans* - A_sans_obs| / A_sans_obs = %.3g ; perturbation relative max de A par la colonne = %.3g\n",
              dmin, max(abs(jo[, "A"] / jo[, "A_sans"] - median(jo[, "A"] / jo[, "A_sans"])))))
  invisible(NULL)
}
mesure_B("T2 exact (delta = 0)", T2)
mesure_B("T2, premier volet (delta = +-0,5e-12)", degenerer_derniere(tri_mw[, 1:5], c(-5, 5, -5, 5) * 1e-13))
mesure_B("T2, second volet (delta = 0 ; 0,9 ; 1,8 ; 2,7 e-12)", degenerer_derniere(tri_mw[, 1:5], c(0, 0.9, 1.8, 2.7) * 1e-12))
mesure_B("T1, premier volet (delta = -0,9 ; 0 ; +0,9 e-12)", degenerer_derniere(tri_trap, c(-0.9, 0, 0.9) * 1e-12))

## ---- Mesure C : valeurs numeriques du .tex recalculees ------------------------
cat("\n==== MESURE C : valeurs du .tex recalculees ====\n")
puiss <- function(df, ncp, a) { q <- qt(1 - a / 2, df); 1 - pt(q, df, ncp) + pt(-q, df, ncp) }
cat(sprintf("mw:m1c, puissance Student bilateral, ncp = 3 : ddl 1 a 5 %% = %.3f ; ddl 1 a 10 %% = %.3f ; ddl 2 a 10 %% = %.3f (tex : 0,186 ; 0,361 ; 0,617)\n",
            puiss(1, 3, 0.05), puiss(1, 3, 0.10), puiss(2, 3, 0.10)))
mn <- vapply(c(7, 6, 5, 4, 3), function(n) uniroot(function(d) puiss(n - 2, d, 0.10) - 0.80, c(0.5, 50))$root, numeric(1))
cat("mw:m1id, multiplicateurs m_n (n = 7..3) :", sprintf("%.3f", mn), " (tex : 2,905 ; 3,040 ; 3,299 ; 3,979 ; 8,192)\n")
cat(sprintf("mw:m4gr, qt(1 - 0.002, 1) = %.2f (tex : 159) ; mw:m6sig, rapport des quantiles 95 %% / 5 %% du khi-deux(2) = %.1f (tex : 58)\n",
            qt(1 - 0.002, 1), qchisq(0.95, 2) / qchisq(0.05, 2)))
nk <- c(2, 3, 4, 4, 6, 5); ez <- nk / 2 - choose(nk - 1, floor((nk - 1) / 2)) * nk / 2^nk
vz <- nk * (nk - 1) / 4 - choose(nk - 1, floor((nk - 1) / 2)) * nk * (nk - 1) / 2^nk + ez - ez^2
cat(sprintf("mw:m3cal, E[Z] = %.4f ; Var[Z] = %.4f ; Z* = %.3f ; intervalle de Mack [%.2f ; %.2f] ; p_min = %.3g (tex : 7,375 ; 2,3047 ; -3,54 ; [4,34 ; 10,41] ; 3,81e-6)\n",
            sum(ez), sum(vz), (2 - sum(ez)) / sqrt(sum(vz)), sum(ez) - 2 * sqrt(sum(vz)), sum(ez) + 2 * sqrt(sum(vz)), prod(2^(1 - nk))))
ni <- c(6, 6, 5, 4, 3, 2, 1)
cat(sprintf("mw:m3acc, p_min = %.3g (tex : 8,29e-15) ; mw:m3cor, p_min = %.3g (tex : 1,61e-7) ; mw:m1b, p_min = %.3g (tex : 1,53e-9)\n",
            exp(lfactorial(7) + sum(lfactorial(ni)) - lfactorial(27)), 2 / prod(factorial(c(6, 5, 4, 3))), 16 / prod(factorial(c(7, 6, 5, 4)))))
cat("\nFIN\n")

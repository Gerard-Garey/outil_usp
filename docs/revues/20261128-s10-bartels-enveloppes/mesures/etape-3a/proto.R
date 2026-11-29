S <- "/tmp/claude-0/-home-user-outil-usp/317afa10-50e3-534e-8c05-c635c84add03/scratchpad"
source("R/charger_moteur.R")
A <- new.env(); charger_moteur(file.path(S, "engine_head.R"), A)
P <- new.env(); charger_moteur(file.path(S, "engine_proto.R"), P)
d2 <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv")
d1 <- utils::read.csv("tests/donnees/donnees_ln.csv")
set.seed(1); g0 <- .Random.seed
un <- function(E, d, B = 999) { f <- E$usp_ajuster(d$xt, d$yt); list(f = f, b = E$usp_bootstrap(f, B = B, seed = 20260831)) }
t0 <- proc.time()[["elapsed"]]
a2 <- un(A, d2); p2 <- un(P, d2)
cat("duree deux bootstraps J2 (s):", round(proc.time()[["elapsed"]] - t0, 1), "\n")
cat("etat du generateur de l'appelant inchange:", identical(g0, .Random.seed), "\n")
b <- p2$b
cat("J2 noms ajoutes:", setdiff(names(b), names(a2$b)), "| champs existants identical():",
    identical(b[names(a2$b)], a2$b), "| ordre des noms existants:", identical(names(b)[seq_along(a2$b)], names(a2$b)), "\n")
Z <- b$z_boot_regime; r <- b$p_mc_regime
cat("dim Zc:", dim(Z), " retenus:", r$retenus, " retenus_v1:", r$retenus_v1, " tirages:", r$tirages, " nrow stats_boot:", nrow(b$stats_boot), "\n")
cat("lignes toutes finies:", sum(apply(is.finite(Z), 1, all)), "\n")
int <- vapply(b$delta_boot, function(d) !P$usp_regime(d, d2$xt)$delta_au_bord, logical(1))
ret <- apply(is.finite(b$z_boot), 1, all)
cat("delta_boot aligne sur lignes retenues de z_boot:", length(b$delta_boot) == sum(ret), "\n")
zint <- b$z_boot[ret, , drop = FALSE][int, , drop = FALSE]
cat("lignes 1..a = z_boot des tirages V1 interieurs (b croissant):", identical(Z[seq_len(r$retenus_v1), , drop = FALSE], zint), "\n")
dw <- vapply(seq_len(nrow(Z)), function(i) P$stat_dw(Z[i, ]), 0)
rn <- vapply(seq_len(nrow(Z)), function(i) P$test_runs(Z[i, ])$stat, 0)
ad <- vapply(seq_len(nrow(Z)), function(i) P$stat_ad(Z[i, ]), 0)
cat("alignement DW:", identical(dw, unname(b$stats_boot[, "DW"])), " Runs:", identical(rn, unname(b$stats_boot[, "Runs"])),
    " AD:", identical(ad, unname(b$stats_boot[, "AD"])), "\n")
Zp <- Z; Zp[c(300, 700), ] <- Zp[c(700, 300), ]
dwp <- vapply(seq_len(nrow(Zp)), function(i) P$stat_dw(Zp[i, ]), 0)
cat("cas negatif (lignes 300 et 700 permutees) detecte par DW:", !identical(dwp, unname(b$stats_boot[, "DW"])), "\n")
# Enveloppes
T <- 8L; x <- d2$xt
qc <- P$engine_enveloppe_qq(Z, T); qi <- P$engine_enveloppe_qq(b$z_boot, T)
lg <- function(e) mean(e$bandes[, "sim_haut"] - e$bandes[, "sim_bas"])
cat(sprintf("QQ cond : B_eff %d k %d taux %.4f largeur sim %.3f extremes %.3f / %.3f\n", qc$info$B_eff, qc$info$k, qc$info$taux_global_simultane, lg(qc), min(qc$bandes[, "sim_bas"]), max(qc$bandes[, "sim_haut"])))
cat(sprintf("QQ incond: B_eff %d k %d taux %.4f largeur sim %.3f extremes %.3f / %.3f\n", qi$info$B_eff, qi$info$k, qi$info$taux_global_simultane, lg(qi), min(qi$bandes[, "sim_bas"]), max(qi$bandes[, "sim_haut"])))
sc <- P$engine_enveloppe_spread(Z, x); si <- P$engine_enveloppe_spread(b$z_boot, x)
cat(sprintf("Spread cond : B_eff %d k %d taux %.4f | incond : B_eff %d k %d taux %.4f | bandes identiques : %s\n", sc$B_eff, sc$k, sc$taux_global_simultane, si$B_eff, si$k, si$taux_global_simultane, identical(sc$bandes, si$bandes)))
cat("borne basse ponctuelle en x = 300 : cond", round(sc$bandes$bas[sc$bandes$x == 300], 3), " incond", round(si$bandes$bas[si$bandes$x == 300], 3), "\n")
# regime rare, par sous-matrices
for (n in c(0, 19, 20, 49, 50, 499, 500)) { e <- P$engine_enveloppe_qq(Z[seq_len(n), , drop = FALSE], T); s <- P$engine_enveloppe_spread(Z[seq_len(n), , drop = FALSE], x)
  cat(sprintf("n = %3d : QQ ponct %s sim %s motif [%s] | spread ponct %s sim %s\n", n, any(is.finite(e$bandes[, "bas"])), any(is.finite(e$bandes[, "sim_bas"])), e$info$motif, any(is.finite(s$bandes$bas)), any(is.finite(s$bandes$sim_bas)))) }
e0 <- P$engine_enveloppe_qq(NULL, T); cat("NULL : B_eff", e0$info$B_eff, "motif [", e0$info$motif, "]\n")
cat("memoire Zc:", format(object.size(Z), units = "Kb"), "\n")
# V1 (J1)
a1 <- un(A, d1); p1 <- un(P, d1)
cat("J1 (V1) champs existants identical():", identical(p1$b[names(a1$b)], a1$b), "| z_boot_regime NULL:", is.null(p1$b$z_boot_regime),
    "| nom present:", "z_boot_regime" %in% names(p1$b), "| longueur:", length(p1$b), "\n")
# B = 99 bout en bout
a99 <- un(A, d2, 99); p99 <- un(P, d2, 99)
cat("J2 B = 99 : identical existants:", identical(p99$b[names(a99$b)], a99$b), " dim Zc:", dim(p99$b$z_boot_regime), " retenus:", p99$b$p_mc_regime$retenus, " motif QQ:", P$engine_enveloppe_qq(p99$b$z_boot_regime, T)$info$motif, "\n")

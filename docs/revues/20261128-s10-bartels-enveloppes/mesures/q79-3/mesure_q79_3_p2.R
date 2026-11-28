###############################################################################
# Mesure exploratoire de la consultation Q-79-3 (actuary-approfondi, Fable) :
# rapport de von Neumann sur les rangs (Bartels 1982) applique aux residus de
# Mack, triangle 8 x 8. NON VERSIONNEE, hors moteur, hors batterie.
# Reference de rejet : ORACLE (loi nulle simulee sous le DGP vrai, N0
# triangles), et non le bootstrap de residus du moteur (pas de bootstrap
# imbrique). Moteur : R/engine.R du commit HEAD, extrait par git show.
# Usage : Rscript mesure_q79_3.R <depot> <engine_HEAD.R> <N0> <R> <coeurs>
###############################################################################
args <- commandArgs(trailingOnly = TRUE)
DEPOT <- args[1]; MOTEUR <- args[2]
N0 <- as.integer(args[3]); R <- as.integer(args[4]); COEURS <- as.integer(args[5])
source(file.path(DEPOT, "R", "charger_moteur.R"))
charger_moteur(fichier = MOTEUR)
tri0 <- local({
  df <- utils::read.csv(file.path(DEPOT, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m)
})
AJ0 <- mw_ajuster(tri0)
C0_P1 <- AJ0$tri[, 1]
C0_P2 <- mean(C0_P1) + 3.4 * (C0_P1 - mean(C0_P1))
aj_plan <- function(c0) { a <- AJ0; a$tri[, 1] <- c0; a }
AJP <- list(P1 = aj_plan(C0_P1), P2 = aj_plan(C0_P2))

# --- Generateurs (copies de tests/puissance_mw_t8.R, sauf gen_acc) -----------
# Forme commune : eps(aj, j, idx, etat) rend les erreurs standardisees de la
# colonne j ; mu et echelle selon le scenario.
gen <- function(aj, type = "H0", rho = 0, delta = 0, gamma = 0) {
  I <- aj$I; J <- aj$J
  tri <- matrix(NA_real_, I + 1, J + 1); tri[, 1] <- aj$tri[, 1]
  c_rho <- sqrt(1 - rho^2); eps <- rep(NA_real_, I + 1)
  for (j in 0:(J - 1)) {
    idx <- 0:(I - j - 1)
    sg <- sqrt(aj$sigma2[j + 1]); if (!is.finite(sg)) sg <- 0
    eta <- stats::rnorm(length(idx))
    e <- switch(type,
      AR  = if (j == 0L) eta else rho * eps[idx + 1] + c_rho * eta,   # persistance dans l'annee d'accident (#494)
      ACC = {                                                          # dependance entre annees d'accident voisines, meme colonne
        v <- eta; if (length(v) > 1) for (k in 2:length(v)) v[k] <- rho * v[k - 1] + c_rho * eta[k]; v },
      eta)
    eps[idx + 1] <- e
    Cij <- tri[idx + 1, j + 1]; Cb <- mean(Cij)
    mu <- delta * aj$f[j + 1] * Cb + (aj$f[j + 1] * (1 - delta) + gamma * (sg / sqrt(Cb)) * (idx - (I - j - 1) / 2)) * Cij
    nv <- mu + e * sg * sqrt(Cij)
    if (any(!is.finite(nv) | nv <= 0)) return(NULL)
    tri[idx + 1, j + 2] <- nv
  }
  tri
}
# Derive calendaire DCAL de #309 : increments x 1,05^max(0, i + k - 3), recumul.
dcal <- function(tri) {
  out <- tri
  for (i in 0:(nrow(tri) - 1)) {
    k <- 0:(ncol(tri) - 1 - i); C <- tri[i + 1, k + 1]; X <- c(C[1], diff(C))
    out[i + 1, k + 1] <- cumsum(X * 1.05^pmax(0, i + k - 3))
  }
  out
}
# Choc calendaire CAL7 de #309 : increments de la diagonale 7 x 1,10.
cal7 <- function(tri) {
  out <- tri
  for (i in 0:(nrow(tri) - 1)) {
    k <- 0:(ncol(tri) - 1 - i); C <- tri[i + 1, k + 1]; X <- c(C[1], diff(C))
    out[i + 1, k + 1] <- cumsum(X * ifelse(i + k == 7, 1.10, 1))
  }
  out
}

# --- Statistiques -------------------------------------------------------------
# Rapport de von Neumann sur les rangs (Bartels 1982) : RVN = somme (R_t -
# R_{t+1})^2 / somme (R_t - Rbar)^2, rangs moyens.
rvn <- function(x) { r <- rank(x); sum(diff(r)^2) / sum((r - mean(r))^2) }
SUB <- MW_CATALOGUE_MC[c("Calendrier", "CorrDev", "DW", "Runs", "HomogF", "KruskalAcc")]
p2 <- function(sim, obs) min(1, 2 * min((1 + sum(sim <= obs)) / (length(sim) + 1), (1 + sum(sim >= obs)) / (length(sim) + 1)))
stats_tri <- function(tri, perm = 0L) {
  if (is.null(tri)) return(NULL)
  aj <- tryCatch(mw_ajuster(tri), error = function(e) NULL); if (is.null(aj)) return(NULL)
  e <- .mw_contexte_mc(aj); res <- e$res; r <- e$r
  if (length(r) < 10) return(NULL)
  o_acc <- order(res$i, res$j); o_cal <- order(res$calendrier, res$i)
  v <- c(.mc_evaluer(SUB, e),
         RVN = rvn(r), RVNacc = rvn(r[o_acc]), RVNcal = rvn(r[o_cal]),
         DWacc = stat_dw(r[o_acc]), DWcal = stat_dw(r[o_cal]), n = length(r),
         # correlation de rang voisin (i, j) / (i+1, j) : signe de la dependance intra-colonne
         permT = NA_real_, permC = NA_real_, permT_bas = NA_real_, permT_haut = NA_real_)
  if (perm > 0L) {
    # Loi de permutation TOTALE (echangeabilite des n residus) et loi de
    # permutation INTRA-COLONNE (echangeabilite dans chaque colonne), par
    # tirage de `perm` permutations ; statistique RVN dans l'ordre du moteur.
    rk <- rank(r); den <- sum((rk - mean(rk))^2); n <- length(rk)
    simT <- vapply(seq_len(perm), function(b) sum(diff(rk[sample.int(n)])^2), 1) / den
    blocs <- split(seq_len(n), res$j)
    simC <- vapply(seq_len(perm), function(b) {
      x <- rk; for (bl in blocs) if (length(bl) > 1) x[bl] <- rk[bl[sample.int(length(bl))]]
      sum(diff(x)^2) }, 1) / den
    v[["permT"]] <- p2(simT, v[["RVN"]]); v[["permC"]] <- p2(simC, v[["RVN"]])
    v[["permT_bas"]] <- (1 + sum(simT <= v[["RVN"]])) / (perm + 1)
    v[["permT_haut"]] <- (1 + sum(simT >= v[["RVN"]])) / (perm + 1)
  }
  v
}
CELL <- list(
  "P1.H0"    = list(plan = "P1", f = function(a) gen(a)),
  "P1.ACC03" = list(plan = "P1", f = function(a) gen(a, "ACC", rho = 0.3)),
  "P1.ACC05" = list(plan = "P1", f = function(a) gen(a, "ACC", rho = 0.5)),
  "P1.ACCm05"= list(plan = "P1", f = function(a) gen(a, "ACC", rho = -0.5)),
  "P1.AR05"  = list(plan = "P1", f = function(a) gen(a, "AR", rho = 0.5)),
  "P1.DFI"   = list(plan = "P1", f = function(a) gen(a, gamma = 0.2)),
  "P1.DCAL"  = list(plan = "P1", f = function(a) { t <- gen(a); if (is.null(t)) NULL else dcal(t) }),
  "P1.CAL7"  = list(plan = "P1", f = function(a) { t <- gen(a); if (is.null(t)) NULL else cal7(t) }),
  "P1.CST20" = list(plan = "P1", f = function(a) gen(a, delta = 0.2)),
  "P2.H0"    = list(plan = "P2", f = function(a) gen(a)),
  "P2.ACC05" = list(plan = "P2", f = function(a) gen(a, "ACC", rho = 0.5)),
  "P2.AR05"  = list(plan = "P2", f = function(a) gen(a, "AR", rho = 0.5)),
  "P2.DFI"   = list(plan = "P2", f = function(a) gen(a, gamma = 0.2)),
  "P2.CST20" = list(plan = "P2", f = function(a) gen(a, delta = 0.2)))
CELL <- CELL[c("P2.ACC05", "P2.AR05", "P2.DFI", "P2.CST20")]   # reprise : cellules non calculees par la premiere execution (arretee a la limite de duree)
# Graines : oracle 79300000 + 100000 p + k ; cellules 79600000 + b (memes b
# pour toutes les cellules d'un plan : nombres aleatoires communs) ;
# permutations 79800000 + b. Tirages sous engine_sous_graine().
lot <- function(f, a, graines, perm = 0L)
  do.call(rbind, parallel::mclapply(graines, function(g) {
    v <- engine_sous_graine(g, stats_tri(f(a)))
    if (is.null(v)) return(NULL)
    if (perm > 0L) v <- engine_sous_graine(79800000L + g %% 100000L, { set <- engine_sous_graine(g, f(a)); stats_tri(set, perm) })
    v }, mc.cores = COEURS))
t0 <- Sys.time()
ORA <- list(P1 = NULL, P2 = lot(function(a) gen(a), AJP$P2, 79400000L + seq_len(N0)))
cat(sprintf("oracle P2 (reprise, memes graines) : %d triangles admis sur %d ; moyenne de RVN %.4f, de DW %.4f\n", nrow(ORA$P2), N0, mean(ORA$P2[, "RVN"]), mean(ORA$P2[, "DW"])))
QUEUE <- c(Calendrier = "bas", CorrDev = "deux", DW = "deux", Runs = "deux", HomogF = "haut", KruskalAcc = "haut",
           RVN = "deux", RVNacc = "deux", RVNcal = "deux", DWacc = "deux", DWcal = "deux")
p_oracle <- function(sim, obs, q) {
  N <- length(sim); bas <- (1 + findInterval(obs, sort(sim))) / (N + 1)        # P(sim <= obs)
  haut <- (1 + N - findInterval(obs, sort(sim), left.open = TRUE)) / (N + 1)   # P(sim >= obs)
  switch(q, bas = bas, haut = haut, deux = pmin(1, 2 * pmin(bas, haut)))
}
RES <- list(); PV <- list()
for (nm in names(CELL)) {
  cel <- CELL[[nm]]; h0 <- grepl("H0$", nm)
  S <- lot(cel$f, AJP[[cel$plan]], 79600000L + seq_len(R), perm = if (h0) 999L else 0L)
  P <- sapply(names(QUEUE), function(s) p_oracle(ORA[[cel$plan]][, s], S[, s], QUEUE[[s]]))
  PV[[nm]] <- cbind(P, permT = S[, "permT"], permC = S[, "permC"], permT_bas = S[, "permT_bas"], permT_haut = S[, "permT_haut"])
  # cote du rejet bilateral de RVN et DW : part des rejets a 0,10 du cote bas (autocorrelation positive)
  RES[[nm]] <- rbind(n = nrow(S), a10 = colMeans(P < 0.10), a05 = colMeans(P < 0.05))
  cat(sprintf("\n== %s (n = %d ; %.0f s) : taux de rejet oracle a 0,10 puis 0,05\n", nm, nrow(S), as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  print(round(rbind(a10 = colMeans(P < 0.10), a05 = colMeans(P < 0.05)), 3))
  cat(sprintf("   RVN : moyenne %.3f (oracle H0 %.3f) ; part des rejets de RVN a 0,10 du cote bas : %.3f ; Spearman p(RVN), p(DW) : %.3f ; RVN rejette et DW non (0,10) : %.3f ; DW rejette et RVN non : %.3f\n",
              mean(S[, "RVN"]), mean(ORA[[cel$plan]][, "RVN"]),
              mean(S[P[, "RVN"] < 0.10, "RVN"] < stats::median(ORA[[cel$plan]][, "RVN"])),
              stats::cor(P[, "RVN"], P[, "DW"], method = "spearman"),
              mean(P[, "RVN"] < 0.10 & !(P[, "DW"] < 0.10)), mean(P[, "DW"] < 0.10 & !(P[, "RVN"] < 0.10))))
  if (h0) {
    cat(sprintf("   NIVEAU des lois de permutation de RVN (999 permutations, bilateral) : totale 0,10 : %.4f ; 0,05 : %.4f | intra-colonne 0,10 : %.4f ; 0,05 : %.4f\n",
                mean(S[, "permT"] < 0.10), mean(S[, "permT"] < 0.05), mean(S[, "permC"] < 0.10), mean(S[, "permC"] < 0.05)))
    cat(sprintf("   permutation totale, unilateral a 0,05 : cote bas (autocorr. positive) %.4f ; cote haut (alternance) %.4f\n",
                mean(S[, "permT_bas"] < 0.05), mean(S[, "permT_haut"] < 0.05)))
    cat(sprintf("   valeurs distinctes de RVN dans l'oracle : %d sur %d ; de Runs : %d ; moyenne de RVN %.4f, de DW %.4f\n",
                length(unique(ORA[[cel$plan]][, "RVN"])), nrow(ORA[[cel$plan]]), length(unique(ORA[[cel$plan]][, "Runs"])),
                mean(ORA[[cel$plan]][, "RVN"]), mean(ORA[[cel$plan]][, "DW"])))
  }
}
saveRDS(list(RES = RES, PV = PV, args = args, moteur_md5 = unname(tools::md5sum(MOTEUR))), file.path(dirname(MOTEUR), "mesure_q79_3_p2.rds"))
cat(sprintf("\nfin : %.0f s ; R %s ; moteur md5 %s\n", as.numeric(difftime(Sys.time(), t0, units = "secs")), R.version.string, unname(tools::md5sum(MOTEUR))))

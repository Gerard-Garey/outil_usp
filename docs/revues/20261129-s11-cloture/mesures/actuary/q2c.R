# Q2(c) : oracle elargi, DW en ordre calendaire contre le test calendaire de
# Mack, chocs de 10 % sur les diagonales k = 3 a 7 (CAL7 = cas du Fable) et
# ordre intra-diagonale inverse. Reprend les generateurs de mesure_q79_3.R
# (plan P1, triangle_mw.csv). Oracle : loi nulle simulee sous le DGP vrai.
args <- commandArgs(TRUE); N0 <- as.integer(args[1]); R <- as.integer(args[2]); COEURS <- as.integer(args[3])
source("R/charger_moteur.R"); charger_moteur()
tri0 <- local({ df <- utils::read.csv("tests/donnees/triangle_mw.csv")
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m) })
AJ <- mw_ajuster(tri0)
gen <- function(aj) {
  I <- aj$I; J <- aj$J; tri <- matrix(NA_real_, I + 1, J + 1); tri[, 1] <- aj$tri[, 1]
  for (j in 0:(J - 1)) { idx <- 0:(I - j - 1); sg <- sqrt(aj$sigma2[j + 1]); if (!is.finite(sg)) sg <- 0
    Cij <- tri[idx + 1, j + 1]; nv <- aj$f[j + 1] * Cij + stats::rnorm(length(idx)) * sg * sqrt(Cij)
    if (any(!is.finite(nv) | nv <= 0)) return(NULL); tri[idx + 1, j + 2] <- nv }
  tri }
calk <- function(kk, fac = 1.10) function(tri) { out <- tri
  for (i in 0:(nrow(tri) - 1)) { k <- 0:(ncol(tri) - 1 - i); C <- tri[i + 1, k + 1]; X <- c(C[1], diff(C))
    out[i + 1, k + 1] <- cumsum(X * ifelse(i + k == kk, fac, 1)) }
  out }
SUB <- MW_CATALOGUE_MC[c("Calendrier", "DW", "KruskalAcc")]
stats_tri <- function(tri) {
  if (is.null(tri)) return(NULL)
  aj <- tryCatch(mw_ajuster(tri), error = function(e) NULL); if (is.null(aj)) return(NULL)
  e <- .mw_contexte_mc(aj); res <- e$res; r <- e$r
  o1 <- order(res$calendrier, res$i); o2 <- order(res$calendrier, -res$i)
  kw <- tryCatch(stats::kruskal.test(r, factor(res$calendrier))$statistic, error = function(e) NA_real_)
  c(.mc_evaluer(SUB, e), DWcal = stat_dw(r[o1]), DWcal_inv = stat_dw(r[o2]), KWcal = unname(kw))
}
lot <- function(f, graines) do.call(rbind, parallel::mclapply(graines, function(g)
  engine_sous_graine(g, stats_tri(f())), mc.cores = COEURS))
QUEUE <- c(Calendrier = "bas", DW = "deux", KruskalAcc = "haut", DWcal = "deux", DWcal_inv = "deux", KWcal = "haut")
p_or <- function(sim, obs, q) { N <- length(sim); s <- sort(sim)
  bas <- (1 + findInterval(obs, s)) / (N + 1); haut <- (1 + N - findInterval(obs, s, left.open = TRUE)) / (N + 1)
  switch(q, bas = bas, haut = haut, deux = pmin(1, 2 * pmin(bas, haut))) }
t0 <- Sys.time()
ORA <- lot(function() gen(AJ), 48100000L + seq_len(N0))
cat("oracle :", nrow(ORA), "triangles ;", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), "s\n")
CELL <- c(list(H0 = function() gen(AJ)),
          setNames(lapply(3:7, function(k) { fk <- calk(k); function() { t <- gen(AJ); if (is.null(t)) NULL else fk(t) } }),
                   paste0("CAL", 3:7)))
for (nm in names(CELL)) {
  S <- lot(CELL[[nm]], 48200000L + seq_len(R))
  P <- sapply(names(QUEUE), function(s) p_or(ORA[, s], S[, s], QUEUE[[s]]))
  cat(sprintf("== %s (n = %d)\n", nm, nrow(S))); print(round(rbind(a10 = colMeans(P < 0.10), a05 = colMeans(P < 0.05)), 3))
}
cat("duree", round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), "s\n")

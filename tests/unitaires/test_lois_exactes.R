###############################################################################
#  tests/unitaires/test_lois_exactes.R  --  LOIS EXACTES SOUS H0
#
#  Mann-Kendall (loi mahonienne), suites de Wald-Wolfowitz (Swed-Eisenhart),
#  Durbin-Watson (Imhof), moments de Z du test calendaire de Mack, loi nulle
#  simulee de Shapiro-Wilk.
#  References : enumeration exhaustive sur petit n, fonctions de stats::
#  (cor.test, pf, dbinom), valeurs de lmtest::dwtest ecrites en dur (voir
#  generer_valeurs_externes.R), simulation a graine fixe.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_lois_exactes.R")

# Toutes les permutations de 1..n (une par ligne), R base.
permutations <- function(n) {
  if (n == 1) return(matrix(1L, 1, 1))
  p <- permutations(n - 1)
  do.call(rbind, lapply(seq_len(n), function(k) cbind(k, ifelse(p >= k, p + 1L, p))))
}
# S de Kendall de chaque ligne d'une matrice (serie chronologique en ligne).
S_kendall <- function(M) {
  n <- ncol(M); S <- numeric(nrow(M))
  for (i in 1:(n - 1)) for (j in (i + 1):n) S <- S + sign(M[, j] - M[, i])
  S
}

z1 <- c(0.52, -1.31, 0.87, 1.64, -0.23, -0.95, 0.31, -0.48)
z2 <- c(1.2, 1.5, 0.9, 0.4, -0.3, -0.8, -1.1, -1.6)
z3 <- c(1, -1, 1.2, -0.8, 0.9, -1.1, 1.05, -0.9)

## --- Mann-Kendall -----------------------------------------------------------
for (n in 2:12) {
  d <- .mk_loi_exacte(n)
  verifier(sprintf("MK n=%d : loi exacte de S de masse 1 et symetrique", n),
           isTRUE(proche(sum(d$prob), 1, abs = 1e-14)) &&
           isTRUE(proche(d$prob, rev(d$prob), abs = 1e-15)) &&
           isTRUE(proche(d$S, -rev(d$S))))
}
# Enumeration exhaustive des n! permutations (n <= 7).
for (n in 3:7) {
  P <- permutations(n); S <- S_kendall(P)
  d <- .mk_loi_exacte(n)
  freq <- vapply(d$S, function(s) mean(S == s), numeric(1))
  verifier(sprintf("MK n=%d : loi mahonienne = enumeration des %d permutations", n, nrow(P)),
           proche(d$prob, freq, abs = 1e-14))
}
# Nombre de permutations de 4 elements a k inversions : 1 3 5 6 5 3 1
# (nombres de Mahon, OEIS A008302, ligne n = 4).
verifier("MK n=4 : effectifs mahoniens 1 3 5 6 5 3 1",
         proche(.mk_loi_exacte(4)$prob * 24, c(1, 3, 5, 6, 5, 3, 1), abs = 1e-12))
# Serie strictement croissante : seule l'identite atteint S = n(n-1)/2, et son
# symetrique S = -n(n-1)/2 : p = 2 / n!.
verifier("MK n=5 serie croissante : p exacte = 2/120",
         proche(mk_p_exacte(c(1, 2, 4, 7, 11)), 2 / 120, rel = 1e-12))
# p exacte = P(|S| >= |S_obs|) par enumeration, pour quelques series n = 7.
set.seed(101)
P7 <- permutations(7); S7 <- S_kendall(P7)
for (k in 1:4) {
  v <- stats::rnorm(7); Sobs <- S_kendall(matrix(v, 1))
  verifier(sprintf("MK n=7 serie %d : p exacte = enumeration", k),
           proche(mk_p_exacte(v), mean(abs(S7) >= abs(Sobs)), abs = 1e-12))
}
# Equivalence avec stats::cor.test(method = "kendall", exact = TRUE) : la loi
# de S etant symetrique, 2 min(P(S <= s), P(S >= s)) = P(|S| >= |s|).
set.seed(102)
for (n in c(5, 8, 10, 12, 13, 15, 20, 30, 49)) {
  v <- stats::rnorm(n)
  verifier(sprintf("MK n=%d : p exacte = cor.test(kendall, exact = TRUE)", n),
           proche(mk_p_exacte(v),
                  stats::cor.test(seq_len(n), v, method = "kendall", exact = TRUE)$p.value,
                  rel = 1e-10))
}
verifier("MK : p exacte invariante par transformation croissante et par symetrie",
         isTRUE(proche(mk_p_exacte(exp(z1)), mk_p_exacte(z1))) &&
         isTRUE(proche(mk_p_exacte(3 + 2 * z1), mk_p_exacte(z1))) &&
         isTRUE(proche(mk_p_exacte(-z1), mk_p_exacte(z1))) &&
         isTRUE(proche(mk_p_exacte(rev(z1)), mk_p_exacte(z1))))
# Domaine porte de 12 a 49 (#714). Valeurs ecrites en dur : P(|S| >= s) en
# arithmetique entiere exacte (Fraction de Python 3, produit des memes
# polynomes, verifie contre n!), aux deux valeurs de S qui encadrent 0,05 et
# a S maximal (2/n!). serie714() : permutation de 1..n au S voulu.
serie714 <- function(n, S) {
  inv <- (n * (n - 1) / 2 - S) / 2; L <- integer(n)
  for (i in n:1) { L[i] <- min(inv, i - 1); inv <- inv - L[i] }
  v <- integer(0)
  for (i in seq_len(n)) v <- append(v, i, after = length(v) - L[i])
  as.numeric(v)
}
P714 <- list(                       # n = c(S, p, S - 2, p)
  "8"  = c(18, 0.03115079365079365, 16, 0.06101190476190476),
  "12" = c(30, 0.04473689858238469, 28, 0.06286914699241088),
  "13" = c(34, 0.04218179261582039, 32, 0.05725682817696707),
  "15" = c(41, 0.04629247541540862, 39, 0.058995845051235264),
  "20" = c(62, 0.04676893674989459, 60, 0.05475354574726313),
  "30" = c(111, 0.04907734410780932, 109, 0.053446654046814514),
  "49" = c(230, 0.04800512194141143, 228, 0.05001883305753047))
for (k in names(P714))
  verifier(sprintf("#714 MK n = %s : p exacte egale aux valeurs en dur, a 2/n! a S maximal, et a cor.test(kendall, exact = TRUE), S des deux signes", k),
           {
             n <- as.integer(k); a <- P714[[k]]
             all(vapply(c(1, 3), function(i) {
               v <- serie714(n, a[i])
               ct <- stats::cor.test(seq_len(n), v, method = "kendall", exact = TRUE)$p.value
               test_mann_kendall(v)$S == a[i] && test_mann_kendall(rev(v))$S == -a[i] &&
                 isTRUE(proche(mk_p_exacte(v), a[i + 1], rel = 1e-12)) &&
                 identical(mk_p_exacte(rev(v)), mk_p_exacte(v)) &&
                 isTRUE(proche(mk_p_exacte(v), ct, rel = 1e-8))
             }, NA)) && isTRUE(proche(mk_p_exacte(seq_len(n) + 0), 2 / factorial(n), rel = 1e-12))
           })
# A n = 49, les effectifs atteignent 4,2e60 (au-dela de 2^53) : masse,
# symetrie et positivite tiennent a l'arrondi pres.
verifier("#714 MK n = 49 : loi de masse 1, symetrique, strictement positive, support -1176 a 1176 par pas de 2",
         {
           d <- .mk_loi_exacte(49)
           identical(d$S, seq(1176, -1176, by = -2)) && all(d$prob > 0) &&
             isTRUE(proche(sum(d$prob), 1, rel = 1e-14)) && isTRUE(proche(d$prob, rev(d$prob), rel = 1e-13))
         })
verifier("MK : p exacte NA avec ex aequo et au-dela de T_MAX_LOI_MK = 49 (#714) ; loi non calculee a 50 ni a 200",
         identical(T_MAX_LOI_MK, 49L) && is.na(mk_p_exacte(c(1, 2, 2, 3, 4))) &&
           is.finite(mk_p_exacte(1:49 + 0.5)) && is.na(mk_p_exacte(1:50 + 0.5)) &&
           is.null(.mk_loi_exacte(50)) && is.null(.mk_loi_exacte(200)))
verifier("MK : statistique asymptotique = cor.test(kendall, exact = FALSE, continuity = TRUE)",
         proche(test_mann_kendall(z1)$stat,
                stats::cor.test(seq_along(z1), z1, method = "kendall",
                                exact = FALSE, continuity = TRUE)$statistic, rel = 1e-10))
v_ea <- c(3, 1, 2, 2, 5, 4, 4, 6)
verifier("MK : variance corrigee des ex aequo = cor.test(kendall)",
         proche(test_mann_kendall(v_ea)$stat,
                suppressWarnings(stats::cor.test(seq_along(v_ea), v_ea, method = "kendall",
                                                 exact = FALSE, continuity = TRUE)$statistic),
                rel = 1e-10))

## --- Suites de Wald-Wolfowitz ------------------------------------------------
# Enumeration des choose(n, n1) arrangements de n1 signes + et n2 signes -.
runs_enum <- function(n1, n2) {
  n <- n1 + n2
  pos <- utils::combn(n, n1)
  apply(pos, 2, function(p) { s <- rep(-1, n); s[p] <- 1; 1 + sum(diff(s) != 0) })
}
for (cas in list(c(1, 1), c(2, 3), c(4, 4), c(3, 5), c(5, 4), c(6, 6))) {
  n1 <- cas[1]; n2 <- cas[2]; n <- n1 + n2
  d <- .runs_dens(n1, n2); R <- runs_enum(n1, n2)
  freq <- vapply(d$R, function(r) mean(R == r), numeric(1))
  verifier(sprintf("Suites n1=%d n2=%d : loi de Swed-Eisenhart = enumeration", n1, n2),
           proche(d$prob, freq, abs = 1e-14))
  # Moments de Wald & Wolfowitz (1940) : E = 1 + 2 n1 n2 / n,
  # V = 2 n1 n2 (2 n1 n2 - n) / (n^2 (n - 1)).
  if (n > 2) verifier(sprintf("Suites n1=%d n2=%d : moments de Wald-Wolfowitz", n1, n2),
           isTRUE(proche(sum(d$R * d$prob), 1 + 2 * n1 * n2 / n, rel = 1e-12)) &&
           isTRUE(proche(sum(d$R^2 * d$prob) - sum(d$R * d$prob)^2,
                         2 * n1 * n2 * (2 * n1 * n2 - n) / (n^2 * (n - 1)), rel = 1e-10)))
}
# p exacte bilaterale par enumeration directe, convention du DOUBLEMENT
# (issue #29, decision M8 ; Gibbons & Pratt, 1975, Amer. Statist. 29, 20-25) :
# 2 min(P(R <= R_obs), P(R >= R_obs)) bornee a 1, celle du bootstrap
# (queue = "deux"). Les frequences sont comptees sur les choose(n, n1)
# arrangements, sans passer par .runs_dens().
runs_p_enum <- function(z) {
  s <- sign(z - stats::median(z)); s <- s[s != 0]
  n1 <- sum(s > 0); n2 <- sum(s < 0); Robs <- 1 + sum(diff(s) != 0)
  R <- runs_enum(n1, n2)
  min(1, 2 * min(mean(R <= Robs), mean(R >= Robs)))
}
for (k in 1:3) {
  z <- list(z1, z2, z3)[[k]]
  verifier(sprintf("Suites : p exacte = enumeration (serie %d)", k),
           proche(runs_p_exacte(z), runs_p_enum(z), abs = 1e-12))
}
set.seed(103)
z7 <- stats::rnorm(7)     # n impair : la valeur egale a la mediane est ecartee
verifier("Suites n impair : p exacte = enumeration (mediane ecartee)",
         proche(runs_p_exacte(z7), runs_p_enum(z7), abs = 1e-12))
# n1 = n2 = 4 : P(R = 2) = P(R = 8) = 2 / C(8, 4) = 2/70. En doublement,
# p = 2 P(R <= 2) = 2 P(R >= 8) = 4/70 (valeur identique en vraisemblance
# minimale : cette assertion ne discrimine pas les deux conventions).
verifier("Suites : z2 (R = 2) et z3 (R = 8) ont la p minimale 4/70",
         isTRUE(proche(runs_p_exacte(z2), 4 / 70, rel = 1e-12)) &&
         isTRUE(proche(runs_p_exacte(z3), 4 / 70, rel = 1e-12)))
# Convention du doublement (issue #29, M8), valeurs ecrites en dur a partir de
# 70 P(R = 2..8) = (2, 6, 18, 18, 18, 6, 2) : z1 a R = 6 (signes + - + + - - + -),
# p = 2 P(R >= 6) = 2 x 26/70 = 52/70 = 0,743 ; la vraisemblance minimale
# donnerait 1 (R = 4, 5, 6 equiprobables). Assertion discriminante.
verifier("Suites (#29) : doublement, z1 (R = 6) -> p = 52/70, et non 1 (vraisemblance minimale)",
         identical(test_runs(z1)$runs, 6) &&
         isTRUE(proche(runs_p_exacte(z1), 52 / 70, rel = 1e-12)))
# Valeurs atteignables a T = 8 (n1 = n2 = 4) : sur les 70 arrangements des
# signes, la p exacte ne prend que 4 valeurs, 1 (R = 5), 52/70 = 0,743
# (R = 4, 6), 16/70 = 0,229 (R = 3, 7), 4/70 = 0,057 (R = 2, 8).
verifier("Suites (#29) : T = 8, valeurs atteignables {1 ; 0,743 ; 0,229 ; 0,057}",
         {
           pos <- utils::combn(8, 4)
           pv <- apply(pos, 2, function(p) { s <- rep(-1, 8); s[p] <- 1; runs_p_exacte(s) })
           vals <- sort(unique(round(pv, 12)), decreasing = TRUE)
           isTRUE(proche(vals, c(1, 52 / 70, 16 / 70, 4 / 70), abs = 1e-12)) &&
           isTRUE(all.equal(round(vals, 3), c(1, 0.743, 0.229, 0.057)))
         })
# T = 5 (n1 = n2 = 2 apres ecart de la valeur mediane) : R uniforme sur
# {2, 3, 4} ; en doublement p = 2/3 pour R = 2 ou 4, 1 pour R = 3 (la
# vraisemblance minimale donnerait 1 quel que soit R).
verifier("Suites (#29) : T = 5, p exacte = 2/3 (R = 2, 4) ou 1 (R = 3), ensemble {0,667 ; 1}",
         {
           s5 <- list(c(-2, -1, 0, 1, 2), c(2, 1, 0, -1, -2),       # R = 2
                      c(1, -1, 0, -2, 2), c(-1, 1, 0, 2, -2),       # R = 3
                      c(1, -1, 0, 2, -2), c(-1, 1, 0, -2, 2))       # R = 4
           R5 <- vapply(s5, function(v) test_runs(v)$runs, numeric(1))
           p5 <- vapply(s5, runs_p_exacte, numeric(1))
           identical(R5, c(2, 2, 3, 3, 4, 4)) &&
           isTRUE(proche(p5, c(2, 2, 3, 3, 2, 2) / 3, abs = 1e-12)) &&
           isTRUE(proche(p5, vapply(s5, runs_p_enum, numeric(1)), abs = 1e-12)) &&
           isTRUE(all.equal(sort(unique(round(p5, 3))), c(0.667, 1)))
         })
verifier("Suites : p exacte invariante par transformation croissante",
         proche(runs_p_exacte(exp(z1)), runs_p_exacte(z1)))
verifier("Suites : NA si un seul cote de la mediane est represente",
         is.na(runs_p_exacte(c(1, 1, 1, 1, 2))))
# Statistique asymptotique : Z = (R - E) / sqrt(V), E et V calcules ici par
# enumeration (et non par la formule utilisee par le moteur).
verifier("Suites : Z asymptotique = (R - E) / sqrt(V), moments par enumeration",
         {
           s <- sign(z1 - stats::median(z1)); R <- runs_enum(4, 4)
           Robs <- 1 + sum(diff(s) != 0)
           isTRUE(proche(test_runs(z1)$stat, (Robs - mean(R)) / sqrt(mean(R^2) - mean(R)^2),
                         rel = 1e-10))
         })
# Signe de Z : une serie regroupee (4 valeurs sous la mediane puis 4 au-dessus,
# R = 2 < E = 5) a trop peu de suites, donc Z < 0 ; une serie alternee (R = 8)
# en a trop, donc Z > 0. Assertion independante de la convention bilaterale
# de runs_p_exacte() (seule la statistique Z est lue).
verifier("Suites : Z < 0 pour une serie regroupee (R = 2), Z > 0 pour une serie alternee (R = 8)",
         {
           rg <- test_runs(c(-1, -1, -1, -1, 1, 1, 1, 1))
           al <- test_runs(c(-1, 1, -1, 1, -1, 1, -1, 1))
           identical(rg$runs, 2) && rg$stat < 0 && identical(al$runs, 8) && al$stat > 0
         })
# T = 5 : test_runs() et runs_p_exacte() ecartent la valeur egale a la mediane
# (s[s != 0]), d'ou n1 = n2 = 2. Les 6 arrangements de ++-- donnent
# R = 2 (++--, --++), R = 3 (+--+, -++-), R = 4 (+-+-, -+-+) : loi uniforme
# sur {2, 3, 4}, verifiee par l'enumeration et par la valeur 1/3 ecrite en dur.
verifier("Suites T = 5 (n1 = n2 = 2) : .runs_dens(2, 2) uniforme sur {2, 3, 4}",
         {
           d22 <- .runs_dens(2, 2); R22 <- runs_enum(2, 2)
           isTRUE(all.equal(d22$R, 2:4)) &&
           isTRUE(proche(d22$prob, rep(1 / 3, 3), abs = 1e-14)) &&
           isTRUE(proche(d22$prob, as.numeric(table(factor(R22, levels = 2:4))) / 6,
                         abs = 1e-14))
         })
# Dichotomie a T = 5 : 1:5 -> mediane 3 ecartee, signes --++, R = 2 ; Z calcule
# avec n1 = n2 = 2 (E = 3, V = 2/3), et non avec n = 5.
verifier("Suites T = 5 : mediane ecartee, Z = (2 - 3) / sqrt(2/3)",
         identical(test_runs(1:5)$runs, 2) &&
         isTRUE(proche(test_runs(1:5)$stat, -1 / sqrt(2 / 3), rel = 1e-12)))
# Coherence loi simulee / loi exacte. Sous H0 (8 tirages i.i.d. continus), les
# 70 arrangements des signes par rapport a la mediane sont equiprobables, donc
# le R compte par test_runs() suit .runs_dens(4, 4). On simule N = 10 000
# series i.i.d. N(0, 1) et on compare les frequences de R aux probabilites
# exactes, classe par classe, a 4 ecarts-types binomiaux sqrt(p (1 - p) / N)
# (risque de fausse alerte < 7e-5 par classe sous l'approximation normale,
# < 5e-4 pour les 7 classes ; la graine est fixe, le resultat est donc
# deterministe). Ce que l'assertion prouve : la chaine de test_runs()
# (dichotomie par la mediane, comptage de R) appliquee a des tirages i.i.d.
# reproduit la loi exacte, a l'erreur Monte-Carlo pres ; un ecart de
# probabilite superieur a ~0,018 sur une classe centrale serait detecte. Ce
# qu'elle ne prouve pas : que le bootstrap parametrique de usp_bootstrap()
# reproduise cette loi. Celui-ci simule sous le modele ajuste et recalcule
# les residus apres re-estimation ; ces residus ne sont pas i.i.d., et la loi
# de R qui en resulte n'a pas a coincider avec .runs_dens(4, 4). Elle ne dit
# rien non plus de la convention bilaterale de runs_p_exacte() (#29).
verifier("Suites : loi de R simulee (i.i.d., N = 10 000) = .runs_dens(4, 4) a 4 ecarts-types",
         {
           avant <- if (exists(".Random.seed", envir = globalenv()))
                      get(".Random.seed", envir = globalenv()) else NULL
           set.seed(107); N <- 10000
           Rsim <- vapply(seq_len(N), function(i) test_runs(stats::rnorm(8))$runs,
                          numeric(1))
           if (!is.null(avant)) assign(".Random.seed", avant, envir = globalenv())
           d44 <- .runs_dens(4, 4)
           fsim <- vapply(d44$R, function(r) mean(Rsim == r), numeric(1))
           all(Rsim %in% d44$R) &&
           all(abs(fsim - d44$prob) <= 4 * sqrt(d44$prob * (1 - d44$prob) / N))
         })

## --- Issue #29 (M8) : p exacte du test des suites sur ratios bruts ---------
# usp_runsr_p_exacte() n'attribue la p exacte a la ligne Runsr que si DEUX
# conditions tiennent : pi_constant (usp_regime(), tolerance TOL_DELTA_BORD) et
# identite effective des signes de z_t - med(z) et de u_t - med(u), u = r -
# moyenne(r) etant le vecteur effectivement teste. A pi_t
# EXACTEMENT constant la seconde decoule de la premiere (transformation
# monotone) ; dans la bande de tolerance elle peut tomber, et le cas
# f29_bande ci-dessous en est un exemple construit. Chaque condition est
# testee isolement (deux mutations), puis dans usp_tests().
x29 <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
y29 <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
f29 <- usp_ajuster(x29, y29)                        # delta = 1 : pi_t constant
f29_0 <- usp_ajuster(x29[1:5], y29[1:5])            # delta = 0 : pi_t variable
# Cas construit : delta = 1 - TOL_DELTA_BORD / 2 (pi_constant vrai a la
# tolerance pres) et deux ratios centraux distants de 1e-10 relatif ; le
# terme 1/(2 pi_t) de z_t les ordonne a l'inverse des r_t, donc les signes
# des deux annees centrales s'echangent.
f29_bande <- local({
  d <- 1 - TOL_DELTA_BORD / 2; r <- y29 / x29; o <- order(r)
  r[o[5]] <- r[o[4]] * (1 - 1e-10); yy <- r * x29
  c(usp_noyau(d, f29$gamma, x29, yy),
    list(delta = d, gamma = f29$gamma, T = length(x29), x = x29, y = yy,
         xbar = mean(x29), convergence = 0L, part_starts_convergents = 1,
         delta_au_bord = usp_regime(d, x29)$delta_au_bord))
})
u_de <- function(f) { r <- f$y / f$x; r - mean(r) }
signes_egaux <- function(f) {
  u <- u_de(f)
  all(sign(f$z - stats::median(f$z)) == sign(u - stats::median(u)))
}
boot29 <- function(f) {
  s <- .stats_bootstrapables(f$x, f$y, f$z, f$pi)
  p <- stats::setNames(rep(0.5, length(s)), names(s))
  list(stats_obs = as.list(s), p_mc = p, err_mc = p * 0 + 0.01)
}
ligne29 <- function(f, nom) Filter(function(l) l$test == nom, usp_tests(f, boot29(f), methode = "premium"))[[1]]
verifier("Runsr (#29) : les trois cas couvrent les trois combinaisons des deux conditions",
         isTRUE(usp_regime(f29$delta, f29$x)$pi_constant) && signes_egaux(f29) &&
         !isTRUE(usp_regime(f29_0$delta, f29_0$x)$pi_constant) &&
         isTRUE(usp_regime(f29_bande$delta, f29_bande$x)$pi_constant) &&
         !isTRUE(usp_regime(f29_bande$delta, f29_bande$x)$pi_constant_exact) &&
         !signes_egaux(f29_bande))
verifier("Runsr (#29) : usp_runsr_p_exacte() = runs_p_exacte(u) si les deux conditions tiennent",
         {
           u <- u_de(f29); pu <- .usp_plancher_u(f29$y / f29$x)
           isTRUE(proche(usp_runsr_p_exacte(f29$z, u, TRUE, pu), runs_p_exacte(u), abs = 0)) &&
           isTRUE(proche(usp_runsr_p_exacte(f29$z, u, TRUE, pu), 52 / 70, rel = 1e-12))
         })
verifier("Runsr (#29) : mutation 1, pi_constant FALSE a signes identiques -> NA",
         {
           u <- u_de(f29); pu <- .usp_plancher_u(f29$y / f29$x)
           is.na(usp_runsr_p_exacte(f29$z, u, FALSE, pu)) &&
           is.na(usp_runsr_p_exacte(f29$z, u, NA, pu))
         })
verifier("Runsr (#29) : mutation 2, pi_constant TRUE a signes differents -> NA",
         {
           u <- u_de(f29); pu <- .usp_plancher_u(f29$y / f29$x)
           zp <- f29$z[c(2:8, 1)]                    # memes valeurs, signes decales
           !all(sign(zp - stats::median(zp)) == sign(u - stats::median(u))) &&
           is.na(usp_runsr_p_exacte(zp, u, TRUE, pu))
         })
# Depuis #303 (regle R15), la ligne Runsr a pi_t constant est un diagnostic :
# sa p exacte reste calculee (colonne p_exacte), egale a la p retenue de la
# ligne des suites sur residus standardises, mais n'est pas retenue.
verifier("Runsr (#29, #303) : pi_t constant (delta = 1), p exacte de Runsr = p retenue exacte de Runs ; Runsr en diagnostic R15",
         {
           a <- ligne29(f29, "Test des suites (aleatoire des signes)")
           b <- ligne29(f29, "Test des suites sur ratios bruts")
           identical(a$stat, b$stat) && identical(a$p_retenue, b$p_exacte) &&
           identical(a$nature_p, "exacte") && identical(b$type, "diagnostic") &&
           is.na(b$p_retenue) && is.na(b$nature_p) && identical(b$verdict, "INFO") &&
           isFALSE(b$inoperant) && isTRUE(proche(b$p_exacte, 52 / 70, rel = 1e-12))
         })
# A T = 5, la p minimale atteignable des suites (n1 = n2 = 2) vaut 2/3 >= alpha :
# la ligne est un test inoperant restitue en diagnostic, sans p retenue (#44,
# regle R1) ; ses p-values calculees sont conservees.
verifier("Runsr (#29) : pi_t variable (T = 5, delta = 0), pas de p exacte, p Monte-Carlo calculee ; inoperant (#44)",
         {
           b <- ligne29(f29_0, "Test des suites sur ratios bruts")
           is.na(b$p_exacte) && identical(b$p_mc, 0.5) &&
           identical(b$type, "diagnostic") && is.na(b$p_retenue) &&
           isTRUE(proche(b$p_min, 2 / 3, rel = 1e-12))
         })
verifier("Runsr (#29, #303) : pi_constant vrai mais signes differents (bande de tolerance), pas de p exacte ; p_mc conservee, diagnostic R15",
         {
           b <- ligne29(f29_bande, "Test des suites sur ratios bruts")
           is.na(b$p_exacte) && identical(b$p_mc, 0.5) && identical(b$type, "diagnostic") &&
             is.na(b$p_retenue) && is.na(b$nature_p)
         })
# Divergence flottante r / u (revue d'audit du commit #29) : r a deux valeurs
# centrales distantes de 1 ulp relatif ; r_5 - med(r) vaut 0 exactement,
# u_5 - med(u) vaut un negatif apres le centrage par la moyenne. La
# condition porte sur u, le vecteur teste : avec z = u elle tient, avec
# z = r (signes de r) elle tombait avant #112. Depuis #112, les deux valeurs
# centrales, distantes de 1 ulp, sont ex aequo a TOL_EX_AEQUO : aplaties
# dans .signes_mediane_egaux() et runs_p_exacte(), elles sont ecartees sur r
# comme sur u, la divergence flottante disparait et la condition tient
# (mesure du 29/09/2026 : avant #112, usp_runsr_p_exacte(r, u, TRUE) = NA et
# runs_p_exacte(u) = 0,743 ; apres, 0,2 et 0,2).
# A TOL_EX_AEQUO = 1e-12, .signes_mediane_egaux() devient un garde-fou sans
# exemple flottant connu (la divergence de signes par le centrage n'excede
# pas quelques ulp) ; il reste exerce par le test "mutation 2" (signes
# decales, zp) et par le cas construit f29_bande (ecart de 1e-10) ci-dessus.
verifier("Runsr (#29, #112) : divergence flottante r / u de 1 ulp absorbee par l'aplatissement des ex aequo",
         {
           r <- c(0.53089313523378223, 0.60298728744965047, 0.58827837626449764,
                  0.8435114233288914, 0.69205185910686851, 0.88492070999927819,
                  0.69205185910686862, 0.85880925413221121)
           u <- r - mean(r)
           sr <- sign(r - stats::median(r)); su <- sign(u - stats::median(u))
           if (all(sr == su)) "cas non discriminant sur cette plateforme : signes de r et u egaux"
           else engine_ex_aequo(r) && engine_ex_aequo(u) &&
             .signes_mediane_egaux(r, u) &&
             isTRUE(proche(usp_runsr_p_exacte(r, u, TRUE, .usp_plancher_u(r)), runs_p_exacte(u), abs = 0)) &&
             isTRUE(proche(usp_runsr_p_exacte(u, u, TRUE, .usp_plancher_u(r)), runs_p_exacte(u), abs = 0))
         })
# Cas de bout en bout a volumes constants (pi_t exactement constant quel que
# soit delta) : T = 5 (T impair, valeur mediane ecartee, n1 = n2 = 2) et
# T = 8 avec deux ratios ex aequo sur la mediane (n1 = n2 = 3). Les p
# attendues sont recalculees par l'enumeration independante runs_p_enum().
f29_t5 <- usp_ajuster(rep(100, 5), c(66, 70, 75, 82, 91))     # signes - - 0 + +, R = 2
f29_ea <- usp_ajuster(rep(100, 8), c(70, 82, 75, 75, 66, 90, 60, 88))
# Les deux cas suivants (T = 5 ; T = 8 avec deux ex aequo sur la mediane,
# n1 = n2 = 3) ont une p minimale atteignable >= alpha (2/3 ; 0,2) ; pi_t y
# est exactement constant (volumes constants) : depuis #303, la ligne est un
# diagnostic de la regle R15, posee avant add(), et la regle R1 (#44), qui ne
# porte que sur une ligne de type test, ne s'y applique plus (inoperant
# FALSE) ; la p exacte et p_min restent calculees et verifiees.
verifier("Runsr (#29, #303) : T = 5 a volumes constants, p exacte = 2/3 par usp_tests() ; diagnostic R15",
         {
           b <- ligne29(f29_t5, "Test des suites sur ratios bruts")
           a <- ligne29(f29_t5, "Test des suites (aleatoire des signes)")
           isTRUE(usp_regime(f29_t5$delta, f29_t5$x)$pi_constant_exact) &&
           identical(a$p_exacte, b$p_exacte) &&
           isTRUE(proche(b$p_exacte, 2 / 3, rel = 1e-12)) &&
           isTRUE(proche(b$p_exacte, runs_p_enum(u_de(f29_t5)), abs = 1e-12)) &&
           identical(b$type, "diagnostic") && is.na(b$p_retenue) && isFALSE(b$inoperant) &&
           isTRUE(proche(b$p_min, 2 / 3, rel = 1e-12))
         })
verifier("Runsr (#29, #303) : ex aequo sur la mediane (T = 8, n1 = n2 = 3), p exacte = enumeration ; diagnostic R15",
         {
           u <- u_de(f29_ea)
           b <- ligne29(f29_ea, "Test des suites sur ratios bruts")
           sum(u == stats::median(u)) == 2 && signes_egaux(f29_ea) &&
           isTRUE(proche(b$p_exacte, runs_p_enum(u), abs = 1e-12)) &&
           isTRUE(proche(b$p_exacte, 0.2, rel = 1e-12)) &&
           identical(b$type, "diagnostic") && isFALSE(b$inoperant) &&
           isTRUE(proche(b$p_min, 0.2, rel = 1e-12))
         })
# Champs loi et detail de Runsr, par regime (revue d'audit et d'actuary).
cas_runsr <- list(f29 = f29, f29_0 = f29_0, f29_bande = f29_bande,
                  f29_t5 = f29_t5, f29_ea = f29_ea)
# Critere sur p_exacte (et non sur nature_p) : un test inoperant (#44) garde
# sa p exacte calculee mais n'a plus de p retenue ni de nature.
# Depuis #514 (specification finale d'actuary, Runsr), le detail de la
# branche 1 dit "statistique et p exacte identiques" au lieu de "EXACTE".
txt_r15_514 <- function(h) paste0("Diagnostic (regle R15), sans verdict ni p-value retenue : la ligne \"",
                                  h, "\" fait foi.")
TXT_RUNSR_B1 <- paste("statistique et p exacte identiques a celles de la ligne homologue sur",
                      "residus standardises (doublon exact).")
verifier("Runsr (#29) : loi contient EXACTE et detail 'p exacte identiques' si et seulement si une p exacte est attribuee",
         {
           ok <- vapply(cas_runsr, function(f) {
             b <- ligne29(f, "Test des suites sur ratios bruts")
             ex <- is.finite(b$p_exacte)
             ex == grepl("EXACTE", b$loi, fixed = TRUE) &&
               ex == grepl(TXT_RUNSR_B1, b$detail, fixed = TRUE)
           }, logical(1))
           if (all(ok)) TRUE else paste("cas en defaut :", paste(names(ok)[!ok], collapse = ", "))
         })
verifier("Runsr (#29) : detail du regime 1 a pi_t exactement constant, sans variante de tolerance",
         {
           d <- ligne29(f29, "Test des suites sur ratios bruts")$detail
           identical(d, paste(paste("CONTROLE SANS OBJET ICI : pi_t constant,", TXT_RUNSR_B1),
                              txt_r15_514("Test des suites (aleatoire des signes)"))) &&
             !grepl("TOL_DELTA_BORD", d, fixed = TRUE)
         })
# Depuis #514 (specification finale d'actuary, Runsr, branches 1 et 2), les
# lignes R15 ne portent aucune mention de regime : la tolerance n'est plus
# dite (elle reste dans la fiche et dans res$metadata).
verifier("Runsr (#29) : bande de tolerance a signes differents, 'ni identite garantie', pas d'egalite affirmee",
         {
           d <- ligne29(f29_bande, "Test des suites sur ratios bruts")$detail
           grepl("ni identite garantie", d, fixed = TRUE) && !grepl("identiques a celles", d, fixed = TRUE) &&
             !grepl("TOL_DELTA_BORD", d, fixed = TRUE)
         })
verifier("Runsr (#29) : pi_t variable (T = 5, delta = 0), detail 'non equiprobables'",
         {
           d <- ligne29(f29_0, "Test des suites sur ratios bruts")$detail
           grepl(MENTION_PI_VARIABLE_TEST, d, fixed = TRUE) &&
             !grepl("SANS OBJET", d, fixed = TRUE)
         })
verifier("Runsr (#29) : variante 1b, pi_t constant a la tolerance pres avec signes identiques",
         {
           f <- local({
             d <- 1 - TOL_DELTA_BORD / 2
             c(usp_noyau(d, f29$gamma, x29, y29),
               list(delta = d, gamma = f29$gamma, T = length(x29), x = x29, y = y29,
                    xbar = mean(x29), convergence = 0L, part_starts_convergents = 1,
                    delta_au_bord = usp_regime(d, x29)$delta_au_bord))
           })
           b <- ligne29(f, "Test des suites sur ratios bruts")
           signes_egaux(f) && is.finite(b$p_exacte) && identical(b$type, "diagnostic") &&
             grepl(TXT_RUNSR_B1, b$detail, fixed = TRUE) && !grepl("TOL_DELTA_BORD", b$detail, fixed = TRUE)
         })
verifier("Base r (#29) : les quatre autres detail ne disent plus 'statistique est meme identique'",
         {
           nn <- c("Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts",
                   "Rupture de niveau (sup-F) sur ratios bruts",
                   "Stabilite cumulee (OLS-CUSUM) sur ratios bruts",
                   "Valeur aberrante isolee (Grubbs) sur ratios bruts")
           dd <- unlist(lapply(cas_runsr, function(f)
             vapply(nn, function(n) ligne29(f, n)$detail, character(1))))
           dc <- vapply(nn, function(n) ligne29(f29, n)$detail, character(1))
           !any(grepl("statistique est meme identique", dd, fixed = TRUE)) &&
             all(grepl("quasi-doublon de la ligne homologue sur residus standardises.", dc, fixed = TRUE))
         })
# Depuis #303 : a pi_t constant (f29, f29_bande), les quatre lignes sont des
# diagnostics de la regle R15 (p Monte-Carlo conservee, non retenue) ; a pi_t
# variable (f29_0), des tests a p Monte-Carlo retenue. LB1r est retiree.
verifier("Base r (#29, #303) : DWr, supFr, CUSUMr, Grubbsr sans p exacte ; p Monte-Carlo retenue a pi_t variable seulement",
         {
           nn <- c("Autocorrelation d'ordre 1 (Durbin-Watson) sur ratios bruts",
                   "Rupture de niveau (sup-F) sur ratios bruts",
                   "Stabilite cumulee (OLS-CUSUM) sur ratios bruts",
                   "Valeur aberrante isolee (Grubbs) sur ratios bruts")
           all(vapply(list(f29, f29_0, f29_bande), function(f) {
             cst <- isTRUE(usp_regime(f$delta, f$x)$pi_constant)
             all(vapply(nn, function(n) {
               l <- ligne29(f, n)
               is.na(l$p_exacte) && identical(l$p_mc, 0.5) &&
                 if (cst) identical(l$type, "diagnostic") && is.na(l$nature_p)
                 else identical(l$type, "test") &&
                   identical(l$nature_p, "Monte-Carlo (bootstrap parametrique)")
             }, logical(1)))
           }, logical(1)))
         })

## --- Durbin-Watson : loi exacte ---------------------------------------------
# Controle de l'integrale d'Imhof sur une forme dont la loi est connue :
# Q = chi2_k - c chi2_1 (independants), P(Q > 0) = P(F(k, 1) > c / k)
# (issue #33 : la fonction rend P(Q > 0), Imhof 1961).
for (k in c(1, 3, 5)) for (cc in c(0.5, 7)) {
  h <- c(rep(1, k), -cc)
  verifier(sprintf("Imhof : forme chi2_%d - %.1f chi2_1, P(Q > 0) = pf(c/k, %d, 1, lower.tail = FALSE)", k, cc, k),
           proche(.imhof_p_sup0(h), stats::pf(cc / k, k, 1, lower.tail = FALSE), abs = 1e-7))
}
verifier("Imhof : les valeurs pour h et -h sont complementaires",
         proche(.imhof_p_sup0(c(2, 1, -0.7)) + .imhof_p_sup0(-c(2, 1, -0.7)), 1, abs = 1e-8))
# Valeurs de reference : lmtest::dwtest(z ~ 1, exact = TRUE, alternative =
# "two.sided"), algorithme de Pan, independant d'Imhof (lmtest 0.9-40).
verifier("DW exacte = lmtest::dwtest (Pan), z1",
         proche(dw_p_exacte(z1), 0.732330931379162, rel = 1e-7))
verifier("DW exacte = lmtest::dwtest (Pan), z2 (forte autocorrelation positive)",
         proche(dw_p_exacte(z2), 9.09462245183251e-06, rel = 1e-5))
verifier("DW exacte = lmtest::dwtest (Pan), z3 (autocorrelation negative)",
         proche(dw_p_exacte(z3), 0.00469722960450603, rel = 1e-6))
# Controle par simulation (graine fixe, 1e5 tirages N(0, 1), T = 8) :
# erreur-type Monte-Carlo de la p bilaterale <= 0,0032 ; tolerance 0,01.
set.seed(104)
Zs <- matrix(stats::rnorm(1e5 * 8), ncol = 8)
Zc <- Zs - rowMeans(Zs)
DWs <- rowSums((Zc[, -1] - Zc[, -8])^2) / rowSums(Zc^2)
for (k in 1:2) {
  z <- list(z1, c(0.3, -0.2, 0.9, 1.1, 0.4, -0.6, -1.2, -0.5))[[k]]
  d <- stat_dw(z)
  p_emp <- 2 * min(mean(DWs <= d), mean(DWs >= d))
  verifier(sprintf("DW exacte = simulation a 0,01 pres (serie %d)", k),
           proche(dw_p_exacte(z), p_emp, abs = 0.01))
}
verifier("DW : p exacte invariante par z -> a + b z (b < 0 compris) et par retournement",
         isTRUE(proche(dw_p_exacte(5 - 3 * z1), dw_p_exacte(z1), rel = 1e-8)) &&
         isTRUE(proche(dw_p_exacte(rev(z1)), dw_p_exacte(z1), rel = 1e-8)))
verifier("DW : p dans [0, 1] et NA pour T < 4",
         all(vapply(list(z1, z2, z3), dw_p_exacte, numeric(1)) >= 0) &&
         all(vapply(list(z1, z2, z3), dw_p_exacte, numeric(1)) <= 1) &&
         is.na(dw_p_exacte(c(1, 2, 0))))
# Issue #33 (defaut releve par audit, repris de l'issue #7), corrige : la
# fonction renvoyait P(Q < 0) (0,5 - integrale / pi) alors qu'Imhof 1961
# donne P(Q > x) = 0,5 + integrale / pi. Sans effet sur la p bilaterale de
# dw_p_exacte(), symetrique (valeurs de lmtest ci-dessus inchangees).
verifier(".imhof_p_sup0 renvoie P(Q > 0) comme annonce (#33)",
         isTRUE(proche(.imhof_p_sup0(c(1, -0.5)),
                       stats::pf(0.5, 1, 1, lower.tail = FALSE), abs = 1e-7)) &&
         .imhof_p_sup0(c(1, 1, 1)) > 0.999999 && .imhof_p_sup0(-c(1, 1, 1)) < 1e-6)

## --- Durbin-Watson : puissance contre un AR(1), dw_puissance_ar1() (#170) ---
# Controle de coherence, pas recoupement : a rho = 0, p_sup() integre les
# memes valeurs propres (lam - d) que celles dont uniroot() a tire les points
# critiques, et rend alpha par construction. Le recoupement independant des
# points critiques par dw_p_exacte() suit.
for (a in c(0.10, 0.05)) for (n in c(8L, 12L))
  verifier(sprintf("DW, puissance AR(1) : rho = 0 rend alpha = %.2f (T = %d, coherence)", a, n),
           proche(dw_puissance_ar1(n, 0, a), a, abs = 1e-8))
# Recoupement des points critiques d_bas, d_haut de dw_puissance_ar1() par
# dw_p_exacte(), sans toucher l'interface du moteur. Copie de la fonction dont
# .imhof_p_sup0() enregistre ses arguments ; a rho = 0, les deux derniers
# appels (P(DW > d_bas), P(DW > d_haut), dans cet ordre) recoivent
# h = (lam - d) / c, c > 0 (normalisation par max|h|), d'ou
# c = (max lam - min lam) / (max h - min h) et d = max lam - c max h, lam
# etant recalculees ici sans .dw_matrices(). Puis, comme vecteur_dw() de
# l'ancien puissance_t8.R : z combinaison des vecteurs propres extremes de
# M A M, de statistique DW egale a d ; dw_p_exacte(z) doit rendre alpha (p
# bilaterale egale a alpha au point critique). La p bilaterale ne distingue
# pas d_bas de d_haut : on exige aussi que les points encadrent E0(DW) =
# mean(lam) et que leurs p unilaterales, par Imhof sur les lam recalculees,
# valent alpha / 2 a gauche de d_bas (1 - P0(DW > d_bas)) et a droite de
# d_haut (P0(DW > d_haut)) ; un remaniement qui recalculerait deux fois
# d_haut echoue ici (mutant d'audit, #170).
local({
  for (a in c(0.10, 0.05)) for (n in c(8L, 12L)) {
    hs <- list()
    env <- new.env(parent = environment(dw_puissance_ar1))
    env$.imhof_p_sup0 <- function(h) { hs[[length(hs) + 1L]] <<- h; .imhof_p_sup0(h) }
    f <- dw_puissance_ar1; environment(f) <- env
    f(n, 0, a)
    D <- diff(diag(n))                       # sum(diff(z)^2) = z' D'D z
    Mc <- diag(n) - 1 / n
    eg <- eigen(Mc %*% crossprod(D) %*% Mc, symmetric = TRUE)
    lam <- eg$values[1:(n - 1)]
    d_de <- function(h) {
      c0 <- (max(lam) - min(lam)) / (max(h) - min(h))
      max(lam) - c0 * max(h)
    }
    k <- length(hs)
    dc <- c(d_de(hs[[k - 1L]]), d_de(hs[[k]]))
    vecteur_dw <- function(d) {
      s2 <- (d - lam[n - 1]) / (lam[1] - lam[n - 1])
      sqrt(1 - s2) * eg$vectors[, n - 1] + sqrt(s2) * eg$vectors[, 1]
    }
    z <- lapply(dc, vecteur_dw)
    p_rec <- vapply(z, dw_p_exacte, numeric(1))
    p_uni <- c(1 - .imhof_p_sup0(lam - dc[1]), .imhof_p_sup0(lam - dc[2]))
    verifier(sprintf("DW, puissance AR(1) : dw_p_exacte() aux points critiques rend alpha = %.2f (T = %d, recoupement)", a, n),
             dc[1] < mean(lam) && mean(lam) < dc[2] &&
             isTRUE(proche(vapply(z, stat_dw, numeric(1)), dc, rel = 0, abs = 1e-10)) &&
             isTRUE(proche(p_rec, c(a, a), rel = 0, abs = 1e-6)) &&
             isTRUE(proche(p_uni, c(a, a) / 2, rel = 0, abs = 1e-6)))
  }
})
# Valeurs citees dans la fiche DW et le tableau tab:tracabilite-puissance
# (issue #116, T = 8, alpha = 0,10, test bilateral). Controle principal a
# 6 decimales avec tolerance 1e-6 (valeurs de dw_puissance_ar1() au
# 17/10/2026 : 0,277839764534 ; 0,159269148617 ; 0,262350178434 ;
# 0,398028471085 ; 0,532599444205).
rho_pub <- c(-0.5, 0.3, 0.5, 0.7, 0.9)
puis_pub <- vapply(rho_pub, function(r) dw_puissance_ar1(8L, r, 0.10), numeric(1))
verifier("DW, puissance AR(1) : T = 8, alpha = 0,10, rho = -0,5 ; 0,3 ; 0,5 ; 0,7 ; 0,9 a 1e-6 pres",
         proche(puis_pub, c(0.277840, 0.159269, 0.262350, 0.398028, 0.532599), abs = 1e-6))
# Arrondi publie a 4 decimales. A rho = 0,5, la valeur (0,262350178) n'est
# qu'a 1,8e-7 du point milieu d'arrondi 0,26235 : un ecart de quadrature de
# cet ordre ferait basculer l'arrondi publie vers 0,2623 (le controle a
# 1e-6 ci-dessus resterait vert) ; ce controle est donc fragile a rho = 0,5.
pub <- c(0.2778, 0.1593, 0.2624, 0.3980, 0.5326)
verifier("DW, puissance AR(1) : arrondis publies 0,2778 ; 0,1593 ; 0,2624 ; 0,3980 ; 0,5326 retrouves",
         all(round(puis_pub, 4) == pub))
# Recoupement par simulation, independant de la construction A/M et
# d'Imhof : points critiques = quantiles empiriques alpha/2 et 1 - alpha/2
# de DW sur 1e5 series N(0, I), puissance = taux de rejet sur 1e5 AR(1)
# stationnaires (v_1 = e_1, v_t = rho v_(t-1) + sqrt(1 - rho^2) e_t) ;
# erreur-type de l'estimation de l'ordre de 0,002 ; tolerance 0,01.
dw_lignes <- function(Z) {
  Zc <- Z - rowMeans(Z)
  rowSums((Zc[, -1] - Zc[, -ncol(Z)])^2) / rowSums(Zc^2)
}
# Tirages sous engine_sous_graine() (generateur fixe ENGINE_RNG_KIND, graine
# 170) : le .Random.seed du reste de la batterie n'en depend pas.
E01 <- engine_sous_graine(170, list(E0 = matrix(stats::rnorm(1e5 * 8), ncol = 8),
                                    E1 = matrix(stats::rnorm(1e5 * 8), ncol = 8)))
E0 <- E01$E0; E1 <- E01$E1
q0 <- stats::quantile(dw_lignes(E0), c(0.05, 0.95), names = FALSE)
for (r in c(-0.5, 0.5, 0.9)) {
  V <- E1
  for (t in 2:8) V[, t] <- r * V[, t - 1] + sqrt(1 - r^2) * E1[, t]
  d1 <- dw_lignes(V)
  verifier(sprintf("DW, puissance AR(1) = simulation a 0,01 pres (T = 8, alpha = 0,10, rho = %.1f)", r),
           proche(dw_puissance_ar1(8L, r, 0.10), mean(d1 <= q0[1] | d1 >= q0[2]), abs = 0.01))
}
# Echec de l'integration d'Imhof au calcul final (et non dans uniroot()) :
# erreur explicite, jamais NA. Copie de dw_puissance_ar1() dont
# .imhof_p_sup0() rend NA au dernier appel seulement (nombre d'appels
# compte sur un calcul normal).
local({
  k <- 0L
  env <- new.env(parent = environment(dw_puissance_ar1))
  env$.imhof_p_sup0 <- function(h) { k <<- k + 1L; .imhof_p_sup0(h) }
  f <- dw_puissance_ar1; environment(f) <- env
  f(8L, 0.5, 0.10); k_tot <- k; k <- 0L
  # NA au dernier appel (P(DW > d_haut) sur h normalise) et au-dela (repli
  # sur h non normalise) : erreur explicite.
  env$.imhof_p_sup0 <- function(h) { k <<- k + 1L; if (k >= k_tot) NA_real_ else .imhof_p_sup0(h) }
  r <- try(f(8L, 0.5, 0.10), silent = TRUE)
  verifier("DW, puissance AR(1) : NA d'Imhof au calcul final -> erreur explicite (pas de NA silencieux)",
           inherits(r, "try-error") && grepl("integration d'Imhof en echec", r, fixed = TRUE))
  # NA au dernier appel seulement : repli sur h non normalise aux deux points
  # critiques, valeur finie egale a celle du calcul normal (rho = 0,5).
  k <- 0L
  env$.imhof_p_sup0 <- function(h) { k <<- k + 1L; if (k == k_tot) NA_real_ else .imhof_p_sup0(h) }
  r <- try(f(8L, 0.5, 0.10), silent = TRUE)
  verifier("DW, puissance AR(1) : NA d'Imhof sur h normalise -> repli sur h non normalise (2 appels de plus)",
           is.numeric(r) && k == k_tot + 2L &&
           isTRUE(proche(r, dw_puissance_ar1(8L, 0.5, 0.10), rel = 0, abs = 1e-9)))
})
# Pres de rho = 1, les valeurs propres de S M (A - dI) M S sont d'ordre
# 1 - rho : avant la normalisation de h par max|h|, integrate() echouait
# (Imhof NA, erreur explicite) a rho = 1 - 1e-6 (constat M-1 d'audit, #170).
# Comparateur : la limite exacte rho -> 1, puissance du meme test (memes
# d_bas, d_haut) sous Sigma = min(i, j), marche aleatoire gaussienne centree.
# Argument : rho^|i-j| = 1 - (1 - rho)|i-j| + o(1 - rho), M annule J, et
# M min(i, j) M = M(-|i-j|/2)M ; DW ne depend que de Mz, invariante d'echelle.
# Limite calculee ici par Imhof (0,5899175 a alpha = 0,10 ; 0,4878612 a 0,05).
local({
  n <- 8L
  D <- diff(diag(n)); Mc <- diag(n) - 1 / n; A <- crossprod(D)
  lam <- eigen(Mc %*% A %*% Mc, symmetric = TRUE)$values[1:(n - 1)]
  W <- outer(seq_len(n), seq_len(n), pmin)
  ew <- eigen(W, symmetric = TRUE)
  W12 <- ew$vectors %*% diag(sqrt(ew$values)) %*% t(ew$vectors)
  p_w <- function(d) {
    h <- eigen(W12 %*% Mc %*% (A - d * diag(n)) %*% Mc %*% W12,
               symmetric = TRUE, only.values = TRUE)$values
    .imhof_p_sup0(h[abs(h) > 1e-10])
  }
  for (a in c(0.10, 0.05)) {
    p0 <- function(d) .imhof_p_sup0(lam - d)
    lo <- min(lam) + 1e-9; hi <- max(lam) - 1e-9
    db <- stats::uniroot(function(d) (1 - p0(d)) - a / 2, c(lo, hi), tol = 1e-12)$root
    dh <- stats::uniroot(function(d) p0(d) - a / 2, c(lo, hi), tol = 1e-12)$root
    lim <- (1 - p_w(db)) + p_w(dh)
    p6 <- try(dw_puissance_ar1(n, 1 - 1e-6, a), silent = TRUE)
    verifier(sprintf("DW, puissance AR(1) : rho = 1 - 1e-6 a 1e-5 de la limite marche aleatoire (T = 8, alpha = %.2f)", a),
             is.numeric(p6) && is.finite(p6) && p6 >= 0 && p6 <= 1 &&
             is.finite(lim) && abs(p6 - lim) < 1e-5)
  }
})
verifier("DW, puissance AR(1) : T > .Machine$integer.max refuse par la garde de T",
         { r <- try(dw_puissance_ar1(1e10, 0.5, 0.1), silent = TRUE)
           inherits(r, "try-error") && grepl("T doit etre un entier", r, fixed = TRUE) })
verifier("DW, puissance AR(1) : arguments hors domaine refuses (T < 4, |rho| >= 1, alpha hors ]0, 1[)",
         inherits(try(dw_puissance_ar1(3L, 0.5, 0.1), silent = TRUE), "try-error") &&
         inherits(try(dw_puissance_ar1(8L, 1, 0.1), silent = TRUE), "try-error") &&
         inherits(try(dw_puissance_ar1(8L, 0.5, 0), silent = TRUE), "try-error") &&
         inherits(try(dw_puissance_ar1(8.5, 0.5, 0.1), silent = TRUE), "try-error"))
# Domaine borne a rho <= 1 - 1e-10 (#170) : au-dela, valeur fausse sans
# erreur (0,5906 a 1 - 1e-13 pour une limite de 0,5899175).
verifier("DW, puissance AR(1) : 1 - rho < 1e-10 refuse par la garde de rho, 1 - rho = 1e-10 admis",
         { r1 <- try(dw_puissance_ar1(8L, 1 - 1e-11, 0.1), silent = TRUE)
           r3 <- try(dw_puissance_ar1(8L, 1 - 1e-13, 0.1), silent = TRUE)
           r4 <- try(dw_puissance_ar1(8L, 1 - 1e-10, 0.1), silent = TRUE)
           all(vapply(list(r1, r3), function(r) inherits(r, "try-error") &&
                        grepl("-1 + 1e-6 <= rho <= 1 - 1e-10", r, fixed = TRUE), logical(1))) &&
           is.numeric(r4) && is.finite(r4) })
# Garde de rho < 0 (#339), uniforme en T : 1 - |rho| >= 1e-6. Pres de rho = -1,
# Imhof rend 1 sans erreur (T = 8, des 1 - |rho| <= 10^-8,5) ou echoue, alors
# que le deficit vrai reste de l'ordre de 1e-4 (T = 8). Mesure du 19/10/2026 a
# rho = -1 + 1e-6, T = 8, alpha = 0,10 : 1 - puissance = 1,2188e-3 (valeur
# rendue 0,998781204557699). Tolerance 1e-4 sur le deficit (8 % de 1,2e-3) :
# elle isole la valeur de la rupture (deficit nul, ou 1,2e-4 a 1e-8) sans
# prejuger de la derive d'optimiseur entre plateformes, non mesuree ici.
verifier("DW, puissance AR(1) : rho = -1 + 1e-7 et -1 + 1e-11 refuses avec le message du domaine (#339, T = 8, alpha = 0,10)",
         { r <- try(dw_puissance_ar1(8L, -1 + 1e-7, 0.10), silent = TRUE)
           r2 <- try(dw_puissance_ar1(8L, -1 + 1e-11, 0.10), silent = TRUE)
           inherits(r, "try-error") && inherits(r2, "try-error") &&
           grepl("-1 + 1e-6 <= rho <= 1 - 1e-10", r2, fixed = TRUE) &&
           grepl("dw_puissance_ar1() : rho doit verifier -1 + 1e-6 <= rho <= 1 - 1e-10 (domaine de precision numerique)",
                 r, fixed = TRUE) })
verifier("DW, puissance AR(1) : rho = -1 + 1e-6 admis, valeur dans ]0 ; 1[ et 1 - valeur = 1,2e-3 a 1e-4 pres (#339)",
         { v <- dw_puissance_ar1(8L, -1 + 1e-6, 0.10)
           is.numeric(v) && is.finite(v) && v > 0 && v < 1 && abs((1 - v) - 1.2e-3) < 1e-4 })
verifier("DW, puissance AR(1) : garde de rho < 0 uniforme en T (T = 4, 5, 12, 50 : -1 + 1e-7 refuse, -1 + 1e-6 admis, #339)",
         all(vapply(c(4L, 5L, 12L, 50L), function(n) {
           r <- try(dw_puissance_ar1(n, -1 + 1e-7, 0.10), silent = TRUE)
           v <- try(dw_puissance_ar1(n, -1 + 1e-6, 0.10), silent = TRUE)
           inherits(r, "try-error") && is.numeric(v) && is.finite(v) && v >= 0 && v <= 1
         }, logical(1))))
verifier("DW, puissance AR(1) : garde positive inchangee (1 - 1e-10 admis, 1 - 1e-11 refuse, message du domaine, #339)",
         { r <- try(dw_puissance_ar1(8L, 1 - 1e-11, 0.10), silent = TRUE)
           v <- try(dw_puissance_ar1(8L, 1 - 1e-10, 0.10), silent = TRUE)
           inherits(r, "try-error") && is.numeric(v) && is.finite(v) &&
           grepl("rho <= 1 - 1e-10 (domaine de precision numerique)", r, fixed = TRUE) })

## --- Moments de Z = min(L, n - L), test calendaire de Mack --------------------
for (n in 2:15) {
  l <- 0:n; pz <- stats::dbinom(l, n, 0.5); zz <- pmin(l, n - l)
  m <- .mack_moments_Z(n)
  verifier(sprintf("Mack : E et V de Z exacts (loi binomiale), n = %d", n),
           isTRUE(proche(m[["E"]], sum(zz * pz), rel = 1e-12, abs = 1e-14)) &&
           isTRUE(proche(m[["V"]], sum(zz^2 * pz) - sum(zz * pz)^2, rel = 1e-10, abs = 1e-14)))
}
verifier("Mack : moments nuls pour n < 2", all(.mack_moments_Z(1) == 0))

## --- Shapiro-Wilk : loi nulle simulee ---------------------------------------
w_null <- sw_loi_nulle(8)
verifier("SW simulee : p dans [1/(B+1), 1] et croissante en W",
         {
           W <- seq(0.6, 1, by = 0.01); p <- vapply(W, sw_p_loi_nulle, numeric(1), n = 8)
           all(p >= 1 / (length(w_null) + 1)) && all(p <= 1) && all(diff(p) >= 0)
         })
verifier("SW simulee : NA si W non fini ou n < 3",
         is.na(sw_p_loi_nulle(NA, 8)) && is.na(sw_p_loi_nulle(0.9, 2)))
# Coherence avec la normalisation de Royston (shapiro.test) : ecart attendu =
# erreur Monte-Carlo (<= 0,0036 pour 20 000 tirages) + erreur d'approximation
# de Royston ; tolerance 0,02.
set.seed(105)
ecarts <- vapply(1:8, function(k) {
  v <- stats::rnorm(8); s <- stats::shapiro.test(v)
  abs(sw_p_loi_nulle(unname(s$statistic), 8) - s$p.value)
}, numeric(1))
verifier("SW simulee : coherente avec shapiro.test (Royston) a 0,02 pres", max(ecarts) <= 0.02)
verifier("SW simulee : etat du generateur restaure s'il existait",
         {
           set.seed(106); avant <- .Random.seed
           sw_loi_nulle(9, B_null = 300, seed = 3)
           identical(avant, .Random.seed)
         })

fin_fichier()

# Illustration (hors modele reglementaire pour la dynamique des volumes) :
# niveau, a T = 8, de tests a loi de reference "volumes fixes" quand le volume
# de l'exercice suivant contient une part de y_t (structure de la reserve n 1).
set.seed(20261223); R <- 20000; T <- 8; sig <- 0.10
sim <- function(endogene, part = 1, nouveau_cv = 0.05) {
  rej <- matrix(NA, R, 4, dimnames = list(NULL, c("const_mcp", "pente_mco", "spearman_r_x", "spearman_r_t")))
  for (i in seq_len(R)) {
    e <- rnorm(T); e2 <- rnorm(T); x <- numeric(T); y <- numeric(T); x[1] <- 100
    for (t in 1:T) {
      y[t] <- x[t] * exp(sig * e[t] - sig^2 / 2)                  # delta = 1, beta = 1
      if (t < T) {
        yy <- if (endogene) y[t] else x[t] * exp(sig * e2[t] - sig^2 / 2)   # temoin : meme loi des volumes, independante des y
        x[t + 1] <- 0.6 * (x[t] + part * (yy - x[t])) + 40 * exp(nouveau_cv * rnorm(1))
      }
    }
    r <- y / x
    f <- summary(lm(r ~ I(1 / x)))$coefficients          # MCP de poids 1/x^2 : y/x = b + a/x + erreur
    rej[i, 1] <- f[2, 4] < 0.10
    g <- summary(lm(log(y) ~ log(x)))$coefficients; rej[i, 2] <- 2 * pt(-abs((g[2, 1] - 1) / g[2, 2]), T - 2) < 0.10
    rej[i, 3] <- suppressWarnings(cor.test(r, x, method = "spearman", exact = TRUE)$p.value) < 0.10
    rej[i, 4] <- suppressWarnings(cor.test(r, 1:T, method = "spearman", exact = TRUE)$p.value) < 0.10
  }
  colMeans(rej)
}
cat("Taux de rejet a alpha = 0,10 (R = 20000, T = 8 ; erreur binomiale ~ 0,002)\n")
print(round(rbind(temoin_volumes_independants = sim(FALSE), volumes_lies_a_y = sim(TRUE),
                  volumes_lies_part_0.5 = sim(TRUE, part = 0.5)), 4))

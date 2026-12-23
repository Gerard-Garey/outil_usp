set.seed(20261224); R <- 20000; T <- 8; sig <- 0.10
sim <- function(endogene, rho) {
  rej <- matrix(NA, R, 3, dimnames = list(NULL, c("const_mcp", "pente_mco", "spearman_r_x")))
  for (i in seq_len(R)) {
    e <- rnorm(T); e2 <- rnorm(T); x <- numeric(T); y <- numeric(T); x[1] <- 100
    for (t in 1:T) {
      y[t] <- x[t] * exp(sig * e[t] - sig^2 / 2)
      if (t < T) { yy <- if (endogene) y[t] else x[t] * exp(sig * e2[t] - sig^2 / 2)
        x[t + 1] <- rho * yy + (1 - rho) * 100 * exp(0.05 * rnorm(1)) }
    }
    r <- y / x
    rej[i, 1] <- summary(lm(r ~ I(1 / x)))$coefficients[2, 4] < 0.10
    g <- summary(lm(log(y) ~ log(x)))$coefficients; rej[i, 2] <- 2 * pt(-abs((g[2, 1] - 1) / g[2, 2]), T - 2) < 0.10
    rej[i, 3] <- suppressWarnings(cor.test(r, x, method = "spearman", exact = TRUE)$p.value) < 0.10
  }
  colMeans(rej)
}
print(round(rbind(temoin_rho_0.85 = sim(FALSE, 0.85), lies_rho_0.85 = sim(TRUE, 0.85),
                  temoin_rho_0.30 = sim(FALSE, 0.30), lies_rho_0.30 = sim(TRUE, 0.30)), 4))

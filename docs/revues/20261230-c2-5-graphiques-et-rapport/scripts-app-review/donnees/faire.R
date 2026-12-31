# Triangles de travail : 6 x 6 et 8 x 8, 15 x 15 a colonne j = 2 constante, 8 x 8 a colonne j = 1 constante
set.seed(20261230)
gen <- function(n) { f <- 1 + 2.2 * exp(-0.55 * seq_len(n - 1)); M <- matrix(NA_real_, n, n)
  M[, 1] <- round(1000 * 1.04^seq_len(n) * exp(rnorm(n, 0, 0.08)), 2)
  for (i in seq_len(n)) for (j in seq_len(n - 1)) if (i + j <= n) M[i, j + 1] <- round(M[i, j] * f[j] * exp(rnorm(1, 0, 0.04 / sqrt(j))), 2); M }
ec <- function(M, f) { d <- data.frame(i = seq_len(nrow(M)), M); names(d) <- c("i", paste0("j", 0:(ncol(M) - 1))); write.csv(d, f, row.names = FALSE, na = "") }
ec(gen(6), "tri6.csv"); M <- gen(8); ec(M, "tri8.csv"); k <- !is.na(M[, 2]); M[k, 2] <- 2500; ec(M, "tri8const.csv")

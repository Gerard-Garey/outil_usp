setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur(); cred_tab <- list(long = c(.34,.43,.51,.59,.67,.74,.81,.87,.92,.96,1), court = c(.34,.51,.67,.81,.92,1)); cr <- function(T, b) { v <- cred_tab[[b]]; v[min(T - 4, length(v))] }
## --- D : transcription litterale (consolidee), convention (B) pour I > J ---
msep_D <- function(C) {
  I <- nrow(C) - 1; J <- ncol(C) - 1
  Cc <- function(i, j) C[i + 1, j + 1]
  fh <- sapply(0:(J - 1), function(j) { ii <- 0:(I - j - 1); sum(C[ii + 1, j + 2]) / sum(C[ii + 1, j + 1]) })
  F <- function(j) fh[j + 1]
  s2 <- sapply(0:(J - 2), function(j) { ii <- 0:(I - j - 1)
    sum(C[ii + 1, j + 1] * (C[ii + 1, j + 2] / C[ii + 1, j + 1] - F(j))^2) / (I - j - 1) })
  s2 <- c(s2, min(s2[J - 1], s2[J - 2], s2[J - 1]^2 / s2[J - 2]))
  Q <- function(j) if (j >= J) 0 else s2[j + 1] / F(j)^2
  S <- function(j) sum(C[(0:(I - j - 1)) + 1, j + 1])
  Sp <- function(j) sum(C[(0:(I - j)) + 1, j + 1])
  last <- function(i) Cc(i, min(I - i, J))
  Chat <- function(i, j) { d <- I - i; if (d >= j) return(Cc(i, j)); v <- Cc(i, d); for (k in d:(j - 1)) v <- v * F(k); v }
  br <- function(i) { a <- if (I - i >= J) 0 else Q(I - i) / S(I - i)
    if (I - i + 1 <= J - 1) for (j in (I - i + 1):(J - 1)) a <- a + Cc(I - j, j) / Sp(j) * Q(j) / S(j); a }
  t <- 0
  for (i in 1:I) t <- t + Chat(i, J)^2 * ((if (I - i >= J) 0 else Q(I - i) / last(i)) + br(i))
  for (i in 1:I) if (i < I) for (k in (i + 1):I) t <- t + 2 * Chat(i, J) * Chat(k, J) * br(i)
  R <- sum(sapply(0:I, function(i) Chat(i, J) - last(i)))
  list(msep = t, R = R, I = I)
}
for (f in c("triangle_mw.csv", "triangle_mw_trapeze.csv")) {
  M <- as.matrix(read.csv(file.path("tests/donnees", f))[, -1])
  dimnames(M) <- NULL
  t <- msep_D(M)
  c0 <- cr(t$I + 1, "long")
  su <- c0 * sqrt(t$msep) / t$R + (1 - c0) * .09
  r <- run_engine(triangle = M, methode = "reserve2", segment = 1, B = 99,
                  date_reference = "2027-01-30", cdd_qualifiante = FALSE)
  cat(sprintf("%-24s MSEP moteur %.10f transcription %.10f | R %.6f/%.6f | sigma_USP %.12f / %.12f ecart %.2e\n",
    f, r$msep$msep, t$msep, r$ajustement$reserve, t$R, r$parametre$sigma_usp, su, r$parametre$sigma_usp - su))
}
str(r$msep[1:3]); str(r$parametre[1:8])

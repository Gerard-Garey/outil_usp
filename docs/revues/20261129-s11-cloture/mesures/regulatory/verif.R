# Transcription independante de l'annexe XVII B(4)-(6), D(4)-(5), G
setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
## --- B : transcription litterale ---
pi_t <- function(d, g, x) { xb <- mean(x); 1 / log(1 + ((1 - d) * xb / x + d) * exp(2 * g)) }
sig_hat <- function(d, g, x, y) { p <- pi_t(d, g, x); T <- length(x)
  exp(g + (0.5 * T + sum(p * log(y / x))) / sum(p)) }
crit <- function(d, g, x, y) { p <- pi_t(d, g, x)
  sum(p * (log(y / x) + 1 / (2 * p) + g - log(sig_hat(d, g, x, y)))^2) - sum(log(p)) }
minim <- function(x, y) {
  best <- c(NA, NA, Inf)
  for (d in seq(0, 1, by = 0.001)) {
    o <- optimize(function(g) crit(d, g, x, y), c(-12, 3), tol = 1e-10)
    if (o$objective < best[3]) best <- c(d, o$minimum, o$objective) }
  # affinage
  f <- function(p) { d <- min(max(p[1], 0), 1); crit(d, p[2], x, y) }
  o <- optim(best[1:2], f, method = "Nelder-Mead", control = list(reltol = 1e-14, maxit = 5000))
  d <- min(max(o$par[1], 0), 1)
  o2 <- optimize(function(g) crit(d, g, x, y), c(-12, 3), tol = 1e-12)
  c(delta = d, gamma = o2$minimum, obj = o2$objective) }
cred_tab <- list(long = c(.34,.43,.51,.59,.67,.74,.81,.87,.92,.96,1), court = c(.34,.51,.67,.81,.92,1))
cr <- function(T, b) { v <- cred_tab[[b]]; v[min(T - 4, length(v))] }
for (f in c("donnees_ln.csv", "donnees_ln_interieur.csv")) {
  dd <- read.csv(file.path("tests/donnees", f))
  x <- dd$xt; y <- dd$yt; T <- length(x)
  m <- minim(x, y); s <- sig_hat(m["delta"], m["gamma"], x, y)
  for (cas in list(list(meth = "premium", nat = "brutes", seg = 1, sstd = .10, date = "2026-12-31", np = NULL),
                   list(meth = "premium", nat = "nettes", seg = 1, sstd = .08, date = "2026-12-31", np = NULL),
                   list(meth = "premium", nat = "nettes", seg = 1, sstd = .10, date = "2027-01-30", np = FALSE),
                   list(meth = "premium", nat = "nettes", seg = 1, sstd = .08, date = "2027-01-30", np = TRUE),
                   list(meth = "reserve1", nat = NULL, seg = 1, sstd = .09, date = "2027-01-30", cdd = FALSE))) {
    c0 <- cr(T, "long")
    su <- c0 * s * sqrt((T + 1) / (T - 1)) + (1 - c0) * cas$sstd
    args <- list(xt = x, yt = y, methode = cas$meth, segment = cas$seg, B = 99,
                 date_reference = cas$date)
    if (!is.null(cas$nat)) args$nature_donnees <- cas$nat
    if (!is.null(cas$np)) args$reassurance_np <- cas$np
    if (!is.null(cas$cdd)) args$cdd_qualifiante <- cas$cdd
    r <- do.call(run_engine, args)
    cat(sprintf("%-26s %-8s %-6s %s np=%s : moteur %.10f transcription %.10f ecart rel %.2e (delta %.4f/%.4f)\n",
      f, cas$meth, format(cas$nat), cas$date, format(cas$np), r$parametre$sigma_usp, su,
      r$parametre$sigma_usp / su - 1, r$ajustement$delta, m["delta"]))
  }
}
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
    f, r$msep$msep, t$msep, r$parametre$reserve, t$R, r$parametre$sigma_usp, su, r$parametre$sigma_usp - su))
}

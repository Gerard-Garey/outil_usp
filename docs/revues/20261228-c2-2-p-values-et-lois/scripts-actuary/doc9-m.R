source("R/charger_moteur.R"); charger_moteur()
en <- environment(run_engine)
CAT <- get("MW_CATALOGUE_MC", en); CATLN <- get("USP_CATALOGUE_MC", en); apl <- get("engine_aplatir_ex_aequo", en)
pj <- function(x, q, tol) { ok <- is.finite(x); v <- x[ok]; if (tol) v <- apl(v)
  n <- length(v); up <- rank(-v, ties.method="max"); dn <- rank(v, ties.method="max")
  p <- switch(q, haut=up, bas=dn, deux=pmin(2*pmin(up,dn), n))/n; o <- rep(NA_real_, length(x)); o[ok] <- p; o }
comp <- function(S, C) { # observe chacune des replications
  E <- sapply(colnames(S), function(k) pj(S[,k], C[[k]]$queue, FALSE)); T <- sapply(colnames(S), function(k) pj(S[,k], C[[k]]$queue, TRUE)); list(E=E,T=T) }
r <- readRDS("tests/reference/reserve2.rds"); aj <- mw_ajuster(r$triangle)
cat("CorrDev obs:", r$bootstrap$stats_obs$CorrDev, "\n")
f <- function(g) { b <- mw_bootstrap(aj, B=999, seed=g); S <- b$stats_boot; z <- comp(S, CAT)
  d <- abs(z$E-z$T) > 1e-9
  M3 <- c("Calendrier","KruskalAcc","CorrDev","DW")
  fam <- function(P) { m <- apply(P[,M3],1,min); rank(m, ties.method="max")/length(m) }
  a <- fam(z$E); t <- fam(z$T)
  list(ch=colMeans(d,na.rm=TRUE), baisse10=mean(z$E[,"CorrDev"]<.1)-mean(z$T[,"CorrDev"]<.1), baisse05=mean(z$E[,"CorrDev"]<.05)-mean(z$T[,"CorrDev"]<.05), minsens=min(z$T-z$E,na.rm=TRUE),
   fch=mean(abs(a-t)>1e-9), fmax=max(abs(a-t)), f10=mean(a<.1)-mean(t<.1), f05=mean(a<.05)-mean(t<.05), fsens=range(t-a)) }
gr <- c(1:10, 301:314)
t0 <- Sys.time(); L <- parallel::mclapply(gr, f, mc.cores=4); print(Sys.time()-t0)
cat("part changee par stat, moyenne puis max\n"); X <- sapply(L, `[[`, "ch"); print(round(cbind(moy=rowMeans(X), max=apply(X,1,max)),4))
b <- sapply(L, `[[`, "baisse10"); cat("baisse10 moy", mean(b), "max", max(b), "min", min(b), "\n"); b <- sapply(L, `[[`, "baisse05"); cat("baisse05 moy", mean(b), "max", max(b), "\n")
cat("p_tol - p_exact min", min(sapply(L, `[[`, "minsens")), "\n")
for (s in list(1:10, 11:24)) cat("M3 part", range(sapply(L[s], `[[`, "fch")), "max", max(sapply(L[s], `[[`, "fmax")), "d10", range(sapply(L[s], `[[`, "f10")), "d05", range(sapply(L[s], `[[`, "f05")), "sens", range(sapply(L[s], `[[`, "fsens")), "\n")
for (n in c("premium","premium_interieur")) { q <- readRDS(sprintf("tests/reference/%s.rds", n)); S <- q$bootstrap$stats_boot; z <- comp(S, CATLN); cat(n, ncol(S), "stats ; nb p changees", sum(abs(z$E-z$T)>1e-9, na.rm=TRUE), "\n") }
cat("--- MK\n"); set.seed(1)
for (T in c(8,49,50)) { x <- round(1000+500*runif(T)); y <- x*0.7*exp(0.1*rnorm(T)); for (k in 1:2) { if (k==2) x <- rep(1000,T)
 q <- try(run_engine(xt=x, yt=y, methode="premium", segment=1, B=99, date_reference=as.Date("2026-12-28")), silent=TRUE)
 if (inherits(q,"try-error")) {print(q); next}; if(!isTRUE(q$ok)) {str(q$validation); next}
 l <- Filter(function(l) identical(l$fonction,"test_mann_kendall"), q$tests); l <- if(length(l)) l[[1]] else NULL
 cat(T,k,"\n"); if (is.null(l)) str(q$tests,1) else cat(l$nature_p, "|", l$loi, "|", substr(l$detail,1,330), "\n") } }

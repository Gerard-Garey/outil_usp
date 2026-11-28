L <- readRDS("loi8.rds"); tot <- sum(L$cnt); T <- 8
F <- cumsum(L$cnt)/tot; G <- rev(cumsum(rev(L$cnt)))/tot; P <- pmin(1, 2*pmin(F, G))
pb <- function(x) { r <- rank(x); P[match(sum(diff(r)^2), L$N)] }
ar1 <- function(rho) { e <- rnorm(T); x <- numeric(T); x[1] <- e[1]/sqrt(1-rho^2); for (t in 2:T) x[t] <- rho*x[t-1]+e[t]; x }
set.seed(1); R <- 20000
sc <- list(nul=function() rnorm(T), rho05=function() ar1(0.5), rho09=function() ar1(0.9),
  tend2=function() rnorm(T)+2*(0:7)/7, rupt2=function() rnorm(T)+2*c(0,0,0,0,1,1,1,1), t3=function() rt(T,3))
for (k in names(sc)) { p <- replicate(R, pb(sc[[k]]())); cat(sprintf("%-6s alpha=0.10: %.3f  alpha=0.05: %.3f\n", k, mean(p<0.10), mean(p<0.05))) }

L <- readRDS("loi8.rds"); T <- 8; D <- 42; tot <- sum(L$cnt)
pex <- function(v){ r <- rank(v); N <- sum(diff(r)^2); i <- match(N, L$N)
  c(N=N, RVN=N/D, p=min(1, 2*min(sum(L$cnt[L$N<=N]), sum(L$cnt[L$N>=N]))/tot)) }
cas <- list(id=1:8, rev=8:1, alt=c(1,8,2,7,3,6,4,5), paires=c(2,1,4,3,6,5,8,7), mid=c(4,8,1,5,2,7,3,6), vmax=NULL)
# trouver une permutation au max
perm <- function(n){ if(n==1) return(matrix(1)); p<-perm(n-1); do.call(rbind, lapply(1:n, function(i) cbind(i, ifelse(p>=i,p+1,p))))}
P <- perm(8); Nall <- apply(P,1,function(r) sum(diff(r)^2)); cas$vmax <- P[which(Nall==161)[1],]
cat("perm max:", cas$vmax, " ; nb:", sum(Nall==161), "\n")
stopifnot(identical(as.numeric(table(Nall)), as.numeric(L$cnt)))
cat("brute force == DP : OK\n")
for (k in names(cas)) { cat(k, ":", paste(cas[[k]], collapse=","), "->", format(pex(cas[[k]]), digits=7), "\n") }
# p = 1 atteinte ?
F <- cumsum(L$cnt)/tot; G <- rev(cumsum(rev(L$cnt)))/tot; p <- pmin(1,2*pmin(F,G))
cat("valeurs N a p=1:", L$N[p>=1], "\n")

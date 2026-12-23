options(digits = 6)
ln <- data.frame(jeu=rep(c("J1","J2"),each=10), fam=rep(rep(c("B.","D.","E.","F.","LC"),each=2),2), a=rep(c(0.10,0.05),10),
 kS9=c(37,17,33,12,34,17,38,18,34,18, 27,15,31,15,27,16,36,20,27,12), nS9=300,
 k297=c(219,117,186,94,186,104,199,109,215,105, 166,80,196,85,192,111,204,109,198,83), n297=2000)
mw <- data.frame(jeu="P1/N", fam=rep(c("M1","M2","M3","LC"),each=2), a=rep(c(0.10,0.05),4),
 kS9=c(45,20,43,17,42,18,37,14), nS9=500, k297=c(185,79,176,75,192,88,143,73), n297=2000)
f <- function(d) mapply(function(a,b,c,e) fisher.test(matrix(c(a,b-a,c,e-c),2))$p.value, d$kS9,d$nS9,d$k297,d$n297)
cat("D-33 : plus petite p de Fisher LN", min(f(ln)), " MW", min(f(mw)), "\n")
cat("D-32 : McNemar unilateral 14/26 :", pbinom(14, 40, 0.5), " bilateral", 2*pbinom(14,40,.5), "\n")
cp <- function(k, n, niv) c(qbeta((1-niv)/2, k, n-k+1), qbeta(1-(1-niv)/2, k+1, n-k))
cat("D-21 : CP99 4019/39996 :", cp(4019, 39996, .99), " ; 5 graines 4993/49995 :", cp(4993, 49995, .99), "\n")
cat("       tirages 5000..9999 de la graine du dossier : K(9999)=974 ; K(4999) = 0.0926*5000-1 =", 0.0926*5000-1, "\n")
cat("       tirages pour trancher a 99 % si p=0,1005 :", (qnorm(.995)*sqrt(.1005*.8995)/.0005)^2, "\n")
cat("classes : CP95 168/300 :", cp(168,300,.95), " ; 175/300 :", cp(175,300,.95), " ; 156/300 :", cp(156,300,.95), " ; 237/500 :", cp(237,500,.95), "\n")
# difference detectable (McNemar apparie, R = 300) : puissance du test exact contre pi = niveau + d, paires independantes (borne prudente)
pw <- function(p0, p1, n, nsim = 4000) { set.seed(1); mean(replicate(nsim, { a <- rbinom(n,1,p0); b <- rbinom(n,1,p1); n01 <- sum(b==1&a==0); n10 <- sum(b==0&a==1); if (n01+n10==0) FALSE else binom.test(n01, n01+n10)$p.value < 0.05 })) }
cat("puissance de la classe 'distinguee' (R=300, niveau 0,11, paires independantes) pour pi = 0,15 / 0,18 / 0,20 :", pw(.11,.15,300), pw(.11,.18,300), pw(.11,.20,300), "\n")
# B. contre E. sous A sur J1 : 101 contre 68 rejets sur les memes 300 replications (independance supposee, borne prudente)
cat("B. (101/300) contre E. (68/300) sous A, J1 ; test de deux proportions independantes :", prop.test(c(101,68), c(300,300))$p.value, "\n")
# Bartels : loi exacte de N a T = 8
perms <- function(v) { if (length(v) == 1) return(matrix(v, 1)); do.call(rbind, lapply(seq_along(v), function(i) cbind(v[i], perms(v[-i])))) }
P <- perms(1:8); N <- rowSums((P[, -1] - P[, -8])^2); cat("Bartels T=8 : nb valeurs distinctes de N", length(unique(N)), " min", min(N), " max", max(N), " P(N<=7)", mean(N <= 7), " 4/8! =", 4/factorial(8), " P(N>=161)", mean(N>=161), "\n")
pv <- sapply(N, function(n) min(1, 2*min(mean(N <= n), mean(N >= n)))); cat("  taille exacte a 0,10 et 0,05 :", mean(pv < 0.10), mean(pv < 0.05), "\n")
# correlation S_MK / rho_s a T = 8
S <- apply(P, 1, function(r) sum(sign(outer(r, r, "-")[lower.tri(diag(8))]))); D <- as.vector(P %*% (1:8)); cat("corr(S_MK, D) T=8 :", cor(S, D), " formule :", 2*9/sqrt(16*21), "\n")

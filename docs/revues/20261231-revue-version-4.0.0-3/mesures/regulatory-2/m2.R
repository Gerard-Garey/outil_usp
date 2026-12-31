setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
cat("moteur", tools::md5sum("R/engine.R"), "\n")
# --- transcription refaite sur les images (B(4)-(6), C(4)-(6), D(3)-(5) acte 2016/467 p.18, G)
pi_t <- function(d,g,x){ xb <- sum(x)/length(x); 1/log(1+((1-d)*xb/x + d)*exp(2*g)) }
sg <- function(d,g,x,y){ p <- pi_t(d,g,x); T <- length(x); exp(g + (T/2 + sum(p*log(y/x)))/sum(p)) }
crit <- function(d,g,x,y){ p <- pi_t(d,g,x); sum(p*(log(y/x)+1/(2*p)+g-log(sg(d,g,x,y)))^2) - sum(log(p)) }
est <- function(x,y){ best <- NULL
 for (d0 in c(0,.25,.5,.75,1)) for (g0 in c(-4,-3,-2,-1)) { o <- try(optim(c(d0,g0), function(q) crit(q[1],q[2],x,y), method="L-BFGS-B", lower=c(0,-12), upper=c(1,3), control=list(factr=10,pgtol=0,maxit=2000)),silent=TRUE)
  if (!inherits(o,"try-error") && (is.null(best) || o$value < best$value)) best <- o }
 for (d in c(0,1)) { o <- optimize(function(g) crit(d,g,x,y), c(-12,3), tol=1e-12); if (o$objective < best$value) best <- list(par=c(d,o$minimum), value=o$objective) }
 sg(best$par[1],best$par[2],x,y) }
long <- c("5"=.34,"6"=.43,"7"=.51,"8"=.59,"9"=.67,"10"=.74,"11"=.81,"12"=.87,"13"=.92,"14"=.96); court <- c("5"=.34,"6"=.51,"7"=.67,"8"=.81,"9"=.92)
cred <- function(T,b) { v <- if (b=="long") long else court; if (as.character(T) %in% names(v)) v[[as.character(T)]] else 1 }
lnusp <- function(x,y,s,b){ T <- length(x); cc <- cred(T,b); cc*est(x,y)*sqrt((T+1)/(T-1)) + (1-cc)*s }
mw <- function(C,s,b){ # indices reglementaires i=0..I, j=0..J
 I <- nrow(C)-1; J <- ncol(C)-1; g <- function(i,j) C[i+1,j+1]
 S <- sapply(0:(J-1), function(j) sum(sapply(0:(I-j-1), g, j=j))); Sp <- sapply(0:J, function(j) sum(sapply(0:(I-j), g, j=j)))
 f <- sapply(0:(J-1), function(j) sum(sapply(0:(I-j-1), g, j=j+1))/S[j+1])
 s2 <- sapply(0:(J-2), function(j) sum(sapply(0:(I-j-1), function(i) g(i,j)*(g(i,j+1)/g(i,j)-f[j+1])^2))/(I-j-1))
 s2 <- c(s2, min(s2[J-1], s2[J-2], s2[J-1]^2/s2[J-2])); Q <- s2/f^2
 ii <- (I-J+1):I; Ch <- function(i) g(i,I-i)*prod(f[(I-i):(J-1)+1])
 K <- function(i) { r <- Q[I-i+1]/S[I-i+1]; if (I-i+1 <= J-1) for (j in (I-i+1):(J-1)) r <- r + g(I-j,j)/Sp[j+1]*Q[j+1]/S[j+1]; r }
 M <- sum(sapply(ii, function(i) Ch(i)^2*(Q[I-i+1]/g(i,I-i) + K(i))))
 for (i in ii) for (k in ii) if (k > i) M <- M + 2*Ch(i)*Ch(k)*K(i)
 R <- sum(sapply(ii, function(i) Ch(i)-g(i,I-i))); cc <- cred(I+1,b); cc*sqrt(M)/R + (1-cc)*s }
x <- c(100,108,115,121,130,138,149,160); y <- c(71,80,77,92,88,101,104,118)
z <- function(...) { r <- run_engine(..., B=99); if (isTRUE(r$ok)) r$parametre_final$sigma_usp else paste("REFUS", paste(substr(r$validation$erreurs,1,150), collapse=" || ")) }
cmp <- function(nom,a,b) if (is.numeric(a)) cat(sprintf("%-52s %s %.10f ecart %.1e\n", nom, format(a,digits=10), b, abs(a-b)/b)) else cat(nom, a, "\n")
D <- "2025-12-31"; N <- "2027-01-30"
cmp("II-1 brutes", z(x,y,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference=D), lnusp(x,y,.10,"long"))
cmp("II-1 nettes 2019/981", z(x,y,methode="premium",segment=1,annexe="II",nature_donnees="nettes",date_reference=D), lnusp(x,y,.08,"long"))
cmp("II-1 nettes 2026/269 NP non", z(x,y,methode="premium",segment=1,annexe="II",nature_donnees="nettes",date_reference=N,reassurance_np=FALSE), lnusp(x,y,.10,"long"))
cmp("II-1 nettes 2026/269 NP oui", z(x,y,methode="premium",segment=1,annexe="II",nature_donnees="nettes",date_reference=N,reassurance_np=TRUE), lnusp(x,y,.08,"long"))
cmp("II-8 reserve1", z(x,y,methode="reserve1",segment=8,annexe="II",date_reference=N,cdd_qualifiante=FALSE), lnusp(x,y,.22,"court"))
for (p in list(FALSE,"entierement")) { e <- identical(p,"entierement")
 cmp(paste("XIV-1 primes", p), z(x,y,methode="premium",segment=1,annexe="XIV",nature_donnees="brutes",date_reference=D,activite_perequation=p), lnusp(x,y,if(e) .027 else .05,"court"))
 cmp(paste("XIV-1 reserve1", p), z(x,y,methode="reserve1",segment=1,annexe="XIV",date_reference=N,cdd_qualifiante=FALSE,activite_perequation=p), lnusp(x,y,if(e) .05 else .057,"court")) }
tr <- as.matrix(read.csv("tests/donnees/triangle_mw.csv")); if (colnames(tr)[1] %in% c("i","X")) tr <- tr[,-1]; dimnames(tr) <- NULL; print(dim(tr))
n <- nrow(tr); for (J in c(ncol(tr), ncol(tr)-2, ncol(tr)-4)) { t2 <- tr[,1:J]; cmp(paste("II-5 reserve2", n,"x",J), z(methode="reserve2",triangle=t2,segment=5,annexe="II",date_reference=D), mw(t2,.11,"long"))
 cmp(paste("XIV-1 entierement reserve2", n,"x",J), z(methode="reserve2",triangle=t2,segment=1,annexe="XIV",date_reference=N,cdd_qualifiante=FALSE,activite_perequation="entierement"), mw(t2,.05,"court")) }
cat("\n-- formes (#732)\n"); P <- list(methode="reserve1",segment=2,annexe="II",date_reference=D); q <- function(a,b,...) do.call(z,c(list(a,b),P,list(...)))
r0 <- q(x,y); f <- function(nom,v) cat(sprintf("%-40s %s\n",nom, if (is.numeric(v)) if (identical(v,r0)) "identique au vecteur" else format(v,digits=12) else v))
f("ts annuelle", q(ts(x,start=2018),ts(y,start=2018))); f("matrice 1 col", q(matrix(x),matrix(y))); f("ts trim", q(ts(x,frequency=4),y)); f("ts periodes diff", q(ts(x,start=2017),ts(y,start=2018))); f("ts + ordre inverse", q(ts(x,start=2018),ts(y,start=2018),plus_recent_en_dernier=FALSE)); f("matrice 2 col", q(cbind(x,x),cbind(y,y)))
f("T=4", q(x[1:4],y[1:4])); f("au 31.12.2019", do.call(z,c(list(x,y),modifyList(P,list(date_reference="2019-12-31")))))
cat("\n-- en-tetes de triangle\n"); h <- function(nm) { d <- as.data.frame(tr); names(d) <- nm; r <- engine_lire_triangle(d); cat(paste(nm,collapse=","), "->", r$ok, substr(paste(c(r$erreurs, r$avertissements),collapse=" | "),1,220), "\n") }
m <- ncol(tr); h(seq(3,by=3,length.out=m)); h(seq(0,by=2,length.out=m)); h(c(0:(m-2),m)); h(2001+seq_len(m)); h(seq(12,by=12,length.out=m))

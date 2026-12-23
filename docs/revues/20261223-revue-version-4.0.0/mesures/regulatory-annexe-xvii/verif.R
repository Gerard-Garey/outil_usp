setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
ch <- function(...) cat(sprintf(...), "\n")
## --- barèmes et annexes, valeurs relevées à l'image / dans le xhtml
A2p <- c(10,8,15,8,14,19,8.3,6.4,13,17,17,17)/100; A2r <- c(9,8,11,10,11,17.2,5.5,22,20,20,20,20)/100
A14p <- c(5,8.5,9.6,17)/100; A14r <- c(5.7,14,11,17)/100
ch("II primes %s reserve %s ; XIV primes %s reserve %s",
   all(abs(ANNEXE_II$sigma_prime_brut-A2p)<1e-15), all(abs(ANNEXE_II$sigma_reserve-A2r)<1e-15),
   all(abs(ANNEXE_XIV$sigma_prime_brut-A14p)<1e-15), all(abs(ANNEXE_XIV$sigma_reserve-A14r)<1e-15))
L <- c(34,43,51,59,67,74,81,87,92,96,100)/100; C <- c(34,51,67,81,92,100)/100
ch("G(1) %s (%s) ; G(2) %s (%s)", all(abs(CRED_LONG-L)<1e-15), paste(names(CRED_LONG),collapse=","), all(abs(CRED_COURT-C)<1e-15), paste(names(CRED_COURT),collapse=","))
b2 <- sapply(1:12, usp_bareme_segment, annexe="II"); b14 <- sapply(1:4, usp_bareme_segment, annexe="XIV")
ch("bareme II : %s", paste(b2,collapse=" ")); ch("bareme XIV : %s", paste(b14,collapse=" "))
ch("NP : %s | %s", paste(ANNEXE_II$np_standard,collapse=" "), paste(ANNEXE_XIV$np_standard,collapse=" "))
ch("c(20,long)=%g c(15,long)=%g c(11,court)=%g", usp_credibilite(20,"long"),usp_credibilite(15,"long"),usp_credibilite(11,"court"))
## --- B(4)-(6) transcription littérale
piT <- function(d,g,x){ xb <- sum(x)/length(x); 1/log(1+((1-d)*xb/x+d)*exp(2*g)) }
sig <- function(d,g,x,y){ p <- piT(d,g,x); T <- length(x); exp(g+(0.5*T+sum(p*log(y/x)))/sum(p)) }
mont <- function(d,g,x,y){ p <- piT(d,g,x); sum(p*(log(y/x)+1/(2*p)+g-log(sig(d,g,x,y)))^2)-sum(log(p)) }
mini <- function(x,y){ best <- c(Inf,NA,NA)
  f1 <- function(d){ o <- optimize(function(g) mont(d,g,x,y), c(-8,1), tol=1e-12); c(o$objective,o$minimum) }
  ds <- seq(0,1,by=0.005); v <- sapply(ds,function(d) f1(d)[1]); k <- which.min(v)
  lo <- ds[max(1,k-1)]; hi <- ds[min(length(ds),k+1)]
  o <- optimize(function(d) f1(d)[1], c(lo,hi), tol=1e-12); cand <- c(lo,hi,o$minimum); vv <- sapply(cand,function(d) f1(d)[1]); d <- cand[which.min(vv)]
  c(d,f1(d)[2]) }
lire <- function(f){ d <- read.csv(f); d }
for (f in c("tests/donnees/donnees_ln.csv","tests/donnees/donnees_ln_interieur.csv")) {
  d <- lire(f); nx <- if("xt" %in% names(d)) "xt" else names(d)[2]; ny <- if("yt" %in% names(d)) "yt" else names(d)[3]
  x <- d[[nx]]; y <- d[[ny]]; T <- length(x); m <- mini(x,y); s <- sig(m[1],m[2],x,y)
  for (cas in list(list("premium",1,"II","brutes",.10,.59),list("premium",1,"II","nettes",.08,.59),list("premium",1,"XIV","brutes",.05,.81),list("reserve1",2,"II",NULL,.08,.81),list("reserve1",4,"XIV",NULL,.17,.81))) {
    a <- list(xt=x,yt=y,methode=cas[[1]],segment=cas[[2]],annexe=cas[[3]],date_reference="2026-12-31",B=99)
    if(!is.null(cas[[4]])) a$nature_donnees <- cas[[4]]
    if (cas[[3]]=="XIV" && cas[[2]]==1) a$activite_perequation <- FALSE
    r <- do.call(run_engine,a); if(!isTRUE(r$ok)){print(r$validation$erreurs);next}
    att <- cas[[6]]*s*sqrt((T+1)/(T-1))+(1-cas[[6]])*cas[[5]]
    ch("%-28s %-8s %s-%d %-6s moteur %.10f texte %.10f ecart rel %.1e (delta %.4f)", basename(f),cas[[1]],cas[[3]],cas[[2]],if(is.null(cas[[4]]))"-" else cas[[4]], r$parametre_final$sigma_usp, att, r$parametre_final$sigma_usp/att-1, m[1])
  } }
## --- D transcription littérale (borne I-j-1)
lit <- function(C, borne="j"){ I <- nrow(C)-1; J <- ncol(C)-1; c0 <- function(i,j) C[i+1,j+1]
  f <- sapply(0:(J-1),function(j){i<-0:(I-j-1); sum(c0(i,j+1))/sum(c0(i,j))})
  s2 <- sapply(0:(J-2),function(j){i<-0:(I-j-1); sum(c0(i,j)*(c0(i,j+1)/c0(i,j)-f[j+1])^2)/(I-j-1)})
  a<-s2[J-1]; b<-s2[J-2]; s2 <- c(s2,min(a,b,a^2/b)); Q <- s2/f^2
  S <- sapply(0:(J-1),function(j) sum(c0(0:(I-j-1),j))); Sp <- sapply(0:(J-1),function(j) sum(c0(0:(I-j),j)))
  der <- sapply(0:I,function(i) c0(i,min(I-i,J))); U <- sapply(0:I,function(i){ d<-min(I-i,J); u<-c0(i,d); if(d<J) for(j in d:(J-1)) u<-u*f[j+1]; u})
  q <- function(j) if(j<=J-1) Q[j+1] else 0; ss <- function(j) if(j<=J-1) S[j+1] else 1
  D <- function(i){ v<-q(I-i)/ss(I-i); if(I-i+1<=J-1) for(j in (I-i+1):(J-1)) v<-v+c0(I-j,j)/Sp[j+1]*Q[j+1]/S[j+1]; v}
  m<-0; for(i in 1:I) m<-m+U[i+1]^2*(q(I-i)/der[i+1]+D(i)); for(i in 1:I) if(i<I) for(k in (i+1):I) m<-m+2*U[i+1]*U[k+1]*D(i)
  m15<-0; for(i in 1:I) m15<-m15+U[i+1]^2*q(I-i)/der[i+1]; for(i in 1:I) for(k in 1:I) m15<-m15+U[i+1]*U[k+1]*D(i)
  list(msep=m,msep15=m15,R=sum(U-der)) }
for (f in c("tests/donnees/triangle_mw.csv","tests/donnees/triangle_mw_trapeze.csv")) {
  tt <- engine_lire_triangle(read.csv(f,check.names=FALSE)); tri <- if(is.list(tt)&&!is.null(tt$triangle)) tt$triangle else tt; tri <- as.matrix(tri)
  l <- lit(tri); r <- run_engine(triangle=tri,methode="reserve2",segment=1,annexe="II",date_reference="2026-12-31",B=99)
  att <- .59*sqrt(l$msep)/l$R+.41*.09; a15 <- .59*sqrt(l$msep15)/l$R+.41*.09
  ch("%-28s %dx%d MSEP moteur %.6f texte %.6f | sigma_USP moteur %.10f texte %.10f ecart %.1e | forme 2015 : MSEP %.3f, sigma %.10f", basename(f),nrow(tri),ncol(tri), r$msep$msep, l$msep, r$parametre_final$sigma_usp, att, r$parametre_final$sigma_usp/att-1, l$msep15, a15)
}

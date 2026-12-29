source("R/charger_moteur.R"); charger_moteur()
D <- "/tmp/claude-0/s/124456526546/scratchpad/actuary-final"
k <- read.csv(file.path(D,"mk_exact.csv"))
cat("== MK, recalcul entier\n")
for (n in unique(k$n)) { q <- k[k$n==n,]; d <- .mk_loi_exacte(n)
 pe <- vapply(q$S, function(S) min(1,sum(d$prob[abs(d$S)>=S-1e-9])), 0)
 cat(n, "nS=",nrow(q)," ecart rel max", max(abs(pe/q$p-1)), " min p", min(q$p), "2/n!", 2/factorial(n),"\n") }
# p par la fonction complete sur series, contre table et cor.test
set.seed(1)
m <- 0; mc <- 0
for (i in 1:400) { n <- sample(c(13,14,15,17,20,25,30,37,40,48,49),1); v <- cumsum(rnorm(n))*runif(1)+rnorm(n)*3+50
 S <- sum(outer(1:n,1:n,function(a,b) ifelse(b>a, sign(v[b]-v[a]),0)))
 p <- mk_p_exacte(v,0); m <- max(m,abs(p/k$p[k$n==n&k$S==abs(S)]-1)); mc <- max(mc,abs(p/cor.test(v,1:n,method="kendall",exact=TRUE)$p.value-1)) }
cat("serie : ecart rel table", m, " cor.test", mc, "\n")
v <- 1:20+0; v[3] <- v[2]; cat("ex aequo T=20:", mk_p_exacte(v,0), " T=50:", mk_p_exacte(1:50,0)," T=49:", mk_p_exacte(1:49,0)," T=2,3",mk_p_exacte(1:2,0),mk_p_exacte(1:3,0),"\n")
cat("T=20, un ex aequo a 1e-13 rel :", mk_p_exacte({v<-(1:20)+0;v[3]<-v[2]*(1+1e-13);v},0),"\n")
# Loi conditionnelle avec ex aequo : ecart de la p sans-ex-aequo (motif du refus), T=8, une paire
perms <- function(n) if(n==1) matrix(1) else {p<-perms(n-1);do.call(rbind,lapply(1:n,function(i) cbind(i,ifelse(p>=i,p+1,p))))}
P <- perms(8); r <- c(1,2,3,4,4,6,7,8)
Sv <- rowSums(sapply(combn(8,2,simplify=FALSE),function(ij) sign(r[P[,ij[2]]]-r[P[,ij[1]]])))
cat("T=8 avec une paire ex aequo : P(|S|>=s) s=13,15,17:", sapply(c(13,15,17),function(s) mean(abs(Sv)>=s)),"\n")
cat("== suites : p_min avec deux annees a la mediane\n")
for (ef in list(c(3,3),c(4,3),c(4,4),c(5,4),c(5,5))) { n1<-ef[1];n2<-ef[2];n<-n1+n2
 cb<-combn(n,n1); R<-apply(cb,2,function(i){s<-rep(-1,n);s[i]<-1;1+sum(diff(s)!=0)})
 p<-sapply(sort(unique(R)),function(q) min(1,2*min(mean(R<=q),mean(R>=q)))); cat(ef,"enum",min(p),"moteur",runs_p_min(n1,n2),"\n")}
# 4/20
z<-function(R,n1,n2){n<-n1+n2;(R-(2*n1*n2/n+1))/sqrt(2*n1*n2*(2*n1*n2-n)/(n^2*(n-1)))}
en<-function(n1,n2){n<-n1+n2;apply(combn(n,n1),2,function(i){s<-rep(-1,n);s[i]<-1;1+sum(diff(s)!=0)})}
z4<-z(en(4,4),4,4); z3<-z(en(3,3),3,3); p3<-sapply(z3,function(q) min(1,2*min(mean(z4<=q+1e-12),mean(z4>=q-1e-12))))
cat("rejet a 0,10 :",mean(p3<.10),"\n")

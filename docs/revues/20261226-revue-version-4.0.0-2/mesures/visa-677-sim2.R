setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
A <- commandArgs(TRUE); n1 <- as.integer(A[1])
d <- read.csv("tests/donnees/donnees_ln.csv")
F <- list(J1=usp_ajuster(d$xt,d$yt), J2=usp_ajuster(c(50,80,120,200,300,150,90,60),c(29.92,56.9,101.25,123.06,207.23,105.91,68.59,40.05)))
cat(names(F$J2),"\n"); br <- read.delim("docs/tableaux/20261226-issue297-calibration-famille-ln-brut.tsv",check.names=FALSE)
ci <- function(k,n) sprintf("%d/%d=%.4f [%.4f;%.4f]",k,n,k/n,binom.test(k,n)$conf[1],binom.test(k,n)$conf[2])
# 1. p exacte ideale sur les innovations vraies des jeux de #677 (aucun reajustement)
for (j in 1:2) { f <- F[[j]]
  Y <- engine_sous_graine(20260927, t(vapply(1:2000,function(b) usp_simuler(f),numeric(8))))
  if (j==1) Y1 <- Y else Y2 <- Y
  mu <- log(f$beta*f$x)-1/(2*f$pi); E <- sweep(sweep(log(Y),2,mu),2,sqrt(f$pi),"*")
  pi0 <- apply(E,1,bartels_p_exacte); b <- br[br$jeu==names(F)[j],]; b <- b[order(b$b),]
  pm <- b[["p_mc:Bartels"]]
  for (a in c(.1,.05)) { ta <- c(.0961309524,.0470238095)[1+(a==.05)]; li <- c(.0932,.04474)[1+(a==.05)]
    cat(names(F)[j],a,"ideale tous",ci(sum(pi0<a),2000)); for(g in unique(b$regime)) cat(" |",g,ci(sum(pi0[b$regime==g]<a),sum(b$regime==g)))
    D <- (pm<a-1e-12)-(pi0<a); cat("\n   variable de controle: taux mc corrige", round(mean(D)+ta,4),"se",round(sd(D)/sqrt(2000),4),
      " discordances +",sum(D>0)," -",sum(D<0),"\n") } }
# 2. loi de RVN sous modele ajuste, jeux neufs (graine distincte), reajustement
pat <- bartels_p_exacte; B<-999
lis <- function(v){u<-sort(unique(round(v,9)));f<-tabulate(match(round(v,9),u),length(u))/length(v);hi<-rev(cumsum(rev(f)));lo<-cumsum(f)
 sapply(c(.1,.05),function(a){cc<-ceiling(round(a*(B+1)/2,9))-2;sum(f*(pbinom(cc,B,hi)+pbinom(cc,B,lo)))})}
f3 <- F$J2; f3$delta <- 0; f3$pi <- usp_pi(0,f3$gamma,f3$x)
f4 <- F$J2; f4$delta <- 1; f4$pi <- usp_pi(1,f4$gamma,f4$x)
P <- list(J1=F$J1,J2=F$J2,J2d0=f3); t0<-proc.time()[3]
for (k in names(P)) { f<-P[[k]]; Z <- engine_sous_graine(77000000+match(k,names(P)), t(vapply(seq_len(n1),function(b) usp_simuler(f),numeric(8))))
  r <- t(vapply(seq_len(n1),function(i){g<-usp_ajuster(f$x,Z[i,]); z<-if(!is.null(g$z)) g$z else sqrt(g$pi)*(log(Z[i,]/(g$beta*f$x))+1/(2*g$pi)); c(stat_bartels(z),bartels_p_exacte(z),g$delta)},numeric(3)))
  cat(k,"n",n1,"lissee propre",round(lis(r[,1]),4),"| p perm<.1",ci(sum(r[,2]<.1),n1),"<.05",ci(sum(r[,2]<.05),n1),"| duree",proc.time()[3]-t0,"\n")
  saveRDS(r,paste0("/tmp/claude-0/s/343136038069/scratchpad/visa677/r_",k,".rds")) }
# temoin : meme calcul sur des permutations pures, meme taille d'echantillon (biais de l'estimation des atomes)
w <- engine_sous_graine(77000009, replicate(200, lis(vapply(seq_len(n1),function(i) stat_bartels(sample(8)+0),0))))
cat("temoin permutation n",n1,"moyenne",round(rowMeans(w),4),"et",round(apply(w,1,sd),4),"\n")

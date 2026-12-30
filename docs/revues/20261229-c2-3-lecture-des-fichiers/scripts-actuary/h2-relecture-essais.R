source("R/charger_moteur.R"); charger_moteur()
T <- as.matrix(engine_lire_csv("tests/donnees/triangle_mw_trapeze.csv")); T <- apply(T,2,as.numeric)
C <- apply(as.matrix(engine_lire_csv("tests/donnees/triangle_mw.csv")),2,as.numeric)
i <- T[,1]; T <- T[,-1]; C <- C[,-1]
proj <- function(m, ou=function(a,b) TRUE){ for(a in 1:nrow(m)){d<-max(which(!is.na(m[a,])));for(b in seq_len(ncol(m))) if(b>d&&ou(a-1,b-1)) m[a,b]<-m[a,d]+10*(b-d)};m}
diag1 <- function(a,b) a+b==8
N <- function(k) c("N",paste0("N+",seq_len(k)))
tot <- rowSums(T,na.rm=TRUE); totC <- rowSums(C,na.rm=TRUE)
go <- function(lab, m, noms, avec_i=TRUE){
  d <- as.data.frame(if(avec_i) cbind(i,m) else m); names(d) <- if(avec_i) c("i",noms) else noms
  f <- tempfile(fileext=".csv"); write.csv(d,f,row.names=FALSE,na="")
  r <- engine_lire_triangle(engine_lire_csv(f))
  s <- if(isTRUE(r$ok)) { z <- run_engine(triangle=r$triangle, segment=1, methode="reserve2", B=99, seed=20260831, date_reference="2026-12-31"); if(isTRUE(z$ok)) format(z$parametre_final$sigma_usp,digits=10) else paste("KO",paste(z$validation$erreurs,collapse=" "))} else NA
  cat(sprintf("%-62s | ok=%s | %s | %s\n",lab,r$ok,s,if(!r$ok) substr(paste(r$erreurs,collapse=" // "),1,110) else paste(substr(r$avertissements_lecture,1,60),collapse="//")))
}

j <- paste0("j",0:5); jc <- paste0("j",0:7)
go("temoin", T, j)
go("trapeze complete N..", proj(T), N(5))
go("trapeze complete N->j0", proj(T), c("j0",N(5)[-1]))
go("carre complete N..", proj(C), N(7)); go("carre complete N->j0", proj(C), c("j0",N(7)[-1])); go("carre temoin", C, jc)
go("diag suivante N..", proj(T,diag1), N(5)); go("diag suivante N->j0", proj(T,diag1), c("j0",N(5)[-1]))
go("diag suivante N.., cellules projetees videes", T, N(5))
go("carre diag suivante N..", proj(C,diag1), N(7))
go("complete, N + Total", cbind(proj(T),tot), c(N(5),"Total")); 
go(" .. Total retire seulement", proj(T), N(5)); go(" .. N renomme seulement", cbind(proj(T),tot), c("j0",N(5)[-1],"Total"))
go(" .. les deux remedes", proj(T), c("j0",N(5)[-1]))
go("N + Total, N renomme seulement", cbind(T,tot), c("j0",N(5)[-1],"Total"))
go("N + Total 2024 (chiffre)", cbind(T,tot), c(N(5),"Total 2024"))
go(" .. N renomme j0 (suit le motif)", cbind(T,tot), c("j0",N(5)[-1],"Total 2024"))
go(" .. N->j0, Total 2024 retire", T, c("j0",N(5)[-1]))
go("annee1 + N..", T, N(5), TRUE)
go("0..4, ultime, complete", proj(T), c(0:4,"ultime")); go(" .. ultime->j5", proj(T), c(0:4,"j5")); go(" .. ultime->5", proj(T), 0:5)
go("N,1..5, complete", proj(T), c("N",1:5)); go(" .. N->j0", proj(T), c("j0",1:5)); go(" .. N->0", proj(T), 0:5)
go("carre complete + Total j0..", cbind(proj(C),totC), c(jc,"Total")); go("carre complete, Total retire", proj(C), jc)
an <- c(2015,2017:2023)
go("annee non cons. + N..", cbind(an,T), c("annee",N(5)), FALSE); go(" .. annee retiree", T, N(5), FALSE)
go("annee non cons., j0 complete", cbind(an,proj(T)), c("annee",j), FALSE)
inv <- 8:1; go("annee decroissante, lignes inversees", cbind(2024:2017,T[inv,]), c("annee",j), FALSE); go(" .. annee retiree", T[inv,], j, FALSE)
go("Primes avec i, N..", cbind(tot,T), c("Primes",N(5)))
go("titre 'premiere annee','j1'.. complete", proj(T), c("premiere annee",j[-1]))
go("une seule cellule projetee (a=8,j1), N", proj(T,function(a,b) a==7&&b==1), N(5))
go("projection sauf derniere ligne, N", proj(T,function(a,b) a<7), N(5))

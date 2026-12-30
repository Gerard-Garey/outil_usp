S <- "/tmp/claude-0/s/743482382977/scratchpad/"; source(paste0(S,"f718/R/charger_moteur.R")); P <- new.env(); charger_moteur(paste0(S,"f718/R/engine.R"),P)
STD <- P$usp_parametre_standard("reserve2",1,"II","nettes",NULL,"2026-12-31",NULL,NULL,NULL)$sigma_standard
sig <- function(tri) { tri[row(tri)+col(tri)>nrow(tri)+1] <- NA; aj <- P$mw_ajuster(tri); suppressWarnings(P$mw_parametre(aj,P$mw_msep(aj)$msep,STD,"long")$sigma_usp) }
rd <- function(n) as.matrix(read.csv(paste0(S,"f718/tests/donnees/",n),header=FALSE,colClasses="character",na.strings=character(0)))
v <- function(n,M) { f <- tempfile(); writeLines(apply(M,1,paste,collapse=","),f); r <- P$engine_lire_triangle(P$engine_lire_csv(f))
 cat(n,":",if (r$ok) sprintf("lu %dx%d %.10g avert.lect. %d",r$I+1,r$J+1,sig(r$triangle),length(r$avertissements_lecture)) else substr(r$erreurs[1],1,150),"\n"); invisible(r) }
h <- function(M,k,t) { M[1,k] <- t; M }
for (n in c("triangle_mw.csv","triangle_mw_trapeze.csv")) { M <- rd(n); k <- ncol(M); cat("=====",n,"\n"); v("sain",M)
 A <- h(M,1,"annee"); A[-1,1] <- 2017:2024; r <- v("annee",A); if (k==9) cat(r$erreurs,"\n"); v(" remede i",h(A,1,"i"))
 B <- cbind(M[,1],A); v("i + annee",B); v(" remede retirer",B[,-2]); v(" remede i a tort (i deja la)",h(B,2,"i"))
 C <- cbind(M[,-1],A[,1]); v("annee en dernier",C); v(" remede i",h(C,k,"i"))
 V <- h(A,1,""); v("titre vide",V); v(" remede i",h(V,1,"i"))
 N <- cbind(c("num",1:8),A); v("num + annee",N); N1 <- h(N,1,"i"); v(" num -> i",N1); v(" puis annee retiree",N1[,-2])
 # transpose : lignes = developpement, colonnes = annees d'accident
 T <- t(M[-1,-1]); J <- nrow(T)
 for (tt in c("AY","num")) { X <- rbind(c("dev",if (tt=="AY") paste0("AY",2017:2024) else 1:8),cbind(0:(J-1),T)); v(paste("transpose, titres",tt),X)
  R <- t(X); R[1,1] <- "i"; if (tt=="AY") R[-1,1] <- 2017:2024; v(" remede : transposer",R); R[1,1] <- "annee"; v(" transposer, coin garde 'annee'",R); R[1,1] <- "dev"; v(" transposer, coin garde 'dev'",R) }
 # montants consecutifs sous titre sans chiffre
 Z <- M; for (a in 2:9) for (b in 2:k) if (nzchar(Z[a,b])) Z[a,b] <- sprintf("%d",round((8+a)*as.numeric(M[a,b])/as.numeric(M[a,2])))
 v("montants 10..17 sous j0",Z); Y <- h(Z,2,"initial"); v("montants sous 'initial'",Y); v(" remede j0",h(Y,2,"j0")) }

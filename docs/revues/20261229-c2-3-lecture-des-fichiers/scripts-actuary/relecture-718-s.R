C <- "/tmp/claude-0/s/743482382977/scratchpad/audit718b/"; W <- "/tmp/claude-0/s/743482382977/scratchpad/act718rel/"
source(paste0(C,"R/charger_moteur.R")); P <- new.env(); charger_moteur(paste0(C,"R/engine.R"),P); A <- new.env(); charger_moteur(paste0(W,"engine_av.R"),A); N <- new.env(); charger_moteur(paste0(W,"engine_n.R"),N)
rd <- function(n){m<-as.matrix(read.csv(paste0(C,"tests/donnees/",n),header=FALSE,colClasses="character",na.strings=character(0)));unname(m)}
Q <- rd("triangle_mw.csv"); Z <- rd("triangle_mw_trapeze.csv"); f <- tempfile()
go <- function(n,M,sig=TRUE){ writeLines(apply(M,1,paste,collapse=","),f); d <- P$engine_lire_csv(f); cat("\n##",n)
 for (e in c("A","P","N")) { E <- get(e); r <- E$engine_lire_triangle(d); s <- if (r$ok && sig && e!="N") {x <- suppressWarnings(E$run_engine(methode="reserve2",triangle=r$triangle,segment=1,annexe="II",B=99,seed=1,date_reference="2026-12-31")); format(x$parametre_final$sigma_usp,digits=10)} else ""
 cat("\n ",c(A="avant",P="apres",N="propose")[[e]],":",if(r$ok) paste("lu",s,"| avert.:",paste(r$avertissements_lecture,collapse=" / ")) else r$erreurs) } }
T1 <- t(Q); T1[1,1] <- "dev"; T1[1,-1] <- 1:8; T1[-1,1] <- 0:7
go("transpose carre dev, titres 1..8",T1,FALSE); T1[1,1] <- "i"; go("  remede i",T1); T1[1,1] <- "";T1[1,-1] <- paste0("AY",2017:2024); go("transpose, titres AY",T1,FALSE); T1[1,1]<-"i"; go(" remede i",T1,FALSE)
M <- Z; M[1,1] <- "annee"; go("trapeze annee 1..8",M); M[-1,1] <- 2017:2024; go("trapeze annee 2017..",M)
M <- Z; go("trapeze jours",{M[1,-1] <- c(365,730,1095,1461,1826,2191);M}); M <- Z; M[1,1]<-"annee1"; M[-1,1]<-2017:2024; go("annee1",M)

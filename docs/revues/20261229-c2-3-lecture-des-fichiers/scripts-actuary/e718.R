R0 <- "/tmp/claude-0/s/743482382977/scratchpad/regen/"; source(paste0(R0,"R/charger_moteur.R")); P <- new.env(); charger_moteur(paste0(R0,"R/engine.R"),P); A <- new.env(); charger_moteur("engine_avant.R",A)
cat("md5", tools::md5sum(paste0(R0,"R/engine.R")), "\n")
Z <- as.matrix(read.csv(paste0(R0,"tests/donnees/triangle_mw_trapeze.csv"),header=FALSE,colClasses="character",na.strings=character(0)))
ec <- function(M) { f <- tempfile(); writeLines(apply(M,1,paste,collapse=","),f); f }
v <- function(n,M) { f <- ec(M); d <- tryCatch(P$engine_lire_csv(f), error=function(e) conditionMessage(e)); if (is.character(d)) return(cat("##",n,": lecture refusee :",substr(d,1,90),"\n"))
 a <- A$engine_lire_triangle(d); p <- P$engine_lire_triangle(d)
 cat("##",n,"| avant",a$ok,a$I+1,"x",a$J+1,"| apres",p$ok,"\n   avert. avant:",substr(a$avertissements,1,170),"\n   avert. lecture avant:",substr(a$avertissements_lecture,1,120),"\n   apres:",substr(c(p$erreurs),1,170),"\n") }
v("sans en-tete ni i",Z[-1,-1]); v("sans en-tete, annees",Z[-1,])
t <- function(h) { M <- Z; M[1,-1] <- h; M }
v("5..0",t(5:0)); v("repete",t(c(0,1,1,2,3,4))); v("500",t(rep(500,6)))
v("12 24 48.., colonne omise",t(c(12,24,36,48,60,72))[,-4]); v("0,1,2,3,4,4",t(c(0:4,4)))
v("remede : j0.. sans i",rbind(paste0("j",0:5),Z[-1,-1])); v("remede : i, j0.. ajoute a un fichier sans i",Z[-1,-1] |> (\(x) rbind(c("i",paste0("j",0:4)),x))())
f <- ec(Z[-1,-1]); writeLines(c("i,j0,j1,j2,j3,j4,j5",readLines(f)),f); cat("remede litteral, fichier sans i :", tryCatch({P$engine_lire_csv(f);"lu"},error=function(e) substr(conditionMessage(e),1,90)),"\n")

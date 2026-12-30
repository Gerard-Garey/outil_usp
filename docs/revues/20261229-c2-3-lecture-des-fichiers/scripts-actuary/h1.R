S <- "/tmp/claude-0/s/743482382977/scratchpad/"; source(paste0(S,"audit718/R/charger_moteur.R"))
A <- new.env(); charger_moteur(paste0(S,"audit718/R/engine.R"),A); P <- new.env(); charger_moteur(paste0(S,"act717/h1/R/engine.R"),P)
SSTD <- A$usp_parametre_standard("reserve2",1,"II","nettes",NULL,"2026-12-31",NULL,NULL,NULL)$sigma_standard
sig <- function(tri) { tri[row(tri)+col(tri) > nrow(tri)+1] <- NA; aj <- A$mw_ajuster(tri); suppressWarnings(A$mw_parametre(aj, A$mw_msep(aj)$msep, SSTD, "long")$sigma_usp) }
rd <- function(n) as.matrix(read.csv(paste0(S,"audit718/tests/donnees/",n),header=FALSE,colClasses="character",na.strings=character(0)))
Q <- rd("triangle_mw.csv"); Z <- rd("triangle_mw_trapeze.csv")
regA <- function(M) { h <- suppressWarnings(as.numeric(M[1,])); c1 <- suppressWarnings(as.numeric(M[-1,1])); is.na(h[1]) && trimws(M[1,1])!="i" && all(is.finite(h[-1])) && max(diff(h[-1]))==min(diff(h[-1])) && all(is.finite(c1)) && all(diff(c1)==1) }
v <- function(n,M) { f <- tempfile(); writeLines(apply(M,1,paste,collapse=","),f); d <- A$engine_lire_csv(f); a <- A$engine_lire_triangle(d); p <- P$engine_lire_triangle(d)
 cat("##",n,"|",if(a$ok) sprintf("lu %dx%d %.10g, avert. lecture %d",a$I+1,a$J+1,tryCatch(sig(a$triangle),error=function(e) NA),length(a$avertissements_lecture)) else paste("refuse :",substr(a$erreurs[1],1,110)),"| regle audit :",regA(M),"| ma regle :",if(p$ok) "lu" else substr(p$erreurs[1],1,60),"\n"); invisible(p) }
t1 <- function(M,h=M[1,1],i=M[-1,1],hd=M[1,-1]) { M[1,1] <- h; M[-1,1] <- i; M[1,-1] <- hd; M }
an <- 2017:2024
cat("controle", sig(A$engine_lire_triangle(A$engine_lire_csv(paste0(S,"audit718/tests/donnees/triangle_mw_trapeze.csv")))$triangle),"\n")
for (o in c("Z","Q")) { M <- get(o); k <- ncol(M)-1
 v(paste(o,"annee 1..8, j0.."),t1(M,"annee")); v(paste(o,"annee 2017.., j0.."),t1(M,"annee",an)); v(paste(o,"vide 1..8, j0.."),t1(M,"")); v(paste(o,"vide 2017.., 0.."),t1(M,"",an,0:(k-1))); v(paste(o,"annee 2017.., 0.."),t1(M,"annee",an,0:(k-1)))
 v(paste(o,"Colonne1.., 2017.."),t1(M,"Colonne1",an,paste0("Colonne",2:(k+1)))); v(paste(o,"annee en dernier"),cbind(M[,-1],c("annee",an))); v(paste(o,"i puis annee"),cbind(M[,1],c("annee",an),M[,-1]))
 v(paste(o,"annee en numeros de serie de dates"),t1(M,"annee",as.integer(as.Date(paste0(an,"-12-31"))-as.Date("1899-12-30"))))
 v(paste(o,"titres 365,730.."),t1(M,hd=as.integer(cumsum(rep(c(365,365,365,366),2)))[1:k])); v(paste(o,"titres dates"),t1(M,hd=as.integer(as.Date(paste0(2017:2024,"-12-31"))-as.Date("1899-12-30"))[1:k])); v(paste(o,"titres 0.33.."),t1(M,hd=round((1:k)/3,2))); v(paste(o,"titres 12.."),t1(M,hd=12*(1:k))) 
 v(paste(o,"sain"),M); v(paste(o,"sain sans i"),M[,-1]) }
M <- Q; x <- 10:17; for (r in 2:9) for (j in 2:9) if (nzchar(M[r,j])) M[r,j] <- sprintf("%d",round(x[r-1]*as.numeric(Q[r,j])/as.numeric(Q[r,2])))
p <- v("carre, montants entiers C(i,0) = 10..17",M); cat(p$erreurs,"\n")
M2 <- M; M2[-1,-1][nzchar(M2[-1,-1])] <- paste0(M2[-1,-1][nzchar(M2[-1,-1])],"000"); v("le meme x 1000",M2)
# faux positifs : arrondi des triangles du depot a des unites grossieres
n <- 0; fp <- 0; for (f in c("triangle_mw.csv","triangle_mw_trapeze.csv","triangle_mw_volatil.csv")) { c0 <- as.numeric(rd(f)[-1,2]); for (u in 10^seq(-1,3,length=2000)) { n <- n+1; y <- round(c0/u); fp <- fp + (all(diff(y)==1)) } }; cat("arrondis :",fp,"sur",n,"\n")
for (f in list.files(c(paste0(S,"audit718/tests/donnees"),paste0(S,"audit718/docs/revues")),pattern="[.](csv|xlsx)$",recursive=TRUE,full.names=TRUE)) { d <- tryCatch(if (grepl("xlsx$",f)) A$engine_lire_xlsx(f) else A$engine_lire_csv(f),error=function(e) NULL); if (is.null(d)) next; a <- A$engine_lire_triangle(d); q <- P$engine_lire_triangle(d); assign("nf",get0("nf",ifnotfound=0)+1); if (a$ok) assign("na",get0("na",ifnotfound=0,inherits=FALSE)+1); if (!identical(a,q)) cat("ECART",f,a$ok,q$ok,"\n") }; cat("fichiers",nf,"acceptes",na,"\n")
M <- t1(Z,"annee",an); f <- tempfile(); writeLines(apply(M,1,paste,collapse=","),f)
for (w in 1:2) { if (w==2) { M <- t1(Z,"annee",as.integer(as.Date(paste0(an,"-12-31"))-as.Date("1899-12-30"))); writeLines(apply(M,1,paste,collapse=","),f) }
r <- suppressWarnings(A$run_engine(methode="reserve2",triangle=A$engine_lire_triangle(A$engine_lire_csv(f))$triangle,segment=1,annexe="II",B=99,seed=1,date_reference="2026-12-31")); cat("run_engine",c("millesimes","dates")[w],r$ok,format(r$parametre_final$sigma_usp,digits=10),substr(r$validation$erreurs,1,300),"\n") }

source("/tmp/claude-0/s/692004940939/scratchpad/mes/lire.R"); source("tests/outils_classes_simulees.R"); i64 <- simuler_integer64
d <- read.csv("tests/donnees/donnees_ln.csv"); d2 <- read.csv("tests/donnees/donnees_ln_interieur.csv")
g <- function(d, ...) tryCatch({ r <- suppressWarnings(run_engine(d$xt,d$yt,methode="premium",annexe="II",date_reference="2026-12-31",nature_donnees="brutes",...)); if(!r$ok) return(paste("REFUS:", paste(substr(r$validation$erreurs,1,400),collapse=" | "))); l<-Filter(function(l) grepl("TOST",l$test),r$tests)[[1]]; paste(r$metadata$T, sprintf("%.10f",r$parametre_final$sigma_usp), sprintf("%.4f",l$p_asymptotique), l$verdict) }, error=function(e) paste("ERREUR:", substr(conditionMessage(e),1,160)))
v <- function() { cat("T=6:", g(d,segment=1,B=99,T=i64(6)), "\nDelta:", g(d2,segment=1,B=99,delta_equiv=i64(9)), "\ntheta:", g(d,segment=1,B=99,theta_equiv=i64(1)), "\n")
 cat("B:", g(d,segment=1,B=i64(99)), "\nseed:", g(d,segment=1,B=99,seed=i64(1)), "\nalpha:", g(d,segment=1,B=99,alpha=i64(1)), "\nsegment:", g(d,B=99,segment=i64(1)), "\nsigma:", g(d,segment=1,B=99,sigma_standard=i64(1)), "\n") }
cat("bit64 non charge\n"); v(); cat("bit64 charge (methodes simulees)\n"); avec_methodes(METHODES_INTEGER64, v())
cat("as.double sans bit64 :", format(as.double(i64(9))), " ; accepte :", g(d2,segment=1,B=99,delta_equiv=as.double(i64(9))), "\n")
cat("references : ", g(d,segment=1,B=99,T=6), "|", g(d,segment=1,B=99), "|", g(d2,segment=1,B=99,delta_equiv=9), "\n")
Z <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw_trapeze.csv"))$triangle; cat("trapeze", dim(Z), sigt(Z), "; sans 2 lignes", sigt(Z[-(1:2),]), "; 7x6", sigt(Z[-8,]), "\n")
T <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw.csv"))$triangle; cat("triangle", sigt(T), "; 8x7", sigt(T[,-8]), "; 8x6", sigt(T[,1:6]), "; 7 ans", sig(d$xt[-8], d$yt[-8]), "\n")
for (w in list(d[1:5,])) { r <- run_engine(w$xt,w$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99); print(r$validation$avertissements) }
# ligne des volumes resserres : verdict Pitman

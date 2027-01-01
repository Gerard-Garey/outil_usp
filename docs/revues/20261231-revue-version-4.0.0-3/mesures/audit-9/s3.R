setwd("/tmp/claude-0/s/250433500012/scratchpad/clone-audit"); S <- "/tmp/claude-0/s/250433500012/scratchpad/audit-fin/"
source("R/charger_moteur.R"); ch <- function(f){e<-new.env(parent=globalenv());charger_moteur(f,dans=e);e}
N <- ch("R/engine.R"); A <- ch(paste0(S,"e48.R")); source("tests/outils_classes_simulees.R"); i <- simuler_integer64
r <- N$engine_lire_donnees_csv(N$engine_lire_xlsx(paste0(S,"x/19_array_vertical.xlsx"))); cat("array vertical: ok",r$ok," n",r$n,"\n")
d <- read.csv("tests/donnees/donnees_ln.csv"); tri <- as.matrix(read.csv("tests/donnees/triangle_mw.csv")[,-1])
p <- list(segment=1,annexe="II",B=99,date_reference="2026-12-31")
ln <- function(m,x,y,...) do.call(m$run_engine, modifyList(c(list(x,y,methode="premium",nature_donnees="brutes"),p), list(...)))
net <- function(z){ z$metadata$duree <- NULL; z$metadata$date <- NULL; z$metadata[grep("date|heure|duree|horod|empreinte|temps", names(z$metadata))] <- NULL; z }
for (T in list(NULL,5,6)) { a<-net(ln(A,d$xt,d$yt,T=T)); b<-net(ln(N,d$xt,d$yt,T=T)); cat("LN T",T,": identique",identical(a,b)," s=",format(b$parametre_final$sigma_usp,digits=10),"\n"); if(!identical(a,b)) print(all.equal(a,b)) }
a<-net(do.call(A$run_engine,c(list(methode="reserve2",triangle=tri,nature_donnees="nettes"),p))); b<-net(do.call(N$run_engine,c(list(methode="reserve2",triangle=tri,nature_donnees="nettes"),p))); cat("MW identique",identical(a,b)," s=",format(b$parametre_final$sigma_usp,digits=10),"\n"); if(!identical(a,b)) print(head(all.equal(a,b)))
V <- ch(paste0(S,"e400.R")); f <- function(...) { z <- tryCatch(ln(V,d$xt,d$yt,...),error=function(e) conditionMessage(e)); if(is.character(z)) substr(z,1,150) else paste("ok",z$ok,"T",z$metadata$T,"s",format(z$parametre_final$sigma_usp,digits=10), paste(z$validation$erreurs,collapse="|")) }
cat("v4.0.0 delta i64:", f(delta_equiv=i(9)),"\n"); cat("v4.0.0 theta i64(1):", f(theta_equiv=i(1)),"\n"); cat("v4.0.0 T i64(6) sans bit64:", f(T=i(6)),"\n")
cat("v4.0.0 T i64(6) bit64:", avec_methodes(METHODES_INTEGER64, f(T=i(6))),"\n"); cat("v4.0.0 delta bit64:", avec_methodes(METHODES_INTEGER64, f(delta_equiv=i(9))),"\n"); cat("v4.0.0 theta bit64:", avec_methodes(METHODES_INTEGER64, f(theta_equiv=i(1))),"\n")

# Script de mesure archive (avis d'actuary sur #670, 25/12/2026, tete 74674d9), verse tel
# quel sous cet en-tete. Hors CI. Le repertoire S contenait engine_v400.R (R/engine.R de
# l'etiquette v4.0.0) et les prototypes ecrits par prototypes_670.py : l'adapter pour rejouer.
S <- "/tmp/claude-0/s/598891991756/scratchpad/"; source("R/charger_moteur.R")
v <- charger_moteur(paste0(S,"engine_v400.R"),new.env()); t <- charger_moteur("R/engine.R",new.env()); A <- charger_moteur(paste0(S,"engine_A.R"),new.env()); B <- charger_moteur(paste0(S,"engine_B.R"),new.env())
ln <- read.csv("tests/donnees/donnees_ln.csv"); tr <- read.csv("tests/donnees/triangle_mw.csv")
tri <- as.matrix(tr[, setdiff(names(tr),"i")]); storage.mode(tri) <- "double"; tri <- unname(tri)
rec <- function(a,b,p="") { if (identical(a,b)) return(character(0)); if (is.list(a)&&is.list(b)&&length(a)==length(b)&&length(a)) unlist(lapply(seq_along(a),function(i) rec(a[[i]],b[[i]],paste0(p,"$",if(is.null(names(a))) i else names(a)[i])))) else p }
for (m in c("premium","reserve1","reserve2")) { ar <- c(if (m=="reserve2") list(triangle=tri) else list(xt=ln$xt,yt=ln$yt), list(methode=m,segment=1,annexe="XIV",date_reference="2026-12-31",activite_perequation=FALSE,B=99,nature_donnees=if (m=="premium") "brutes"))
 a <- do.call(v$run_engine,ar); b <- do.call(t$run_engine,ar); a$metadata[c("horodatage","duree_sec")]<-NULL; b$metadata[c("horodatage","duree_sec")]<-NULL
 cat(m,":",rec(a,b),"\n"); if (m=="premium") {print(names(a$validation)); print(a$validation$avertissements)}
 ta<-v$engine_table_tests(a);tb<-t$engine_table_tests(b); cat(" verdicts identiques:",identical(ta$verdict,tb$verdict),"\n"); i<-which(!mapply(identical,ta$verdict,tb$verdict)); print(cbind(substr(ta$test[i],1,60),ta$verdict[i],tb$verdict[i])) }
# T de 5 a 8, donnees reelles, et reserve2 a petites tailles
for (T in 5:8) for (m in c("premium","reserve1")) { f<-function(p) A$run_engine(xt=ln$xt,yt=ln$yt,methode=m,segment=1,annexe="XIV",T=T,date_reference="2026-12-31",B=99,nature_donnees=if (m=="premium") "brutes",activite_perequation=p)
 x<-f("entierement");y<-f(FALSE); cat(T,m,"c",x$parametre_final$credibilite,"est",sprintf("%.10f",x$parametre_final$sigma_estime),"FALSE",sprintf("%.10f",y$parametre_final$sigma_usp),"entier",sprintf("%.10f",x$parametre_final$sigma_usp),"ecart",sprintf("%.8f",x$parametre_final$sigma_usp-y$parametre_final$sigma_usp),sprintf("%.1f%%",100*(x$parametre_final$sigma_usp/y$parametre_final$sigma_usp-1)),"\n")}
# engine_valider_declarations : enumeration sous A contre la tete
S16<-t$SEGMENTS; n<-0;dif<-character(0);autre<-0
etats <- list(absente=NULL,faux=FALSE,vrai=TRUE)
for (m in c("premium","reserve1","reserve2")) for (i in 1:nrow(S16)) for (d in c("2026-12-31","2027-01-30")) for (nd in if (m=="premium") c("brutes","nettes") else "nettes") for (k in 1:5) {
  p <- if (k==1) NULL else list(NULL,FALSE,TRUE,"entierement","en_partie")[[k]]
  g<-function(e) e$engine_valider_declarations(m,S16$segment[i],S16$annexe[i],nd,d,reassurance_np=FALSE,cdd_qualifiante=FALSE,activite_perequation=p)
  a<-g(A); n<-n+1; if (k<=3) {h<-g(t); if (!identical(a[names(h)],h)) autre<-autre+1} else {
   u<-A$engine_valider_declarations(m,S16$segment[i],S16$annexe[i],nd,d,reassurance_np=FALSE,cdd_qualifiante=FALSE,activite_perequation=FALSE); if (!identical(a$ok,u$ok) || !is.na(a$sigma_acte)) dif<-union(dif,paste(S16$cle[i],p)) }}
cat("enumeres",n,"| etats 4.0.0 differents de la tete:",autre,"| etats nouveaux avec effet:",dif,"\n")
# references
source("tests/outils_tests.R")

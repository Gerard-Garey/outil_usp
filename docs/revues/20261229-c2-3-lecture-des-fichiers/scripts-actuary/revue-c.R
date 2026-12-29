R <- "/tmp/claude-0/s/743482382977/scratchpad/revue-actu"
source(file.path(R,"R/charger_moteur.R")); charger_moteur(file.path(R,"R/engine.R"))
cat("md5", tools::md5sum(file.path(R,"R/engine.R")), R.version.string, "\n")
D <- file.path(R,"tests/donnees")
ln <- function(l){ if(!l$ok) return(paste("REFUS:",substr(paste(l$erreurs,collapse=" | "),1,220)))
  r <- run_engine(xt=l$xt,yt=l$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",T=length(l$xt),B=99,seed=20260831)
  if(!r$ok) return(paste("REFUS moteur",paste(r$validation$erreurs,collapse="|"))); format(r$parametre_final$sigma_usp,digits=10)}
tr <- function(l){ if(!l$ok) return(paste("REFUS:",substr(paste(l$erreurs,collapse=" | "),1,220)))
  r <- run_engine(methode="reserve2",triangle=l$triangle,segment=1,annexe="II",date_reference="2026-12-31",B=99,seed=20260831)
  if(!r$ok) return(paste("REFUS moteur",paste(r$validation$erreurs,collapse="|")))
  paste(format(r$parametre_final$sigma_usp,digits=10)," dim",paste(dim(l$triangle),collapse="x")," avL:",paste(substr(l$avertissements_lecture,1,70),collapse="|")," av:",paste(substr(r$validation$avertissements,1,60),collapse="|"))}
X <- function(f) tryCatch({d<-engine_lire_xlsx(f); paste("[",attr(d,"feuille_lue"),"]", d$xt[1], ln(engine_lire_donnees_csv(d)))}, error=function(e) paste("ERR",class(e)[1],substr(conditionMessage(e),1,230)))
for (f in c(list.files(pattern="xlsx$"),list.files("lo",full.names=TRUE))) cat(f,"=>",X(f),"\n")
s("bin", {n<-0;for(g in 1:200){set.seed(g);f<-tempfile();writeBin(as.raw(sample(1:255,2000,TRUE)),f);r<-tryCatch(engine_lire_csv(f),usp_refus_lecture=function(e)"r",error=function(e)"e");n<-n+identical(r,"r")};n})
s("CSV vide",engine_lire_csv(w(character(0))))
s("usp_lire_vecteur",usp_lire_vecteur(w(c("xt","1,2","3"))))

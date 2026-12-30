R0<-"/tmp/claude-0/s/743482382977/scratchpad/actu-doc/"; setwd(paste0(R0,"repo")); source("R/charger_moteur.R"); charger_moteur()
W<-paste0(R0,"s/")
rl <- function(l) run_engine(xt=l$xt,yt=l$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99,seed=20260831)
for (f in c("deux","t_maj","t_autre","t_vide","t_sansrel","t_apres")) cat(f,"=>",tryCatch({d<-engine_lire_xlsx(paste0(W,f,".xlsx"));l<-engine_lire_donnees_csv(d);paste("feuille",attr(d,"feuille_lue"),"xt1",l$xt[1],"sigma",format(rl(l)$parametre_final$sigma_usp,digits=10))},error=function(e)paste("ERR",substr(conditionMessage(e),1,200))),"\n")
# regle neutralisee
e<-environment(run_engine); 
e$.motif_colonne_en_plus <- function(...) character(0)
s<-function(d){l<-e$engine_lire_triangle(d);if(!l$ok)return(paste(l$erreurs,collapse="|"));paste(paste(dim(l$triangle),collapse="x"),format(e$run_engine(methode="reserve2",triangle=l$triangle,segment=1,annexe="II",date_reference="2026-12-31",B=99,seed=20260831)$parametre_final$sigma_usp,digits=10))}
lire <- function(n) read.csv(file.path("tests/donnees",n),check.names=FALSE,colClasses="character")
tot<-function(d) format(rowSums(suppressWarnings(sapply(d[-1],as.numeric)),na.rm=TRUE),digits=15,trim=TRUE)
TRA<-lire("triangle_mw_trapeze.csv");VOL<-lire("triangle_mw_volatil.csv")[1:7]; print(names(VOL))
cat("neutralise trapeze:",s(TRA)," Total:",s(cbind(TRA,Total=tot(TRA))),"\nneutralise volatil:",s(VOL)," Total:",s(cbind(VOL,Total=tot(VOL))),"\n")
# corpus : balises sheet sans relation
fs<-list.files(c("tests","docs"),pattern="\\.xlsx$",recursive=TRUE,full.names=TRUE); n<-0;orph<-character(0)
for(f in fs){t<-tempfile();r<-try({unzip(f,exdir=t);wb<-paste(readLines(file.path(t,"xl/workbook.xml"),warn=FALSE),collapse="\n");rr<-paste(readLines(file.path(t,"xl/_rels/workbook.xml.rels"),warn=FALSE),collapse="\n")
 ids<-sub('.*r:id="','',sub('"$','',regmatches(wb,gregexpr('<sheet [^>]*?r:id="[^"]*"',wb,perl=TRUE))[[1]]));rid<-sub('"$','',sub('.* Id="','',regmatches(rr,gregexpr('<Relationship [^>]*? Id="[^"]*"',rr,perl=TRUE))[[1]]));if(!length(ids))cat("? ",f,"\n");if(!all(ids%in%rid))orph<-c(orph,f)},silent=TRUE);if(inherits(r,"try-error"))cat("illisible",f,"\n") else n<-n+1}
cat("classeurs examines",n,"orphelins",length(orph),orph,"\n")

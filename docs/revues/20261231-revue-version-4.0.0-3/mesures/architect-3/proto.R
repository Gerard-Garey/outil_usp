source("R/charger_moteur.R"); charger_moteur(); E <- environment(run_engine)
# prototype minimal, hors depot : lignes a cellule a valeur et hidden vrai
f <- function(p){ d<-tempfile();dir.create(d);on.exit(unlink(d,recursive=TRUE)); a<-E$.xlsx_admettre(p,d,TRUE); j<-E$.xlsx_jetons(a$xml); cc<-a$cellules
 v <- !is.na(cc$v)|cc$is; r <- which(j$nom=="row"&j$genre!="f"); k<-findInterval(cc$deb[v], j$deb[r])
 h <- vapply(j$tok[r],E$.xlsx_attribut,"",nom="hidden",local=FALSE,USE.NAMES=FALSE) %in% c("1","true")
 lig <- unique(sub("^[A-Z]+","",cc$ref[v][h[k]]))
 cl <- which(j$nom=="col"&j$genre!="f"); g<-function(n) vapply(j$tok[cl],E$.xlsx_attribut,"",nom=n,local=FALSE,USE.NAMES=FALSE)
 cv <- sort(unique(E$.xlsx_colonnes(sub("[0-9]+$","",cc$ref[v]))))
 if(length(cl)){hh<-g("hidden")%in%c("1","true");mi<-as.numeric(g("min"))[hh];ma<-as.numeric(g("max"))[hh]; cm<-cv[vapply(cv,function(x)any(mi<=x&x<=ma),NA)]} else cm<-integer(0)
 cat(basename(dirname(p)),basename(p),"lignes:",lig,"colonnes:",cm,"\n")}
for(p in c(Sys.glob("../x/*.xlsx"),Sys.glob("../lo/*.xlsx"),Sys.glob("../y/*.xlsx"),Sys.glob("../loy/*.xlsx"))) f(p)
n<-0; for(p in list.files("tests/donnees/classeurs",pattern="xlsx$",recursive=TRUE,full.names=TRUE)) {n<-n+1; invisible(capture.output(f(p)->z) -> o); if(!grepl("lignes: colonnes: *$",o)) cat("CORPUS",o,"\n")}; cat(n,"classeurs du corpus\n")

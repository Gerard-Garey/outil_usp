source("depot/R/charger_moteur.R"); ch <- function(f){e<-new.env(parent=globalenv());charger_moteur(f,dans=e);e}
AV<-ch("mes/engine_avant.R"); AP<-ch("depot/R/engine.R")
for(f in c(list.files("mes/x",full.names=TRUE),list.files("mes/lo",pattern="xlsx$",full.names=TRUE))) for(m in c("AV","AP")){
 r<-tryCatch(get(m)$engine_lire_xlsx(f),error=function(e)conditionMessage(e))
 cat(m,basename(dirname(f)),basename(f),if(is.character(r))substr(r,1,130) else sprintf("LU %dx%d derniere %s",nrow(r),ncol(r),paste(unlist(r[nrow(r),]),collapse=" ")),"\n")}

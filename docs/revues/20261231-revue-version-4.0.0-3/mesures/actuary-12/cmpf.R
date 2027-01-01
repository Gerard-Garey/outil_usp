lire<-function(ref){f<-tempfile(); if(is.null(ref)) return("R/engine.R"); system(paste0("git show ",ref,":R/engine.R > ",f)); f}
ref<-commandArgs(TRUE)[1]
ob<-function(f){e<-parse(f,keep.source=FALSE); n<-vapply(e,function(z) if(is.call(z)&&as.character(z[[1]])%in%c("<-","=")&&is.name(z[[2]])) as.character(z[[2]]) else "",""); setNames(as.list(e),n)}
a<-ob(lire(ref)); print(tools::md5sum(lire(ref))); b<-ob("R/engine.R")
n<-intersect(names(a),names(b)); n<-n[nzchar(n)]
ch<-n[!vapply(n,function(k) identical(a[[k]],b[[k]]),NA)]
print(ch)
q<-c("usp_ajuster","usp_objectif","usp_gradient_optim","usp_kkt_satisfaite","usp_controles_numeriques","usp_condition_premier_ordre","usp_pas_newton_borne","usp_hessienne","usp_hessienne_libre","usp_simuler","mk_p_exacte","usp_regime"); print(setNames(q%in%ch,q)); print(q%in%n)

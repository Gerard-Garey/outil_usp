R <- "/tmp/claude-0/s/133555905580/scratchpad/act2/depot/R/charger_moteur.R"
source(R)
mk <- function(f){e<-new.env(); charger_moteur(f,e); e}
A<-mk("avant.R");P<-mk("apres.R")
ess<-function(m,f,me){ t<-tryCatch(m$engine_lire_xlsx(f),error=function(e)e)
 if(inherits(t,"error")) return(paste0("REFUS[",class(t)[1],"] ",substr(conditionMessage(t),1,150)))
 v<-if(me=="reserve2") m$engine_lire_triangle(t) else m$engine_lire_donnees_csv(t)
 if(!v$ok) return(paste("REFUS interp :",substr(paste(v$erreurs,collapse=" "),1,110)))
 a<-list(segment=1,annexe="II",B=99,seed=20260831,date_reference="2026-12-31",methode=me)
 a<-c(a,if(me=="reserve2")list(triangle=v$triangle) else list(xt=v$xt,yt=v$yt,T=length(v$xt)),if(me=="premium")list(nature_donnees="brutes"))
 r<-suppressWarnings(do.call(m$run_engine,a)); if(!isTRUE(r$ok)) return(paste("non ok",r$validation$erreurs))
 paste(sprintf("%.10g",r$parametre_final$sigma_usp), if(!is.null(k<-attr(t,"colonnes_masquees")))paste("attr",paste(k,collapse=","))else "") }
for(f in c("f/col_TRUE_sansmin.xlsx","f/col_TRUE_vide.xlsx")) cat(f,"\n",tryCatch({P$engine_lire_xlsx(f);"lu"},error=conditionMessage),"\n")

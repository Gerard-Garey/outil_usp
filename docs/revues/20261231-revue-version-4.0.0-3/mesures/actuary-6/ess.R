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
fs<-c(sort(list.files("f",full.names=TRUE)),list.files("lo",full.names=TRUE))
for(f in fs) for(me in if(grepl("tri|tra",f))"reserve2" else if(grepl("anc|/ln\\.",f)) c("premium","reserve1") else "premium")
 cat(sprintf("%-28s %-8s\n   avant %s\n   apres %s\n",f,me,ess(A,f,me),ess(P,f,me)))
cat("\n--- attribut perime\n")
l<-function(d){v<-P$engine_lire_donnees_csv(d);if(v$ok)"lu" else substr(v$erreurs[1],1,60)}
d<-P$engine_lire_xlsx("f/noteA_mA.xlsx");print(attr(d,"colonnes_masquees"));cat("note(A) masquee, tel quel:",l(d),"\n");d$note<-NULL;cat("puis note<-NULL:",l(d),"\n")
d<-P$engine_lire_xlsx("f/noteA_mD.xlsx");print(attr(d,"colonnes_masquees"));cat("yt(D) masquee, tel quel:",l(d),"\n");e<-d;e$note<-NULL;cat("puis note<-NULL:",l(e),"\n")
ops<-list(sel=function(d)d[,c("t","xt","yt")],sel1=function(d)d[c("t","xt","yt")],moins1=function(d)d[-1],sub=function(d)subset(d,select=-note),dbl=function(d){d[["note"]]<-NULL;d},within=function(d)within(d,rm(note)),lignes=function(d)d[1:8,],ordre=function(d)d[order(-d$t),],head=function(d)head(d,8),transform=function(d)transform(d,xt=xt),adf=function(d)as.data.frame(d),rbind=function(d)rbind(d[1:4,],d[5:8,]),noms=function(d){names(d)<-toupper(names(d));names(d)<-tolower(names(d));d})
for(n in names(ops)){x<-ops[[n]](d);cat(sprintf("%-10s attr=%s  -> %s\n",n,paste(attr(x,"colonnes_masquees"),collapse=","),l(x)))}

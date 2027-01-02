source("R/charger_moteur.R"); charger_moteur()
set.seed(1); d<-data.frame(t=2015:2024,xt=c(100,104,110,113,120,126,131,137,140,148)*10)
d$yt<-round(d$xt*c(.7,.62,.75,.68,.8,.66,.71,.77,.69,.73),1)
f<-function(d,...) {l<-engine_lire_donnees_csv(d); cat("valide",l$ok,"| noms",names(l),"\n"); if(length(l$erreurs))print(l$erreurs);if(length(l$avertissements))print(l$avertissements)
 if(!is.null(l$xt)||!is.null(l$donnees)){x<-if(is.null(l$xt)) l$donnees else l
 r<-run_engine(x$xt,x$yt,"premium",segment=1,annexe="XIV",B=99,date_reference="2026-12-31",activite_perequation=FALSE,nature_donnees="brutes",...)
 cat("ok",r$ok," n_fournies",r$metadata$n_fournies,"\n"); if(!r$ok)print(r$validation); der<-engine_derogations(r); print(der$parametre)}}
f(d); f(d,T=8); f(d[3:10,]); f(d[-5,])
C<-outer(1:10,1:10,function(i,j)1000*(1+i/20)*(1-.5^j)); C[row(C)+col(C)>11]<-NA
tr<-data.frame(i=0:9,round(C,1)); names(tr)<-c("i",0:9)
g<-function(z){l<-engine_lire_triangle(z);str(l,max.level=1)}
g(tr); g(tr[3:10,1:9]); 

a<-new.env();b<-new.env();source("avant/R/charger_moteur.R",local=a);source("depot/R/charger_moteur.R",local=b)
A<-new.env();B<-new.env();a$charger_moteur("avant/R/engine.R",A);b$charger_moteur("depot/R/engine.R",B)
n<-union(ls(A,all=TRUE),ls(B,all=TRUE))
d<-n[!vapply(n,function(k){x<-A[[k]];y<-B[[k]];if(is.function(x)&&is.function(y))identical(deparse(x),deparse(y)) else identical(deparse(x),deparse(y))},NA)]
cat("objets",length(n),"differents:",d,"\n")
x<-c(100,104,109,115,118,125,131,137);y<-c(62,70,66,75,71,84,79,90)
f<-function(E,df)E$engine_lire_donnees_csv(df)
mk<-function(...)data.frame(...,check.names=FALSE,stringsAsFactors=FALSE)
L<-list(seul=mk(xt=x,yt=y),annee=mk(annee=2015:2022,xt=x,yt=y),fac=mk(annee=factor(c(rep("",7),"z")),xt=x,yt=y),facvide=mk(annee=factor(rep(" ",8)),xt=x,yt=y),
 log=mk(k=rep(FALSE,8),xt=x,yt=y),nan=mk(k=rep(NaN,8),xt=x,yt=y),tx=mk(T=8:1,xt=x,yt=y,note="a"),date=mk(d=as.Date("2020-01-01")+0:7,xt=x,yt=y),
 V1=mk(V1=1:8,xt=x,yt=y),X1=mk(X1=1:8,xt=x,yt=y),V3=mk(V3=1:8,xt=x,yt=y),pct=mk(`50%s <b>`=1:8,xt=x,yt=y),
 blancs=mk(annee=c(2015:2022,NA),xt=c(x,NA),yt=c(y,NA)),xtb=mk(xt=x,` xt`=1:8,yt=y),XT=mk(xt=x,XT=1:8,yt=y),
 acc={z<-mk(k=2015:2022,xt=x,yt=y);names(z)[1]<-"ann\u00e9e";z},un=mk(annee=1,xt=5,yt=3),ref=mk(annee=1:8,xt=c("a",x[-1]),yt=y),posix={z<-mk(k=1:8,xt=x,yt=y);z$k<-as.POSIXct("2020-01-01",tz="UTC")+1:8;z},
 posixlt={z<-mk(k=1:8,xt=x,yt=y);z$k<-as.POSIXlt("2020-01-01",tz="UTC")+1:8;z},liste={z<-mk(k=1:8,xt=x,yt=y);z$k<-I(as.list(1:8));z},tibblelike={z<-mk(k=1:8,xt=x,yt=y);names(z)[1]<-NA;z})
m<-mk(annee=2015:2022,xt=x,yt=y);attr(m,"colonnes_masquees")<-1L;L$masq<-m
for(k in names(L)){p<-tryCatch(f(A,L[[k]]),error=function(e)conditionMessage(e));q<-tryCatch(f(B,L[[k]]),error=function(e)conditionMessage(e))
 h<-function(r)if(is.list(r))r[setdiff(names(r),"avertissements_lecture")]else r
 cat(sprintf("%-10s hors avert identique=%s | avant: %s | apres: %s\n",k,identical(h(p),h(q)),if(is.list(p))substr(paste(p$avertissements_lecture,collapse="|"),1,60)else paste("ERR",p),if(is.list(q))substr(paste(q$avertissements_lecture,collapse="|"),1,150)else paste("ERR",q)))}
cat(f(B,L$annee)$avertissements_lecture,"\n")
av<-readLines("depot/docs/revues/20261231-revue-version-4.0.0-3/actuary-8-avis-seconde-seance.md",encoding="UTF-8");t<-sub("^> ","",grep("^> Aucune colonne t",av,value=TRUE))
cat("mot pour mot:",identical(f(B,L$annee)$avertissements_lecture,sprintf(t,"1 (annee)",8L,8L)),"\n")

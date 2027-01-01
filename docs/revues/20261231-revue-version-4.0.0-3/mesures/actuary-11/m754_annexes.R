`%||%`<-function(a,b) if(is.null(a)) b else a
# 1. Exemple de Mack (RAA) ; 2. profil en delta des jeux au bord, J1 et J2
source("R/charger_moteur.R"); charger_moteur()
v<-list(c(5012,8269,10907,11805,13539,16181,18009,18608,18662,18834),c(106,4285,5396,10666,13782,15599,15496,16169,16704),c(3410,8992,13873,16141,18735,22214,22863,23466),c(5655,11555,15766,21266,23425,26083,27067),c(1092,9565,15836,22169,25955,26180),c(1513,6445,11702,12935,15852),c(557,4020,10946,12314),c(1351,6947,13112),c(3133,5395),2063)
t<-t(sapply(v,function(a)c(a,rep(NA,10-length(a)))))
r<-tryCatch(mw_test_annees_calendaires(mw_ajuster(t)),error=function(e)e); print(unlist(r[c("Z","E","V")]),digits=9)
d1<-read.csv("tests/donnees/donnees_ln.csv"); d2<-read.csv("tests/donnees/donnees_ln_interieur.csv")
mono<-function(x,y){a<-usp_ajuster(x,y); if(a$delta>0&&a$delta<1) return(c(a$delta,NA))
 g<-seq(0,1,by=0.02); o<-sapply(g,function(d) optimize(function(h) usp_objectif(c(d,h),x,y,mean(x)),c(a$gamma-4,a$gamma+4),tol=1e-10)$objective)
 if(a$delta==1) o<-rev(o); c(a$delta, all(diff(o)>=-1e-9))}
set.seed(754)
for (nm in c("J1","J2")) { d<-if(nm=="J1") d1 else d2; f<-usp_ajuster(d$xt,d$yt)
 r<-t(replicate(150, {y<-usp_simuler(f); mono(d$xt, y)}))
 b<-r[!is.na(r[,2]),]; cat(nm,"au bord",nrow(b),"non monotones",sum(b[,2]==0),"\n") }

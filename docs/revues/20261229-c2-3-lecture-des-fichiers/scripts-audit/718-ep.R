R <- commandArgs(TRUE)[1]; setwd(R); source("R/charger_moteur.R"); charger_moteur()
TRA <- readLines("tests/donnees/triangle_mw_trapeze.csv"); TRI <- readLines("tests/donnees/triangle_mw.csv")
h <- function(l) sub("^[^,]*,","",l); pre <- function(l) sub(",.*$","",l)
csv <- function(l){f<-tempfile(fileext=".csv");writeLines(l,f,useBytes=TRUE);engine_lire_triangle(engine_lire_csv(f))}
xl <- function(l){f<-tempfile(fileext=".xlsx");d<-utils::read.csv(text=l,check.names=FALSE);names(d)[is.na(names(d))]<-"";engine_ecrire_xlsx(d,f);engine_lire_triangle(engine_lire_xlsx(f))}
sh <- function(n,r) cat(sprintf("%-58s ok=%s %s | %s\n",n,r$ok,if(r$ok)paste(r$I,r$J,sep="x") else "",substr(paste(r$erreurs,collapse=" // "),1,150)), if(r$ok&&length(r$avertissements_lecture)) paste0("      AVERT ",substr(r$avertissements_lecture,1,90),"\n"))
an <- function(l,t,v) paste(c(t,v),h(l),sep=",")
two <- function(n,l){ sh(paste(n,"csv"),tryCatch(csv(l),error=function(e)list(ok=NA,erreurs=paste("ERREUR R",conditionMessage(e))))); sh(paste(n,"xlsx"),tryCatch(xl(l),error=function(e)list(ok=NA,erreurs=paste("ERREUR R",conditionMessage(e)))))}
y<-2017:2024
for(t in c("annee","V1","v1","X1","V2","X","Colonne1","annee 1","  "," i","N","II","Ann\u00e9e","\u5e74","\uff11","Annee de survenance","#REF!")) two(paste0("titre [",t,"] annees"),an(TRA,t,y))
two("descendant",an(TRA,"annee",rev(y))); two("trou",an(TRA,"annee",c(2015,2017:2023)))
two("negatifs -3..4",an(TRA,"annee",-3:4)); two("decimales 2017.0",an(TRA,"annee",sprintf("%d.0",y)))
two("1e15",an(TRA,"annee",sprintf("%.0f",1e15+0:7))); two("2^53",an(TRA,"annee",sprintf("%.0f",2^53+0:7)));two("1e308..",an(TRA,"annee",rep("1e308",8)));two("Inf",an(TRA,"annee",rep("Inf",8)))
two("dates serie",an(TRA,"annee",c(43100,43465,43830,44196,44561,44926,45291,45657)))
two("date texte",an(TRA,"annee",paste0("31/12/",y)))
# i en derniere position, propre ; i derniere + annee premiere
sh("i en dernier, 1:8",csv(paste(h(TRA),c("i",1:8),sep=",")))
sh("annee puis ... i dernier",csv(paste(an(TRA,"annee",y),c("i",1:8),sep=",")))
# montants consecutifs sous j0/V1.. utilisateur
mt<-function(t) c(paste(t,collapse=","),paste(10:17,h(h(TRA))[-1],sep=","))
sh("V1..V6 saisis, montants 10:17",csv(mt(paste0("V",1:6))));sh("X1..X6 saisis",csv(mt(paste0("X",1:6))));sh("v1..v6 saisis",csv(mt(paste0("v",1:6))));sh("i,V1..V6",csv(paste(c("i",1:8),mt(paste0("V",1:6)),sep=",")))
two("V1..V6 saisis montants reels",{l<-h(TRA);l[1]<-"V1,V2,V3,V4,V5,V6";l})
sh("II..VII montants 10:17",csv(mt(c("II","III","IV","V","VI","VII"))))
m<-csv(TRA)$triangle; m2<-m; m2[,1]<-10:17; sh("matrice sans noms, 10:17",engine_lire_triangle(m2)); colnames(m2)<-paste0("j",0:5); sh("matrice j0",engine_lire_triangle(m2))
sh("en-tete NA",{d<-as.data.frame(cbind(y,m));names(d)<-c(NA,paste0("j",0:5));engine_lire_triangle(d)})
sh("facteur",{d<-as.data.frame(cbind(y,m));d$y<-factor(d$y);names(d)<-c("annee",paste0("j",0:5));engine_lire_triangle(d)})
sh("colonne vide avant",csv(paste0(",",an(TRA,"annee",y)))); sh("lignes vides en fin",csv(c(an(TRA,"annee",y),",,,,,,",",,,,,,")))
sh("ligne vide en tete",tryCatch(csv(c(",,,,,,",an(TRA,"annee",y))),error=function(e)list(ok=NA,erreurs=conditionMessage(e))))
sh("write.csv(matrice) sans colnames",{f<-tempfile();write.csv(m,f,na="");engine_lire_triangle(engine_lire_csv(f))})
sh("montants titres mauvais + annee",csv({l<-an(TRA,"annee",y);l[1]<-"annee,300,960,1500,2020,2290,2400";l}))
sh("doublon annee,annee",csv(paste(c("annee",y),an(TRA,"annee",y),sep=",")))
sh("4 lignes",csv(an(TRA,"annee",y)[1:5]));sh("5 lignes",csv(an(TRA,"annee",y)[1:6]))
# sigma

sig<-function(tr){r<-run_engine(list(triangle=tr),NULL)}
cat("args run_engine:",paste(names(formals(run_engine)),collapse=","),"\n")

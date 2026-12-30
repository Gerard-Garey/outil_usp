setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
W <- "/tmp/claude-0/s/743482382977/scratchpad/dw2/"
cat("md5", tools::md5sum("R/engine.R"), R.version.string, "\n")
rl <- function(l) run_engine(xt=l$xt,yt=l$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99,seed=20260831)
for (f in c("deux","une","r1","r1une","mas","mas_target","vis_target")) cat(f,"=>",tryCatch({d<-engine_lire_xlsx(paste0(W,f,".xlsx"));l<-engine_lire_donnees_csv(d);paste("feuille",attr(d,"feuille_lue"),"xt1",l$xt[1],"sigma",format(rl(l)$parametre_final$sigma_usp,digits=10))},error=function(e)paste(class(e)[1],substr(conditionMessage(e),1,420))),"\n")
lire <- function(n) read.csv(file.path("tests/donnees",n),check.names=FALSE,colClasses="character")
TRA<-lire("triangle_mw_trapeze.csv");TRI<-lire("triangle_mw.csv");VOL<-lire("triangle_mw_volatil.csv")[-(8:9)]
num<-function(d) suppressWarnings(sapply(d[-1],as.numeric))
tot<-function(d) format(rowSums(num(d),na.rm=TRUE),digits=15,trim=TRUE)
der<-function(d) apply(num(d),1,function(x) tail(x[!is.na(x)],1))
aj<-function(d,h,v,pos=ncol(d)){n<-append(names(d),h,pos);l<-append(unname(as.list(d)),list(as.character(v)),pos);names(l)<-seq_along(l);e<-as.data.frame(l);names(e)<-n;e}
ti<-function(d,h){names(d)[-1]<-h;d}
an<-function(d,h,v){d[[1]]<-as.character(v);names(d)[1]<-h;d}
comp<-function(d){m<-num(d);n<-nrow(m);for(j in 2:ncol(m))for(i in 1:n)if(is.na(m[i,j]))m[i,j]<-round(m[i,j-1]*sum(m[1:(n-j+1),j])/sum(m[1:(n-j+1),j-1]),2);d[-1]<-lapply(1:ncol(m),function(j)as.character(m[,j]));d}
dg<-function(d){k<-comp(d);m<-num(d);for(i in 2:nrow(m)){j<-which(is.na(m[i,]))[1];if(!is.na(j))d[i,j+1]<-k[i,j+1]};d}
p<-function(n,d){f<-tempfile(fileext=".csv");writeLines(c(paste(names(d),collapse=","),do.call(paste,c(unname(as.list(d)),sep=","))),f)
 l<-engine_lire_triangle(engine_lire_csv(f))
 if(!l$ok){cat("*",n,"-> REFUS",substr(paste(l$erreurs,collapse="|"),1,130),"\n");return(invisible())}
 r<-run_engine(methode="reserve2",triangle=l$triangle,segment=1,annexe="II",date_reference="2026-12-31",B=99,seed=20260831)
 cat("*",n,"->",if(r$ok)format(r$parametre_final$sigma_usp,digits=10)else"KO",paste(dim(l$triangle),collapse="x"),"\n    lecture:",paste(substr(l$avertissements_lecture,1,60),collapse=" | "),"\n    calcul :",paste(substr(r$validation$avertissements,1,60),collapse=" | "),"\n")}
N6<-c("N",paste0("N+",1:5)); u<-round(der(TRA)*1.02,2); L<-c("a","b","c","d","e","f")
p("trapeze",TRA);p("trapeze Total",aj(TRA,"Total",tot(TRA)));p("volatil",VOL);p("volatil Total",aj(VOL,"Total",tot(VOL)))
p("carre + Total",aj(TRI,"Total",tot(TRI)))
p("N.. sain",ti(TRA,N6));p("N.. complete",ti(comp(TRA),N6));p("N.. diag suivante",ti(dg(TRA),N6));p("j0.. diag suivante",dg(TRA))
{x<-ti(TRA,N6);x[8,3]<-comp(TRA)[8,3];p("N.. une seule valeur projetee",x)}
{x<-ti(dg(TRA),N6);names(x)[2]<-"j0";p("N renomme j0, diag suivante",x)}
p("ultime sain",ti(TRA,c(paste0("j",0:4),"ultime")));p("ultime complete",ti(comp(TRA),c(paste0("j",0:4),"ultime")))
p("ultime, diag suivante seule",ti(dg(TRA),c(paste0("j",0:4),"ultime")))
p("LIM Total 2024",aj(TRA,"Total 2024",tot(TRA)))
{v<-tot(TRA);v[8]<-"";p("LIM Total case vide (derniere)",aj(TRA,"Total",v));v<-tot(TRA);v[4]<-"";p("LIM Total case vide (4e)",aj(TRA,"Total",v))}
p("LIM Ultime deux lignes",aj(TRA,"Ultime",c(u[1:2],rep("",6))))
p("LIM a-f Total",aj(ti(TRA,L),"Total",tot(TRA)))
p("an consecutif a-f",an(ti(TRA,L),"annee",2017:2024))
p("an 2017:2024 j",an(TRA,"annee",2017:2024))
for(h in c("annee","annee1")){p(paste(h,"non consec, j"),an(TRA,h,c(2015,2017:2023)));p(paste(h,"decroissant, j"),an(TRA,h,2024:2017))}
p("annee1 consec",an(TRA,"annee1",2017:2024))
p("annee non consec, a-f",an(ti(TRA,L),"annee",c(2015,2017:2023)));p("annee decroissant, a-f",an(ti(TRA,L),"annee",2024:2017))
{x<-an(TRA,"annee",2017:2024);x$annee[3]<-"";p("annee une vide, j",x)}
p("annee1 non consec",an(TRA,"annee1",c(2015,2017:2023)))
p("deux defauts: annee consec + Total",aj(an(TRA,"annee",2017:2024),"Total",tot(TRA)))
{x<-aj(TRA,"Total",tot(TRA));x[2,2]<-"abc";p("cellule + Total",x)}
C<-num(TRI);tc<-as.data.frame(t(C));names(tc)<-paste0("j",0:7);p("transpose carre j",cbind(tc[0],as.data.frame(lapply(tc,function(v)ifelse(is.na(v),"",as.character(v))))))
cat("=== compl\n");p("volatil Total 2024",aj(VOL,"Total 2024",tot(VOL)))
p("carre, une valeur projetee N",{x<-ti(TRI,c("N",paste0("N+",1:7)));x[8,3]<-comp(TRI)[8,3];x})
p("V8 titre vide",aj(TRA,"",tot(TRA)))
p("N.. complete j0",{x<-ti(comp(TRA),N6);names(x)[2]<-"j0";x})
p("ultime complete j5",comp(TRA))
cat("=== bis\n");for(k in 1:3){v<-tot(TRA);v[k]<-"";p(paste("Total vide ligne",k),aj(TRA,"Total",v))}

S<-"/tmp/claude-0/s/743482382977/scratchpad/"
source(paste0(S,"h2-essais/clone/R/charger_moteur.R"))
av<-charger_moteur(paste0(S,"revue-actu2/R/engine.R"),NULL); ap<-charger_moteur(paste0(S,"h2-essais/clone/R/engine.R"),NULL)
don<-function(f) paste0(S,"revue-actu2/tests/donnees/",f)
R<-function(f) read.csv(don(f),check.names=FALSE,colClasses="character")
lire<-function(m,d,ext="csv"){f<-tempfile(fileext=paste0(".",ext)); on.exit(unlink(f))
 if(ext=="csv") writeLines(c(paste(names(d),collapse=","),do.call(paste,c(unname(as.list(d)),sep=","))),f) else {n<-d;n[]<-lapply(d,function(x) suppressWarnings(if(all(x==""|!is.na(as.numeric(x)))) as.numeric(x) else x)); m$engine_ecrire_xlsx(n,f)}
 r<-tryCatch(m$engine_lire_triangle(if(ext=="csv")m$engine_lire_csv(f) else m$engine_lire_xlsx(f)),error=function(e)list(ok=FALSE,erreurs=paste("ERR",conditionMessage(e)))); r}

sig<-function(r){ if(!isTRUE(r$ok)) return("REFUS")
 q<-suppressWarnings(ap$run_engine(segment=1,annexe="II",B=99,seed=20260831,date_reference="2026-12-31",methode="reserve2",triangle=r$triangle))
 if(isTRUE(q$ok)) sprintf("%.10f",q$parametre_final$sigma_usp) else "KO"}
TRA<-R("triangle_mw_trapeze.csv"); TRI<-R("triangle_mw.csv"); VOL<-R("triangle_mw_volatil.csv")
num<-function(d) {m<-suppressWarnings(sapply(d[-1],as.numeric)); m}
tot<-function(d) format(rowSums(num(d),na.rm=TRUE),digits=15,trim=TRUE)
der<-function(d) apply(num(d),1,function(x) tail(x[!is.na(x)],1))
aj<-function(d,h,v,pos=ncol(d)){ n<-append(names(d),h,pos); l<-append(unname(as.list(d)),list(as.character(v)),pos); names(l)<-seq_along(l); e<-as.data.frame(l); names(e)<-n; e}
ti<-function(d,h){names(d)[-1]<-h; d}
comp<-function(d){m<-num(d); for(j in 2:ncol(m)) for(i in 1:nrow(m)) if(is.na(m[i,j])) m[i,j]<-round(m[i,j-1]*sum(m[1:(8-j+1),j])/sum(m[1:(8-j+1),j-1]),2); d[-1]<-lapply(1:ncol(m),function(j) as.character(m[,j])); d}
diag1<-function(d){k<-comp(d); m<-num(d); for(i in 2:8){j<-which(is.na(m[i,]))[1]; if(!is.na(j)) d[i,j+1]<-k[i,j+1]}; d}
PR<-c(5000,5200,5100,5400,5600,5500,5900,6100); U<-round(der(TRA)*1.02,2)
N6<-c("N",paste0("N+",1:5))
cas<-list(
 "TEMOIN trapeze"=TRA,"TEMOIN carre"=TRI,"TEMOIN volatil"=VOL,
 "Total en fin"=aj(TRA,"Total",tot(TRA)),"Primes en fin"=aj(TRA,"Primes",PR),"Primes apres i"=aj(TRA,"Primes",PR,1),"Primes avant i"={x<-aj(TRA,"Primes",PR); x[c(8,1:7)]},
 "Ultime en fin"=aj(TRA,"Ultime",U),"en-tete vide, dernier cumul"=aj(TRA,"",der(TRA)),"Total et Primes"=aj(aj(TRA,"Total",tot(TRA)),"Primes",PR),
 "Provisions au milieu"=aj(TRA,"Provisions",PR,4),
 "en-tetes 0..5 et Total"=aj(ti(TRA,0:5),"Total",tot(TRA)),"en-tetes 12..72 et Total"=aj(ti(TRA,12*1:6),"Total",tot(TRA)),"N,N+1.. et Total"=aj(ti(TRA,N6),"Total",tot(TRA)),
 "sans colonne i, Total"=aj(TRA,"Total",tot(TRA))[-1],
 "annee non consecutive"={x<-TRA;x$i<-c(2015,2017:2023);names(x)[1]<-"annee";x},"annee consecutive et Total"={x<-aj(TRA,"Total",tot(TRA));names(x)[1]<-"annee";x},
 "carre et Total"=aj(TRI,"Total",tot(TRI)),"carre et Primes apres i"=aj(TRI,"Primes",PR,1),
 "RESTE Total 2024"=aj(TRA,"Total 2024",tot(TRA)),"RESTE Colonne8"=aj(TRA,"Colonne8",tot(TRA)),"RESTE Total, une case vide"=aj(TRA,"Total",c(tot(TRA)[1:7],"")),"RESTE Ultime 2 lignes"=aj(TRA,"Ultime",c(U[1:2],rep("",6))),
 "RESTE en-tetes tous sans chiffre + Total"=aj(ti(TRA,letters[1:6]),"Total",tot(TRA)),"RESTE annee1"={x<-TRA;x$i<-2017:2024;names(x)[1]<-"annee1";x},
 "Ligne Total, avec i"=rbind(TRA,c("Total",colSums(num(TRA),na.rm=TRUE))),"Ligne Total, sans i"=rbind(TRA,c("Total",colSums(num(TRA),na.rm=TRUE)))[-1],"Ligne Total sans i, carre"=rbind(TRI,c("Total",colSums(num(TRI),na.rm=TRUE)))[-1],
 "JUSTE N, N+1.. trapeze"=ti(TRA,N6),"JUSTE N, N+1.. carre"=ti(TRI,c("N",paste0("N+",1:7))),"JUSTE j0..j4, ultime"=ti(TRA,c(paste0("j",0:4),"ultime")),"JUSTE 0..4, ultime"=ti(TRA,c(0:4,"ultime")),
 "JUSTE tous sans chiffre"=ti(TRA,letters[1:6]),"JUSTE un en-tete vide au milieu"=ti(TRA,c(0,1,"",3:5)),"JUSTE sans i, premier vide"=ti(TRA,c("",1:5))[-1],"JUSTE sans i"=TRA[-1],
 "JUSTE projete j0.."=comp(TRA),"JUSTE projete tous sans chiffre"=ti(comp(TRA),letters[1:6]),"JUSTE diagonale suivante projetee"=diag1(TRA),"JUSTE derniere colonne j5 pleine"={x<-TRA;x$j5<-comp(TRA)$j5;x},
 "JUSTE projete N, N+1.."=ti(comp(TRA),N6),"JUSTE projete j0..j4, ultime"=ti(comp(TRA),c(paste0("j",0:4),"ultime")),"JUSTE carre projete j0..j6, ultime"=ti(comp(TRI),c(paste0("j",0:6),"ultime")))
rA<-function(d){h<-names(d)[!names(d)%in%"i"]; s<-!grepl("[0-9]",h); any(s)&&!all(s)}
rE<-function(d){p<-vapply(d[!names(d)%in%"i"],function(x) all(x!=""),NA); sum(p)>=2&&!all(p)}
for(n in names(cas)){d<-cas[[n]]; a<-lire(av,d); b<-lire(ap,d); bx<-lire(ap,d,"xlsx"); ax<-lire(av,d,"xlsx")
 cat(sprintf("%-42s | %s | %s | xlsx %s | avert.lect=%d | A:%s E:%s | %s\n",n,sig(a),sig(b),if(identical(ax$ok,a$ok)&&identical(bx$ok,b$ok)&&identical(bx$erreurs,b$erreurs))"idem" else paste("DIFF",ax$ok,bx$ok,bx$erreurs[1]),length(a$avertissements_lecture),if(rA(d))"refus" else "lu",if(rE(d))"refus" else "lu",if(!b$ok) paste0("[av: ",substr(paste(a$erreurs,collapse=""),1,60),"] [ap: ",substr(b$erreurs[1],1,60),"]") else ""))}
cat(lire(ap,cas[["Total et Primes"]])$erreurs,"\n",lire(av,cas[["Total en fin"]])$avertissements_lecture,"\n")
# tous les fichiers du depot
fs<-list.files(paste0(S,"revue-actu2/",c("tests","docs")),pattern="\\.(csv|xlsx)$",recursive=TRUE,full.names=TRUE); nok<-0;nd<-0
for(f in fs){g<-function(m) tryCatch(suppressWarnings(m$engine_lire_triangle(if(grepl("csv$",f)) m$engine_lire_csv(f) else m$engine_lire_xlsx(f))),error=function(e) list(ok=FALSE,erreurs=conditionMessage(e))); a<-g(av);b<-g(ap); nok<-nok+a$ok; if(!identical(a,b)){nd<-nd+1;cat(f,a$ok,b$ok,substr(a$erreurs[1],1,70),"\n")}}
cat("fichiers",length(fs),"lus comme triangles",nok,"differents",nd,"\n")
# exports de l'outil : ecrits puis relus
for(d in list(TRA,TRI,VOL)) for(e in c("csv","xlsx")){f<-tempfile(fileext=paste0(".",e)); x<-cbind(i=1:8,as.data.frame(num(d))); if(e=="csv")ap$engine_ecrire_csv(x,f) else ap$engine_ecrire_xlsx(x,f); r<-ap$engine_lire_triangle(if(e=="csv")ap$engine_lire_csv(f) else ap$engine_lire_xlsx(f)); cat("export",e,r$ok,"")}

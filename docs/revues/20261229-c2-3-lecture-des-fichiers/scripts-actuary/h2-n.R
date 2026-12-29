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
d1<-aj(TRA,"Total",tot(TRA)); T87<-TRI[-9]
p<-function(n,d){a<-lire(av,d);b<-lire(ap,d);cat(sprintf("%-40s %s | %s | %s\n",n,sig(a),sig(b),substr(b$erreurs[1],1,70)))}
p("trapeze projete + Total",{x<-comp(TRA);aj(x,"Total",tot(TRA))})
p("trapeze projete, Primes apres i",aj(comp(TRA),"Primes",PR,1))
p("trapeze 8x7",T87);p("trapeze 8x7 + Total",aj(T87,"Total",tot(T87)))
p("volatil 8x6",VOL[-(8:9)]);p("volatil 8x6 + Total",aj(VOL[-(8:9)],"Total",tot(VOL[-(8:9)])))
p("remede: Total retire",d1[-8]);p("remede: Total et N",{x<-ti(TRA,N6);x})
p("remede: projete N->j0",{x<-ti(comp(TRA),N6);names(x)[2]<-"j0";x});p("remede: projete ultime->j5",comp(TRA))
p("remede detourne: Total->j6",{x<-d1;names(x)[8]<-"j6";x})
p("remede: annee non consec retiree",{x<-TRA;x[-1]})
p("remede: annee non consec -> i",{x<-TRA;x$i<-c(2015,2017:2023);x})
p("cellule non num. et Total",{x<-d1;x$j0[2]<-"abc";x})
p("colonne vide puis Total",aj(aj(TRA,"",rep("",8)),"Total",tot(TRA)))
p("0..5 puis 2024",aj(ti(TRA,0:5),"2024",tot(TRA)))
p("5 lignes,4 col + Total",aj(TRI[1:5,1:5],"Total",tot(TRI[1:5,1:5])))
p("5 lignes,5 col","if"<-{x<-TRI[1:5,1:6];m<-x;for(i in 1:5)for(j in 1:5)if(i+j>6)m[i,j+1]<-"";m})

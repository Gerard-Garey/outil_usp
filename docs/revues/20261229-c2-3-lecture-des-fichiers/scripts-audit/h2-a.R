source("../audit-h2/R/charger_moteur.R")
N <- charger_moteur("../audit-h2/R/engine.R", dans=NULL); P <- charger_moteur("engine_parent.R", dans=NULL); M <- charger_moteur("engine_main.R", dans=NULL)
if(!is.environment(N)){ e<-function(f){x<-new.env();charger_moteur(f,dans=x);x}; N<-e("../audit-h2/R/engine.R");P<-e("engine_parent.R");M<-e("engine_main.R")}
ec <- function(t,f="f/x.csv"){writeBin(if(is.raw(t)) t else charToRaw(enc2utf8(paste0(paste(t,collapse="\n"),"\n"))),f);f}
rd <- function(f) read.csv(f,colClasses="character",check.names=FALSE,na.strings=character(0))
li <- function(t){f<-ec(t); tryCatch(N$engine_lire_triangle(N$engine_lire_csv(f)),error=function(e) list(ok=NA,erreurs=paste("ERR",class(e)[1],conditionMessage(e))))}
mo <- function(t,m=M){f<-ec(t); m$engine_lire_triangle(rd(f))}
sg <- function(m,v){ if(!isTRUE(v$ok)) return("refus"); r<-suppressWarnings(m$run_engine(methode="reserve2",triangle=v$triangle,segment=1,annexe="II",B=99,seed=20260831,date_reference="2026-12-31")); if(!isTRUE(r$ok)) return(paste("refus calc",r$validation$erreurs[1])); format(r$parametre_final$sigma_usp,digits=10)}
T <- gsub('"','',readLines("../audit-h2/tests/donnees/triangle_mw_trapeze.csv")); T<-T[1:9]
add <- function(l,h,v) paste0(l,",",c(h,v))
tt <- sapply(strsplit(T[-1],","),function(x) sum(as.numeric(x[-1]),na.rm=TRUE)); lc<-sapply(strsplit(T[-1],","),function(x) as.numeric(tail(x[x!=""],1)))
PR<-c(5000,5200,5100,5400,5600,5500,5900,6100)
cat("== valeurs independantes main / nouveau\n")
show<-function(n,t) cat(sprintf("%-28s main=%s nouveau=%s | %s\n",n,sg(M,mo(t)),{v<-li(t);sg(N,v)},substr(paste(v$erreurs,collapse=" // "),1,95)))
show("nu",T); show("Total",add(T,"Total",sprintf("%.15g",tt))); show("Primes fin",add(T,"Primes",PR)); show("vide",add(T,"",lc)); show("Ultime",add(T,"Ultime",round(lc*1.02,2)))
show("Primes avant i",paste0(c("Primes",PR),",",T)); show("Total 2024",add(T,"Total 2024",sprintf("%.15g",tt)))
an<-T; an<-sub("^[^,]*","",an); an<-paste0(c("annee",2015,2017:2023),an); show("annee non cons.",an)
show("Total+Primes",add(add(T,"Total",sprintf("%.15g",tt)),"Primes",PR))
cat("== cas limites\n")
show("Total guillemets espaces",add(T," Total ",sprintf("%.15g",tt)))
show("Total valeurs 'espace' case",add(T,"Total",c(tt[1:7]," ")))
show("Total texte NA",add(T,"Total",c(tt[1:7],"NA")))
show("Total zeros",add(T,"Total",rep(0,8)))
show("Total negatifs",add(T,"Total",-tt))
show("ligne vide de fin + Total",c(add(T,"Total",tt),",,,,,,,"))
show("NBSP",add(T,"\u00a0",tt)); show("chiffre exposant",add(T,"Total\u00b2",tt)); show("chiffre arabe-indien",add(T,"\u0662",tt))
show("i dupliquee Total,Total",add(add(T,"Total",tt),"Total",PR))
show("col vide titree 'Note' ",add(T,"Note",rep("",8)))
show("ligne Total + col Total",c(add(T,"Total",tt),paste0("Total,",paste(1:6*1000,collapse=","),",9999")))
show("romains I..VI + Total",add(c("i,II,III,IV,V,VI,VII",T[-1]),"Total",tt))
show("V8 (absent)",add(T,"V8",tt)); show("X8 (absent)",add(T,"X8",tt)); show("V9 (non absent)",add(T,"V9",tt))
show("1 colonne j0",paste0("i,j0")|>c(paste0(1:8,",",300+1:8))); show("1 colonne N",c("N",300+c(1,5,9,14,20,30,33,50)))
show("2 colonnes N,j1",c("N,j1",paste0(300+c(1,5,9,14,20,30,33,50),",",c(501:507,""))))
show("2 colonnes N,j1 pleines",c("N,j1",paste0(300+c(1,5,9,14,20,30,33,50),",",501:508)))
l1<-c(charToRaw(paste0(T[1],",Prim\u00e9")),charToRaw("\n")); l1<-c(charToRaw(T[1]),charToRaw(","),charToRaw("Ann"),as.raw(0xe9),charToRaw("e"),charToRaw("\n"),charToRaw(paste0(paste(add(T,"x",tt)[-1],collapse="\n"),"\n")))
v<-li(l1); cat("latin1 titre:",v$ok,substr(v$erreurs[1],1,60),"\n")
l1[length(charToRaw(T[1]))+5]<-as.raw(0x81); v<-li(l1); cat("octet 0x81:",v$ok,substr(v$erreurs[1],1,60),"\n")
cat("== noms NA, NULL, facteur\n")
d<-rd(ec(add(T,"Total",tt))); d2<-d; names(d2)[8]<-NA; print(substr(N$engine_lire_triangle(d2)$erreurs,1,30)); d3<-d; d3[]<-lapply(d3,factor); print(substr(N$engine_lire_triangle(d3)$erreurs,1,30))
m<-as.matrix(sapply(d,as.numeric)); print(substr(N$engine_lire_triangle(m)$erreurs,1,30)); d4<-d; names(d4)[8]<-"Tot\u00e9"; Encoding(names(d4))<-"bytes"; print(substr(N$engine_lire_triangle(d4)$erreurs,1,40))
quit();cat("== alea contre predicat independant et moteur parent\n")
set.seed(1); n<-0;rf<-0;bad<-0; amont<-0
Hs<-c("Total","","N","N+1","ultime","j0","j1","3","A 2","\u00e9t\u00e9","V1","V3","X2","ultime2")
for(z in 1:6000){ I<-sample(3:9,1);J<-sample(1:min(6,I),1);x<-matrix("",I,J); for(j in 1:J) x[1:(I-j+1),j]<-as.character(100*j+cumsum(sample(2:9,I-j+1,TRUE)))
 k<-sample(0:2,1); if(k) for(q in 1:k){v<-as.character(sample(50:9000,I)); if(runif(1)<.3) v[sample(I,1)]<-""; p<-sample(0:ncol(x),1); x<-cbind(x[,seq_len(p),drop=F],v,x[,seq_len(ncol(x)-p)+p,drop=F])}
 h<-sample(Hs,ncol(x),TRUE); y<-rbind(h,x); if(runif(1)<.5){p<-sample(0:ncol(y),1); y<-cbind(y[,seq_len(p),drop=F],c("i",1:I),y[,seq_len(ncol(y)-p)+p,drop=F])}
 y<-unname(y); t<-apply(y,1,paste,collapse=","); if(ncol(y)==1) next
 d<-rd(ec(t)); a<-N$engine_lire_triangle(d); b<-P$engine_lire_triangle(d)
 pos<-which(y[1,]!="i"); hh<-y[1,pos]; abs<-hh==""|hh==paste0("V",pos)|hh==paste0("X",pos); s<-abs|!grepl("[0-9]",hh)
 pl<-sapply(pos,function(c) all(y[-1,c]!="")) & I>=5; pred<-any(s&pl)&&!all(s)&&sum(pl)>=2
 deja<-!b$ok && grepl("^(En-tete|Colonne|Ligne|Fichier|Cellule\\(s\\) non)",b$erreurs[1]); n<-n+1
 if(deja){amont<-amont+1; if(!identical(a,b)) bad<-bad+1; next}
 R<-!a$ok && startsWith(a$erreurs[1],"Colonne(s)")
 if(R!=pred || (!R && !identical(a,b)) || (R && !grepl(paste0("^Colonne\\(s\\) ",paste(head(pos[s&pl],5),collapse=", "),"( et .*)? du fichier"),a$erreurs))) {bad<-bad+1; if(bad<4){print(y);print(a$erreurs);print(b$erreurs)}}
 rf<-rf+R }
cat("tirages",n,"refuses par la regle",rf,"refus amont",amont,"ecarts",bad,"\n")

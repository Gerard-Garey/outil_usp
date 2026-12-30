source("R/charger_moteur.R"); a<-new.env(); charger_moteur("../avant.R",dans=a); e<-new.env(); charger_moteur("R/engine.R",dans=e)
rec<-function(f)utils::read.csv(f,colClasses="character",blank.lines.skip=FALSE,check.names=FALSE,na.strings=character(0),row.names=NULL)
sh<-function(x) tryCatch({r<-force(x); if(is.data.frame(r)) paste0("df ",nrow(r),"x",ncol(r)," ",substr(paste(unlist(r),collapse="|"),1,90)," noms=",paste(names(r),collapse="|")) else paste("ok",paste(r,collapse=" "))},error=function(z)paste0("[",class(z)[1],"] ",substr(conditionMessage(z),1,170)),warning=function(z)paste("WARN",conditionMessage(z)))
wr<-function(...){f<-tempfile(fileext=".csv");writeBin(do.call(c,lapply(list(...),function(x)if(is.raw(x))x else charToRaw(x))),f);f}
t2<-function(n,f){cat("\n##",n,"\n avant:",sh(suppressWarnings(rec(f))),"\n apres:",sh(e$engine_lire_csv(f)),"\n")}
b<-"t,xt,yt\n1,100,60\n2,101,61\n3,102,62\n4,103,63\n5,104,64\n"
t2("vide",wr("")); t2("blancs seuls",wr("\n\n  \n")); t2("en-tete seul",wr("t,xt,yt\n")); t2("en-tete seul sans EOL",wr("t,xt,yt"))
t2("Ctrl-Z final",wr(b,as.raw(26)));t2("NBSP final",wr(b,as.raw(c(0xc2,0xa0)),"\n"));t2("ligne finale \"\"",wr(b,"\"\"\n"))
t2("latin1 e9 avant virgule",wr("ann",as.raw(0xe9),",xt,yt\n1,100,60\n")); t2("latin1 e9 avant guillemet",wr("\"ann",as.raw(0xe9),"\",xt,yt\n1,100,60\n"))
t2("e9 avant fin de ligne",wr("xt,yt,cl",as.raw(0xe9),"\n1,100,60\n2,3,4\n"))
t2("BOM + en-tete cite avec virgule",wr(as.raw(c(0xef,0xbb,0xbf)),"\"a,b\",xt,yt\n1,100,60\n"))
t2("deux guillemets meme ligne sans virgule",wr(sub("60","60,5\" a 6\" b",sub("yt","yt,note",gsub("6([1-4])\n","6\\1,\n",b)))))
t2("ligne finale etiquette sans separateur",wr(b,"Total\n")); t2("ligne finale etiquette avec separateurs",wr(b,"Total,,\n"))
t2("repertoire",tempdir()); cat("chemin NULL",sh(e$engine_lire_csv(NULL)),"\nchemin nombre",sh(e$engine_lire_csv(3)),"\nsep vide",sh(e$engine_lire_csv(wr("a b\n1 2\n"),sep="")),"\nsep tab",sh(e$engine_lire_csv(wr("a\tb\n1\t2\n"),sep="\t")),"\nsep ;; ",sh(e$engine_lire_csv(wr("a b\n1 2\n"),sep=";;")),"\n")
cat("\n## usp_lire_vecteur\n"); v<-function(n,f,...)cat(n,"\n avant:",sh(suppressWarnings(a$usp_lire_vecteur(f,...))),"\n apres:",sh(e$usp_lire_vecteur(f,...)),"\n")
v("sep vide, espaces",wr("1 2 3 4 5\n"),sep=""); v("sep vide, colonne",wr("1\n2\n3\n4\n5\n"),sep=""); v("sep tab ligne",wr("1\t2\t3\t4\t5\n"),sep="\t"); v("tab, bord vide",wr("a\tb\tc\n1\t2\t3\n"),sep="\t")
v("sep espace, espaces doubles",wr("1  2 3 4\n"),sep=" ")
v("tout en virgule decimale, colonne",wr("1,1\n2,2\n3,3\n4,4\n5,5\n")); v("ligne, virgule decimale",wr("104,2,102,5,109,3\n"))
v("absent","/nexiste"); v("vide",wr("")); v("en-tete 1 cellule sur ligne",wr("xt\n1,2,3,4,5\n")); v("titre puis serie",wr("Primes\n1\n2\n3\n4\n5\n"))
v("commentaire vide a la 1re colonne ,",wr("x,\n1,\n2\n3\n4\n5\n"))
v("chemin %",{f<-file.path(tempdir(),"a%s d.csv");file.copy(wr("1,2\n3\n"),f);f})
# connexions et options
n0<-nrow(showConnections()); o0<-options(); for(i in 1:200){f<-list(wr("a,b\n1,2\n"),wr("a,\"b\n1,2\n"),wr("a",as.raw(0),"\n"),wr(""),wr("a\n\"x\ny\"\n"))[[i%%5+1]];try(e$engine_lire_csv(f),TRUE)}
cat("\nconnexions",n0,nrow(showConnections()),"options identiques",identical(o0,options()),"avert",length(warnings()),"\n")
# options
f<-wr("t,xt,yt,ann",as.raw(c(0xc3,0xa9)),"e\n1,1.5,2,2020\n"); r<-e$engine_lire_csv(f)
for(o in list(list(encoding="UTF-16LE"),list(encoding="UTF-8"),list(OutDec=","),list(stringsAsFactors=FALSE),list(warn=2),list(scipen=-9),list(digits=1))){q<-options(o);z<-tryCatch(identical(r,e$engine_lire_csv(f)),error=conditionMessage);options(q);cat(names(o),z,"; ")}
for(l in c("C","POSIX","en_US.ISO-8859-1")){x<-suppressWarnings(Sys.setlocale("LC_CTYPE",l));cat("\nlocale",l,"'",x,"' cellules identiques",identical(unname(unlist(r)),unname(unlist(e$engine_lire_csv(f)))),names(e$engine_lire_csv(f))[4])}
Sys.setlocale("LC_CTYPE","C.UTF-8")
# duree
for(n in c(1e4,1e5,5e5)){f<-wr(paste0("t,xt,yt\n",paste(rep("1,100.25,60.5\n",n),collapse="")));t0<-system.time(suppressWarnings(rec(f)))[3];t1<-system.time(e$engine_lire_csv(f))[3];cat("\nlignes",n,"Mo",round(file.size(f)/2^20,1),"avant",t0,"s apres",t1,"s")}
f<-wr(paste0("t,xt,yt\n",paste(rep("1,1,6\n",3e5),collapse=""),"2,3\n"));cat("\n",sh(e$engine_lire_csv(f)))
# triangle 20x20 a la maniere d'un bloc de 16 lignes
n<-20;m<-outer(0:(n-1),0:(n-1),function(i,j)ifelse(i+j<n,round(1000*(1+i/50)*(1-exp(-(j+1)/3))+7*sin(i*j),2),NA))
l<-c(paste(c("i",paste0("j",0:(n-1))),collapse=","),vapply(1:n,function(i)paste(c(i-1,ifelse(is.na(m[i,]),"",m[i,])),collapse=","),""))
k<-17:21; larg<-max(lengths(strsplit(l[k],",")));l[k]<-vapply(strsplit(l[k],","),function(x)paste(c(x,rep("",larg-length(x))),collapse=","),"")
f<-wr(paste0(paste(l,collapse="\n"),"\n"));cat("\n\n20x20, lignes 17-21 a",larg,"champs; avant ok:",a$engine_lire_triangle(rec(f))$ok,"\n apres",sh(e$engine_lire_csv(f)),"\n")

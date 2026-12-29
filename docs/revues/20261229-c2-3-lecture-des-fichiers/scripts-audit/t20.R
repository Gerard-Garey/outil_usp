source("R/charger_moteur.R"); a<-new.env(); charger_moteur("../avant.R",dans=a); e<-new.env(); charger_moteur("R/engine.R",dans=e)
l<-readLines("../lo/tri.csv"); k<-18:21; n<-max(lengths(strsplit(l[k],",")));l2<-l;l2[k]<-vapply(strsplit(l[k],","),function(x)paste(c(x,rep("",n-length(x))),collapse=","),"")
f<-tempfile();writeLines(l2,f);g<-"../lo/tri.csv"
rec<-function(f)utils::read.csv(f,colClasses="character",blank.lines.skip=FALSE,check.names=FALSE,na.strings=character(0),row.names=NULL)
cat("tronque = complet avant:",identical(a$engine_lire_triangle(rec(f)),a$engine_lire_triangle(rec(g))),"\n");cat(tryCatch({e$engine_lire_csv(f);"lu"},error=conditionMessage),"\n")

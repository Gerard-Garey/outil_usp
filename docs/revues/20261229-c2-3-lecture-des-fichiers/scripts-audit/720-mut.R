a<-commandArgs(TRUE); s<-paste(readLines("R/engine.R",encoding="UTF-8"),collapse="\n")
M<-list(tronque=c('.xlsx_attribut(entieres[rang], "state")','.xlsx_attribut(feuilles[rang], "state")'),
 noms=c('!(length(noms) == 0L || identical(noms, "state"))','FALSE'),
 vh=c('if (etat != "visible") .refus','if (etat == "hidden") .refus'),
 valeur=c('!etat %in% c("visible", "hidden", "veryHidden")','FALSE'),
 compte=c('length(entieres) != length(feuilles) ||','FALSE ||'),
 toujours=c('nom = if (length(feuilles) > 1L) nom)','nom = nom)'),
 premiere=c('entieres[rang], "state") else','entieres[1L], "state") else'))[[a]]
stopifnot(lengths(regmatches(s,gregexpr(M[1],s,fixed=TRUE)))==1); writeLines(sub(M[1],M[2],s,fixed=TRUE),"R/engine.R",useBytes=TRUE)

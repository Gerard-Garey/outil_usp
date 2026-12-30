source("/tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais/t/com.R")
X<-file.path(T0,"../x")
for(f in c(list.files(X,"xlsx$"),file.path("lo",list.files(file.path(X,"lo"))))){
 mw<-grepl("^(lo/)?(tref|combo|ent_|ann_|sans_)",f)
 o<-sapply(list(av,ap),function(E){d<-lx(E,file.path(X,f)); v<-if(mw)tri(E,d) else ser(E,d); paste0(if(!is.null(attr(d,"feuille_lue")))paste0("[",attr(d,"feuille_lue"),"] "),substr(sig(E,v,mw),1,330))})
 cat(sprintf("%-22s AV %s\n%-22s AP %s\n",f,substr(o[1],1,150),"",o[2]))}
for(f in c("note_lf.csv","note_crlf.csv"))cat(f,sig(ap,ser(ap,lc(ap,file.path(X,f)))),"\n")

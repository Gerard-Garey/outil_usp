# comparaison base / tete : nombres identiques, textes changes
options(width=220); H<-readRDS("head.rds"); B<-readRDS("base.rds")
walk<-function(a,b,p=""){ out<-NULL
 if(is.list(a)&&is.list(b)){ na<-names(a); if(!identical(names(a),names(b))) out<-rbind(out,data.frame(p=paste0(p,"$NOMS"),a="",b=""))
  for(i in seq_along(a)) out<-rbind(out,walk(a[[i]],if(i<=length(b)) b[[i]],paste0(p,"/",if(is.null(na)||na[i]=="") i else na[i])))
 } else if(!identical(a,b)) out<-rbind(out,data.frame(p=p,a=paste(head(a[!mapply(identical,a,b)],3),collapse="|"),b=paste(head(b[!mapply(identical,a,b)],3),collapse="|")))
 out}
for(n in names(H)){ d<-walk(H[[n]],B[[n]]); d<-d[!grepl("horodatage|duree_sec|temps",d$p),]; cat("\n###",n,nrow(d),"\n"); for(i in seq_len(nrow(d))) cat(d$p[i],"\n  tete:",substr(d$a[i],1,520),"\n  main:",substr(d$b[i],1,400),"\n")}

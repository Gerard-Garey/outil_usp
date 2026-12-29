source("R/charger_moteur.R"); e<-new.env(); charger_moteur("R/engine.R",dans=e)
f<-tempfile()
set.seed(1); al<-c("1","2",".",",",",",",","\"","\"","\n","\n"," ","a","\t","\r\n","\\","'","#","\\\"")
cl<-list(); bad<-list(); acc<-0; lenmis<-0; warnn<-0
py<-list()
strict<-function(txt){ # analyse independante : guillemets bascule, "" dans cite = "
 ch<-strsplit(gsub("\r\n","\n",txt),"")[[1]]; recs<-list(); rec<-character(0); cur<-""; q<-FALSE; i<-1; n<-length(ch)
 while(i<=n){c<-ch[i]
  if(q){ if(c=="\""){ if(i<n&&ch[i+1]=="\""){cur<-paste0(cur,"\"");i<-i+1} else q<-FALSE} else cur<-paste0(cur,c)}
  else if(c=="\"") q<-TRUE else if(c==","){rec<-c(rec,cur);cur<-""} else if(c=="\n"){recs<-c(recs,list(c(rec,cur)));rec<-character(0);cur<-""} else cur<-paste0(cur,c)
  i<-i+1}
 if(length(rec)||nzchar(cur)) recs<-c(recs,list(c(rec,cur))); recs}
for(k in 1:40000){
 txt<-paste(sample(al,sample(5:40,1),TRUE),collapse="")
 writeBin(charToRaw(txt),f)
 for(ent in c(TRUE,FALSE)){
 w<-NULL
 r<-withCallingHandlers(tryCatch(e$engine_lire_csv(f,ent),usp_refus_lecture=function(x)NULL,error=function(x)structure(conditionMessage(x),class="err")),warning=function(x){w<<-conditionMessage(x);invokeRestart("muffleWarning")})
 if(!is.null(w)){warnn<-warnn+1; if(warnn<6) {cat("WARN",w," : ");print(txt)}}
 if(inherits(r,"err")){cl[[unclass(r)]]<-c(cl[[unclass(r)]],txt);next}
 if(is.null(r)) next
 acc<-acc+1
 s<-strict(txt); if(ent){h<-s[[1]];s<-s[-1]} 
 m<-unname(as.matrix(r)); n<-ncol(r)
 s<-lapply(s,function(v)c(v,rep("",max(0,n-length(v)))))
 tr<-function(x)gsub("^[ \t]+|[ \t]+$","",x)
 ok<-length(s)==nrow(m)&&all(vapply(seq_along(s),function(i)identical(tr(s[[i]]),tr(m[i,])),NA))
 if(ok&&ent) ok<-identical(tr(h),tr(names(r)))
 if(!ok) bad[[length(bad)+1]]<-list(ent,txt,r)
 }}
cat("acceptes",acc,"differents",length(bad),"avert",warnn,"\n")
for(n in names(cl)){cat("ERR",n,length(cl[[n]]),"\n");print(head(cl[[n]],2))}
o<-order(vapply(bad,function(b)nchar(b[[2]]),1)); for(b in bad[head(o,25)]){cat(b[[1]]," ");print(b[[2]]);print(b[[3]])}

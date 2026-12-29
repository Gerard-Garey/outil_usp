source("/tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais/t/com.R")
X<-file.path(T0,"../x"); cat(substr(lx(ap,file.path(X,"masq_target.xlsx")),1,260),"\n")
r<-read.csv(don("triangle_mw_trapeze.csv"));r$Total<-rowSums(r[,-1],na.rm=TRUE);f<-tempfile(tmpdir=T0,fileext=".xlsx");ap$engine_ecrire_xlsx(r,f);v<-tri(ap,lx(ap,f));cat("classeur Total",sig(ap,v,TRUE),"\n")
f<-ec(readLines(file.path(X,"../x/tronq.xlsx"),warn=FALSE)); e<-tryCatch(ap$engine_lire_xlsx(file.path(X,"tronq.xlsx")),error=identity);print(class(e))

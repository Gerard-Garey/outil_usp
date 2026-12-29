src <- readLines("/tmp/claude-0/s/743482382977/scratchpad/a719x/lire.R"); eval(parse(text=src[1:(length(src)-1)]))
for (f in file.path(X,"f",c("inline_SharedStrings.xlsx","accent_feuille.xlsx"))) cat(basename(f),"\n  ",f1(A,f),"\n  ",f1(P,f),"\n")
invisible(Sys.setlocale("LC_CTYPE","C")); f<-file.path(X,"f","accent_feuille.xlsx"); cat("locale C\n  ",f1(A,f),"\n  ",f1(P,f),"\n"); invisible(Sys.setlocale("LC_CTYPE","C.UTF-8"))
crc <- get(".crc32",environment(P)); con <- file(file.path(X,"crc.bin"),"rb"); n<-0; ko<-0
repeat { l <- readBin(con,"integer",1,size=4,endian="little"); if(!length(l)) break; h <- readBin(con,"raw",4); d <- readBin(con,"raw",l); n<-n+1; if(!identical(crc(d),h)) ko<-ko+1 }
cat("CRC vs zlib de Python :",n,"suites,",ko,"ecart\n")
o <- as.raw(sample(0:255,2^24,TRUE)); print(system.time(crc(o))); print(system.time(crc(raw(1e6))))
# mutations aleatoires
set.seed(1); base <- file.path(X,"f",c("ok_base.xlsx","ok_libreoffice.xlsx","ok_flux.xlsx","ok_force64.xlsx"))
res <- list(); mx <- 0; msgs<-character()
for (b in base) { o <- readBin(b,"raw",file.size(b)); for (i in 1:2500) { x<-o; mode <- i%%4
  if (mode==0) x <- x[-(sample(length(x),1)+0:sample(0:20,1))] else if (mode==1) { p<-sample(length(x),1); x<-c(x[1:p],as.raw(sample(0:255,sample(9,1),TRUE)),x[-(1:p)]) } else { p<-sample(length(x),mode-1); x[p]<-as.raw(sample(0:255,mode-1,TRUE)) }
  x<-x[!is.na(x)]; f<-file.path(X,"m.xlsx"); writeBin(x,f); s<-f1(P,f); t<-as.numeric(sub(".*\\[([0-9.]+)s.*","\\1",s)); mx<-max(mx,t); k<-sub(" .*","",s); res<-c(res,k); if (k=="ERREUR") msgs<-union(msgs,substr(s,1,60)); if(k=="AUTRE") cat("AUTRE",b,i,s,"\n") } }
print(table(unlist(res))); cat("max s",mx,"\n"); print(sub("\\[.*","",msgs)|>unique())

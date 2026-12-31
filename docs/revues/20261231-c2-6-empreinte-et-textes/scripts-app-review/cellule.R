# identification independante de la cellule de plus petite p de Student (residus studentises externes)
f <- function(ch){ C<-as.matrix(read.csv(ch)[,-1]); r<-NULL
 for(j in 1:(ncol(C)-1)){ ok<-which(!is.na(C[,j+1])&!is.na(C[,j])); n<-length(ok); if(n<4) next
  m<-lm(C[ok,j+1]~0+C[ok,j],weights=1/C[ok,j]); t<-rstudent(m); r<-rbind(r,data.frame(i=ok-1,j=j-1,n=n,t=unname(t),p=2*pt(-abs(unname(t)),n-2))) }
 cat(ch,"N =",nrow(r),"\n"); print(head(r[order(r$p),],3),digits=6)}
a<-commandArgs(TRUE); for(x in a) f(x)

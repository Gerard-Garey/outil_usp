src <- readLines("/tmp/claude-0/s/743482382977/scratchpad/a719x/lire.R"); eval(parse(text=src[1:(length(src)-1)]))
source("tests/outils_tests.R")
s <- function(e,L,f) tryCatch({d<-L(f); r<-e$run_engine(xt=d$xt,yt=d$yt,methode="premium",annexe="II",segment=1,B=99,seed=20260831,date_reference="2026-12-31",nature_donnees="brutes"); if(isTRUE(r$ok)) format(r$parametre_final$sigma_usp,digits=10) else paste("ok=FALSE",r$validation$erreurs)},error=function(e)paste(class(e)[1],conditionMessage(e)))
print(args(ap$run_engine))
for(f in c("ok_base","ok_libreoffice","ok_force64","BAD_valeur","DBL")) {g<-file.path(X,"f",paste0(f,".xlsx")); cat(f,"|",s(av,A,g),"|",s(ap,P,g),"\n")}

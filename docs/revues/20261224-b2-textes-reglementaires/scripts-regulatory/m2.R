setwd("/tmp/claude-0/s/356055783059/scratchpad/regulatory-b2/head"); source("R/charger_moteur.R"); charger_moteur("R/engine.R")
d <- utils::read.csv("/home/user/outil_usp/tests/donnees/triangle_mw.csv")
m <- as.matrix(d[, setdiff(names(d), "i")]); storage.mode(m) <- "double"; m <- unname(m)
aj <- mw_ajuster(m); M <- mw_msep(aj); I<-aj$I;J<-aj$J; u <- aj$C_chapeau[-1,J+1]
cat("I,J",I,J,"msep",M$msep,"\n"); Q<-aj$Q;S<-aj$S;Sp<-aj$Sp
dl <- vapply(1:I,function(i){v<-Q[I-i+1]/S[I-i+1]; if(I-i+1<=J-1) for(j in (I-i+1):(J-1)) v<-v+m[I-j+1,j+1]/Sp[j+1]*Q[j+1]/S[j+1]; v},0)
m15 <- M$terme_variance + sum(u*sum(u)*dl)
R <- sum(u) - sum(aj$dernier_observe[-1])
cat("racines/msep: consolidee",M$msep," 2015",m15," ecart 2015 vs appliquee",m15/M$msep-1," appliquee vs 2015",M$msep/m15-1,"\n")
for (seg in 1:12) {c <- CRED_COURT; if(seg %in% c(1,5,6)) c<-CRED_LONG; c<-c[[as.character(I+1)]]; s<-ANNEXE_II$sigma_reserve[seg]
 cat(seg,"c",c,"R",R,"sigma cons",c*sqrt(M$msep)/R+(1-c)*s," 2015",c*sqrt(m15)/R+(1-c)*s,"\n")}

suppressMessages(library(jsonlite)); source("R/charger_moteur.R"); charger_moteur()
o <- fromJSON("../sortie/s2.json", simplifyVector=FALSE)
d <- data.frame(xt=c(104.20,102.25,109.34,114.64,118.41,121.28,132.40,131.22),yt=c(68.97,76.76,83.49,95.38,88.96,70.22,78.89,117.37))
r <- run_engine(xt=d$xt,yt=d$yt,methode="premium",segment=1L,annexe="II",T=8,B=999,alpha=.10,seed=20260831,theta_equiv=.1,nature_donnees="brutes",date_reference="2026-12-31")
saveRDS(r,"../sortie/r_prem.rds"); tb <- engine_table_tests(r)
cat("lignes",nrow(tb)," sigma",sprintf("%.6f",r$parametre_final$sigma_usp),"\n")
ex <- read.csv("../sortie/tests.csv",check.names=FALSE); cat("csv lignes",nrow(ex)," p identiques",isTRUE(all.equal(ex$p_retenue,tb$p_retenue,tolerance=1e-12))," verdicts",identical(ex$verdict,tb$verdict),"\n")
print(table(tb$variante,tb$base)); print(tb[tb$variante!="principale"|tb$base=="r",c("famille","test","base","variante")],right=FALSE)
syn <- do.call(rbind,lapply(o$synth,function(t) do.call(rbind,lapply(t[-1],function(l) data.frame(verdict=sub("\n.*","",l[[1]]),test=sub("\n.*","",l[[2]]),p=l[[5]],sens=l[[7]])))))
num <- function(s) suppressWarnings(as.numeric(sub(",",".",s)))
m <- match(paste(syn$test),tb$test); 
s0 <- tb[tb$variante=="principale"&tb$base%in%c("commun","z"),]
cat("synth lignes",nrow(syn),"attendues",nrow(s0),"\n")
s0 <- s0; ord<-match(syn$test,s0$test); # doublons possibles (p de famille)
for(t in unique(syn$test)){a<-syn[syn$test==t,];b<-s0[s0$test==t,]; if(nrow(a)!=nrow(b)||!identical(a$verdict,b$verdict)||any(abs(num(a$p)-round(b$p_retenue,4))>1e-9,na.rm=TRUE)||any(is.na(num(a$p))!=is.na(b$p_retenue))) {cat("ECART",t,"\n");print(a);print(b[,c("verdict","p_retenue")])}}
cat("comparaison synthese finie\n")
print(r$validation$avertissements)

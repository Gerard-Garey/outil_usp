source("charger_moteur.R"); m<-charger_moteur("e714.R",NULL)
for(T in 8:16){ n<-T-2; a<-ceiling(n/2);b<-floor(n/2); cat("T",T,"paire a la mediane n1,n2",a,b,"p_min",format(m$runs_p_min(a,b),digits=4)," sans egalite",format(m$runs_p_min(floor(T/2),floor(T/2)),digits=4),"\n")}
r9<-c(.55,.80,.60,.83,.62,.70,.86,.70,.90); x9<-c(50,80,120,200,300,150,90,60,240)
a<-suppressWarnings(m$run_engine(xt=x9,yt=x9*r9,methode="premium",segment=1,annexe="II",nature_donnees="brutes",B=199,seed=20260831,date_reference="2026-12-31"))
l<-Filter(function(l) identical(l$mc_nom,"Runsr"),a$tests)[[1]]; cat("T=9 delta",a$metadata$delta," ",l$type,l$verdict,l$inoperant,l$p_min,"\n",substr(l$detail,1,200),"\n")
x<-deparse(stats:::cor.test.default); i<-grep("pkendall",x); cat(x[i[1]:(max(i)+8)],sep="\n")

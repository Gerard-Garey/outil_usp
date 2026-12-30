setwd("/tmp/claude-0/s/806248881350/scratchpad/audit-4/repo"); source("R/charger_moteur.R"); charger_moteur(); source("../dh_9c.R")
m<-matrix(NA_real_,6,6); m[,1]<-1000+40*(1:6); for(j in 1:5) for(i in 1:6) if(i+j<=6) m[i,j+1]<-round(m[i,j]*(1+2*exp(-.5*j))*(1+.02*sin(7*i+3*j)),2)
r<-run_engine(methode="reserve2",triangle=m,segment=1,B=99,date_reference="2026-12-31")
for(k in c(TRUE,FALSE)) {o<-rapport_html(r,NULL,sprintf("../out/six-%s.html",k),interactif=k); cat(o$mode,"\n")}

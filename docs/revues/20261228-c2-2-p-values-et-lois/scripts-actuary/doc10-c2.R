source("R/charger_moteur.R"); charger_moteur()
yy<-c(68.97,76.76,83.49,95.38,88.96,70.22,78.89,10)
for(e in c(0,3.4e-7,9e-7,1.05e-6,1e-4,1e-2)){x<-100*(1+e*(0:7)/7);f<-usp_ajuster(x,yy);l<-usp_lr_delta(f,B=199);b<-l[c("borne0","borne1")]
 brut<-usp_ajuster_contraint(x,yy,0,f$gamma)$obj-f$obj_min
 cat("e",e,"constants",usp_volumes_constants(x),"ecart brut/e",brut/e,"LR",sapply(b,`[[`,"lr"),"p_mc",sapply(b,`[[`,"p_mc"),"\n")}

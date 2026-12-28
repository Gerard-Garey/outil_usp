source("charger_moteur.R"); m<-charger_moteur("e714.R",NULL)
J<-list(jeu=list(c(50,80,120,200,300,150,90,60),c(.52,.80,.70,.66,.83,.62,.70,.93)),T12var=list(c(50,80,120,200,300,150,90,60,240,110,70,180),c(.55,.80,.60,.83,.62,.70,.86,.64,.90,.70,.66,.95)))
for(n in names(J)){ x<-J[[n]][[1]];r<-J[[n]][[2]];f<-m$usp_ajuster(x,x*r); TT<-length(x); set.seed(3)
 Z<-replicate(40000,{v<-m$usp_simuler(f)/x; s<-sign(v-median(v)); k<-rank(v); s2<-s[!(k%in%c(TT/2,TT/2+1))]; c(1+sum(diff(s)!=0),1+sum(diff(s2)!=0))})
 u<-r-mean(r); tt<-m$test_runs(u,plancher=max(r)); zf<-m$.runs_z(Z[1,],TT/2,TT/2); zz<-m$.runs_z(Z[2,],TT/2-1,TT/2-1)
 p<-function(z) 2*min(mean(z>=tt$stat-1e-9),mean(z<=tt$stat+1e-9))
 cat(n,"delta",f$delta,"R",tt$runs,"Z",tt$stat,"p comme avant",p(zf),"p egalite reproduite",p(zz)," p exacte echangeable",m$runs_p_exacte(u,plancher=max(r)),"\n")}
# niveau (loi echangeable, T=12) : rejets de la p d'avant avec egalite mediane
q<-function(n1,z0) {d<-m$.runs_dens(n1,n1); d}
str(q(5)); 
for(TT in c(8,10,12,14,16)){ n<-TT/2; full<-m$.runs_dens(n,n); red<-m$.runs_dens(n-1,n-1); R1<-2:(2*n);R0<-2:(2*n-2)
 pf<-if(is.list(full)) full$prob else as.numeric(full); pr<-if(is.list(red)) red$prob else as.numeric(red)
 zf<-m$.runs_z(R1,n,n); zr<-m$.runs_z(R0,n-1,n-1); pv<-sapply(zr,function(z) min(1,2*min(sum(pf[zf>=z-1e-9]),sum(pf[zf<=z+1e-9]))))
 pe<-sapply(seq_along(R0),function(i) min(1,2*min(sum(pr[1:i]),sum(pr[i:length(pr)]))))
 cat("T",TT,"rejets a 0,10 avec egalite mediane : ancienne p",round(sum(pr[pv<.1]),4)," p exacte reduite",round(sum(pr[pe<.1]),4)," a 0,05:",round(sum(pr[pv<.05]),4),round(sum(pr[pe<.05]),4),"\n")}

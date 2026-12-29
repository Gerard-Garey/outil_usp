source("R/charger_moteur.R"); charger_moteur()
# loi exacte de S avec groupes d'ex aequo t : inversions du multi-ensemble, [n]!/prod [t_i]!
mul<-function(a,b){r<-numeric(length(a)+length(b)-1);for(i in seq_along(b))r[i:(i+length(a)-1)]<-r[i:(i+length(a)-1)]+a*b[i];r}
qf<-function(n){p<-1;for(k in seq_len(n)[-1])p<-mul(p,rep(1,k));p}
div<-function(a,b){q<-numeric(length(a)-length(b)+1);for(i in seq_along(q)){q[i]<-a[i]/b[1];a[i:(i+length(b)-1)]<-a[i:(i+length(b)-1)]-q[i]*b};q}
loiS<-function(n,t){p<-qf(n);for(k in t)p<-div(p,qf(k));M<-length(p)-1;list(S=M-2*(0:M),pr=p/sum(p))}
# controle par enumeration T=8, une paire
l<-loiS(8,2);cat("T=8 paire P(|S|>=13,15,17):",sapply(c(13,15,17),function(s) sum(l$pr[abs(l$S)>=s])),"\n")
Zf<-function(S,n,t){tt<-sum(t*(t-1)*(2*t+5));V<-(n*(n-1)*(2*n+5)-tt)/18;ifelse(S>0,(S-1)/sqrt(V),ifelse(S<0,(S+1)/sqrt(V),0))}
cat("Taille de la p de Monte-Carlo (B infini) de MK, observe a ex aequo, simulations sans, seuils 0,10 / 0,05 ; et sans ex aequo (exacte)\n")
for(n in c(8,10,12,13,15,20)) for(t in list(2,c(2,2),3)) { a<-loiS(n,1);za<-Zf(a$S,n,0*1+1); b<-loiS(n,t);zb<-Zf(b$S,n,t)
 pf<-function(z,z0,pr) sapply(z,function(q) min(1,2*min(sum(pr[z0>=q-1e-9]),sum(pr[z0<=q+1e-9]))))
 pb<-pf(zb,za,a$pr); pa<-pf(za,za,a$pr); pc<-pf(zb,zb,b$pr)
 cat(sprintf("T=%d t=%s  MC %.4f %.4f | sans ex aequo %.4f %.4f | loi conditionnelle %.4f %.4f\n",n,paste(t,collapse="+"),sum(b$pr[pb<.1]),sum(b$pr[pb<.05]),sum(a$pr[pa<.1]),sum(a$pr[pa<.05]),sum(b$pr[pc<.1]),sum(b$pr[pc<.05])))}

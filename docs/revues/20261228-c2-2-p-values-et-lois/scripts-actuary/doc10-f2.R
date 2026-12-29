source("R/charger_moteur.R"); charger_moteur()
pv<-function(v,q,tol){if(tol)v<-{o<-order(v);s<-v[o];g<-cumsum(c(TRUE,diff(s)>1e-11*pmax(1,abs(s[-1]))));w<-v;w[o]<-s[!duplicated(g)][g];w}
 n<-length(v);h<-rank(-v,ties.method="max")/n;b<-rank(v,ties.method="max")/n;pmin(1,switch(q,haut=h,bas=b,deux=2*pmin(h,b)))}
ex<-function(M,cat,lab){for(j in colnames(M)){v<-M[,j];v<-v[is.finite(v)];if(length(v)<50)next;a<-pv(v,cat[[j]]$queue,FALSE);b<-pv(v,cat[[j]]$queue,TRUE);if(any(a!=b))cat(lab,j,sprintf("part changee %.3f, hausse max %.4f, baisse max %.4f, taux 0,10 : %.4f -> %.4f ; 0,05 : %.4f -> %.4f\n",mean(a!=b),max(b-a),max(a-b),mean(a<.1),mean(b<.1),mean(a<.05),mean(b<.05)))}}
t<-unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[-1]));aj<-mw_ajuster(t)
for(T in c(8,9,10,11,14,15)){set.seed(T);x<-50+300*runif(T);y<-x*exp(rnorm(T,-.4,.2));f<-usp_ajuster(x,y);ex(usp_bootstrap(f,B=999,seed=401)$stats_boot,USP_CATALOGUE_MC,paste("LN T =",T))}
cat("fin\n")

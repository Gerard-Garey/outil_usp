setwd("/tmp/claude-0/s/784234532199/scratchpad/wtdoc"); source("R/charger_moteur.R"); charger_moteur(); E<-environment(run_engine)
OT<-new.env(); sys.source("tests/outils_tests.R",OT)
g<-function(n,x,r){z<-suppressWarnings(run_engine(xt=x,yt=x*r,methode="premium",segment=1,annexe="II",nature_donnees="brutes",B=199,date_reference="2026-12-31"))
 cat("\n##",n,"delta",z$fit$delta,"\n"); for(l in z$tests) if(isTRUE(l$mc_nom%in%c("Runs","Runsr"))) cat(sprintf("%-9s %-11s %-6s inop=%s ex=%s as=%s mc=%s pmin=%s ret=%s\n   %s\n",l$mc_nom,l$type,l$verdict,l$inoperant,format(l$p_exacte),format(l$p_asymptotique),format(l$p_mc),format(l$p_min),format(l$p_retenue),substr(l$detail,1,300)))}
r8<-c(.52,.80,.70,.66,.83,.62,.70,.93); g("T8 r ea, volumes distincts",c(50,80,120,200,300,150,90,60),r8); g("T8 jumelles",c(50,80,120,200,300,150,120,60),r8); g("T8 cst",rep(100,8),r8)
C<-E$MW_CATALOGUE_MC
p<-function(v){N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max");pmin(2*pmin(u,d),N)/N}
o<-parallel::mclapply(201:212,function(s){z<-suppressWarnings(run_engine(methode="reserve2",triangle=OT$.tri,segment=1,annexe="II",B=999,seed=s,date_reference="2026-12-31"));b<-z$bootstrap
 v<-c(b$stats_obs$CorrDev,b$stats_boot[,"CorrDev"]);a<-p(v);w<-p(E$engine_aplatir_ex_aequo(v));c(d10=mean(w<.1)-mean(a<.1),d05=mean(w<.05)-mean(a<.05))},mc.cores=4)
print(C$CorrDev$queue); print(summary(t(simplify2array(o)))); print(t(simplify2array(o)))

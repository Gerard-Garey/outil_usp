setwd("/tmp/claude-0/s/784234532199/scratchpad/wtdoc"); source("R/charger_moteur.R"); charger_moteur(); E<-environment(run_engine)
OT<-new.env(); sys.source("tests/outils_tests.R",OT); C<-E$MW_CATALOGUE_MC
p<-function(v,q){N<-length(v);u<-rank(-v,ties.method="max");d<-rank(v,ties.method="max");switch(q,haut=u,bas=d,deux=pmin(2*pmin(u,d),N))/N}
o<-parallel::mclapply(101:112,function(g){z<-suppressWarnings(run_engine(methode="reserve2",triangle=OT$.tri,segment=1,annexe="II",B=999,seed=g,date_reference="2026-12-31"))
 b<-z$bootstrap; r<-sapply(colnames(b$stats_boot),function(nm){v<-c(b$stats_obs[[nm]],b$stats_boot[,nm]);v<-v[is.finite(v)];a<-p(v,C[[nm]]$queue);w<-p(E$engine_aplatir_ex_aequo(v),C[[nm]]$queue);c(ch=mean(a!=w),mx=max(w-a),d10=mean(w<.1)-mean(a<.1),d05=mean(w<.05)-mean(a<.05))})
 m<-unlist(lapply(z$tests,function(l) if(grepl("^M3",l$famille)&&identical(l$type,"test")&&!is.na(l$mc_nom)&&is.finite(l$p_mc)) l$mc_nom))
 A<-rbind(unlist(b$stats_obs[m]),unname(b$stats_boot[,m])); h<-function(ap){n<-sapply(seq_along(m),function(j){v<-A[,j];if(ap)v<-E$engine_aplatir_ex_aequo(v);p(v,C[[m[j]]]$queue)});mm<-apply(n,1,min);rank(mm,ties.method="max")/length(mm)}
 a<-h(FALSE);w<-h(TRUE);list(r=r,M3=c(ch=mean(a!=w),hmax=max(w-a),bmin=min(w-a),d10=mean(w<.1)-mean(a<.1),d05=mean(w<.05)-mean(a<.05),dis10=mean((w<.1)!=(a<.1)),dis05=mean((w<.05)!=(a<.05))))},mc.cores=4)
R<-simplify2array(lapply(o,`[[`,"r")); print(round(apply(R,1:2,mean),5)); print(round(apply(R,1:2,max),5)); print(round(apply(R,1:2,min),5)); print(t(sapply(o,`[[`,"M3")))

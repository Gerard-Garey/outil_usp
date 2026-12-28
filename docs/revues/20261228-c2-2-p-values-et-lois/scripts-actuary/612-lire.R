d<-"/tmp/claude-0/s/784234532199/scratchpad/avis612"; S<-readRDS(file.path(d,"res.rds"))
source(file.path(d,"charger.R"),local=TRUE); e<-new.env(parent=globalenv()); charger_moteur(file.path(d,"apres.R"),dans=e)
for(g in names(S)[1:3]){a<-S[[g]]$avant;b<-S[[g]]$apres
 cat("\n==",g,"\n"); nm<-grep("sigma2|Jm1",names(a$ajustement),value=TRUE); cat(names(a$ajustement),"\n")
 J<-as.integer(sub(".*x","",g)); 
 sb<-a$bootstrap$stats_boot; cat(class(sb),dim(sb),"\n"); 
 cat("detail M6 apres:",b$tests[[20]]$detail,"\n")
 print(e$MW_CATALOGUE_MC[c("PenteIntra","Alpha")])
 T0<-e$engine_table_tests(a)
 for(k in c("PenteIntra","Alpha")){ i<-which(T0$mc_nom==k); obs<-T0$statistique[i]; if(is.na(obs)) obs<-T0$estimation[i]
  x<-a$bootstrap$stats_boot[,k]; y<-b$bootstrap$stats_boot[,k]
  cat(k,"ligne",i,"obs",obs,"n|x|>=|obs| avant",sum(abs(x)>=abs(obs)),"apres",sum(abs(y)>=abs(obs)),
   "entrees",sum(abs(y)>=abs(obs)&abs(x)<abs(obs)),"sorties",sum(abs(y)<abs(obs)&abs(x)>=abs(obs)),"signe: x>=obs",sum(x>=obs),sum(y>=obs)," x<=obs",sum(x<=obs),sum(y<=obs),"sd",sd(x),sd(y),"\n")}
 cat("ic avant",unlist(a$ic_bootstrap),"\nic apres",unlist(b$ic_bootstrap),"\n")
 chg<-names(a$bootstrap$p_mc)[a$bootstrap$p_mc!=b$bootstrap$p_mc]; cat("p_mc changes:",chg,"\n"); cat("sorties sans p_mc: famille",capture.output(str(a$bootstrap[setdiff(names(a$bootstrap),c("stats_boot","sigma_boot","p_mc","err_mc"))],1)),sep="\n")}

setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
f <- function(m,s,a,n,d,...) { r <- engine_valider_declarations(m,s,a,n,d,...); cat(sprintf("%-8s %s-%s %-6s %s ok=%s texte=%s np=%s\n",m,a,format(s),format(n),d,r$ok,format(r$texte_applicable),format(r$facteur_np)), if(!r$ok) paste0("   ",substr(paste(r$erreurs,collapse=" | "),1,170),"\n") else "") }
f("premium",1,"II","nettes","2019-12-31"); f("premium",1,"II","nettes","2020-01-01"); f("premium",1,"II","nettes","2027-01-29"); f("premium",1,"II","nettes","2027-01-30"); f("premium",1,"II","nettes","2027-01-30",reassurance_np=TRUE); f("premium",4,"II","nettes","2027-01-30",reassurance_np=FALSE); f("premium",2,"XIV","nettes","2027-01-30"); f("reserve1",2,"XIV",NULL,"2027-01-30"); f("reserve2",2,"XIV",NULL,"2027-01-30",cdd_qualifiante=TRUE); f("reserve2",2,"XIV",NULL,"2027-01-30",cdd_qualifiante=FALSE); f("reserve1",1,"XIV",NULL,"2026-12-31"); f("reserve1",1,"XIV",NULL,"2026-12-31",activite_perequation=TRUE)
# sens des ecarts des formes fautives
ta <- NULL; tri <- as.matrix(read.csv("tests/donnees/triangle_mw.csv")[,-1])
aj <- mw_ajuster(unname(tri)); m <- mw_msep(aj)$msep; I<-aj$I; J<-aj$J
D <- sapply(1:I,function(i){v<-aj$Q[I-i+1]/aj$S[I-i+1]; if(I-i+1<=J-1) for(j in (I-i+1):(J-1)) v<-v+tri[I-j+1,j+1]/aj$Sp[j+1]*aj$Q[j+1]/aj$S[j+1]; v}); u<-aj$ultime[-1]
p <- sum(u^2*aj$Q[I-(1:I)+1]/aj$dernier_observe[-1]); m15 <- p+sum(u*sum(u)*D); mf <- p+sum(sapply(1:I,function(i) u[i]*sum(u[seq_len(I)>i])*D[i]))
cat(sprintf("moteur %.3f ; 2015 %.3f ; ancien %.3f\n moteur/2015-1 = %+.1f%% ; 2015/moteur-1 = %+.1f%% ; moteur/ancien-1 = %+.1f%% ; ancien/moteur-1 = %+.1f%%\n",m,m15,mf,100*(m/m15-1),100*(m15/m-1),100*(m/mf-1),100*(mf/m-1)))

C <- "/tmp/claude-0/s/743482382977/scratchpad/audit718b/"
source(paste0(C,"R/charger_moteur.R")); P <- new.env(); charger_moteur(paste0(C,"R/engine.R"),P)
tz <- read.csv(paste0(C,"tests/donnees/triangle_mw_trapeze.csv")); cr <- read.csv(paste0(C,"tests/donnees/triangle_mw.csv"))
tz <- as.matrix(tz)[,-1]; cr <- as.matrix(cr); cr <- cr[, colnames(cr)!="i"]
print(dim(cr)); f <- tempfile(fileext=".csv")
go <- function(nom, ent, M, ref=NULL){ x <- apply(M,2,function(v) ifelse(is.na(v),"",format(v,digits=15,trim=TRUE)))
 l <- apply(x,1,paste,collapse=","); if(!is.null(ent)) l <- c(paste(ent,collapse=","),l); writeLines(l,f)
 t <- tryCatch(P$engine_lire_csv(f),error=function(e) conditionMessage(e)); r <- if(is.character(t)) list(ok=FALSE,erreurs=paste("CSV:",t)) else P$engine_lire_triangle(t)
 cat("\n##",nom,": ok=",isTRUE(r$ok), if(isTRUE(r$ok)) paste(dim(r$triangle),collapse="x"), if(!is.null(ref)&&isTRUE(r$ok)) paste("identique:",isTRUE(all.equal(unname(r$triangle),unname(ref),tolerance=0))),"\n  ",substr(c(r$erreurs,r$avertissements_lecture),1,190),sep=" ","\n") }
j <- paste0("j",0:5); jc <- paste0("j",0:7); a <- 1:8; m <- 2017:2024
cat("---- motif 1\n")
go("sans rien",NULL,tz); go("remede j",j,tz,tz); go("sans ent, annees",NULL,cbind(a,tz)); go("remede i,j",c("i",j),cbind(a,tz),tz)
go("remede i,j sur millesimes",c("i",j),cbind(m,tz),tz); go("sans ent, millesimes",NULL,cbind(m,tz))
go("remede inadapte: i en trop",c("i",j),tz)
go("montants, i titre",c("i",300,962.71,1564.43,2025.44,2296.1,2512.37),cbind(a,tz)[-1,])
go("jours",c("i",365,730,1095,1461,1826,2191),cbind(a,tz)); go("ages arrondis",c("i",.33,.67,1,1.33,1.67,2),cbind(a,tz)); go("remede 12..",c("i",12*1:6),cbind(a,tz),tz)
go("desordre colonnes",c("i",0,2,1,3,4,5),cbind(a,tz[,c(1,3,2,4,5,6)])); go("desordre, remede titres seuls",c("i",0:5),cbind(a,tz[,c(1,3,2,4,5,6)]))
go("colonne finale numerique 5,5",c("i",0:4,4),cbind(a,tz)); go("total dernier 99",c("i",0:5,99),cbind(a,tz,rowSums(tz,na.rm=T)))
go("5 annees dev, 1er titre vide",c("",0:5),cbind(a,tz)); go("millesimes en-tete + annees sous titre num",c(0,2017:2022),cbind(a,tz)); 
go("sans ent carre",NULL,cr)
go("sans ent, col finale nulle part, trapeze 1 lg",c(1:7),cbind(a,tz))
cat("\n---- motif 2\n")
go("annee",c("annee",j),cbind(m,tz)); go("annee->i",c("i",j),cbind(m,tz),tz); go("annee fin",c(j,"annee"),cbind(tz,m)); go("fin->i",c(j,"i"),cbind(tz,m),tz)
go("i+annee",c("i","annee",j),cbind(a,m,tz)); go("retiree",c("i",j),cbind(a,tz),tz); go("num + annee",c("num","annee",j),cbind(a,m,tz)); go("i + annee apres 1er remede",c("i","annee",j),cbind(a,m,tz)); go("carre annee",c("annee",jc),cbind(m,cr)); go("carre ->i",c("i",jc),cbind(m,cr),cr)
t10 <- tz; t10[,1] <- 10:17; go("dev 10:17",c("i","dev",j[-1]),cbind(a,t10)); go("remede j0",c("i",j),cbind(a,t10),t10); go("remede j0, autres sans chiffre",c("i","j0","b","c","d","e","f"),cbind(a,t10),t10)
go("transpose carre, col dev 0..7, titres millesimes",c("dev",m),cbind(0:7,t(cr))); go("  puis renomme i",c("i",m),cbind(0:7,t(cr))); go("  renomme j0",c("j0",m),cbind(0:7,t(cr)))
go("transpose carre, dev, j",c("dev",paste0("a",1:8)),cbind(0:7,t(cr)));go("  puis i",c("i",paste0("a",1:8)),cbind(0:7,t(cr)))
go("transpose trapeze, dev",c("dev",m),cbind(0:5,t(tz)));go("  puis i",c("i",m),cbind(0:5,t(tz)))
go("annees decroissantes",c("annee",j),cbind(rev(m),tz)); go("5 lignes max: 4 annees",c("annee","j0","j1","j2"),cbind(1:4,rbind(c(10,20,30),c(11,21,NA),c(12,NA,NA),c(12,NA,NA))))
go("Colonne1",c("Colonne1",j),cbind(m,tz)); go("Annee N-1? 'annee 1'",c("annee1",j),cbind(m,tz)); go("exercice 2017 saute",c("exercice",j),cbind(c(2016,2018:2024),tz)); go("ligne Total",c("annee",j),cbind(c(2017:2024),tz)[c(1:8),]);
cat("\n---- millesimes\n"); go("trapeze millesimes",c("i",2017:2022),cbind(a,tz),tz); go("montants ronds 1900 2000 2100",c("i",1900,2000,2100),cbind(1:6,rbind(c(10,20,30),c(11,21,30),c(12,22,31),c(13,22,32),c(14,25,NA),c(15,NA,NA))));go("carre transpose",c("i",m),cbind(0:7,t(cr)));go("carre droit",c("i",m),cbind(a,cr))
go("calendaire carre",c("i",m),cbind(a,t(sapply(1:8,function(k) c(rep(NA,k-1),cr[k,1:(9-k)])))))

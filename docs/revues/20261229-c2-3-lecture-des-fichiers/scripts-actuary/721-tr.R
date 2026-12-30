S <- "/tmp/claude-0/s/384839443229/scratchpad"; setwd(file.path(S,"regen")); source("R/charger_moteur.R"); charger_moteur()
print(ls(pattern="lire_triangle|lire_donnees")); print(args(engine_lire_triangle))
run <- function(m) tryCatch({ r <- run_engine(methode="reserve2", triangle=m, segment=1, annexe="II", B=99, seed=20260831, date_reference="2026-12-31"); if (isTRUE(r$ok)) paste("sigma", format(r$parametre_final$sigma_usp,digits=6)) else paste("REFUS", paste(r$validation$erreurs, collapse=" | ")) }, error=conditionMessage)
imp <- function(n, d, hdr=TRUE) { f <- tempfile(fileext=".csv"); write.table(d, f, sep=",", na="", row.names=FALSE, col.names=hdr, quote=FALSE)
  r <- tryCatch(engine_lire_csv(f), error=conditionMessage); if(!is.data.frame(r)) {cat(n,": lecture:",r,"\n"); return()}
  v <- engine_lire_triangle(r); cat("\n##",n,": ok",v$ok,"| err:",v$erreurs,"| avert:",unlist(v[grep("avert|mess|info",names(v))]),"\n")
  if (v$ok) { m <- v[[which(vapply(v,is.matrix,NA))[1]]]; print(dim(m)); cat(run(m),"\n") } }
for (nom in c("triangle_mw.csv","triangle_mw_trapeze.csv")) { d <- read.csv(file.path("tests/donnees",nom),check.names=FALSE); print(names(d))
 num <- as.matrix(d); if (nrow(num)!=ncol(num) && nom=="triangle_mw.csv") num <- num[,-1]
 imp(paste(nom,"droit"), d)
 m <- if (grepl("^(i|annee|acc)",names(d)[1],ignore.case=TRUE)) as.matrix(d[,-1]) else as.matrix(d)
 cat("dim m",dim(m),"\n"); t1 <- as.data.frame(t(m)); names(t1) <- paste0("X",seq_len(ncol(t1)))
 imp(paste(nom,"transpose, en-tetes X"), t1)
 t2 <- t1; names(t2) <- 2016+seq_len(ncol(t2)); imp(paste(nom,"transpose, en-tetes millesimes"), t2)
 imp(paste(nom,"transpose, sans en-tete"), t1, FALSE)
 t3 <- cbind(dev=seq_len(nrow(t2)), t2); imp(paste(nom,"transpose, colonne dev et millesimes"), t3) }

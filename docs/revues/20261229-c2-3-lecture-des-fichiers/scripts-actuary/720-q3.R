source("R/charger_moteur.R"); charger_moteur()
T0 <- read.csv("tests/donnees/triangle_mw.csv"); M <- as.matrix(T0[grep("^j",names(T0))])
for (d in list(T0, setNames(as.data.frame(t(M)),paste0("j",0:7)))) { r <- engine_lire_triangle(d); m <- r$triangle; if (is.null(m)) m <- r$valeurs; if (is.null(m)) {print(names(r)); m <- r[[which(vapply(r,is.matrix,NA))[1]]]}
 e <- run_engine(methode="reserve2", triangle=m, segment=1L, B=99, date_reference="2026-12-31", nature_donnees="nettes"); cat(e$ok, unlist(e$validation$erreurs), format(e$parametre$sigma_usp, digits=10),"\n"); cat("avert:", length(e$validation$avertissements), "\n"); if(isTRUE(e$ok)) str(e$parametre[vapply(e$parametre,is.numeric,NA)]) }

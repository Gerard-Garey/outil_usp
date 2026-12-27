source("R/charger_moteur.R"); charger_moteur()
z <- read.csv("tests/donnees/triangle_mw_trapeze.csv",check.names=FALSE); m <- as.matrix(z[,-1]); 
k <- !is.na(m[,ncol(m)]); m[k,ncol(m)] <- 1.05*m[k,ncol(m)-1]
d <- cbind(z[1],m); write.csv(d,"../donnees/trapeze_degenere.csv",row.names=FALSE,na="")
v <- engine_lire_triangle(read.csv("../donnees/trapeze_degenere.csv",colClasses="character",check.names=FALSE)); a <- mw_ajuster(v$triangle); print(.GlobalEnv$engine_lire_triangle |> is.function()); print(get(".mw_cas_sigma_direct",envir=environment(run_engine))(a))
r <- run_engine(methode="reserve2",triangle=v$triangle,segment=1L,annexe="II",B=199,date_reference="2026-12-31"); print(r$ok); print(r$plots_data$usage_sigma); print(r$plots_data$facteurs); print(r$validation$avertissements)

# Classeurs reels : openpyxl, puis reenregistrement LibreOffice ; moteur avant / apres
options(warn=1); source("R/charger_moteur.R")
M <- lapply(c(avant="../engine_0.R", apres="R/engine.R"), function(f){e<-new.env(parent=globalenv()); charger_moteur(f,dans=e); e})
for (f in commandArgs(TRUE)) for (n in names(M)) { m <- M[[n]]
  r <- tryCatch({ d <- m$engine_lire_xlsx(f); mw <- "j0" %in% names(d)
    v <- if (mw) m$engine_lire_triangle(d) else m$engine_lire_donnees_csv(d)
    if (!v$ok) paste("REFUS int :", substr(paste(v$erreurs,collapse=" "),1,150)) else {
      a <- list(segment=1,annexe="II",B=99,date_reference="2026-06-30")
      z <- suppressWarnings(do.call(m$run_engine, c(a, if (mw) list(methode="reserve2",triangle=v$triangle) else list(methode="premium",nature_donnees="brutes",xt=v$xt,yt=v$yt))))
      if (z$ok) sprintf("%s sigma=%.10f", if (mw) paste(dim(v$triangle),collapse="x") else length(v$xt), z$parametre_final$sigma_usp) else paste("REFUS calc :", substr(paste(z$validation$erreurs,collapse=" "),1,150)) } },
    error=function(e) paste("REFUS lect :", class(e)[1], substr(conditionMessage(e),1,170)))
  cat(basename(f), n, r, sep=" | "); cat("\n") }

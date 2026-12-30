E <- "/tmp/claude-0/s/743482382977/scratchpad/revue-app-essais"
setwd(file.path(E,"app")); source("R/charger_moteur.R"); charger_moteur()
for (f in sort(list.files(file.path(E,"fichiers"), full.names=TRUE))) { b <- basename(f)
 r <- tryCatch(if (grepl("xlsx$",f)) engine_lire_xlsx(f) else engine_lire_csv(f), error=function(e) e)
 if (inherits(r,"error")) { cat("##",b,"->",class(r)[1],nchar(conditionMessage(r)),":",conditionMessage(r),"\n"); next }
 v <- if (startsWith(b,"t")) engine_lire_triangle(r) else engine_lire_donnees_csv(r)
 cat("##",b,"-> ok",v$ok,"| feuille",attr(r,"feuille_lue"),"|",v$erreurs,"|",v$avertissements_lecture,"\n")
 if (v$ok) { a <- if (startsWith(b,"t")) list(triangle=v$triangle,methode="reserve2") else list(xt=v$xt,yt=v$yt,methode="premium",nature_donnees="agregee")
 } }

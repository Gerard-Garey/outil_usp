M <- "/tmp/claude-0/s/692004940939/scratchpad/mes/"; options(width=200)
source("R/charger_moteur.R"); charger_moteur()
sig <- function(xt, yt, ...) { r <- suppressWarnings(run_engine(xt=xt, yt=yt, methode="premium", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99, ...))
  if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else paste("REFUS calcul:", substr(r$validation$erreurs[1],1,150)) }
sigt <- function(tri) { r <- suppressWarnings(run_engine(triangle=tri, methode="reserve2", segment=1, annexe="II", date_reference="2026-12-31", B=99)); if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else paste("REFUS calcul:", substr(r$validation$erreurs[1],1,150)) }
lire <- function(f) if (grepl("xlsx$", f)) engine_lire_xlsx(f) else engine_lire_csv(f)
jug <- function(d, tri=FALSE) { l <- if (tri) engine_lire_triangle(d) else engine_lire_donnees_csv(d)
  if (!l$ok) return(paste("motif d'erreurs:", substr(paste(l$erreurs, collapse=" | "),1,190)))
  paste0("LU ", if (tri) paste(dim(l$triangle),collapse="x") else l$n, " sigma=", if (tri) sigt(l$triangle) else sig(l$xt,l$yt), if (length(l$avertissements_lecture)) paste(" INFO:", substr(l$avertissements_lecture,1,110))) }
un <- function(f, tri=FALSE) cat(sprintf("%-34s: %s\n", f, tryCatch(jug(lire(paste0(M,f)), tri), error=function(e) paste0("[",class(e)[1],"] ",substr(conditionMessage(e),1,200)))))

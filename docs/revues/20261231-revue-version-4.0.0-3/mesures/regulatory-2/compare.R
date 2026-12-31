f <- function(p){ e <- parse(p, keep.source=FALSE, encoding="UTF-8"); o <- list()
 for (x in e) if (is.call(x) && as.character(x[[1]]) %in% c("<-","=") ) o[[paste(deparse(x[[2]]),collapse="")]] <- x[[3]]
 o }
a <- f("/tmp/claude-0/s/250433500012/scratchpad/regulatory-2/old/engine.R"); b <- f("/home/user/outil_usp/R/engine.R")
cat("avant", length(a), "apres", length(b), "\n")
cat("ajoutes:", setdiff(names(b),names(a)), "\n\nretires:", setdiff(names(a),names(b)), "\n\n")
c <- intersect(names(a),names(b)); d <- c[!mapply(function(n) identical(a[[n]],b[[n]]), c)]
cat("changes:", d, "\n\n")
k <- c("ANNEXE_II","ANNEXE_XIV","SEGMENTS","SYSTEMES_PEREQUATION","CRED_LONG","CRED_COURT","TEXTES_APPLICABLES","usp_pi","usp_noyau","usp_objectif","usp_ajuster","usp_parametre","usp_parametre_standard","usp_credibilite","usp_bareme_segment","mw_ajuster","mw_msep","mw_parametre","engine_valider_declarations",".engine_etat_perequation","engine_valider_donnees","mw_valider_triangle","run_engine",".run_engine_mw")
print(sapply(k, function(n) c(present=n %in% names(b), identique= n %in% c && !(n %in% d))))

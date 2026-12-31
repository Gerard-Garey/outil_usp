setwd("/tmp/claude-0/s/133555905580/scratchpad/aud749/depot")
source("R/charger_moteur.R")
a <- new.env(); b <- new.env(); 
A <- charger_moteur("../avant.R", a); B <- charger_moteur("R/engine.R", b)
args <- commandArgs(TRUE)
un <- function(e,f){ d <- tryCatch(e$engine_lire_xlsx(f), error=identity)
 if (inherits(d,"error")) return(list(paste0("REFUS[",class(d)[1],"] ",substr(gsub("Classeur [a-z]+ : dans la feuille lue, ","",conditionMessage(d)),1,170)),d=NULL))
 r <- (if (any(names(d) %in% c("j0"))) e$engine_lire_triangle else e$engine_lire_donnees_csv)(d)
 list(if(r$ok) paste("lu n =", if(is.null(r$n)) paste(dim(r$triangle),collapse="x") else r$n, "attr:", paste(attr(d,"colonnes_masquees"),collapse=",")) else paste("NON OK:",substr(paste(r$erreurs,collapse=" "),1,120)), d=d, r=r)}
for (f in args){ x<-un(a,f); y<-un(b,f); y0<-y; if(!is.null(y0$d)) attr(y0$d,"colonnes_masquees")<-NULL
 cat(sprintf("%-26s avant: %-22s apres: %s | id=%s\n", basename(f), substr(x[[1]],1,60), y[[1]], identical(x[-1],y0[-1])))}

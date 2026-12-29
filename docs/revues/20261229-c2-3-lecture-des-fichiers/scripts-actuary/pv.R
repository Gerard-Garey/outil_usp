R0 <- "/tmp/claude-0/s/743482382977/scratchpad/audit717/"; source(paste0(R0,"R/charger_moteur.R")); Ap <- new.env(); charger_moteur(paste0(R0,"R/engine.R"), Ap)
L <- readLines(paste0(R0,"tests/donnees/triangle_mw.csv"))
ent <- gsub("[.][0-9]+","",L)
for (n in c("montants entiers","virgule decimale")) { M <- if (n=="montants entiers") chartr(",",";",ent) else chartr(".,",",;",L); f <- tempfile(); writeLines(M,f)
 nc <- count.fields(f,sep=",",quote="\"",comment.char="",blank.lines.skip=FALSE); cat(n,"| garde d'avant (exces) :", any(nc>nc[1]), "| ")
 if (!any(nc>nc[1])) { t <- Ap$engine_lire_triangle(read.csv(f,colClasses="character",blank.lines.skip=FALSE,check.names=FALSE,na.strings=character(0),row.names=NULL)); cat("ok =",t$ok,substr(t$erreurs[1],1,120)) }; cat("\n") }

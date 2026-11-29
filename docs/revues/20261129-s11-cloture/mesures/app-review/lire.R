r <- readRDS(commandArgs(TRUE)[1]); library(jsonlite)
for (n in names(r)) { m <- fromJSON(r[[n]], simplifyVector=TRUE)
 cat("\n=====", n, " fig", unlist(m$figure), " zone haut/bas/g/d", unlist(m$zone), "\n")
 print(m$lignes_titre)
 a <- as.data.frame(m$annotations); a$txt <- substr(m$annotations_texte,1,50); print(a)
 print(as.data.frame(m$traces))
 if (length(m$recouvrements)) print(m$recouvrements) else cat("aucun recouvrement\n") }

source("/tmp/claude-0/s/692004940939/scratchpad/mes/lire.R")
d <- cbind(note=paste0("n",1:8), engine_lire_xlsx(paste0(M,"f/L00_temoin.xlsx"))); attr(d,"colonnes_masquees") <- 4L
d[["note"]] <- NULL; cat("df[[note]] <- NULL, yt masquee :", jug(d), attr(d,"colonnes_masquees"), "\n")

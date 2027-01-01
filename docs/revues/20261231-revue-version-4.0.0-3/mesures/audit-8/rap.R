a <- commandArgs(TRUE); o<-getwd(); setwd(a[1]); source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
h<-paste(vapply(c("OK","ALERTE","ECHEC"),badge_verdict,""),collapse=" ")
writeLines(paste0("<html><body style='margin:20px'>",h,"<br><br><input id='x' type='number'></body></html>"),file.path(o,a[2]))

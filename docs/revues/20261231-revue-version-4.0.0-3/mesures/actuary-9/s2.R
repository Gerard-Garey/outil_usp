source("R/charger_moteur.R"); m<-new.env(parent=globalenv()); charger_moteur("R/engine.R",dans=m)
for (f in c("../f/serie_annee_seule_xw.xlsx","../lo/serie_annee_seule_op.xlsx")) { v <- m$engine_lire_donnees_csv(m$engine_lire_xlsx(f)); print(f); str(v[setdiff(names(v),c("donnees"))], vec.len=8, nchar.max=700) }

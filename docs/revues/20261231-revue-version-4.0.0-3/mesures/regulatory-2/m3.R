setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
x <- c(100,108,115,121,130,138,149,160); y <- c(71,80,77,92,88,101,104,118)
r <- run_engine(x,y,methode="reserve1",segment=1,annexe="XIV",date_reference="2027-01-30",cdd_qualifiante=FALSE,activite_perequation="entierement",B=99)
t <- engine_parametre_standard(r); print(names(t)); for (i in seq_len(nrow(t))) cat(paste(format(unlist(t[i,]), digits=6), collapse=" | "), "\n")
cat("\nAVERT:\n"); cat(paste("-", substr(r$validation$avertissements,1,260)), sep="\n")
tt <- engine_table_tests(r); print(table(tt$famille)); cat(EXIGENCES_DONNEES_PEREQUATION, "\n")
for (d in list(list(segment=1,annexe="XIV"),list(segment=1,annexe="XIV",activite_perequation=TRUE),list(segment=1,annexe="XIV",activite_perequation="en_partie"),list(segment=1,annexe="II",cdd_qualifiante=TRUE),list(segment=1,annexe="II"))) { a <- c(list(x,y,methode="reserve1",date_reference="2027-01-30",B=99), d); if (is.null(d$cdd_qualifiante) && d$annexe=="XIV") a$cdd_qualifiante <- FALSE; q <- do.call(run_engine,a); cat(q$ok, substr(paste(q$validation$erreurs,collapse=" || "),1,400), "\n\n") }
q <- run_engine(x,y,methode="premium",segment=5,annexe="II",nature_donnees="nettes",date_reference="2027-01-30",B=99); cat(q$ok, substr(q$validation$erreurs,1,300), "\n")

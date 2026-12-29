E <- "/tmp/claude-0/s/743482382977/scratchpad/revue-app-essais"; setwd(file.path(E,"app")); source("R/charger_moteur.R"); charger_moteur()
for (f in c("s1_sain.csv","l1_libreoffice_note.xlsx")) {g<-file.path(E,"fichiers",f); l <- engine_lire_donnees_csv(if(grepl("csv$",f)) engine_lire_csv(g) else engine_lire_xlsx(g))
 r <- run_engine(l$xt,l$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2025-12-31",reassurance_np=FALSE); cat(f,r$ok,sprintf("%.4f",r$parametre_final$sigma_usp),"\n")}
for (f in c("t1_sain.csv","t4_millesimes.csv","t5_transpose.csv","t6_sain_trapeze.csv")) {l <- engine_lire_triangle(engine_lire_csv(file.path(E,"fichiers",f)))
 r <- run_engine(triangle=l$triangle,methode="reserve2",segment=1,annexe="II",date_reference="2025-12-31",cdd_qualifiante=FALSE); cat(f,r$ok,sprintf("%.4f",r$parametre_final$sigma_usp),"\n")}

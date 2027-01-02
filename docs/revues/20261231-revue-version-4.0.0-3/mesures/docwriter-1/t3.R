source("/tmp/claude-0/s/692004940939/scratchpad/mes/lire.R")
for (f in c("f/melange2.xlsx","lo/melange2.xlsx","lor/melange2.xlsx")) un(f)
l0 <- readLines("tests/donnees/donnees_ln.csv"); f <- tempfile(fileext=".csv")
for (v in c("117.37","117.3","117.","117","11","1","")) { l <- l0; l[9] <- sub("117\\.37$",v,l[9]); cat(paste(l,collapse="\n"), file=f, sep=""); d <- engine_lire_donnees_csv(engine_lire_csv(f)); cat("fin '",v,"' : ",if(d$ok) {r<-run_engine(xt=d$xt,yt=d$yt,methode="premium",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99); paste(sprintf("%.10f",r$parametre_final$sigma_usp),"|",paste(substr(r$validation$avertissements,1,60),collapse=" ; "))} else d$erreurs,"\n",sep="") }
# triangle coupe
t0 <- readLines("tests/donnees/triangle_mw.csv"); print(tail(t0,2))
# vecteur avec total

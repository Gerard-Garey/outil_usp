source("R/charger_moteur.R"); charger_moteur()
S <- "/tmp/claude-0/s/250433500012/scratchpad/"
for (f in c("an.xlsx","lo/an.xlsx")) { b <- engine_lire_xlsx(paste0(S,f)); print(b$t); l <- engine_lire_donnees_csv(b); cat(f, l$ok, substr(l$avertissements_lecture,1,70), "\n")
 for (T in c(8,6)) { n<-length(l$xt); r <- run_engine(xt=l$xt, yt=l$yt, T=T, methode="premium", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99); cat(T, r$ok, r$parametre_final$sigma_usp, unlist(r$validation$erreurs), "\n") } }
d <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw.csv"))
print(grep("tri", names(formals(run_engine)), value=TRUE))
r <- run_engine(triangle=d$triangle, methode="reserve2", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99)
print(r$validation$erreurs); print(names(r)); tt <- r$tests
if (is.data.frame(tt)) print(tt[,intersect(c("famille","nom","test","type","nature_p","verdict","inoperant"),names(tt))]) else str(tt[[1]])

source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R"); setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes")
serie("lo2/formule_derniere_annee.xlsx")
d <- engine_lire_xlsx("f_sanslxml/formule_derniere_annee.xlsx"); print(d); print(attributes(d))
l <- engine_lire_donnees_csv(d); str(l)
r <- run_engine(xt=l$xt, yt=l$yt, methode="premium", segment=1, nature_donnees="brutes", date_reference="2026-12-31", B=99)
cat("avertissements du moteur :", length(r$validation$avertissements), "\n"); print(r$validation$avertissements)
r8 <- { l8 <- engine_lire_donnees_csv(engine_lire_xlsx("f_sanslxml/temoin_ln.xlsx")); run_engine(xt=l8$xt, yt=l8$yt, methode="premium", segment=1, nature_donnees="brutes", date_reference="2026-12-31", B=99) }
cat("temoin a 8 annees, avertissements :", length(r8$validation$avertissements), "\n"); print(r8$validation$avertissements)
# total sans t
l9 <- engine_lire_donnees_csv(engine_lire_xlsx("f/ln_total_sans_t.xlsx")); r9 <- run_engine(xt=l9$xt, yt=l9$yt, methode="premium", segment=1, nature_donnees="brutes", date_reference="2026-12-31", B=99); print(r9$validation$avertissements)
# memes classeurs, <v></v> contre <v />
for (f in c("f/formule_derniere_annee.xlsx","f_sanslxml/formule_derniere_annee.xlsx")) serie(f, f)

source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R"); setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/c")
L <- readLines(paste0(D,"donnees_ln.csv")); N <- gsub('"','',L)
v <- strsplit(N[-1], ","); an <- function(k) paste(c(2016+as.integer(v[[k]][1]), v[[k]][2:3]), collapse=",")
A <- vapply(1:8, an, "")
essai <- function(nom, lignes, dir = ".") { f <- file.path(tempdir(), nom); writeLines(lignes, f); serie(f, nom) }
essai("annee_seule.csv", c("annee,xt,yt", A))
essai("annee_total.csv", c("annee,xt,yt", A, "Total,933.74,680.04"))
essai("annee_total_et_moyenne.csv", c("annee,xt,yt", A, "Total,933.74,680.04", "Moyenne,116.7,85.0"))
essai("annee_trou.csv", c("annee,xt,yt", A[-4]))
essai("annee_trou_milieu_t.csv", c("t,xt,yt", A[-4]))
essai("annee_repetee.csv", c("annee,xt,yt", A[1:4], A[4], A[5:8]))
essai("annee_decroissante.csv", c("annee,xt,yt", rev(A)))
# profondeur T = 6 : les 6 plus recentes selon l'ordre du fichier
l <- engine_lire_donnees_csv(engine_lire_csv(file.path(tempdir(),"annee_decroissante.csv")))
for (T in c(6)) { r <- run_engine(xt=l$xt, yt=l$yt, methode="premium", segment=1, nature_donnees="brutes", date_reference="2026-12-31", B=99, T=T); cat("annee decroissante, T=6 :", r$parametre_final$sigma_usp, "\n")
 l2 <- engine_lire_donnees_csv(engine_lire_csv(paste0(D,"donnees_ln.csv"))); r <- run_engine(xt=l2$xt, yt=l2$yt, methode="premium", segment=1, nature_donnees="brutes", date_reference="2026-12-31", B=99, T=T); cat("ordre juste, T=6 :", r$parametre_final$sigma_usp, "\n") }

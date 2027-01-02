source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R"); setwd(tempdir())
L <- utils::read.csv(paste0(D,"donnees_ln.csv"))
engine_ecrire_csv(data.frame(t = 1:8, xt = L$xt, yt = L$yt), "usp_donnees_LN.csv"); engine_ecrire_xlsx(data.frame(t = 1:8, xt = L$xt, yt = L$yt), "usp_donnees_LN.xlsx")
file.copy(paste0(D,"triangle_mw.csv"), "usp_donnees_MW.csv")
lu <- engine_lire_donnees_csv(engine_lire_csv("usp_donnees_LN.csv")); lu_tri <- engine_lire_triangle(engine_lire_csv("usp_donnees_MW.csv")); lx <- engine_lire_donnees_csv(engine_lire_xlsx("usp_donnees_LN.xlsx"))
cat("csv et xlsx identiques aux donnees :", identical(lu$xt, L$xt), identical(lx$xt, L$xt), identical(lx$yt, L$yt), "\n")
res <- run_engine(xt = lu$xt, yt = lu$yt, methode = "premium", segment = 1, annexe = "II", nature_donnees = "brutes", date_reference = "2026-12-31", T = 8, B = 99, seed = 20260831); cat(res$parametre_final$sigma_usp, dim(engine_table_tests(res)), "\n")
tri <- lu_tri$triangle; res <- run_engine(methode = "reserve2", triangle = tri, segment = 1, annexe = "II", date_reference = "2026-12-31", B = 99, seed = 20260831); cat(res$parametre_final$sigma_usp, "\n")
# attribut colonnes_masquees : manipulations citees par le README
f <- "/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/g/masq.xlsx"; d <- engine_lire_xlsx(f); a <- function(x) paste(deparse(attr(x, "colonnes_masquees")), collapse="")
cat("attribut lu :", a(d), " noms :", names(d), "\n")
e <- d; e$note <- NULL
for (n in c("selection","subset","transform","as.matrix","NULL")) { x <- switch(n, selection = d[, c("t","xt","yt")], subset = subset(d, select = c(t,xt,yt)), transform = transform(d, xt = xt), as.matrix = as.matrix(d), "NULL" = e)
  r <- if (is.data.frame(x)) engine_lire_donnees_csv(x) else list(ok = NA); cat(n, ": attribut", a(x), "; ok =", r$ok, if (isTRUE(r$ok)) sig(r$xt, r$yt), "\n") }
cat("tel que lu : ok =", engine_lire_donnees_csv(d)$ok, "\n")
# en-tete " xt"
for (h in c('t, xt,yt', 't," xt",yt', '"t"," xt","yt"')) { writeLines(c(h, sprintf("%d,%s,%s", 1:8, L$xt, L$yt)), "h.csv"); r <- engine_lire_donnees_csv(engine_lire_csv("h.csv")); cat("en-tete [", h, "] : ok =", r$ok, "noms", dQuote(names(engine_lire_csv("h.csv")), FALSE), "\n") }

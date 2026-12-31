# Attribut colonnes_masquees, chemin de l'application : lecture, interpretation, statut (lot MD)
source("R/charger_moteur.R"); charger_moteur()
app <- parse("app.R", keep.source = FALSE); env <- new.env(parent = globalenv())
source("R/display_helpers.R", local = env)
for (e in as.list(app)) if (is.call(e) && identical(e[[1]], as.name("<-")) && is.name(e[[2]]) &&
  as.character(e[[2]]) %in% c("lire_tableau", "MESSAGE_ILLISIBLE", "journaliser", "texte_refus_import")) try(eval(e, env), silent = TRUE)
if (!exists("journaliser", env)) env$journaliser <- function(...) NULL
d <- tempfile("w_"); dir.create(d)
faire <- function(df, sed, nom) { f <- file.path(d, nom); engine_ecrire_xlsx(df, f)
  u <- file.path(d, "u"); unlink(u, recursive = TRUE); dir.create(u); utils::unzip(f, exdir = u)
  s <- file.path(u, "xl/worksheets/sheet1.xml"); x <- paste(readLines(s, warn = FALSE), collapse = "\n"); y <- sed(x); stopifnot(!identical(x, y)); writeLines(y, s)
  g <- file.path(d, paste0("m_", nom)); w <- setwd(u); on.exit(setwd(w)); utils::zip(g, list.files(".", recursive = TRUE, all.files = TRUE), flags = "-qr9X"); g }
ln <- engine_lire_donnees_csv(engine_lire_csv("tests/donnees/donnees_ln.csv"))
S <- data.frame(t = 1:8, xt = ln$xt, yt = ln$yt, note = 1:8)
cols <- function(k) function(x) sub("<sheetData>", sprintf('<cols><col min="%d" max="%d" width="9" hidden="1"/></cols><sheetData>', k, k), x, fixed = TRUE)
for (k in 1:4) { g <- faire(S, cols(k), sprintf("s%d.xlsx", k)); l <- env$lire_tableau(g, TRUE)
  r <- engine_lire_donnees_csv(l$df); cat("colonne", names(S)[k], ": attribut", attr(l$df, "colonnes_masquees"), "ok", r$ok, substr(paste(r$erreurs, collapse = " "), 1, 90), "\n") }
# Donnees a partir de la colonne C : positions de la feuille = positions du tableau
S2 <- data.frame(a = c("x", rep("", 7)), b = "", xt = ln$xt, yt = ln$yt); 
g <- faire(S2, cols(3), "c.xlsx"); l <- env$lire_tableau(g, TRUE); print(names(l$df)); cat("attribut", attr(l$df, "colonnes_masquees"), "\n"); r <- engine_lire_donnees_csv(l$df); cat(r$ok, substr(r$erreurs[1], 1, 120), "\n")
tri <- engine_lire_triangle(engine_lire_csv("tests/donnees/triangle_mw.csv"))$triangle
Td <- as.data.frame(tri); names(Td) <- paste0("j", seq_len(ncol(Td)) - 1L)
for (k in c(1, ncol(Td))) { g <- faire(Td, cols(k), sprintf("t%d.xlsx", k)); l <- env$lire_tableau(g, TRUE); r <- engine_lire_triangle(l$df); cat("triangle colonne", k, ": attribut", attr(l$df, "colonnes_masquees"), "ok", r$ok, substr(paste(r$erreurs, collapse = " "), 1, 90), "\n") }
# Ligne masquee : refus motive transmis tel quel
g <- faire(S, function(x) sub('<row r="5"', '<row r="5" hidden="1"', x, fixed = TRUE), "l.xlsx"); l <- env$lire_tableau(g, TRUE); cat("ligne :", is.null(l$df), l$refus_moteur, substr(l$erreur, 1, 110), "\n")

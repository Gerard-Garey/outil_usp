setwd("/tmp/claude-0/s/384839443229/scratchpad/regen"); source("R/charger_moteur.R"); charger_moteur()
W <- "/tmp/claude-0/s/743482382977/scratchpad/doc/m"
ln <- readLines("tests/donnees/donnees_ln.csv"); tr <- readLines("tests/donnees/triangle_mw_trapeze.csv"); tc <- readLines("tests/donnees/triangle_mw.csv")
cat(ln[1:3], sep="\n"); cat(tr[1:3], sep="\n"); cat(tc[1:3],sep="\n")
dr <- "2026-12-31"
essai <- function(nom, lignes, tri = FALSE, ...) {
  f <- file.path(W, "x.csv"); writeLines(lignes, f, useBytes = TRUE)
  juger(nom, tryCatch(engine_lire_csv(f), error = identity), tri)
}
juger <- function(nom, df, tri) {
  if (inherits(df, "error")) { cat("*", nom, "->", class(df)[1], ":", substr(conditionMessage(df),1,230), "\n"); return(invisible(df)) }
  l <- if (tri) engine_lire_triangle(df) else engine_lire_donnees_csv(df)
  if (!l$ok) { cat("*", nom, "-> refus interp :", substr(paste(l$erreurs, collapse=" | "),1,260), "\n"); return(invisible(l)) }
  r <- if (tri) run_engine(triangle = l$triangle, methode = "reserve2", segment = 1, annexe="II", date_reference = dr, B = 99, seed = 20260831)
       else run_engine(xt = l$xt, yt = l$yt, methode = "premium", segment = 1, annexe="II", date_reference = dr, B = 99, seed = 20260831, nature_donnees = "brutes")
  cat("*", nom, "->", if (r$ok) sprintf("sigma %.10g", r$parametre_final$sigma_usp) else paste("refus run:", substr(paste(r$validation$erreurs,collapse="|"),1,200)),
      "; lecture:", substr(paste(l$avertissements_lecture, collapse=" | "),1,250), "\n"); invisible(l)
}

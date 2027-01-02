# MA-7 : empreinte (cas limites, cout) et Mann-Kendall de T = 8 a 60 de bout en bout
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
nu <- function(r) { r$metadata[c("horodatage","duree_sec")] <- NULL; r }
tx <- function(o) paste(.empreinte_texte_canonique(o), collapse="\n")
paires <- list(c1=list(list(NULL), list()), c2=list(list(a=1), list(b=1)), c3=list(NA, NA_character_), c4=list("NA", NA_character_), c5=list(NaN, NA_real_),
  c6=list(c("a\nb"), c("a","b")), c7=list(list("a","b"), c("a","b")), c8=list(1, "1"), c9=list(TRUE, 1), c10=list(matrix(1:4,2), 1:4), c11=list(matrix(1:6,2), matrix(1:6,3)),
  c12=list(0.1+0.2, 0.3), c13=list(data.frame(a=1:2), list(a=1:2)), c14=list(factor("a"), 1L), c15=list(Inf, -Inf), c16=list(list(a=NULL,b=1)[1:2], list(b=1)), c17=list(c(a=1,2), c(1,2)), c18=list(structure(1, u=1), structure(1, v=1)),
  c19=list(NULL, list()), c20=list(numeric(0), integer(0)), c21=list(character(0), logical(0)))
cat("paires au meme texte (attendu : c20 seule, entier et double) :", names(paires)[vapply(paires, function(p) identical(tx(p[[1]]), tx(p[[2]])), NA)], "\n")
s8 <- "ann\u00e9e"; l1 <- iconv(s8, "UTF-8", "latin1"); cat("meme texte UTF-8 / latin1 marque :", identical(tx(s8), tx(l1)), "\n")
nm <- s8; Encoding(nm) <- "unknown"; ut <- tx(nm); a <- Sys.setlocale("LC_CTYPE", "C"); cat("sans marque, locale UTF-8 / C :", identical(ut, tx(nm)), "; marque, locale C :", identical(tx(s8), tx(l1)), "\n"); invisible(Sys.setlocale("LC_CTYPE", "C.UTF-8"))
d <- read.csv("tests/donnees/donnees_ln.csv")
r <- suppressWarnings(run_engine(d$xt, d$yt, methode="premium", segment=1, B=999, nature_donnees="brutes", date_reference="2026-12-31"))
cat("cout de l'empreinte a B = 999 :", system.time(engine_empreinte(r))[[3]], "s ; vecteur ligne de texte :", length(.empreinte_texte_canonique(r)), "\n")
g <- tempfile(fileext=".rds"); saveRDS(r, g, ascii=TRUE); u <- readRDS(g); cat("rds ascii : identical() de l'objet lui-meme :", identical(nu(r), nu(u)), "\n")
set.seed(11)
for (n in c(8, 9, 12, 13, 20, 49, 50, 60)) {
  x <- 100 * exp(cumsum(rnorm(n, 0.02, 0.05))); y <- x * exp(rnorm(n, -0.3, 0.12))
  t0 <- proc.time()[[3]]; r <- suppressWarnings(run_engine(x, y, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31")); t1 <- proc.time()[[3]] - t0
  if (!r$ok) { cat(n, r$validation$erreurs, "\n"); next }
  l <- Filter(function(l) identical(l$mc_nom, "MK"), r$tests)[[1]]
  ct <- suppressWarnings(cor.test(seq_len(n), y/x, method="kendall", exact = n < 50)$p.value)
  cat(sprintf("T = %2d (%.1f s) delta %.3f : p_ex %s p_mc %.3f p_ret %.4f nature %s ; cor.test %.4f ; p_min %.2e\n    loi : %s\n    detail : %s\n", n, t1, r$ajustement$delta, format(l$p_exacte, digits=4), l$p_mc, l$p_retenue, l$nature_p, ct, l$p_min, l$loi, substr(l$detail, 1, 230)))
}

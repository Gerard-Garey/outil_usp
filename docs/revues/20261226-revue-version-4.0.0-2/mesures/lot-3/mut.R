# Mutations du moteur en memoire : quel fichier de test du lot les voit ?
setwd("/tmp/claude-0/s/343136038069/scratchpad/etape7/3/src")
a <- commandArgs(TRUE); m <- a[1]; f <- a[2]
L <- readLines("R/engine.R")
sub1 <- function(old, new) { i <- grep(old, L, fixed=TRUE); if (length(i)!=1) stop("motif trouve ", length(i), " fois : ", old); L[i] <<- sub(old, new, L[i], fixed=TRUE) }
switch(m,
 profil = sub1("      interval = c(0, 1)), silent = TRUE))", "      interval = c(0, 0.5)), silent = TRUE))"),
 theta  = sub1('else sprintf("%.0f %% de la moyenne de y", 100 * theta_equiv)', 'else sprintf("%.0f %% de la moyenne de y", 10 * floor(10 * theta_equiv))'),
 leviers = sub1("repere_levier = REPERE_LEVIER * k / T, repere_cook", "repere_levier = REPERE_LEVIER * k / (T - 1), repere_cook"),
 coupe = sub1("  coupe <- vapply(gd, function(d) usp_objectif(c(d, fit$gamma), fit$x, fit$y,", "  coupe <- vapply(gd, function(d) usp_objectif(c(d, fit$gamma + 0.05), fit$x, fit$y,"),
 bandep = sub1("  q <- apply(M, 2L, stats::quantile, probs = ENVELOPPE_QQ_PROBS, type = 7, names = FALSE)", "  q <- apply(M, 2L, stats::quantile, probs = ENVELOPPE_QQ_PROBS, type = 6, names = FALSE)"),
 r14 = sub1("  tost_r14 <- tost_calcule && isTRUE(tost_p_plancher >= alpha)", "  tost_r14 <- tost_calcule && isTRUE(tost_p_plancher > alpha)"),
 qq2 = sub1("    g <- x > stats::median(x)", "    g <- x >= stats::median(x)"),
 contour = sub1("    r <- sqrt(D * k * (1 - h) / h)", "    r <- sqrt(D * k / h)"),
 fam = sub1("    reduit <- any(colSums(is.finite(X0)) > B_eff)", "    reduit <- FALSE"),
 stop("mutation inconnue"))
f0 <- tempfile(fileext=".R"); writeLines(L, f0)
source("R/charger_moteur.R"); charger_moteur(f0, dans=globalenv()); ENGINE_CHARGE <- TRUE; RACINE <- "."
source("tests/unitaires/outils_unitaires.R"); LANCEUR_UNITAIRES <- TRUE
invisible(capture.output(source(file.path("tests/unitaires", f)) -> z)) 
d <- .tu$lignes; cat(m, f, ":", sum(d$statut=="ECHEC"), "echec(s) sur", nrow(d), "\n"); if (any(d$statut=="ECHEC")) cat("   ", head(substr(d$nom[d$statut=="ECHEC"],1,130),3), sep="\n    ")

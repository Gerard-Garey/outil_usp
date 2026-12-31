# MA-14 : un calcul ne depend pas des calculs precedents de la session (caches) ; ordre melange, deux moteurs
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a"); source("R/charger_moteur.R")
neuf <- function() { e <- new.env(parent=globalenv()); charger_moteur("R/engine.R", dans=e); e }
nu <- function(r) { r$metadata[c("horodatage","duree_sec")] <- NULL; r }
jeux <- lapply(1:14, function(i) { set.seed(500+i); T <- c(5,6,7,8,8,8,9,10,12,13,8,8,8,8)[i]; x <- round(100*exp(rnorm(T,0,.3)),2); if (i==11) x <- jeux1x; if (i==1) jeux1x <<- x; if (length(x)!=T) x <- rep_len(x,T)
  y <- x*exp(rnorm(T,-.4,.1)); if (i==12) x <- rep(100,T); if (i==13) y <- rep(70,T); if (i==14) x <- as.integer(round(x)); list(x=x,y=y,a=c(.1,.05,.1,.1,.25,.1,.1,.1,.1,.1,.1,.1,.1,.1)[i]) })
f <- function(m, j) nu(suppressWarnings(m$run_engine(j$x, j$y, methode="premium", segment=1, B=99, alpha=j$a, nature_donnees="brutes", date_reference="2026-12-31")))
seul <- lapply(jeux, function(j) f(neuf(), j))
m <- neuf(); o1 <- 1:14; suite <- lapply(o1, function(i) f(m, jeux[[i]])); o2 <- rev(o1); rebours <- lapply(o2, function(i) f(m, jeux[[i]]))
cat("session neuve = a la suite :", all(mapply(identical, seul, suite)), "; = a rebours, meme session :", all(mapply(identical, seul[o2], rebours)), "; ok :", sum(vapply(seul, function(r) isTRUE(r$ok), NA)), "/ 14\n")

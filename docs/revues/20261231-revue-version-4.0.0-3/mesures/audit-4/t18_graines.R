S <- "/tmp/claude-0/s/250433500012/scratchpad/aud7b/"; source(paste0(S,"R/charger_moteur.R")); av <- charger_moteur(paste0(S,"_mes/engine_712_avant.R"), NULL); ap <- charger_moteur(paste0(S,"R/engine.R"), NULL)
x <- as.matrix(utils::read.csv(paste0(S,"tests/donnees/triangle_mw.csv"))[,-1]); dimnames(x) <- NULL; t <- x[1:7,1:7]; t[row(t)+col(t) > 8L] <- NA
p <- function(m, g) { r <- suppressWarnings(m$run_engine(methode="reserve2", triangle=t, segment=1, annexe="II", B=999L, seed=g, date_reference="2026-12-31")); l <- Filter(function(z) identical(z$mc_nom,"CorrDev"), r$tests)[[1]]; c(l$p_mc, l$verdict) }
t0 <- Sys.time(); G <- c(1:20, 20260831); F <- character(0)
for (g in G) { a <- p(av,g); b <- p(ap,g); if (a[2] != b[2]) F <- c(F, sprintf("graine %d : %s %s -> %s %s", g, a[1], a[2], b[1], b[2])) }
cat(length(G), "graines ;", length(F), "franchissements\n", paste(F, collapse="\n "), "\n"); print(Sys.time()-t0)

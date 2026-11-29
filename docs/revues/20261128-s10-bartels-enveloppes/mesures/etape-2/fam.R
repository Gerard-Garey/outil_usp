setwd("/home/user/outil_usp")
source("R/charger_moteur.R"); charger_moteur()
E <- environment(run_engine)
stat_bartels <- function(z) { za <- E$engine_aplatir_ex_aequo(z); r <- rank(za); d <- sum((r - mean(r))^2)
  if (!(d > 0)) return(NA_real_); sum(diff(r)^2) / d }
cat0 <- E$USP_CATALOGUE_MC
cat1 <- c(cat0, list(Bartels = E$.mc_entree(function(e) stat_bartels(e$z), "deux")))
for (cas in c("premium", "premium_interieur")) {
  ref <- readRDS(file.path("tests/reference", paste0(cas, ".rds")))
  f <- if (cas == "premium") "donnees_ln.csv" else "donnees_ln_interieur.csv"
  d <- read.csv(file.path("tests/donnees", f)); fit <- E$usp_ajuster(d$xt, d$yt)
  assign("USP_CATALOGUE_MC", cat1, envir = E); b1 <- E$usp_bootstrap(fit); assign("USP_CATALOGUE_MC", cat0, envir = E)
  lignes <- ref$tests[!grepl("minP", vapply(ref$tests, function(l) as.character(l$test), ""))]
  ru <- lignes[[which(vapply(lignes, function(l) l$test, "") == "Test des suites (aleatoire des signes)")]]
  bl <- ru; bl$test <- "Bartels"; bl$mc_nom <- "Bartels"; bl$p_mc <- b1$p_mc[["Bartels"]]
  for (avec in c(FALSE, TRUE)) {
    L <- if (avec) c(lignes, list(bl)) else lignes
    out <- E$engine_p_famille(L, b1, cat1)
    for (o in out) if (grepl("^(E\\.|LC)", o$args$fam)) cat(cas, if (avec) "AVEC" else "SANS", substr(o$args$fam,1,2), "membres:", paste(o$membres, collapse=","), "B_eff", o$B_eff, "p =", signif(o$args$p_mc_ext, 4), "\n")
  }
}

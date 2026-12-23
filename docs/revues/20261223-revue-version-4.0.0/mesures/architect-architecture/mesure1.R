source("R/charger_moteur.R"); charger_moteur()
cat("USP_CATALOGUE_MC:", length(USP_CATALOGUE_MC), "dernier:", tail(names(USP_CATALOGUE_MC), 1), "\n")
cat("MW_CATALOGUE_MC:", length(MW_CATALOGUE_MC), "\n")
nx <- function(cat) sum(vapply(cat, function(e) !is.null(e$extremes), logical(1)))
cat("extremes non NULL : USP", nx(USP_CATALOGUE_MC), "MW", nx(MW_CATALOGUE_MC), "\n")
cat("formals run_engine:", paste(names(formals(run_engine)), collapse = ", "), "\n")
cat("formals usp_parametre_standard:", paste(names(formals(usp_parametre_standard)), collapse = ", "), "\n")
d <- engine_valider_declarations("premium", 1, "XIV", "brutes", "2026-12-31")
cat("valider_declarations noms (", length(d), "):", paste(names(d), collapse = ", "), "\n")
cat("XIV-1 sans declaration ok =", d$ok, "; perequation_requise =", d$perequation_requise, "\n")
for (m in c("premium","reserve1","reserve2")) for (a in c("II","XIV")) {
  segs <- SEGMENTS$segment[SEGMENTS$annexe == a]
  req <- vapply(segs, function(s) engine_valider_declarations(m, s, a, if (m=="premium") "brutes" else "nettes", "2026-12-31")$perequation_requise, logical(1))
  cat(m, a, "requise pour segments:", paste(segs[req], collapse=","), "\n")
}
df <- utils::read.csv("tests/donnees/donnees_ln.csv")
cat("colonnes donnees:", paste(names(df), collapse=","), " n=", nrow(df), "\n")
res <- run_engine(xt = df$xt, yt = df$yt, methode = "premium", segment = 1, nature_donnees = "brutes",
                  T = 8, B = 99, seed = 20260831, date_reference = "2026-12-31")
cat("ok:", res$ok, " sigma_usp:", format(res$parametre_final$sigma_usp, digits = 10), "\n")
cat("bootstrap noms (", length(res$bootstrap), "):", paste(names(res$bootstrap), collapse = ", "), "\n")
cat("z_boot_regime NULL:", is.null(res$bootstrap$z_boot_regime), " variante:", res$bootstrap$p_mc_regime$variante, "\n")
cat("plots_data noms (", length(res$plots_data), ") fin:", paste(tail(names(res$plots_data), 4), collapse = ", "), "\n")
cat("enveloppes_regime:", paste(names(res$plots_data$enveloppes_regime), collapse=", "), " motif:", res$plots_data$enveloppes_regime$motif, "\n")
cat("metadata noms:", paste(names(res$metadata), collapse = ", "), "\n")
tt <- engine_table_tests(res); cat("table tests:", nrow(tt), "lignes,", ncol(tt), "colonnes\n")
cat("ligne Bartels: rang", which(grepl("Bartels", tt$test)), " famille:", tt$famille[grepl("Bartels", tt$test)], "\n")
# D-186 : objet anterieur sans le champ
r2 <- res; r2$metadata$activite_perequation <- NULL
e <- tryCatch({engine_parametre_standard(r2); "pas d'erreur"}, error = function(e) conditionMessage(e)); cat("D-186 engine_parametre_standard sans champ ->", e, "\n")
e <- tryCatch({engine_derogations(r2); "pas d'erreur"}, error = function(e) conditionMessage(e)); cat("D-186 engine_derogations sans champ ->", e, "\n")
# D-173 : objet anterieur sans z_boot_regime / p_mc_regime
b3 <- res$bootstrap; b3$z_boot_regime <- NULL; b3$p_mc_regime <- NULL
x <- tail(df$xt, 8); er <- engine_enveloppes_regime(b3, x, sort(stats::qnorm(stats::ppoints(8))))
cat("D-173 sans p_mc_regime -> variante", er$variante, "| motif:", er$motif, "\n")
b4 <- res$bootstrap; b4$p_mc_regime$variante <- "V3b"; b4$z_boot_regime <- NULL
er <- engine_enveloppes_regime(b4, x, sort(stats::qnorm(stats::ppoints(8)))); cat("D-173 V3b sans matrice -> motif:", er$motif, "\n")
# references : structure
for (cas in c("premium", "premium_interieur", "reserve2")) {
  r <- readRDS(file.path("tests/reference", paste0(cas, ".rds")))
  cat(cas, ": bootstrap fin =", paste(tail(names(r$bootstrap), 2), collapse=","), "; plots_data fin =", tail(names(r$plots_data), 1),
      "; activite_perequation =", format(r$metadata$activite_perequation), "; classe z_boot_regime:", paste(class(r$bootstrap$z_boot_regime), collapse="/"),
      if (!is.null(r$bootstrap$z_boot_regime)) paste(dim(r$bootstrap$z_boot_regime), collapse="x") else "", "\n")
}

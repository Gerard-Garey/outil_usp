# Mesure D (relecture AM) : chiffres de mw:m1d (rubrique 7) et textes du cas "degenere" au moteur de la tete relue.
source("R/charger_moteur.R")
m <- charger_moteur("R/engine.R", dans = NULL)
cat("md5 R/engine.R :", tools::md5sum("R/engine.R"), "\n")
lire <- function(f) { df <- utils::read.csv(file.path("tests", "donnees", f))
  x <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(x) <- "double"; unname(x) }
degenerer_derniere <- function(tri) { aj <- m$mw_ajuster(tri); I <- aj$I; J <- aj$J
  for (i in 0:(I - J)) tri[i + 1, J + 1] <- tri[i + 1, J] * aj$f[J]; tri }
tri_trap <- lire("triangle_mw_trapeze.csv"); tri_mw <- lire("triangle_mw.csv")
TR <- list(T1 = degenerer_derniere(tri_trap), T2 = degenerer_derniere(tri_mw[, 1:5]))
for (nm in names(TR)) for (g in c(20260831L, 20261125L)) {
  r <- m$run_engine(methode = "reserve2", triangle = TR[[nm]], segment = 1, annexe = "II",
                    date_reference = "2026-12-31", B = 999, seed = g)
  tt <- m$engine_table_tests(r)
  ia <- grep("famille alpha", tt$test); ifam <- grep("p de famille", tt$test); ig <- grep("p globale", tt$test)
  cat(sprintf("\n%s, graine %d : ok = %s ; sigma_USP = %.11f\n", nm, g, r$ok, r$parametre_final$sigma_usp %||% NA))
  print(tt[c(ia, ifam, ig), intersect(c("famille", "test", "type", "p_mc", "p_retenue", "verdict"), names(tt))], row.names = FALSE)
  if (g == 20260831L) {
    i6 <- grep("Extrapolation de sigma", tt$test)
    d <- r$tests[[i6]]$detail; cat("  mention M6 (fin) : ...", substr(d, regexpr("Trapeze \\(I > J\\)", d), nchar(d)), "\n")
    cat("  usage_sigma :", paste(names(r$plots_data$usage_sigma), r$plots_data$usage_sigma, sep = " = ", collapse = " | "), "\n")
    cat("  ic_bootstrap :", paste(sprintf("%.7f", unlist(r$ic_bootstrap)), collapse = " ; "), "\n")
  }
}
ci <- binom.test(218, 2000)$conf.int; cat(sprintf("\nClopper-Pearson 95 %% de 218/2000 : [%.6f ; %.6f]\n", ci[1], ci[2]))

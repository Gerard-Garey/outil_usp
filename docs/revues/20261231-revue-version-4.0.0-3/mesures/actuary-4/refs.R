source("R/charger_moteur.R"); charger_moteur()
for (cas in c("premium", "premium_interieur", "reserve1")) {
  r <- readRDS(file.path("tests/reference", paste0(cas, ".rds")))
  if (!inherits(r, "usp_engine") && !is.null(r$res)) r <- r$res
  tt <- engine_table_tests(r)
  cat("\n==", cas, ": lignes", nrow(tt), "\n")
  cat("colonnes :", paste(names(tt), collapse = ", "), "\n")
  nat <- ifelse(is.na(tt$nature_p), "(aucune p retenue)", substr(tt$nature_p, 1, 28))
  print(table(type = tt$type, nature = nat, useNA = "ifany"))
  fam <- substr(tt$famille, 1, 2)
  for (f in c("D.", "E.")) {
    s <- tt[fam == f & tt$type == "test", c("test", "nature_p", "verdict")]
    cat("famille", f, ": lignes de type test =", nrow(s), "\n"); print(s, row.names = FALSE)
  }
  if ("base" %in% names(tt)) { s <- tt[tt$base %in% c("r", "z"), c("test", "base", "type", "nature_p")]; cat("lignes doublees :\n"); print(s, row.names = FALSE) }
}

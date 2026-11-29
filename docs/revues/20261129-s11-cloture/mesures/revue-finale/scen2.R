suppressMessages(library(shiny))
DATE_REFERENCE_TESTS <- "2026-12-31"
ea <- new.env(); app <- source("app.R", local = ea)$value
base <- list(annexe = "II", segment = "1", sigma_manuel = FALSE, B = 99, alpha = 0.10,
             seed = 20260831, delta_apriori = FALSE, theta_equiv = 0.10,
             methode = "reserve2", nature_donnees = "brutes", profondeur = 8,
             date_reference = DATE_REFERENCE_TESTS)
assign("showNotification", function(...) invisible(NULL), envir = ea)
fichier_tri <- function(tri) {
  f <- tempfile(fileext = ".csv"); n <- nrow(tri)
  utils::write.csv(data.frame(i = seq_len(n) - 1L,
                              setNames(as.data.frame(tri), paste0("j", seq_len(n) - 1L))),
                   f, row.names = FALSE, na = "")
  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f, stringsAsFactors = FALSE)
}
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(reinit = 1)))
  t_av <- triangle(); k <- which(mw_cellules_observees(t_av), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(t_av[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  t_imp <- round(t_av * 1.3, 2)
  session$setInputs(fichier_import = fichier_tri(t_imp))
  cat("import pris:", isTRUE(all.equal(triangle(), t_imp, check.attributes = FALSE)), "\n")
  # changement de methode avant que le navigateur ait lie la nouvelle grille
  session$setInputs(methode = "premium")
  cat("apres recopie, triangle() = ancien:", isTRUE(all.equal(triangle(), t_av, check.attributes = FALSE)),
      " = importe:", isTRUE(all.equal(triangle(), t_imp, check.attributes = FALSE)), "\n")
})

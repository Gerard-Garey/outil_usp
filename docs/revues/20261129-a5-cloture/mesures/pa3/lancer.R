# Usage : Rscript lancer.R <racine_copie> <port> <dossier_sortie>
# Lance l'application reelle (app.R de la copie) ; seule instrumentation : une
# enveloppe de run_engine() dans l'environnement global (copie exposee par
# charger_moteur()), qui journalise chaque appel (methode, somme des donnees,
# sigma_USP) sur stderr, sans rien changer au calcul.
args <- commandArgs(TRUE); setwd(args[1])
suppressMessages(library(shiny))
ea <- new.env(); app <- source("app.R", local = ea)$value
orig <- get("run_engine", envir = globalenv())
assign("run_engine", function(...) {
  a <- list(...); t0 <- Sys.time()
  r <- orig(...)
  donnee <- if (!is.null(a$triangle)) sprintf("triangle somme=%.2f c_0_1=%.2f dim=%dx%d", sum(a$triangle, na.rm = TRUE),
                                             a$triangle[1, 2], nrow(a$triangle), ncol(a$triangle))
            else sprintf("xt somme=%.2f", sum(a$xt))
  s <- if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else "refus"
  message(sprintf("RUN_ENGINE\t%s\t%s\t%s\tok=%s\tsigma_usp=%s", format(t0, "%H:%M:%OS3"),
                  a$methode, donnee, isTRUE(r$ok), s))
  r
}, envir = globalenv())
tri <- ea$TRIANGLE_INIT
ecrire <- function(tr, f) { n <- nrow(tr)
  utils::write.csv(data.frame(i = seq_len(n) - 1L, setNames(as.data.frame(tr), paste0("j", seq_len(ncol(tr)) - 1L))),
                   f, row.names = FALSE, na = "") }
t13 <- tri; t13[, -1] <- round(t13[, -1] * 1.3, 2); ecrire(t13, file.path(args[3], "tri_x13.csv"))
t16 <- tri; t16[, -1] <- round(t16[, -1] * 1.6, 2); ecrire(t16, file.path(args[3], "tri_x16.csv"))
message(sprintf("TRIANGLES\tinitial somme=%.2f c_0_1=%.2f\tx1.3 somme=%.2f c_0_1=%.2f\tx1.6 somme=%.2f c_0_1=%.2f",
                sum(tri, na.rm=TRUE), tri[1,2], sum(t13, na.rm=TRUE), t13[1,2], sum(t16, na.rm=TRUE), t16[1,2]))
runApp(app, port = as.integer(args[2]), launch.browser = FALSE)

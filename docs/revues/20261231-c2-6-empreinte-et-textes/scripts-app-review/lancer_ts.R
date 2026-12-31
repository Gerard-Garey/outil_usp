# Lance l'application d'une copie du depot en journalisant chaque appel de
# run_engine() : arguments recus, issue, sigma_USP. Aucun fichier de la copie
# n'est modifie : la fonction exposee par app.R est enveloppee en memoire.
# Usage : Rscript lancer.R <copie du depot> <port>   (journal : stderr)
args <- commandArgs(TRUE); setwd(args[1])
suppressMessages(library(shiny))
ea <- new.env(); app <- source("app.R", local = ea)$value
orig <- get("run_engine", envir = globalenv())
h <- function() format(Sys.time(), "%H:%M:%OS3")
v <- function(x) if (is.null(x)) "NULL" else paste(ifelse(is.na(x), "NA", format(x, digits = 10, trim = TRUE)), collapse = ",")
assign("run_engine", function(...) {
  a <- list(...)
  don <- if (is.null(a$triangle)) sprintf("n=%d x=%s y=%s", length(a$xt), v(a$xt), v(a$yt))
         else sprintf("triangle=%dx%d", nrow(a$triangle), ncol(a$triangle))
  message(sprintf("DEBUT|%s|methode=%s|annexe=%s|segment=%s|%s|T=%s|B=%s", h(), a$methode,
                  a$annexe, v(a$segment), don, v(a$T), v(a$B)))
  a$xt <- ts(a$xt, start = 2017); a$yt <- ts(a$yt, start = 2018); r <- do.call(orig, a); k <- length(list.files(Sys.getenv("OBJETS"), "rds$")) + 1L; if (nzchar(Sys.getenv("OBJETS"))) saveRDS(list(args = a, res = r), file.path(Sys.getenv("OBJETS"), sprintf("%02d.rds", k)))
  message(sprintf("FIN|%s|ok=%s|sigma=%s", h(), isTRUE(r$ok),
                  if (isTRUE(r$ok)) sprintf("%.6f", r$parametre_final$sigma_usp)
                  else paste("refus du moteur :", substr(r$validation$erreurs[1], 1, 90))))
  r
}, envir = globalenv())
runApp(app, port = as.integer(args[2]), launch.browser = FALSE)

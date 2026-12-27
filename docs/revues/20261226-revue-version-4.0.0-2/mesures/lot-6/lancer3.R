args <- commandArgs(TRUE); setwd(args[1]); suppressMessages(library(shiny))
ea <- new.env(); app <- source("app.R", local = ea)$value
orig <- get("run_engine", envir = globalenv()); h <- function() format(Sys.time(), "%H:%M:%OS3")
assign("run_engine", function(...) { a <- list(...)
  message(sprintf("DEBUT %s methode=%s annexe=%s segment=%s", h(), a$methode, a$annexe, format(a$segment))); r <- orig(...)
  message(sprintf("FIN %s ok=%s sigma=%s", h(), isTRUE(r$ok), if (isTRUE(r$ok)) sprintf("%.6f standard=%s", r$parametre_final$sigma_usp, r$metadata$sigma_standard) else paste("refus", substr(r$validation$erreurs[1],1,80)))); r }, envir = globalenv())
runApp(app, port = as.integer(args[2]), launch.browser = FALSE)

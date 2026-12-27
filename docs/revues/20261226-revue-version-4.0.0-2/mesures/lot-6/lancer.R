args <- commandArgs(TRUE); setwd(args[1])
suppressMessages(library(shiny))
ea <- new.env(); app <- source("app.R", local = ea)$value
orig <- get("run_engine", envir = globalenv())
assign("run_engine", function(...) { a <- list(...); r <- orig(...)
  message(sprintf("RUN_ENGINE methode=%s donnee=%s ok=%s sigma=%s", a$methode,
    if (is.null(a$triangle)) paste(format(a$xt), collapse=",") else sprintf("tri %dx%d somme=%.2f", nrow(a$triangle), ncol(a$triangle), sum(a$triangle,na.rm=TRUE)),
    isTRUE(r$ok), if (isTRUE(r$ok)) sprintf("%.6f", r$parametre_final$sigma_usp) else "refus")); r }, envir = globalenv())
runApp(app, port = as.integer(args[2]), launch.browser = FALSE)

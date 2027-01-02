f <- "tests/unitaires/test_application_partie_2.R"; L <- readLines(f); ex <- parse(f)
trouve <- function(e, ok) { if (is.call(e)) { if (ok(e)) return(e); for (x in as.list(e)) if (is.call(x)) { r <- trouve(x, ok); if (!is.null(r)) return(r) } }; NULL }
g <- NULL; w <- NULL
for (e in as.list(ex)) { if (is.null(g)) g <- trouve(e, function(e) identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(".bloc_773")))
 if (is.null(w)) w <- trouve(e, function(e) identical(e[[1]], as.name("writeLines")) && identical(e[[3]], as.name(".script"))) }
DATE_REFERENCE_TESTS <- as.Date("2026-12-31")
t2 <- parse(text=grep("DATE_REFERENCE_TESTS <-", readLines("tests/outils_tests.R"), value=TRUE)[1]); try(eval(t2))
args <- as.list(w[[2]])[-1]; pre <- unlist(lapply(args[!vapply(args, is.name, NA)], eval))
defs <- c(L[43:50], L[536:541])
writeLines(c(pre, defs, eval(g[[3]])), commandArgs(TRUE)[1])
writeLines(c(pre, defs), commandArgs(TRUE)[2])

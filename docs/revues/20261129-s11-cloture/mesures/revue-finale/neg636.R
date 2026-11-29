option636 <- function(e) {
  if (!is.call(e)) return(FALSE)
  if (identical(e[[1L]], as.name("outputOptions")) && length(e) >= 4L &&
      identical(e[[2L]], as.name("output")) && identical(e[[3L]], "grille_donnees") &&
      identical(e[["suspendWhenHidden"]], FALSE)) return(TRUE)
  any(vapply(seq_along(e), function(k) tryCatch(option636(e[[k]]), error = function(err) FALSE), NA))
}
src <- readLines("app.R", encoding = "UTF-8")
f <- function(txt) any(vapply(parse(text = txt, keep.source = FALSE), option636, NA))
cat("actuel:", f(src), "\n")
cat("grille_resultats:", f(sub('"grille_donnees", suspendWhenHidden', '"autre", suspendWhenHidden', src, fixed=TRUE)), "\n")
# deplace hors de server : en tete de fichier
i <- grep('outputOptions(output, "grille_donnees"', src, fixed=TRUE)
cat("hors server (tete):", f(c(src[i], src[-i])), "\n")
cat("dans un if(FALSE):", f(sub('outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)', 'if (FALSE) outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE)', src, fixed=TRUE)), "\n")

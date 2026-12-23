# Compare deux versions d'une reference : feuilles ajoutees, retirees, modifiees, et leur type.
aplatir <- function(x, chemin = "") {
  if (is.list(x) && !is.data.frame(x) || is.data.frame(x)) {
    n <- names(x); if (is.null(n)) n <- rep("", length(x))
    res <- list()
    for (i in seq_along(x)) {
      cle <- if (nzchar(n[i])) paste0(chemin, "$", n[i]) else paste0(chemin, "[[", i, "]]")
      res <- c(res, aplatir(x[[i]], cle))
    }
    res
  } else {
    stats::setNames(list(x), chemin)
  }
}
args <- commandArgs(trailingOnly = TRUE)
a <- aplatir(readRDS(args[1])); b <- aplatir(readRDS(args[2]))
aj <- setdiff(names(b), names(a)); re <- setdiff(names(a), names(b))
co <- intersect(names(a), names(b))
mo <- co[!vapply(co, function(k) identical(a[[k]], b[[k]]), logical(1))]
cat(sprintf("%s : feuilles avant %d, apres %d ; ajoutees %d, retirees %d, modifiees %d\n",
            basename(args[2]), length(a), length(b), length(aj), length(re), length(mo)))
for (k in c(aj, mo)) cat(sprintf("   %s : type %s, valeur %s\n", k, typeof(b[[k]]),
                                 paste(utils::head(format(b[[k]]), 1), collapse = "")))

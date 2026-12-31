# MA-1 : references avant (4c5423d2) et apres (HEAD) : feuilles qui different
R <- "/tmp/claude-0/s/250433500012/scratchpad/aud7a/tests/reference"; O <- "/tmp/claude-0/s/250433500012/scratchpad/aud7a-mes/oldref"
feuilles <- function(o, ch = "") {
  if (is.list(o)) { n <- names(o); if (is.null(n)) n <- rep("", length(o))
    n <- ifelse(nzchar(n), n, paste0("[[", seq_along(o), "]]"))
    r <- list(); a <- attributes(o); a$names <- NULL
    r[[paste0(ch, "@attr")]] <- a
    r[[paste0(ch, "@n")]] <- names(o)
    for (i in seq_along(o)) r <- c(r, feuilles(o[[i]], paste0(ch, "$", n[i], "#", i)))
    r } else setNames(list(o), ch) }
tot <- 0
for (f in list.files(R, "rds$")) {
  a <- feuilles(readRDS(file.path(O, f))); b <- feuilles(readRDS(file.path(R, f)))
  stopifnot(length(a) == length(b), identical(names(a), names(b)))
  d <- which(!mapply(identical, a, b))
  ty <- vapply(d, function(i) typeof(b[[i]]), "")
  tot <- tot + length(d)
  cat("==", f, ":", length(a), "feuilles,", length(d), "differentes, types :", paste(names(table(ty)), table(ty)), "\n")
  if (f %in% c("premium.rds", "premium_interieur.rds", "reserve2.rds", "reserve2_trapeze.rds")) for (i in d) cat("  ", names(a)[i], "\n     -", format(a[[i]]), "\n     +", format(b[[i]]), "\n")
}
cat("TOTAL", tot, "\n")

# Comparaison au bit pres (chaines %.17g) de valeurs brutes de tests/calibration_mc_t8.R
# Usage : Rscript comparer_brut_677.R REF.tsv N_ATTENDU NOUVEAU...   (NOUVEAU : brut .tsv, ou sorties de tranches .txt)
#   N_ATTENDU : nombre exact de replications (jeu, b) a comparer. Code 0 : identique ET cas negatifs detectes ; 1 sinon.
# Colonnes nouvelles admises (liste fermee) : les quatre de Bartels ; aucune colonne ne peut disparaitre.
ADMISES <- c("p_mc:Bartels", "e_mc:Bartels", "B_eff:Bartels", "p_retenue:Test de Bartels (rangs de von Neumann)")
A <- commandArgs(TRUE); stopifnot(length(A) >= 3L); N <- as.integer(A[2]); stopifnot(is.finite(N), N > 0L)
rd <- function(f) as.matrix(read.delim(f, colClasses = "character", check.names = FALSE, quote = "", na.strings = character(0)))
tr <- function(f) {
  l <- readLines(f, encoding = "UTF-8", warn = FALSE)
  if (!any(l == "INTEGRITE\tOK") || !grepl("^FIN\t", l[length(l)])) stop(basename(f), " : INTEGRITE ou FIN absente")
  ch <- function(e) strsplit(sub(paste0("^", e, "\t"), "", l[startsWith(l, paste0(e, "\t"))]), "\t", fixed = TRUE)
  m <- do.call(rbind, ch("REP")); colnames(m) <- ch("REPCOLS")[[1]]
  cbind(jeu = sub("^PARAMETRES\tjeu=(J[12]);.*$", "\\1", l[startsWith(l, "PARAMETRES\t")]), m)
}
cle <- function(m) paste(m[, "jeu"], m[, "b"])
comparer <- function(n, r) {                          # rend character(0) si identique, sinon les motifs
  e <- character(0)
  if (nrow(n) != N) e <- c(e, sprintf("replications : %d, attendu %d (comparaison vide ou partielle)", nrow(n), N))
  if (!nrow(n)) return(e)
  if (anyDuplicated(cle(n))) e <- c(e, "cles (jeu, b) en double")
  if (length(x <- setdiff(colnames(r), colnames(n)))) e <- c(e, paste("colonnes disparues :", paste(x, collapse = ", ")))
  if (length(x <- setdiff(colnames(n), c(colnames(r), ADMISES)))) e <- c(e, paste("colonnes hors liste fermee :", paste(x, collapse = ", ")))
  i <- match(cle(n), cle(r)); if (anyNA(i)) return(c(e, sprintf("%d cle(s) absente(s) de la reference", sum(is.na(i)))))
  co <- intersect(colnames(r), colnames(n)); d <- n[, co, drop = FALSE] != r[i, co, drop = FALSE]
  if (!any(startsWith(co, "p_mc:"))) e <- c(e, "aucune colonne p_mc: commune")
  if (sum(n[, co] != "NA") < 100L * nrow(n)) e <- c(e, "moins de 100 cellules non NA par replication")
  if (any(d)) { k <- colSums(d); k <- sort(k[k > 0], decreasing = TRUE)
    e <- c(e, sprintf("%d cellule(s) differente(s), %d replication(s) ; colonnes : %s", sum(d), sum(rowSums(d) > 0), paste(names(k), k, sep = " = ", collapse = " ; "))) }
  attr(e, "cellules") <- length(d); attr(e, "nonNA") <- sum(n[, co] != "NA"); attr(e, "communes") <- length(co); e
}
r <- rd(A[1]); n <- do.call(rbind, lapply(A[-(1:2)], function(f) if (grepl("\\.tsv$", f)) rd(f) else tr(f)))
e <- comparer(n, r)
cat(sprintf("replications %d ; colonnes communes %s ; cellules %s dont non NA %s ; nouvelles : %s\n", nrow(n), attr(e, "communes"), attr(e, "cellules"),
            attr(e, "nonNA"), paste(setdiff(colnames(n), colnames(r)), collapse = ", ")))
print(table(n[, "jeu"], n[, "regime"]))
cat(if (length(e)) paste("ECART :", e) else "IDENTIQUE au bit pres", sep = "\n")
# Cas negatifs, executes a chaque appel, sur une copie en memoire : 1 ulp sur une p_mc ; colonne retiree ; replication manquante ; vide.
s <- which(n[, "p_mc:AD"] != "NA")[1]; p <- as.numeric(n[s, "p_mc:AD"])
n1 <- n; n1[s, "p_mc:AD"] <- sprintf("%.17g", p + 2^(floor(log2(p)) - 52))
neg <- c(ulp = length(comparer(n1, r)) > length(e) || (length(e) > 0L && !identical(c(comparer(n1, r)), c(e))),
         colonne = any(grepl("disparues", comparer(n[, colnames(n) != "p_mc:AD", drop = FALSE], r))),
         partielle = any(grepl("^replications", comparer(n[-1, , drop = FALSE], r))), vide = length(comparer(n[0, , drop = FALSE], r)) > 0L)
cat("cas negatifs detectes :", paste(names(neg), neg, collapse = " ; "), "\n")
quit(status = if (length(e) || !all(neg)) 1L else 0L)

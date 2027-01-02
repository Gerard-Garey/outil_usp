# Valeurs visees ecrites en dur (D-120) contre les tableaux verses
lire <- function(f, nom) { e <- new.env(); for (x in parse(f, keep.source = FALSE)) if (is.call(x) && identical(x[[1L]], as.name("<-")) && identical(x[[2L]], as.name(nom))) return(eval(x[[3L]])); stop(nom) }
fr <- function(x, d) sub(".", ",", formatC(x, digits = d, format = "f"), fixed = TRUE)
v <- lire("tests/tableau_perequation_entiere.R", "VISE"); p <- lire("tests/tableau_perequation_entiere.R", "PIECE_VISEE")
l <- readLines(p, encoding = "UTF-8"); i <- grep("^\\| (Primes|R\u00e9serve)", l)
tab <- strsplit(sub("^\\| ", "", sub(" \\|$", "", l[i])), " \\| ")
cat("670 :", nrow(v), "lignes ;", length(tab), "lignes du tableau\n"); print(utils::head(l[i], 3))
ok <- vapply(seq_len(nrow(v)), function(k) any(startsWith(l[i], paste0("| ", v$variante[k], " |")) & grepl(v$date[k], l[i], fixed = TRUE) & grepl(paste0("| ", v$T[k], " |"), l[i], fixed = TRUE) & grepl(fr(v$sigma[k], 10), l[i], fixed = TRUE)), NA)
print(ok)
w <- lire("tests/tableau_refus_xiv1.R", "VISE"); m <- readLines("docs/tableaux/20261225-issue669-refus-xiv1.md", encoding = "UTF-8")
j <- grep("^\\| (Primes|R\u00e9serve)", m); print(utils::head(m[j], 4))
sg <- function(x) sub(".", ",", trimws(formatC(x, digits = 10, format = "g")), fixed = TRUE)
print(vapply(seq_len(nrow(w)), function(k) sum(startsWith(m[j], paste0("| ", w$variante[k], " |")) & grepl(w$date[k], m[j], fixed = TRUE) & grepl(sg(w$sigma[k]), m[j], fixed = TRUE)), 0L))

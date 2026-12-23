setwd("/home/user/outil_usp")
d <- read.delim("docs/tableaux/20261128-issue48-familles-ln-brut.tsv", check.names = FALSE, stringsAsFactors = FALSE)
cat("lignes :", nrow(d), " colonnes utiles presentes :", all(c("jeu", "point", "pr:Bartels", "pr:DW", "pr:Runs", "nat:Bartels") %in% names(d)), "\n")
num <- function(x) suppressWarnings(as.numeric(x))
for (jn in unique(d$jeu)) for (pt in unique(d$point)) {
  s <- d[d$jeu == jn & d$point == pt, ]; b <- num(s[["pr:Bartels"]]); w <- num(s[["pr:DW"]]); r <- num(s[["pr:Runs"]])
  ok <- is.finite(b) & is.finite(w)
  rb <- b[ok] < 0.10; rw <- w[ok] < 0.10
  cat(sprintf("%s %-6s n=%d  rho_Spearman(pB,pDW)=%.3f  rho(pB,pRuns)=%.3f | a 0,10 : B=%d DW=%d les deux=%d B seul=%d DW seul=%d | au moins un de (DW,Runs)=%d ; de (DW,Runs,B)=%d\n",
              jn, pt, sum(ok), cor(b[ok], w[ok], method = "spearman"), cor(b[ok], r[ok], method = "spearman", use = "complete.obs"),
              sum(rb), sum(rw), sum(rb & rw), sum(rb & !rw), sum(!rb & rw),
              sum((w < 0.10 | r < 0.10)[ok], na.rm = TRUE), sum((w < 0.10 | r < 0.10 | b < 0.10)[ok], na.rm = TRUE)))
}
# association regime / p ideale dans la mesure de selection (Fisher)
for (x in list(S1 = c(582, 6043, 567, 5957), S2 = c(520, 4477, 611, 7523), S3 = c(636, 6063, 477, 5937), S4 = c(325, 2386, 768, 9614)))
  cat(sprintf("Fisher p ideale < 0,10, dans / hors pi estime constant : %d/%d contre %d/%d, p = %.3g\n", x[1], x[2], x[3], x[4],
              fisher.test(matrix(c(x[1], x[2] - x[1], x[3], x[4] - x[3]), 2))$p.value))
cat(sprintf("J2 (S2+S3+S4) regroupes, p du moteur sachant pi estime constant : %d/%d = %.4f ; binomial contre 0,09613 p = %.3g ; contre 0,10 p = %.3g\n",
            480 + 636 + 261, 4477 + 6063 + 2386, (480 + 636 + 261) / (4477 + 6063 + 2386),
            binom.test(1377, 12926, 3876 / 40320)$p.value, binom.test(1377, 12926, 0.10)$p.value))
cat(sprintf("idem a 0,05 : %d/%d = %.4f ; contre 0,04702 p = %.3g ; contre 0,05 p = %.3g\n", 237 + 328 + 131, 12926, 696 / 12926,
            binom.test(696, 12926, 1896 / 40320)$p.value, binom.test(696, 12926, 0.05)$p.value))
r <- readRDS("tests/reference/premium_interieur.rds"); tt <- r$tests
l <- Filter(function(x) grepl("Bartels", x$test), if (is.data.frame(tt)) split(tt, seq_len(nrow(tt))) else tt)
if (length(l)) { x <- l[[1]]; cat("premium_interieur, ligne Bartels : loi =", as.character(x$loi), "| nature_p =", as.character(x$nature_p), "| p_min =", format(x$p_min), "| p_min_mc =", format(x$p_min_mc), "\n") }

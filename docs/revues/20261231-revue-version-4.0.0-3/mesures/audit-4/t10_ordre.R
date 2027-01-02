source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R")
m <- function(b, ...) { f <- tempfile(fileext=".csv"); writeBin(b, f); tryCatch({ d <- engine_lire_csv(f, ...); paste("LU", nrow(d), "x", ncol(d)) }, error=function(e) paste0("[", class(e)[1], "] ", substr(conditionMessage(e), 1, 78))) }
# un fichier qui cumule les cinq fautes ; on retire la premiere a chaque fois
b <- function(nul, impair, etendu, l1, champs) { l <- c("t,xt,yt,note", sprintf("%d,10%d.5,60,a", 1:8, 1:8))
  if (champs) l[8] <- "7,107.5,60"; if (etendu) l[4:5] <- c("3,103.5,60,5\"", "4,104.5,60,6\""); if (impair) l[9] <- "8,108.5,60,7\""
  if (l1) l <- c("", l); r <- charToRaw(paste0(paste(l, collapse="\n"), "\n")); if (nul) { k <- grepRaw("101.5", r); r <- c(r[1:k], as.raw(0), r[-(1:k)]) }; r }
for (k in 0:5) { v <- c(rep(FALSE,k), rep(TRUE,5-k)); cat(k, "faute(s) retiree(s) :", m(do.call(b, as.list(v))), "\n") }
# ligne sans separateur, a texte / blanche ; en fin, au milieu
base <- c("t,xt,yt", sprintf("%d,10%d.5,60", 1:8, 1:8)); o <- function(l) charToRaw(paste0(paste(l, collapse="\n"), "\n"))
cat("texte sans separateur en fin :", m(o(c(base, "Source"))), "\nblancs en fin :", m(o(c(base, "  "))), "\nguillemets vides en fin :", m(o(c(base, "\"\""))), "\nligne insecable en fin :", m(o(c(base, "\u00a0"))), "\n")
# compressions, options
for (cp in c("gzfile","bzfile","xzfile")) { f <- tempfile(fileext=".csv"); con <- get(cp)(f, "wb"); writeBin(o(base), con); close(con); r <- tryCatch(dim(engine_lire_csv(f)), error=conditionMessage); cat(cp, ":", r, "\n") }
for (en in c("latin1","UTF-16","UTF-8")) { op <- options(encoding=en); r <- m(o(sub("yt","yt,ann\u00e9e",sub("60$","60,1",base)))); cat("encoding", en, ":", r, "; option rendue :", getOption("encoding"), "\n"); r2 <- m(o(c(base,"1"))); cat("  apres refus :", getOption("encoding"), "\n"); options(op) }

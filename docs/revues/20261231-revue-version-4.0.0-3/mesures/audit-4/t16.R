source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R")
o <- as.raw(sample(0:255, 5e6, TRUE)); print(system.time(.crc32(o)))
# feuille lue par nom de partie accentue ou relatif, archive ZIP64, commentaire portant une fausse signature de fin
f <- "/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/f/temoin_ln.xlsx"; b <- readBin(f, "raw", file.size(f)); g <- tempfile(fileext=".xlsx")
e <- function(nom, x) { writeBin(x, g); r <- tryCatch({ l <- engine_lire_donnees_csv(engine_lire_xlsx(g)); paste("LU", l$n, l$xt[1]) }, error=function(e) paste0("[", class(e)[1], "] ", substr(conditionMessage(e),1,110))); cat(sprintf("%-52s %s\n", nom, r)) }
n <- length(b); e("temoin", b)
fauxfin <- c(as.raw(c(0x50,0x4b,5,6)), raw(18)); b2 <- b; b2[n-1] <- as.raw(22); e("commentaire = fausse fin (vide)", c(b2, fauxfin))
e("deux classeurs bout a bout (le second fait foi)", c(readBin(sub("temoin_ln","ln_total_sans_t",f),"raw",1e6), b))
e("fichier chiffre (conteneur OLE)", as.raw(c(0xD0,0xCF,0x11,0xE0,0xA1,0xB1,0x1A,0xE1, rep(0,600))))
e("CSV renomme en .xlsx", charToRaw("t,xt,yt\n1,2,3\n"))

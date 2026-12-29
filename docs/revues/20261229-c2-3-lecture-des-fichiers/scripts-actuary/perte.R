source("/tmp/claude-0/s/743482382977/scratchpad/audit717/R/charger_moteur.R")
R0 <- "/tmp/claude-0/s/743482382977/scratchpad/audit717/"
Ap <- new.env(); charger_moteur(paste0(R0,"R/engine.R"), Ap)
lire_av <- function(f) { nc <- count.fields(f, sep=",", quote="\"", comment.char="", blank.lines.skip=FALSE)
  if (any(nc > nc[1], na.rm=TRUE)) stop("exces")
  suppressWarnings(read.csv(f, colClasses="character", blank.lines.skip=FALSE, check.names=FALSE, na.strings=character(0), row.names=NULL)) }
S0 <- suppressWarnings(Ap$run_engine(methode="reserve2", triangle=Ap$engine_lire_triangle(lire_av(paste0(R0,"tests/donnees/triangle_mw.csv")))$triangle, segment=1, annexe="II", B=99, seed=1, date_reference="2026-12-31"))
SSTD <- Ap$usp_parametre_standard("reserve2",1,"II","nettes",NULL,"2026-12-31",NULL,NULL,NULL)$sigma_standard
sig <- function(tri) { tri[row(tri)+col(tri) > nrow(tri)+1] <- NA
  tryCatch({aj <- Ap$mw_ajuster(tri); suppressWarnings(Ap$mw_parametre(aj, Ap$mw_msep(aj)$msep, SSTD, BAR)$sigma_usp)}, error=function(e) NA) }
TQ <- Ap$engine_lire_triangle(lire_av(paste0(R0,"tests/donnees/triangle_mw.csv")))$triangle
for (BAR in c("court","long")) if (isTRUE(all.equal(sig(TQ), S0$parametre_final$sigma_usp, tolerance=1e-14))) break
cat("controle voie rapide / run_engine :", sprintf("%.15g", sig(TQ)), sprintf("%.15g", S0$parametre_final$sigma_usp), BAR, "\n")
essai <- function(M, court, nom, detail=FALSE) {
  # M : matrice de texte, en-tete en ligne 1 ; court : lignes ecrites sans virgules finales
  ecr <- function(L) { f <- tempfile(fileext=".csv"); writeLines(L, f); f }
  ligne <- function(v) { s <- paste(v, collapse=","); if (court) sub(",+$","",s) else s }
  L0 <- apply(M,1,ligne)
  t0 <- Ap$engine_lire_triangle(lire_av(ecr(L0))); s0 <- if (t0$ok) sig(t0$triangle) else NA
  out <- NULL
  for (i in 2:nrow(M)) for (j in seq_len(ncol(M))) if (nzchar(M[i,j])) {
    L <- L0; L[i] <- ligne(M[i,-j])
    if (!nzchar(L[i])) next
    f <- ecr(L)
    t <- Ap$engine_lire_triangle(lire_av(f))
    ap <- tryCatch({Ap$engine_lire_csv(f); "lu"}, usp_refus_lecture=function(e) "refus")
    s <- if (t$ok) sig(t$triangle) else NA
    # condition (b) : ligne courte admise si aucune cellule sous la diagonale dans le fichier
    ss <- length(t$avertissements_lecture) > 0
    out <- rbind(out, data.frame(ligne=i, col=j, ok=t$ok, sigma=s, sousdiag=ss, regle_a=ap, motif=if (t$ok) "" else substr(t$erreurs[1],1,60)))
  }
  cat(sprintf("\n%s ; sigma sans faute %.10g ; %d cellules perdues : lues %d, sigma rendu et different %d, dont sans avertissement sous diagonale %d ; refus par (a) : %d\n",
    nom, s0, nrow(out), sum(out$ok), sum(is.finite(out$sigma) & out$sigma != s0), sum(is.finite(out$sigma)&out$sigma!=s0&!out$sousdiag), sum(out$regle_a=="refus")))
  x <- out[is.finite(out$sigma) & out$sigma != s0,]; if (nrow(x)) { print(range(x$sigma/s0)); print(head(x[,1:5],12)) }
  y <- out[out$regle_a=="lu",]; if (nrow(y)) {cat("non refuses par (a):\n"); print(y)}
  if (detail) print(table(sub("[0-9]+.*","",out$motif)))
}
lm <- function(n) { x <- read.csv(paste0(R0,"tests/donnees/",n), header=FALSE, colClasses="character", na.strings=character(0)); as.matrix(x) }
Q <- lm("triangle_mw.csv"); Z <- lm("triangle_mw_trapeze.csv")
# rectangle complete par chain ladder
compl <- function(M) { m <- matrix(as.numeric(M[-1,-1]), nrow(M)-1); for (j in 2:ncol(m)) { o <- which(!is.na(m[,j])); f <- sum(m[o,j])/sum(m[o,j-1]); m[-o,j] <- m[-o,j-1]*f }
  M[-1,-1] <- formatC(m, digits=10, format="g"); M }
QC <- compl(Q); ZC <- compl(Z)
for (c0 in c(FALSE,TRUE)) { cat("\n===== lignes sans virgules finales :", c0, "\n")
 essai(Q,c0,"carre 8x8, col. i",TRUE); essai(Q[,-1],c0,"carre 8x8, sans i",TRUE); essai(Z,c0,"trapeze 8x6, col. i"); essai(Z[,-1],c0,"trapeze 8x6, sans i") }
cat("\n===== rectangle complete\n"); essai(QC,FALSE,"8x8 complete, col. i"); essai(QC[,-1],FALSE,"8x8 complete, sans i"); essai(ZC,FALSE,"8x6 complete, col. i")
# une seule cellule sous la diagonale, ligne 1 de donnees k
cat("\n===== une seule cellule sous la diagonale, dans la ligne fautive\n")
res <- NULL
for (i in 3:9) { M <- Q; M[i, 12-i-0] <- QC[i, 12-i-0]
  if (12-i > 9) next
  L <- sub(",+$","",apply(M,1,paste,collapse=",")); 
  for (j in 2:(11-i)) { L2 <- L; L2[i] <- sub(",+$","",paste(M[i,-j],collapse=",")); f <- tempfile(); writeLines(L2,f)
   t <- Ap$engine_lire_triangle(lire_av(f)); res <- rbind(res, data.frame(i,j,ok=t$ok, avert=length(t$avertissements_lecture), s=if(t$ok) sig(t$triangle) else NA)) } }
print(res)

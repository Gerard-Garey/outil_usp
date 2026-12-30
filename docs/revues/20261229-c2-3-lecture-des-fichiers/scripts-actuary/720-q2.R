R <- "/tmp/claude-0/s/384839443229/scratchpad/audit720"; setwd(R)
source("R/charger_moteur.R"); charger_moteur(); E <- environment(run_engine)
W <- "/tmp/claude-0/s/384839443229/scratchpad/actuary720"
f0 <- file.path(W,"ecr.xlsx"); LN <- read.csv("tests/donnees/donnees_ln.csv"); engine_ecrire_xlsx(LN,f0)
mod <- function(de, vers, out) { x <- tempfile(); utils::unzip(f0,exdir=x); p <- file.path(x,"xl/worksheets/sheet1.xml"); s <- readChar(p,1e6,useBytes=TRUE)
 stopifnot(grepl(de,s,fixed=TRUE)); writeLines(sub(de,vers,s,fixed=TRUE),p,useBytes=TRUE); od <- setwd(x); on.exit(setwd(od)); unlink(out); utils::zip(out,list.files(".",recursive=TRUE,all.files=TRUE),flags="-r9Xq"); out }
essai <- function(f) { r <- tryCatch(engine_lire_xlsx(f), error=identity); if (inherits(r,"error")) cat("REFUS",conditionMessage(r),"\n") else { print(head(r,3)); d <- engine_lire_donnees_csv(r); cat("ok =",d$ok," ",d$erreurs,"\n")} }
fs <- c(mod('<c r="B2"><v>104.2</v></c>','<c r="B2" t="s"><v>5</v></c>',file.path(W,"r10_xt.xlsx")),
        mod('<c r="B1" t="inlineStr"><is><t>xt</t></is></c>','<c r="B1" t="s"><v>5</v></c>',file.path(W,"r10_tete.xlsx")))
for (f in fs) essai(f)
assign(".xlsx_controler_indices_partages", function(...) invisible(NULL), E); cat("--- neutralise\n"); for (f in fs) essai(f)
cat("--- #718 transpose\n"); T0 <- read.csv("tests/donnees/triangle_mw.csv"); print(names(T0)); M <- as.matrix(T0[grep("^j",names(T0))])
sig <- function(d) { r <- engine_lire_triangle(d); cat("ok =",r$ok,"|",r$erreurs,"| avert :",r$avertissements_lecture,"\n"); str(names(r)); r }
tr <- function(M, noms) setNames(as.data.frame(t(M)), noms)
for (nm in list(paste0("j",0:7), as.character(2017:2024), paste0("i",0:7), as.character(1:8))) { cat(nm[1],"... "); r <- sig(tr(M,nm)); }
Z <- read.csv("tests/donnees/triangle_mw_trapeze.csv"); MZ <- as.matrix(Z[grep("^j",names(Z))]); cat("trapeze "); r <- sig(tr(MZ,paste0("j",0:7)))
print(args(run_engine))

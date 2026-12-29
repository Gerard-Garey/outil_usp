R <- "/tmp/claude-0/s/384839443229/scratchpad/audit720"; setwd(R)
source("R/charger_moteur.R"); charger_moteur()
W <- "/tmp/claude-0/s/384839443229/scratchpad/actuary720"
lire <- function(f){ r <- tryCatch(engine_lire_xlsx(f), error=identity)
 if (inherits(r,"error")) cat("  REFUS:", class(r)[1], conditionMessage(r), "\n") else cat("  lu: xt1 =", r$xt[1], " feuille_lue =", attr(r,"feuille_lue"), "\n"); invisible(r)}
for (f in c("hidden","vh","Hid","vide","vis","absent","lo_tel_quel","lo_Hid_reenregistre","lo_vis","lo_place_premier","lo_supprime","lo_affiche")) { cat(f,"\n"); if (file.exists(p <- file.path(W,paste0(f,".xlsx")))) lire(p) else cat("absent\n") }
cat("--- 4 m-5, controles neutralises\n")
E <- environment(run_engine)
ret <- function(src, partie, de, vers, out) { x <- tempfile("r"); utils::unzip(src, exdir=x); p <- file.path(x,partie)
 s <- readChar(p, file.info(p)$size, useBytes=TRUE); stopifnot(grepl(de,s,fixed=TRUE)); writeLines(sub(de,vers,s,fixed=TRUE),p,useBytes=TRUE)
 od <- setwd(x); on.exit(setwd(od)); unlink(out); utils::zip(out, list.files(".",recursive=TRUE,all.files=TRUE), flags="-r9Xq"); out }
b <- file.path(W,"base.xlsx"); x <- tempfile(); utils::unzip(file.path(W,"lo_place_premier.xlsx"),exdir=x)
rel <- readChar(p <- file.path(x,"xl/_rels/workbook.xml.rels"), 1e5, useBytes=TRUE); m <- regmatches(rel, regexpr("<Relationship [^>]*sheet1\\.xml[^>]*>", rel)); print(m)
src <- file.path(W,"lo_place_premier.xlsx"); cas <- list(tab=sub("<Relationship ","<Relationship\t",m), coupee=sub("<Relationship ","<Relation\nship\t",m), X=sub("<Relationship ","<RelationshipX ",m))
fs <- lapply(names(cas), function(n) ret(src,"xl/_rels/workbook.xml.rels",m,cas[[n]],file.path(W,paste0("rel_",n,".xlsx"))))
for (f in fs) { cat(basename(f),"\n"); lire(f) }
g <- get(".xlsx_controler_balises_relation",E); assign(".xlsx_controler_balises_relation",function(rels) invisible(NULL),E)
cat("neutralise\n"); for (f in fs) { cat(basename(f),"\n"); lire(f) }
assign(".xlsx_controler_balises_relation",g,E)
# R10 : indice hors table
f0 <- file.path(W,"ecr.xlsx"); LN <- read.csv("tests/donnees/donnees_ln.csv"); engine_ecrire_xlsx(LN,f0)
x <- tempfile(); utils::unzip(f0,exdir=x); s <- readChar(file.path(x,"xl/worksheets/sheet1.xml"),1e6,useBytes=TRUE); cat(substr(s,1,700),"\n"); print(list.files(x,recursive=TRUE))

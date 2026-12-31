`%||%` <- function(a,b) if (is.null(a)) b else a
setwd("/tmp/claude-0/s/806248881350/scratchpad/audit-4/repo")
source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
idt <- tryCatch(identite_code(), error=function(e) NULL)
D <- "2026-12-31"; O <- "../out"; dir.create(O, FALSE)
compte <- function(h,x) lengths(regmatches(h, gregexpr(x,h,fixed=TRUE)))
ref <- lapply(c("premium","premium_interieur","reserve1"), function(n) readRDS(file.path("tests/reference", paste0(n,".rds"))))
print(list.files("tests/reference"))
xt <- c(100,110,120,130,140,150,160,170); set.seed(1); yt <- round(xt*.7*exp(rnorm(8,0,.08)),2)
L <- list()
R <- function(...) run_engine(..., segment=1, date_reference=D)
L$ln_bord300 <- R(xt=xt, yt=yt, methode="premium", nature_donnees="brutes", B=300)
L$ln_600 <- R(xt=xt, yt=yt, methode="premium", nature_donnees="brutes", B=600)
L$ln_const <- R(xt=rep(110,8), yt=yt, methode="premium", nature_donnees="brutes", B=600)
L$ln_T5 <- R(xt=xt[1:5], yt=yt[1:5], methode="reserve1", nature_donnees="nettes", B=600)
L$ln_ties <- R(xt=c(100,100,110,110,120,120,130,130), yt=yt, methode="reserve1", nature_donnees="nettes", B=600)
mk <- function(I,J,s=0){ m<-matrix(NA_real_,I,J); m[,1]<-1000+40*(1:I)
 for(j in 1:(J-1)) for(i in 1:I) if(i+j<=I) m[i,j+1]<-round(m[i,j]*(1+2*exp(-.5*j))*(1+.02*sin(7*i+3*j+s)),2); m}
M <- function(t) run_engine(methode="reserve2", triangle=t, segment=1, B=99, date_reference=D)
L$mw8 <- M(mk(8,8)); L$mw5 <- M(mk(5,5)); L$mw_tr <- M(mk(12,8)); L$mw15 <- M(mk(15,15))
t <- mk(15,15); i <- which(!is.na(t[,2])); t[i,2] <- 3000; L$mw15_cst1 <- M(t)
t <- mk(15,15); i <- which(!is.na(t[,11])); t[i,11] <- 9000; t[!is.na(t[,12]),12] <- 9000*(1+.01*(1:4)); L$mw15_cst10 <- M(t)
t <- mk(8,8); t[,1] <- 1000; L$mw8_cst0 <- M(t)
for (n in names(L)) { r <- L[[n]]
  if (!isTRUE(r$ok)) { cat(n, "REFUS\n"); print(r$validation$erreurs %||% r$validation); next }
  pd <- r$plots_data
  for (mode in c(FALSE,TRUE)) { f <- file.path(O, paste0(n,"-",mode,".html"))
    x <- rapport_html(r, NULL, f, interactif=mode, identite=idt)
    h <- paste(readLines(f, encoding="UTF-8", warn=FALSE), collapse="\n")
    cat(sprintf("%-12s %-6s mode=%s indisp=%d script_impr=%d notetracee=%d bande=%d sigma=%.6f\n", n, mode, x$mode,
      compte(h,"Graphique indisponible"), compte(h,"function remplacerGL"), compte(h,"Graphique des r&eacute;gressions limit"), compte(h,"bande simultan&eacute;e"), r$parametre$sigma_usp %||% NA)) }
  if (is.null(pd$regressions)) for (q in c("spread","qq")) { v<-note_bandes(pd,q); k<-if(is.null(v)) 0 else match(v,.TEXTES_BANDES[[q]])
     cat("   ",q,"var=",pd$enveloppes_regime$variante,"texte",k,"bandes",if(q=="spread").spread_bandes(pd) else .qq_bandes(pd),"cond",.cond_bandes(.cond_env(pd,q)),"\n") }
  else { j<-sapply(pd$regressions,`[[`,"j"); b<-suppressWarnings(plotly::plotly_build(plot_mw_regressions(pd)))$x
     cat("   j=",j," a NA en",j[is.na(sapply(pd$regressions,`[[`,"a"))]," origine",pd$origine$j," annot",length(b$layout$annotations),"\n   ", .note_colonnes_non_tracees(pd) %||% "(aucune)","\n") }
}
saveRDS(lapply(L[c("mw8","mw_tr")], function(r) r$plots_data), file.path(O,"pd.rds"))

# MA-2 : entrees des vrais paquets bit64, zoo, xts, data.table (B = 99)
.libPaths(c("/tmp/claude-0/s/250433500012/scratchpad/aud7a-lib", .libPaths()))
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a")
source("R/charger_moteur.R"); charger_moteur()
d <- read.csv("tests/donnees/donnees_ln.csv"); X <- d$xt; Y <- d$yt
XG <- round(X*1e8); YG <- round(Y*1e8)
TRI <- unname(as.matrix(read.csv("tests/donnees/triangle_mw.csv")[, -1L]))
nu <- function(r) { r$metadata[c("horodatage","duree_sec")] <- NULL; r }
ln <- function(x, y, ...) nu(suppressWarnings(run_engine(x, y, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31", ...)))
mw <- function(t, ...) nu(suppressWarnings(run_engine(methode="reserve2", triangle=t, segment=1, B=99, date_reference="2026-12-31", ...)))
dit <- function(nom, r, ref = NULL) {
  r <- tryCatch(r, error = function(e) structure(list(msg = conditionMessage(e)), class = "err"))
  if (inherits(r, "err")) cat(sprintf("%-60s ERREUR R : %s\n", nom, r$msg))
  else if (!isTRUE(r$ok)) cat(sprintf("%-60s REFUS : %s%s\n", nom, paste(substr(r$validation$erreurs, 1, 110), collapse=" | "), if (!is.null(r$validation$erreur_r)) " [erreur_r]" else ""))
  else cat(sprintf("%-60s sigma_usp %.10f %s\n", nom, r$parametre_final$sigma_usp, if (is.null(ref)) "" else if (identical(r, ref)) "IDENTIQUE" else "DIFFERENT"))
}
ref <- ln(X, Y); refG <- ln(XG, YG); refT <- mw(TRI); TG <- round(TRI*1e8); refTG <- mw(TG); dT <- as.data.frame(TG); refdT <- mw(dT)
# 1. objets integer64 forges, bit64 NON charge
f <- tempfile(); 
system2("Rscript", c("-e", shQuote(sprintf('.libPaths(c("/tmp/claude-0/s/250433500012/scratchpad/aud7a-lib", .libPaths())); library(bit64); saveRDS(list(x=as.integer64(c(%s)), y=as.integer64(c(%s))), "%s")', paste(sprintf("%.0f", XG), collapse=","), paste(sprintf("%.0f", YG), collapse=","), f))), stdout=FALSE, stderr=FALSE)
o <- readRDS(f); cat("bit64 charge :", isNamespaceLoaded("bit64"), "\n")
dit("integer64 relu, bit64 absent", ln(o$x, o$y))
dit("integer64 yt seul, bit64 absent", ln(XG, o$y))
suppressMessages(loadNamespace("bit64"))
dit("integer64 relu, bit64 charge", ln(o$x, o$y), refG)
suppressMessages(library(bit64))
dit("integer64 attache", ln(as.integer64(XG), as.integer64(YG)), refG)
dit("integer64 T = 5", ln(as.integer64(XG), as.integer64(YG), T = 5), ln(XG, YG, T=5))
dit("integer64 inverse", ln(as.integer64(rev(XG)), rev(as.integer64(YG)), plus_recent_en_dernier=FALSE), refG)
m64 <- as.integer64(TG); dim(m64) <- dim(TG)
dit("triangle matrice integer64", mw(m64), refTG)
d64 <- dT; d64[] <- lapply(dT, as.integer64); dit("triangle data.frame integer64", mw(d64), refdT)
suppressMessages(library(data.table))
csv <- tempfile(fileext=".csv"); write.csv(format(dT, scientific=FALSE, trim=TRUE), csv, row.names=FALSE, quote=FALSE)
dt <- fread(csv, na.strings="NA"); cat("classes fread :", paste(vapply(dt, function(v) class(v)[1], ""), collapse=" "), "\n")
dit("triangle data.table::fread", mw(dt), refdT)
suppressMessages({library(zoo); library(xts)})
dates <- as.Date(sprintf("%d-12-31", 2010:2017))
dit("zoo x2", ln(zoo(X, 2010:2017), zoo(Y, 2010:2017)))
dit("zooreg annuel x2", ln(zooreg(X, 2010), zooreg(Y, 2010)))
dit("xts x2", ln(xts(X, dates), xts(Y, dates)))
z <- merge(zoo(X, 2010:2017), zoo(Y, 2010:2017)); dit("colonnes d'un zoo", ln(z[,1], z[,2]))
dit("colonnes d'un zoo, coredata", ln(coredata(z)[,1], coredata(z)[,2]), ref)
dit("triangle zoo", mw(zoo(TRI, 2010:2017)), refT)
dit("triangle xts", mw(xts(TRI, dates)), refT)
dit("ts issues de as.ts(zooreg)", ln(as.ts(zooreg(X, 2010)), as.ts(zooreg(Y, 2010))), ref)
dit("window() de ts : periodes communes", ln(window(ts(c(1,X), start=2009), 2010, 2017), ts(Y, start=2010)), ref)
# 2. scalaires integer64
for (a in list(list("T", 6), list("B", 99), list("seed", 7), list("segment", 1), list("delta_equiv", 30))) {
  g <- function(v) { l <- list(X, Y, methode="premium", segment=1, B=99, nature_donnees="brutes", date_reference="2026-12-31"); l[[a[[1]]]] <- v; nu(suppressWarnings(do.call(run_engine, l))) }
  dit(sprintf("argument %s integer64, bit64 attache", a[[1]]), g(as.integer64(a[[2]])), g(a[[2]]))
}

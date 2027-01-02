source("/tmp/claude-0/s/692004940939/scratchpad/mes/lire.R")
d <- cbind(note=paste0("n",1:8), setNames(engine_lire_xlsx(paste0(M,"f/L00_temoin.xlsx")), c("t","xt","yt"))); attr(d,"colonnes_masquees") <- 4L   # yt masquee, note visible en tete
cat("yt masquee, tel quel :", jug(d), "\n"); d$note <- NULL; print(attr(d,"colonnes_masquees")); cat("apres df$note <- NULL :", jug(d), "\n")
g <- cbind(setNames(engine_lire_xlsx(paste0(M,"f/L00_temoin.xlsx")), c("t","xt","yt"))); g <- cbind(z="a", g); attr(g,"colonnes_masquees") <- 1L; g$z <- NULL; cat("note masquee retiree :", jug(g), "\n")
for (f in c("f_an_sanslxml","f_an_lxml","f_note_sanslxml","f_note_lxml","xw_montant","xw_note","xw_annee","melange")) un(paste0("f/",f,".xlsx"))
for (f in c("f_tricol_sanslxml","f_trap_sanslxml")) un(paste0("f/",f,".xlsx"), TRUE)
for (f in c("lo/f_an_sanslxml","lo/xw_montant","lo/xw_note","lo/xw_annee","lo/melange","lor/melange","lor/xw_montant","lor/xw_annee")) un(paste0(f,".xlsx"))
for (f in sort(list.files(paste0(M,"x3"),"xlsx$"))) un(paste0("x3/",f))
l <- engine_lire_donnees_csv(engine_lire_xlsx(paste0(M,"f/xw_annee.xlsx"))); cat("xw_annee T=6 :", sig(l$xt,l$yt,T=6), "; temoin T=6 :", {z<-engine_lire_donnees_csv(engine_lire_xlsx(paste0(M,"f/L00_temoin.xlsx"))); sig(z$xt,z$yt,T=6)}, "\n"); cat(l$avertissements_lecture,"\n")
cat("== #770\n"); S <- engine_lire_csv("tests/donnees/donnees_ln.csv"); ec <- function(nom, df) { f <- tempfile(fileext=".csv"); write.csv(df, f, row.names=FALSE, quote=FALSE); l <- engine_lire_donnees_csv(engine_lire_csv(f)); cat(nom, ":", if (l$ok) paste(l$n, sig(l$xt,l$yt), "|", l$avertissements_lecture) else l$erreurs, "\n"); invisible(f) }
print(S); tot <- c(sum(as.numeric(S$xt)), sum(as.numeric(S$yt))); N <- data.frame(xt=c(S$xt,tot[1]), yt=c(S$yt,tot[2]))
ec("xt,yt", S[,c("xt","yt")]); ec("annee", data.frame(annee=2015:2022, S[,c("xt","yt")])); ec("annee vide", data.frame(annee="", S[,c("xt","yt")])); ec("t + note", data.frame(S, note="a"))
ec("annee + Total", data.frame(annee=c(2015:2022,"Total"), N)); ec("t + Total", data.frame(t=c(2015:2022,"Total"), N)); ec("xt,yt + total", N); ec("t=1..9 + total", data.frame(t=1:9, N))
ec("t=annee descendante", data.frame(t=8:1, S[8:1,c("xt","yt")]))
cat("== #763\n"); fx <- tempfile(); fy <- tempfile(); writeLines("104,2,102,25,109,34,114,64,118,41", fx); writeLines("68,97,76,76,83,49,95,38,88,96", fy)
ch <- usp_charger(fx, fy); print(ch); r <- run_engine(xt=ch$x, yt=ch$y, methode="premium", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99); cat(r$ok, sprintf("%.10f", r$parametre_final$sigma_usp), "\n"); print(r$validation$avertissements)
cat("juste (5 annees):", sig(c(104.2,102.25,109.34,114.64,118.41), c(68.97,76.76,83.49,95.38,88.96)), "\n")
x8 <- paste(sub(".", ",", S$xt, fixed=TRUE), collapse=","); y8 <- paste(sub(".", ",", S$yt, fixed=TRUE), collapse=","); writeLines(x8, fx); writeLines(y8, fy); cat(x8, "\n"); ch <- tryCatch(usp_charger(fx,fy), error=function(e) conditionMessage(e)); print(ch); if (is.list(ch)) {r <- run_engine(xt=ch$x, yt=ch$y, methode="premium", segment=1, annexe="II", nature_donnees="brutes", date_reference="2026-12-31", B=99); cat(r$ok, if(r$ok) sprintf("%.10f", r$parametre_final$sigma_usp) else r$validation$erreurs, "\n"); print(r$validation$avertissements)}
f <- tempfile(fileext=".csv"); l <- readLines("tests/donnees/donnees_ln.csv"); l[9] <- sub("117\\.37$","117.",l[9]); cat(paste(l,collapse="\n"), file=f, sep=""); print(tail(readLines(f,warn=FALSE),1)); cat("coupe :", jug(engine_lire_csv(f)), "\n")
l[9] <- sub("117\\.$","11",l[9]); cat(paste(l,collapse="\n"), file=f, sep=""); cat("coupe a 11 :", jug(engine_lire_csv(f)), "\n")
cat("== #772\n"); Z <- engine_lire_csv("tests/donnees/triangle_mw_trapeze.csv"); m <- suppressWarnings(sapply(Z[,-1], as.numeric)); T0 <- rowSums(m, na.rm=TRUE); mm <- m
v <- function(nom, h, c) { f <- tempfile(fileext=".csv"); c <- as.matrix(c); c[is.na(c)] <- ""; writeLines(c(paste(h,collapse=","), apply(c,1,paste,collapse=",")), f); cat(nom, ":", jug(engine_lire_csv(f), TRUE), "\n") }
v("j0..j5", paste0("j",0:5), m); v("V1..V6", paste0("V",1:6), m); v("V1..V6+Total", c(paste0("V",1:6),"Total"), cbind(m,T0)); v("X1..X6+Total", c(paste0("X",1:6),"Total"), cbind(m,T0)); v("j0..j5+Total", c(paste0("j",0:5),"Total"), cbind(m,T0)); v("i,V2..V7+Total", c("i",paste0("V",2:7),"Total"), cbind(0:7,m,T0)); v("i,V1..V6+Total", c("i",paste0("V",1:6),"Total"), cbind(0:7,m,T0))

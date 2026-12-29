source("../mes_f.R"); cat("########\n")
L <- function(fs, tri=FALSE) for (f in fs) juger(f, tryCatch(engine_lire_xlsx(file.path(W,f)), error=identity), tri)
L(c("lo/fo10.xlsx","lo/fo13.xlsx","lo/capH.xlsx")); L(c("lo/triangle_mw.xlsx","lo/triangle_mw_trapeze.xlsx"), TRUE)
for (p in list(c("triangle_mw",""),c("triangle_mw_trapeze",""))) { a <- engine_lire_triangle(engine_lire_csv(sprintf("tests/donnees/%s.csv",p[1])))$triangle; b <- engine_lire_triangle(engine_lire_xlsx(sprintf("%s/lo/%s.xlsx",W,p[1])))$triangle; cat(p[1], identical(a,b), "\n") }
a <- engine_lire_donnees_csv(engine_lire_csv("tests/donnees/donnees_ln.csv")); for (f in c("lo/a","lo/two","lo/op_lf","lo/op_tab","lo/op_crlf")) { b <- engine_lire_donnees_csv(engine_lire_xlsx(file.path(W,paste0(f,".xlsx")))); cat(f, identical(a$xt,b$xt), identical(a$yt,b$yt), "\n") }
# compensation : avertissements du calcul
run <- function(l) run_engine(xt=l$xt, yt=l$yt, methode="premium", segment=1, annexe="II", date_reference=dr, B=99, seed=20260831, nature_donnees="brutes")
writeLines(c1 <- {n4 <- ln; n4[1] <- paste0(n4[1], ",note"); n4[-1] <- paste0(n4[-1], ",a"); v <- strsplit(n4[7], ",")[[1]]; n4[7] <- paste(v[1], sub("[.]", ",", v[2]), v[3], sep=","); n4}, file.path(W,"c1.csv"))
l1 <- engine_lire_donnees_csv(engine_lire_csv(file.path(W,"c1.csv"))); print(l1$xt); print(l1$yt); r0 <- run(a); r1 <- run(l1); print(setdiff(r1$validation$avertissements, r0$validation$avertissements)); print(r0$validation$avertissements)
rm3 <- file.path(W,"c3.csv"); n5 <- ln; n5[1] <- paste0(n5[1],",note"); n5[-1] <- paste0(n5[-1], ",x"); n5[6] <- sub(",x$", ',5" tuyau', n5[6]); writeLines(n5, rm3)
d <- read.csv(rm3, colClasses="character", check.names=FALSE, blank.lines.skip=FALSE, na.strings=character(0), row.names=NULL); print(d); l <- engine_lire_donnees_csv(d); cat(l$ok, l$n, run(l)$parametre_final$sigma_usp, "\n")
# ligne courte
x <- run_engine; 
# I de montants consecutifs, romains
M <- C; M[,1] <- 10:17; f <- ecr(M, as.character(as.roman(1:8))); essai("carre romains I=10:17", f, TRUE)
M2 <- as.matrix(read.csv(text=tr))[,-1]; M2[,1] <- 10:17; essai("trap romains", ecr(M2, as.character(as.roman(1:6))), TRUE)
# colonne annee carre
essai("carre annee1", ecr(C, paste0("j",0:7), 2017:2024, "annee1"), TRUE)
essai("carre titres jours", ecr(C, c(365,730,1095,1461,1826,2191,2557,2922), 1:8), TRUE)
cat(engine_lire_triangle(engine_lire_csv({writeLines(ecr(t(C),2017:2024), g <- file.path(W,"g.csv")); g}))$avertissements_lecture)

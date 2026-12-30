setwd("/tmp/claude-0/s/384839443229/scratchpad/regen"); source("R/charger_moteur.R"); charger_moteur()
W <- "/tmp/claude-0/s/743482382977/scratchpad/doc/m"
ln <- readLines("tests/donnees/donnees_ln.csv"); tr <- readLines("tests/donnees/triangle_mw_trapeze.csv"); tc <- readLines("tests/donnees/triangle_mw.csv")
cat(ln[1:3], sep="\n"); cat(tr[1:3], sep="\n"); cat(tc[1:3],sep="\n")
dr <- "2026-12-31"
essai <- function(nom, lignes, tri = FALSE, ...) {
  f <- file.path(W, "x.csv"); writeLines(lignes, f, useBytes = TRUE)
  juger(nom, tryCatch(engine_lire_csv(f), error = identity), tri)
}
juger <- function(nom, df, tri) {
  if (inherits(df, "error")) { cat("*", nom, "->", class(df)[1], ":", substr(conditionMessage(df),1,230), "\n"); return(invisible(df)) }
  l <- if (tri) engine_lire_triangle(df) else engine_lire_donnees_csv(df)
  if (!l$ok) { cat("*", nom, "-> refus interp :", substr(paste(l$erreurs, collapse=" | "),1,260), "\n"); return(invisible(l)) }
  r <- if (tri) run_engine(triangle = l$triangle, methode = "reserve2", segment = 1, annexe="II", date_reference = dr, B = 99, seed = 20260831)
       else run_engine(xt = l$xt, yt = l$yt, methode = "premium", segment = 1, annexe="II", date_reference = dr, B = 99, seed = 20260831, nature_donnees = "brutes")
  cat("*", nom, "->", if (r$ok) sprintf("sigma %.10g", r$parametre_final$sigma_usp) else paste("refus run:", substr(paste(r$validation$erreurs,collapse="|"),1,200)),
      "; lecture:", substr(paste(l$avertissements_lecture, collapse=" | "),1,250), "\n"); invisible(l)
}
print(names(formals(run_engine)))
essai("temoin", ln)
# fautes compensees : note en 4e colonne ; ligne 7, 118.41 ecrit 118,41 et note omise
n4 <- ln; n4[1] <- paste0(n4[1], ",note"); n4[-1] <- paste0(n4[-1], ",a")
essai("note", n4)
v <- strsplit(n4[7], ",")[[1]]; print(v)
c1 <- n4; c1[7] <- paste(v[1], sub("[.]", ",", v[2]), v[3], sep=",")   # xt coupe, note omise
essai("compense : decimale virgule, note omise", c1)
c2 <- n4; c2[7] <- paste(v[1], sub("[.]", ",", v[2]), v[3], v[4], sep=","); essai("decimale virgule seule", c2)
# triangle
essai("trapeze", tr, TRUE); essai("carre", tc, TRUE)
essai("trapeze sans entete", tr[-1], TRUE)
essai("trapeze sans entete ni i", sub("^[^,]*,", "", tr[-1]), TRUE)
essai("carre sans entete", tc[-1], TRUE)
tt <- as.matrix(read.csv(text = tr, header = TRUE)); M <- tt[,-1]; C <- as.matrix(read.csv(text = tc))[,-1]
ecr <- function(M, noms, i = NULL, nomi = "i") c(paste(c(if(!is.null(i)) nomi, noms), collapse=","), apply(cbind(if(!is.null(i)) i, M), 1, function(x) paste(ifelse(is.na(x), "", format(x, trim=TRUE, digits=15)), collapse=",")))
essai("trap annee 1:8", ecr(M, paste0("j",0:5), 1:8, "annee"), TRUE)
essai("trap annee 2017:2024", ecr(M, paste0("j",0:5), 2017:2024, "annee"), TRUE)
essai("trap annee1 (chiffre) 2017:2024", ecr(M, paste0("j",0:5), 2017:2024, "annee1"), TRUE)
essai("trap annee non consec", ecr(M, paste0("j",0:5), c(2015,2017:2023), "annee"), TRUE)
essai("trap sans entete arithmetique", {MM <- M; MM[1,] <- 300 + 500*(0:5); ecr(MM, 0:5, NULL)[-1]}, TRUE)
essai("trap sans entete une cellule texte", {z <- ecr(M, 0:5, NULL)[-1]; z[1] <- sub("^([^,]*),", "\\1 e,", z[1]); z}, TRUE)
essai("trap sans entete arith, droit", {MM <- M; MM[1,] <- 300 + 500*(0:5); ecr(MM, 0:5, NULL)}, TRUE)
essai("carre transpose j", ecr(t(C), paste0("j",0:7)), TRUE)
essai("carre transpose mill.", ecr(t(C), 2017:2024), TRUE)
essai("carre transpose col dev", ecr(t(C), 2017:2024, 0:7, "dev"), TRUE)
essai("carre transpose col i", ecr(t(C), 2017:2024, 0:7, "i"), TRUE)
essai("trapeze transpose", ecr(t(M), paste0("j",0:7)), TRUE)
essai("trap jours", ecr(M, c(365,730,1095,1461,1826,2191), 1:8), TRUE)
essai("trap 0 1 3 4 5 6", ecr(M, c(0,1,3,4,5,6), 1:8), TRUE)
essai("trap decroissant", ecr(M, 5:0, 1:8), TRUE)
essai("trap 12 24", ecr(M, 12*(1:6), 1:8), TRUE); essai("trap .5", ecr(M, .5+0:5, 1:8), TRUE)
# csv ligne 1 vide, vide
essai("ligne1 vide", c("", ln)); essai("ligne1 ,,", c(",,", ln)); f <- file.path(W,"v.csv"); file.create(f); juger("fichier vide", tryCatch(engine_lire_csv(f), error=identity), FALSE)
essai("que des ,,", c(",,",",,")); essai("lignes vides fin", c(ln,"","  "))
# binaires
s <- sapply(1:200, function(g) { set.seed(g); writeBin(as.raw(sample(0:255, 2000, TRUE)), f); e <- tryCatch(engine_lire_csv(f), error=identity); if (inherits(e,"usp_refus_lecture")) sub("[(:].*","",sub("Fichier CSV illisible : ","",conditionMessage(e))) else class(e)[1] }); print(table(s))
s <- sapply(1:200, function(g) { set.seed(g); writeBin(as.raw(sample(1:255, 2000, TRUE)), f); e <- tryCatch(engine_lire_csv(f), error=identity); if (inherits(e,"usp_refus_lecture")) substr(sub("Fichier CSV illisible : ","",conditionMessage(e)),1,40) else class(e)[1] }); print(table(s))
# usp_lire_vecteur
vec <- function(nom, l, ...) { writeLines(l, f); r <- tryCatch(usp_lire_vecteur(f, ...), error=function(e) paste(class(e)[1], conditionMessage(e))); cat("vec", nom, ":", substr(paste(r, collapse=" "),1,260), "\n") }
vec("6 blancs", c(rep("  ",6), "2017,2018,2019","1,2,3")); vec("ligne decimale", c("xt","1","2","3","4","5","121,28","7"))
vec("6 vides", c(rep("",6), "2017,2018,2019","1,2,3")); vec("H1", c("a2017,a2018,a2019","1,2,"));vec("surnombre", c("a2017,a2018","1,2,3"))
vec("abs", "x"); print(tryCatch(usp_lire_vecteur("/nexiste"), error=function(e) c(class(e), conditionMessage(e))))
vec("ex1", c("1 000;2 000;3 000","104,2;102,5;109,3"), sep=";", dec=","); vec("ex2", c("1O4.2,1O2.5","1,2")); vec("ex3", c(",a18,a19","abc,102.25,109.34"))
# points d'entree
fn <- ls(usp_moteur <- environment(run_engine), all.names=TRUE); fn <- fn[sapply(fn, function(n) is.function(get(n, usp_moteur)))]
cit <- intersect(unique(unlist(lapply(c("app.R","R/display_helpers.R"), function(f) all.names(parse(f, keep.source=FALSE))))), fn); cat(length(cit), sort(cit), "\n")
print(TEXTE_REFUS_REFERENCE_NUMERIQUE)

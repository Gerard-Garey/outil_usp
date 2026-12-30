R0 <- "/tmp/claude-0/s/743482382977/scratchpad/audit717/"; source(paste0(R0,"R/charger_moteur.R")); Ap <- new.env(); charger_moteur(paste0(R0,"R/engine.R"), Ap)
m <- function(e) substr(conditionMessage(e),1,230)
for (f in c("lo2/triangle_mw.xlsx","lo2/note2.xlsx","lo/x/tri20.xlsx")) cat(f, ":", tryCatch({d <- Ap$engine_lire_xlsx(f); r <- if (grepl("tri",f)) Ap$engine_lire_triangle(d) else Ap$engine_lire_donnees_csv(d); paste("lu, ok =", r$ok)}, error=m), "\n")
lav <- function(f) read.csv(f, colClasses="character", blank.lines.skip=FALSE, check.names=FALSE, na.strings=character(0), row.names=NULL)
# forme decrite par KB 77295 : largeur d'un bloc de 16 lignes = derniere colonne non vide du bloc
bloc <- function(M) { w <- apply(M,1,function(v) max(which(nzchar(v)))); b <- (seq_len(nrow(M))-1)%/%16; g <- ave(w,b,FUN=max); sapply(seq_len(nrow(M)), function(i) paste(M[i,seq_len(g[i])],collapse=",")) }
for (T in c(8,15,16,20,40)) { f0 <- sprintf("lo/tri%d.csv",T); M <- as.matrix(read.csv(f0,header=FALSE,colClasses="character",na.strings=character(0))); L <- bloc(M); f <- tempfile(); writeLines(L,f)
 cat("T =",T,"largeurs",paste(unique(count.fields(f,sep=",")),collapse="/"),"| avant : triangle identique", identical(Ap$engine_lire_triangle(lav(f))$triangle, Ap$engine_lire_triangle(lav(f0))$triangle), "| apres :", tryCatch({Ap$engine_lire_csv(f);"lu"},error=m),"\n") }

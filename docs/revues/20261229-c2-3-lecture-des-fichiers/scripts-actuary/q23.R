R0 <- "/tmp/claude-0/s/743482382977/scratchpad/audit717/"; W <- "/tmp/claude-0/s/743482382977/scratchpad/act717/"
source(paste0(R0,"R/charger_moteur.R")); Ap <- new.env(); charger_moteur(paste0(R0,"R/engine.R"), Ap); Av <- new.env(); charger_moteur(paste0(W,"engine_avant.R"), Av)
X <- readLines(paste0(R0,"tests/donnees/donnees_ln.csv")); cs <- strsplit(X,","); x <- sapply(cs[-1],`[`,2); y <- sapply(cs[-1],`[`,3)
ec <- function(l) { f <- tempfile(); writeLines(l,f); f }
cat("--- par. 4\n")
for (k in 0:8) for (b in c("  ","")) { fx <- ec(c(rep(b,k),paste(2017:2024,collapse=","),paste(x,collapse=","))); fy <- ec(c(rep(b,k),paste(2017:2024,collapse=","),paste(y,collapse=",")))
 g <- function(E) tryCatch({r <- suppressWarnings(E$usp_charger(fx,fy)); s <- suppressWarnings(E$run_engine(methode="premium",nature_donnees="brutes",xt=r$x,yt=r$y,segment=1,annexe="II",B=99,seed=1,date_reference="2026-12-31")); list(t=sprintf("T=%d %.10g",length(r$x),s$parametre_final$sigma_usp),x=r$x)}, error=function(e) list(t=paste("refus :",substr(conditionMessage(e),1,90)),x=NULL))
 a <- g(Av); p <- g(Ap); cat(k, if(nzchar(b))"blancs" else "vides", "| avant", a$t, "| apres", p$t, "\n"); if (k==6 && nzchar(b)) print(a$x) }
cat("--- question 2 : deux guillemets n'importe ou\n")
note <- paste0(X, c(",note",paste0(",n",1:8))); no2 <- paste0(sub("^([^,]*),","\\1,rem,",X)); no2 <- c("t,rem,xt,yt,note", paste0(sapply(cs[-1],`[`,1),",r a,",x,",",y,",n b"))
lit <- function(l) { f <- ec(l); on.exit(unlink(f)); tryCatch({ v <- Ap$engine_lire_donnees_csv(Ap$engine_lire_csv(f)); if (v$ok) c(v$xt,v$yt) else "interp" }, usp_refus_lecture=function(e) "refus", error=function(e) paste("ERR",conditionMessage(e))) }
ins <- function(s,p) paste0(substr(s,1,p),"\"",substring(s,p+1))
set.seed(1)
for (nm in c("note","no2")) { L <- get(nm); ref <- lit(L); stopifnot(is.numeric(ref)); cpt <- c(); faux <- list()
 un <- function(M,d) { r <- lit(M); k <- if (identical(r,ref)) "juste" else if (is.numeric(r)) "FAUX" else r[1]; if (k=="FAUX") faux[[length(faux)+1]] <<- c(d); paste(k) }
 a <- c(); for (i in 1:5) { n <- nchar(L[i]); for (p in 0:n) for (q in p:n) { M <- L; M[i] <- ins(ins(L[i],q),p); a <- c(a, un(M,M[i])) } }
 b <- c(); for (z in 1:3000) { ij <- sort(sample(9,2)); M <- L; for (i in ij) M[i] <- ins(M[i], sample(0:nchar(M[i]),1)); b <- c(b, un(M,M[ij])) }
 cat(nm,"meme ligne :"); print(table(a)); cat(nm,"deux lignes :"); print(table(b)); print(head(faux,8)); cat(length(faux),"\n") }
f <- ec(replace(note,6,sub("n5","5\" x 6\"",note[6]))); print(Ap$engine_lire_csv(f)[5,])
cat("--- Excel T >= 16 : series\n")

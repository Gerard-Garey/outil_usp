source("R/charger_moteur.R"); charger_moteur()
a <- names(formals(run_engine)); print(a)
go <- function(x,y,lab,alpha=.10) { arg <- list(xt=x, yt=y, methode="premium", segment=1, B=99, date_reference="2026-12-28", alpha=alpha)
 if ("nature_donnees" %in% a) arg$nature_donnees <- "brutes"
 q <- do.call(run_engine, arg[names(arg) %in% a]); if(!isTRUE(q$ok)) {print(q$validation$erreurs); return(invisible())}
 cat("=====",lab,"delta",q$ajustement$delta,"\n")
 ts <- if (is.data.frame(q$tests)) split(q$tests, seq_len(nrow(q$tests))) else q$tests
 for (l in ts) if (grepl("test_mann_kendall|test_runs|test_cox_stuart", l$fonction)) cat("-", l$famille, "/", l$nom, "|", l$type, "|", l$verdict, "| inop", l$inoperant, "| pmin", l$p_min, "| p", l$p_retenue, l$nature_p, "\n    ", substr(l$detail,1,300), "\n") }
d <- read.csv("tests/donnees/donnees_ln_interieur.csv"); x <- d$xt; y <- d$yt
f <- function(x,y,lab,alpha=.10){ n<-length(x); r<-y/x; o<-order(r); i<-o[n/2]; j<-o[n/2+1]; y[c(i,j)] <- x[c(i,j)]*mean(r[c(i,j)]); go(x,y,lab,alpha)}
f(x,y,"T8 alpha .10"); f(x,y,"T8 alpha .25",.25)
x10 <- c(x,x[2]*1.3,x[5]*.7); y10 <- c(y, x10[9:10]*c(.62,.81)); f(x10,y10,"T10")

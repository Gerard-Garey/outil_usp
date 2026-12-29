source("R/charger_moteur.R"); charger_moteur()
a <- names(formals(run_engine)); print(a)
go <- function(x,y,lab,alpha=.10) { arg <- list(xt=x, yt=y, methode="premium", segment=1, B=99, date_reference="2026-12-28", alpha=alpha)
 if ("nature_donnees" %in% a) arg$nature_donnees <- "brutes"
 q <- do.call(run_engine, arg[names(arg) %in% a]); if(!isTRUE(q$ok)) {print(q$validation$erreurs); return(invisible())}
 cat("=====",lab,"delta",q$ajustement$delta,"\n")
 ts <- if (is.data.frame(q$tests)) split(q$tests, seq_len(nrow(q$tests))) else q$tests
 for (l in ts) if (grepl("test_mann_kendall|test_runs|test_cox_stuart", l$fonction)) cat("-", l$famille, "/", l$nom, "|", l$type, "|", l$verdict, "| inop", l$inoperant, "| pmin", l$p_min, "| p", l$p_retenue, l$nature_p, "\n    ", substr(l$detail,1,300), "\n") }
d <- read.csv("tests/donnees/donnees_ln_interieur.csv"); print(names(d)); x <- d[[grep("x",names(d))[1]]]; y <- d[[grep("y",names(d))[1]]]
r <- y/x; o <- order(r); i <- o[4]; j <- o[5]; x2 <- round(x); y2 <- y; x2[i] <- 1000*round(x[i]/1000); x2[j] <- 1000*round(x[j]/1000); rr <- round(mean(r[c(i,j)]),2); y2[i] <- x2[i]*rr; y2[j] <- x2[j]*rr
go(x2,y2,"T8 pi variable, ex aequo mediane de u")
set.seed(3); T <- 50; x <- round(1000*exp(rnorm(T,0,1.5))); y <- x*0.7*exp(0.1*rnorm(T)*sqrt(1000/x)); go(x,y,"T50 variable")
x <- rep(1000,T); y <- x*0.7*exp(0.1*rnorm(T)); go(x,y,"T50 constant"); go(x[1:49],y[1:49],"T49 constant")

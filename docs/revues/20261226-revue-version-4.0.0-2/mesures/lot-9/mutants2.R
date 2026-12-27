W <- "/tmp/claude-0/s/343136038069/scratchpad/etape7/9"; source(file.path(W, "clone/R/charger_moteur.R")); ch <- function(p) charger_moteur(file.path(W, p, "R/engine.R"), dans = NULL); ok <- ch("clone"); mt <- ch("mut_theta"); ml <- ch("mut_graine_lr")
x <- c(60, 85, 110, 150, 190, 240, 300, 380); y <- .7 * x * exp(c(.05, -.06, .04, -.03, .05, -.05, .03, -.03))
f <- function(m, ...) m$run_engine(x, y, methode = "premium", segment = 1, nature_donnees = "brutes", date_reference = "2026-12-31", ...)
li <- function(r) { t <- r$tests[[which(vapply(r$tests, function(l) grepl("TOST", l$test), NA))[1]]]; sprintf("%s %s p=%.4f", t$type, t$verdict, t$p_retenue) }
for (th in c(.02, .05, .1, .2)) cat("theta_equiv", th, ": livre", li(f(ok, B = 99, theta_equiv = th)), "| mutant", li(f(mt, B = 99, theta_equiv = th)), "\n")
d <- read.csv(file.path(W, "clone/tests/donnees/donnees_ln_interieur.csv")); x <- d$xt; y <- d$yt
g <- function(r) { k <- Filter(function(l) l$fonction == "usp_lr_delta" && is.finite(l$p_mc), r$tests); paste(sprintf("%.3f", vapply(k, `[[`, 0, "p_mc")), collapse = " ") }
for (s in c(7, 8, 20260831)) cat("seed", s, ": p du LR livre", g(f(ok, seed = s)), "| mutant", g(f(ml, seed = s)), "\n")

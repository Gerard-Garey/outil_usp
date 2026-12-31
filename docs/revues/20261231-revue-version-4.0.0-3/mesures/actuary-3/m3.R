setwd("/home/user/outil_usp")
.libPaths(c("/tmp/claude-0/s/250433500012/scratchpad/al/lib", .libPaths()))
source("R/charger_moteur.R")
neuf <- new.env(); r1 <- charger_moteur(dans = neuf)
vieux <- new.env(); r0 <- charger_moteur(fichier = "/tmp/claude-0/s/250433500012/scratchpad/al/engine_v400.R", dans = vieux)
cat("moteurs : neuf", exists("run_engine", neuf), "; v4.0.0", exists("run_engine", vieux),
    "; fonctions distinctes :", !identical(neuf$run_engine, vieux$run_engine), "\n")
loadNamespace("bit64"); cat("bit64", as.character(packageVersion("bit64")), "\n")
d <- utils::read.csv("tests/donnees/donnees_ln.csv")
appel <- function(env, xt, yt, ...) {
  av <- character(0)
  res <- withCallingHandlers(tryCatch(env$run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, annexe = "II",
      nature_donnees = "brutes", date_reference = "2026-12-31", B = 99, ...), error = function(e) conditionMessage(e)),
    warning = function(w) { av <<- c(av, conditionMessage(w)); invokeRestart("muffleWarning") })
  list(res = res, av = av)
}
dire <- function(nom, a) {
  r <- a$res
  if (is.character(r)) cat(sprintf("%-46s erreur R : %s\n", nom, substr(r, 1, 120)))
  else if (!isTRUE(r$ok)) cat(sprintf("%-46s refus : %s\n", nom, substr(paste(r$validation$erreurs, collapse = " | "), 1, 150)))
  else cat(sprintf("%-46s sigma_usp = %.10f ; verdicts : %s\n", nom, r$parametre_final$sigma_usp,
                   paste(names(table(env_tab(r))), table(env_tab(r)), collapse = " ")))
  if (length(a$av)) cat("    avertissements R :", length(a$av), ":", substr(unique(a$av)[1], 1, 110), "\n")
}
env_tab <- function(r) vapply(r$tests, function(l) as.character(l$verdict), "")
xr <- round(d$xt); yr <- round(d$yt)
cat("\n== B. integer64 reel (bit64), ancien et nouveau moteur\n")
for (v in c("vieux", "neuf")) { e <- get(v)
  dire(paste(v, ": doubles, xt entiere, yt decimale"), appel(e, xr, d$yt))
  dire(paste(v, ": xt integer64, yt decimale"), appel(e, bit64::as.integer64(xr), d$yt))
  dire(paste(v, ": doubles, xt decimale, yt entiere"), appel(e, d$xt, yr))
  dire(paste(v, ": xt decimale, yt integer64"), appel(e, d$xt, bit64::as.integer64(yr)))
  dire(paste(v, ": xt et yt integer64"), appel(e, bit64::as.integer64(xr), bit64::as.integer64(yr)))
  dire(paste(v, ": doubles entiers"), appel(e, xr, yr)) }
cat("\n== I. type entier de R garde (D-78) : montants proches de 1e9\n")
xi <- as.integer(round(d$xt * 1e7)); yi <- as.integer(round(d$yt * 1e7))
cat("etendue xi :", range(xi), "; yi :", range(yi), "; somme en double :", sum(as.numeric(xi)), "\n")
dire("neuf : entiers R ~1e9", appel(neuf, xi, yi)); dire("neuf : memes valeurs en doubles", appel(neuf, as.numeric(xi), as.numeric(yi)))
dire("vieux : entiers R ~1e9", appel(vieux, xi, yi))

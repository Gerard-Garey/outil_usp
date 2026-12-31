# MA-10 : comparaison differentielle du moteur de 4c5423d2 et du moteur courant sur des jeux tires (B = 99).
# Usage : Rscript ma10_differentiel.R ln|mw n_debut n_fin
a <- commandArgs(TRUE); quoi <- a[1]; nd <- as.integer(a[2]); nf <- as.integer(a[3])
setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7a"); source("R/charger_moteur.R")
N <- new.env(parent=globalenv()); charger_moteur("R/engine.R", dans=N)
A <- new.env(parent=globalenv()); charger_moteur("/tmp/claude-0/s/250433500012/scratchpad/aud7a-mes/engine_4c5423d2.R", dans=A)
nu <- function(r) { r$metadata[c("horodatage","duree_sec")] <- NULL; r }
appel <- function(m, l) tryCatch(nu(suppressWarnings(do.call(m$run_engine, l))), error=function(e) list(ok=NA, err=conditionMessage(e)))
compte <- list(); note <- function(k, d=1) compte[[k]] <<- (if (is.null(compte[[k]])) 0 else compte[[k]]) + d
MK <- "Tendance monotone du ratio S/P"
compare <- function(id, o, n, ctx) {
  if (is.na(o$ok) || is.na(n$ok)) { cat(id, "ERREUR", o$err, "/", n$err, "\n"); return(note("erreur R")) }
  if (!identical(o$ok, n$ok)) { cat(id, "ok different", o$ok, n$ok, substr(c(o$validation$erreurs, n$validation$erreurs), 1, 150), "\n"); return(note("ok different")) }
  if (!o$ok) { note("refus des deux"); if (!identical(o$validation$erreurs, n$validation$erreurs)) { cat(id, "motifs differents\n"); note("motifs") }; return() }
  note("calcules")
  if (!identical(o$parametre_final, n$parametre_final)) { cat(id, "PARAMETRE FINAL DIFFERENT\n"); note("sigma") }
  for (k in c("ajustement","jackknife","ic_bootstrap","donnees","msep")) if (!identical(o[[k]], n[[k]])) { cat(id, "champ", k, "different\n"); note(paste("champ", k)) }
  if (!identical(o$bootstrap$sigma_boot, n$bootstrap$sigma_boot) || !identical(o$bootstrap$stats_boot, n$bootstrap$stats_boot)) { note("stats_boot differentes"); cat(id, "stats_boot differentes :", colnames(n$bootstrap$stats_boot)[!vapply(colnames(n$bootstrap$stats_boot), function(k) identical(o$bootstrap$stats_boot[,k], n$bootstrap$stats_boot[,k]), NA)], "\n") }
  nomt <- function(r) vapply(r$tests, `[[`, "", "test"); if (!identical(nomt(o), nomt(n))) { cat(id, "lignes differentes\n"); return(note("lignes")) }
  for (i in seq_along(n$tests)) { x <- o$tests[[i]]; y <- n$tests[[i]]
    ch <- setdiff(names(y)[!vapply(names(y), function(k) identical(x[[k]], y[[k]]), NA)], c("famille","detail","loi"))
    if (!length(ch)) next
    q <- if (is.na(y$mc_nom)) y$test else y$mc_nom
    cause <- if (identical(q, "MK") && ctx$T > 12 && is.finite(y$p_exacte) && is.na(x$p_exacte)) "MK exact T>12"
      else if (q %in% c("Runs","Runsr") && is.finite(x$p_mc) && is.na(y$p_mc)) "suites, ex aequo a la mediane"
      else if (is.finite(x$p_mc) && is.finite(y$p_mc) && y$p_mc > x$p_mc && !grepl("famille|globale", y$test)) "p_mc en hausse (egalites)"
      else if (grepl("p de famille|p globale", y$test)) "p de famille ou globale"
      else if (grepl("Rapport de vraisemblance", y$test)) "LR"
      else "AUTRE"
    note(paste0(cause, " [", if (grepl("famille|globale|Rapport", y$test)) "" else q, "]"))
    if (!identical(x$verdict, y$verdict)) note(paste("  verdict", x$verdict, "->", y$verdict, "|", q))
    if (cause %in% c("AUTRE") || (cause == "LR" && !ctx$bande)) cat(id, ctx$type, "T", ctx$T, "|", y$test, "|", paste(ch, collapse=","), "| p_mc", x$p_mc, "->", y$p_mc, "| stat", x$stat, "->", y$stat, "| verdict", x$verdict, "->", y$verdict, "\n") }
}
for (i in nd:nf) { set.seed(90000 + i)
  if (quoi == "ln") {
    T <- sample(c(5:9, 11:16, 20), 1); type <- sample(c("ordinaire","arrondi","ex aequo mediane","volumes constants","bande","r proportionnel presque"), 1, prob=c(.25,.25,.2,.1,.1,.1))
    x <- round(100*exp(rnorm(T, 0, sample(c(.05,.3,.8),1))), 2); r <- exp(rnorm(T, -.4, sample(c(.03,.1,.25),1)))
    if (type == "arrondi") r <- round(r, 2); if (type == "ex aequo mediane") { r <- round(r, 3); o <- order(r); m <- floor((T+1)/2); r[o[m+1]] <- r[o[m]] }
    if (type == "volumes constants") x <- rep(100, T); if (type == "bande") x <- 100*(1 + 5e-7*(seq_len(T)-1)/(T-1)); if (type == "r proportionnel presque") r <- .7*(1 + 1e-4*rnorm(T))
    y <- x*r; l <- list(xt=x, yt=y, methode=sample(c("premium","reserve1"),1), segment=1, B=99, seed=i, date_reference="2026-12-31"); if (l$methode=="premium") l$nature_donnees <- "brutes"
    compare(paste0("ln", i), appel(A, l), appel(N, l), list(T=T, type=type, bande=type %in% c("volumes constants","bande")))
  } else {
    n <- sample(5:9, 1); J <- sample(max(3, n-2):n, 1); type <- sample(c("ordinaire","arrondi","copies"),1)
    f <- c(1.6,1.25,1.12,1.06,1.03,1.015,1.008,1.004); t <- matrix(NA_real_, n, J); t[,1] <- 1000*exp(rnorm(n, 0, .2)); s <- sample(c(.01,.05,.15),1)
    for (j in 2:J) for (k in 1:(n-j+1)) t[k,j] <- t[k,j-1]*(f[j-1] + s*(f[j-1]-1)*rnorm(1)); if (type=="arrondi") t <- round(t/50)*50
    if (type=="copies") { t[2, 1:2] <- t[1, 1:2]; t[3,1:2] <- t[1,1:2]*2; if (J>2) for (k in 2:3) for (j in 3:J) if (!is.na(t[k,j])) t[k,j] <- t[k,j-1]*(f[j-1] + s*(f[j-1]-1)*rnorm(1)) }
    l <- list(methode="reserve2", triangle=t, segment=1, B=99, seed=i, date_reference="2026-12-31")
    compare(paste0("mw", i), appel(A, l), appel(N, l), list(T=n, type=type, bande=FALSE))
  }
}
cat("\nBILAN", quoi, nd, nf, "\n"); for (k in sort(names(compte))) cat(sprintf("  %-60s %d\n", k, compte[[k]]))

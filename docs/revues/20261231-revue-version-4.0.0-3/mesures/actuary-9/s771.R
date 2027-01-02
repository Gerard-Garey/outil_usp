options(warn=1); source("R/charger_moteur.R"); source("tests/outils_classes_simulees.R")
f <- commandArgs(TRUE)[1]; m <- new.env(parent=globalenv()); charger_moteur(f, dans=m); i <- simuler_integer64
J <- lapply(c(bord="donnees_ln.csv",interieur="donnees_ln_interieur.csv"), function(n) utils::read.csv(file.path("tests/donnees",n)))
go <- function(d, ...) { a <- utils::modifyList(list(xt=d$xt,yt=d$yt,methode="premium",segment=1,B=99,date_reference="2026-12-31",nature_donnees="brutes"), list(...))
  r <- tryCatch(suppressWarnings(do.call(m$run_engine, a)), error=function(e) list(ok=NA, msg=conditionMessage(e)))
  if (is.na(r$ok)) return(paste("erreur :", substr(r$msg,1,200))); if (!r$ok) return(paste("refus :", substr(paste(r$validation$erreurs,collapse=" | "),1,300)))
  to <- Filter(function(l) grepl("TOST", l$test), r$tests)[[1]]
  sprintf("T=%s sigma=%.10f stat=%.6f p=%.4f Delta(bits)=%s classe=%s %s/%s", format(r$metadata$T), r$parametre_final$sigma_usp, unclass(to$stat), to$p_asymptotique, format(unclass(to$estim)), class(to$estim)[1], to$type, to$verdict) }
for (n in names(J)) { d <- J[[n]]; cat("==", n, "\n"); cat("defaut           ", go(d), "\n"); cat("delta=9          ", go(d, delta_equiv=9), "\n"); cat("theta=1e-300     ", go(d, theta_equiv=1e-300), "\n")
 p <- m$usp_ajuster(d$xt,d$yt)$pi; z <- m$.usp_lm_pondere(d$xt,d$yt,p)$coefficients; a <- z[1,1]; se <- z[1,2]; cat("a, se", a, se, "\n")
 pp <- function(a,D) max(pt((a+D)/se,6,lower.tail=FALSE), pt((a-D)/se,6)); cat("p(a,9)",pp(a,9)," p(trunc a,9)",pp(trunc(a),9)," p(a,0)",pp(a,0),"\n")
 for (e in list(list(delta_equiv=i(9)), list(theta_equiv=i(1)), list(theta_equiv=i(0)), list(theta_equiv=i(5)), list(T=i(6)))) {
  q <- paste(names(e), lire_integer64(e[[1]])); cat(sprintf("%-15s non charge: ", q), do.call(go, c(list(d), e)), "\n"); cat(sprintf("%-15s charge    : ", q), avec_methodes(METHODES_INTEGER64, do.call(go, c(list(d), e))), "\n") } }
d <- J$bord
cat("== autres arguments\n")
for (e in list(list(B=i(99)),list(seed=i(5)),list(alpha=i(1)),list(segment=i(1)),list(sigma_standard=i(1)),list(date_reference=i(20261231)),list(bareme=i(1)),list(plus_recent_en_dernier=i(1)),list(reassurance_np=i(0)),list(cdd_qualifiante=i(0)),list(activite_perequation=i(1)))) { cat(names(e), "| non charge:", substr(do.call(go,c(list(d),e)),1,170), "\n"); cat(names(e), "| charge:", substr(avec_methodes(METHODES_INTEGER64, do.call(go,c(list(d),e))),1,170), "\n") }
# appel direct TOST
b <- m$usp_ajuster(d$xt,d$yt); for (th in list(i(1))) { r <- m$test_tost_intercept(d$xt,d$yt,b$pi,theta=th); cat("tost direct theta i64 non charge p=", r$p, r$non_applicable, "\n") }

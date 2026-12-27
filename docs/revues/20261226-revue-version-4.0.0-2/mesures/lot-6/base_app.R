suppressPackageStartupMessages(library(shiny)); setwd("/home/user/outil_usp"); options(usp.graphiques_base=TRUE)
ea <- new.env(); app <- source("app.R", local = ea)$value
assign("showNotification", function(ui, ...) invisible("id"), envir = ea)
base <- list(annexe="II", segment="2", sigma_manuel=FALSE, B=99, alpha=0.10, seed=20260831, delta_apriori=FALSE, theta_equiv=0.10, methode="premium", nature_donnees="brutes", profondeur=8, date_reference="2026-12-31", vue_tests="synth")
d <- ea$DONNEES_DEFAUT
vers <- function(s) setNames(list(shiny::isolate(s$env$version_grille())), ea$CHAMP_VERSION_GRILLE)
sorties <- function(output, ids) for (i in ids) { w<-character(0); r <- withCallingHandlers(tryCatch({o <- output[[i]]; if (is.list(o) && startsWith(o$src,"data:image/png")) sprintf("PNG %d octets", nchar(o$src)) else class(o)[1]}, error=function(e) paste("ERREUR",conditionMessage(e))), warning=function(c){w<<-c(w,conditionMessage(c));invokeRestart("muffleWarning")}); cat(sprintf("%-12s %s %s\n",i,r,paste(unique(w),collapse="|"))) }
testServer(app, {
  do.call(session$setInputs, base); do.call(session$setInputs, c(setNames(as.list(d$xt),paste0("x_",1:8)), setNames(as.list(d$yt),paste0("y_",1:8)), vers(session)))
  session$setInputs(go=1); cat("OutDec avant", getOption("OutDec"),"\n")
  sorties(output, c("g_ajust","g_ratio","g_qq","g_qq2","g_spread","g_resid","g_profil","g_surface","g_coupe","g_boot","g_calib","g_inf_lev","g_inf_cook","g_inf_sigma"))
  session$setInputs(methode="reserve2"); t <- triangle(); k <- which(!is.na(t),arr.ind=TRUE); do.call(session$setInputs, c(setNames(as.list(t[k]),sprintf("c_%d_%d",k[,1]-1L,k[,2]-1L)), vers(session))); session$setInputs(go=2)
  sorties(output, c("mw_fact","mw_res","mw_rC","mw_rdev","mw_racc","mw_rcal","mw_qq","mw_reg","mw_orig","mw_alpha","mw_boot","mw_lev","mw_dfb","mw_contrib"))
  cat("OutDec apres", getOption("OutDec"),"\n")
})

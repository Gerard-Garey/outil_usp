S <- "/tmp/claude-0/s/250433500012/scratchpad/act3/"; R <- commandArgs(TRUE)
source(paste0(S,"depot/R/charger_moteur.R")); invisible(charger_moteur(R[1]))
f <- R[-1]
for (x in f) { d <- tryCatch(engine_lire_xlsx(x), error=function(e) e)
 out <- if (inherits(d,"error")) paste0("REFUS[",class(d)[1],"] ",substr(conditionMessage(d),1,150)) else {
  mw <- any(c("j0","i") %in% names(d)); l <- if (mw) engine_lire_triangle(d) else engine_lire_donnees_csv(d)
  if (!l$ok) paste("refus:",substr(paste(l$erreurs,collapse="|"),1,150)) else {
   r <- if (mw) run_engine(triangle=l$triangle,methode="reserve2",segment=1,date_reference="2026-12-31",B=99) else run_engine(xt=l$xt,yt=l$yt,methode="premium",segment=1,nature_donnees="brutes",date_reference="2026-12-31",B=99)
   paste0(if (mw) paste(dim(l$triangle),collapse="x") else paste0("n=",l$n)," sigma=", if (isTRUE(r$ok)) sprintf("%.10f",r$parametre_final$sigma_usp) else paste("REFUS moteur:",substr(paste(r$validation$erreurs,collapse="|"),1,130)), if(length(l$avertissements_lecture)) " +AVERT" )}}
 cat(sprintf("%-26s %s\n", paste0(basename(dirname(x)),"/",sub(".xlsx","",basename(x))), out)) }

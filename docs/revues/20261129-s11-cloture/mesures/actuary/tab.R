options(width=250)
for (cas in commandArgs(TRUE)) {
 r <- readRDS(file.path("tests/reference", paste0(cas, ".rds")))
 g <- function(l,k){v<-l[[k]]; if(is.null(v)||length(v)!=1) NA else v}
 d <- do.call(rbind, lapply(r$tests, function(l) data.frame(
   fam=substr(g(l,"famille"),1,14), test=substr(g(l,"test"),1,46), type=substr(g(l,"type"),1,5), var=substr(g(l,"variante"),1,4), base=substr(g(l,"base"),1,6),
   mc=g(l,"mc_nom"), pex=signif(g(l,"p_exacte"),3), pmc=signif(g(l,"p_mc"),3), pas=signif(g(l,"p_asymptotique"),3), pret=signif(g(l,"p_retenue"),3),
   nat=substr(g(l,"nature_p"),1,16), v=g(l,"verdict"), inop=g(l,"inoperant"), pmin=signif(g(l,"p_min"),2), sens=substr(g(l,"sens"),1,3))))
 cat("=====", cas, nrow(d), "lignes\n"); print(d, right=FALSE)
}

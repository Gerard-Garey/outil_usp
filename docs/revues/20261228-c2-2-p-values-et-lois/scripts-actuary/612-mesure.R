d <- "/tmp/claude-0/s/784234532199/scratchpad/avis612"
source(file.path(d,"charger.R"), local=TRUE)
ch <- function(f){e<-new.env(parent=globalenv()); charger_moteur(file.path(d,f),dans=e); e}
M <- lapply(c(avant="avant.R",apres="apres.R"), ch)
# isolement : moteur avant, seul le predicat remplace par V2
M$isole <- ch("avant.R")
env <- environment(M$isole$run_engine)
assign(".mw_simulation_sigma_direct", eval(quote(function(aj) !is.null(aj[["sigma2_Jm1_direct"]]) && !.mw_colonne_degeneree(aj, aj$J-1L)), env), env)
environment(env$.mw_simulation_sigma_direct) <- env
TRI <- local({df<-read.csv(file.path(d,"tri.csv")); m<-as.matrix(df[,setdiff(names(df),"i")]); storage.mode(m)<-"double"; unname(m)})
ap <- function(m,t) m$run_engine(methode="reserve2",triangle=t,segment=1,annexe="II",date_reference="2026-12-31")
jeux <- list("8x5"=TRI[,1:5],"8x6"=TRI[,1:6],"8x7"=TRI[,1:7],"8x8"=TRI)
S <- list()
for (g in names(jeux)) {
  r <- lapply(M, ap, t=jeux[[g]]); S[[g]] <- r
  T <- lapply(r, function(x) M$apres$engine_table_tests(x)); a<-T$avant; b<-T$apres; s<-T$isole
  cat("\n=====",g,"\n")
  for(n in names(r)) {p<-r[[n]]$parametre_final; cat(sprintf("%-6s sigma_usp=%.17g sigma=%s\n",n,p$sigma_usp, paste(format(unlist(p[grep("sigma",names(p))]),digits=12),collapse=" ")))}
  cat("sigma_USP identical:",identical(r$avant$parametre_final,r$apres$parametre_final),
      " verdicts:",identical(a$verdict,b$verdict)," apres==isole numerique (bootstrap):",identical(r$apres$bootstrap,r$isole$bootstrap),"\n")
  cat("noms colonnes:",names(a),"\n")
  cols <- names(a)[vapply(a,is.numeric,NA)]
  for(k in cols){ i<-which(!mapply(identical,a[[k]],b[[k]])); if(length(i)) for(j in i) cat(sprintf("ligne %d [%s] %s : %s %.6g -> %.6g (isole %.6g) nature=%s verdict %s -> %s\n",j,a$famille[j],a$test[j],k,a[[k]][j],b[[k]][j],s[[k]][j],b$nature_p[j],a$verdict[j],b$verdict[j]))}
  pn<-r$avant$bootstrap
  cat("champs p du bootstrap changes:",{z<-names(pn)[!mapply(identical,pn,r$apres$bootstrap[names(pn)])]; z},"\n")
  cat("s2 regle/direct:", r$avant$ajustement$sigma2[ncol(jeux[[g]])], r$avant$ajustement$sigma2_Jm1_direct,"\n")
}
saveRDS(S,file.path(d,"res.rds"))

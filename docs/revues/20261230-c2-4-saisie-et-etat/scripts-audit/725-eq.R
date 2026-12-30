source("R/charger_moteur.R"); charger_moteur()
norm <- function(r){ r$metadata[c("horodatage","duree_s","duree","duree_sec")] <- NULL; r }
x <- c(104.2,110,118,121,130,128,140,151); y <- c(80,77,90,99,88,101,97,120)
tri <- local({ s<-c(300,310,325,330,345,360,370,385); f<-c(1.8,1.3,1.12,1.06,1.03,1.02,1.01); set.seed(1)
 m<-matrix(NA_real_,8,8); for(i in 1:8){v<-s[i]; for(j in 1:(9-i)){m[i,j]<-round(v,2); if(j<8) v<-v*f[j]*(1+rnorm(1,0,.02))}}; m})
input <- list(sigma_std=0.09)
test <- function(nom, meth, man, ...) {
  o <- modifyList(list(B=99,alpha=.1,seed=20260831,date="2025-12-31",T=8,nat="brutes"), list(...))
  sigma <- if (man) input$sigma_std else NULL
  nat <- if (meth=="premium") o$nat else NULL
  if (meth=="reserve2") {
    a <- run_engine(methode="reserve2", triangle=tri, segment=1L, annexe="II", sigma_standard=if (man) input$sigma_std else NULL, B=o$B, alpha=o$alpha, seed=o$seed, date_reference=o$date, reassurance_np=NULL, cdd_qualifiante=NULL, activite_perequation=NULL)
    e <- c(list(methode=meth,annexe="II",segment=1L), list(triangle=tri), list(date_reference=o$date,reassurance_np=NULL,cdd_qualifiante=NULL,activite_perequation=NULL,sigma_standard=sigma,B=o$B,alpha=o$alpha,seed=o$seed))
  } else {
    a <- run_engine(xt=x,yt=y,methode=meth, segment=1L, annexe="II", sigma_standard=if (man) input$sigma_std else NULL, T=o$T,B=o$B, alpha=o$alpha, seed=o$seed, theta_equiv=.1, delta_equiv=NULL, nature_donnees=nat, date_reference=o$date, reassurance_np=NULL, cdd_qualifiante=NULL, activite_perequation=NULL)
    e <- c(list(methode=meth,annexe="II",segment=1L), list(xt=x,yt=y), list(date_reference=o$date,reassurance_np=NULL,cdd_qualifiante=NULL,activite_perequation=NULL,sigma_standard=sigma,B=o$B,alpha=o$alpha,seed=o$seed), list(T=o$T,nature_donnees=nat,theta_equiv=.1,delta_equiv=NULL))
  }
  b <- do.call("run_engine", e)
  d <- setdiff(names(unlist(a$metadata)),"") 
  ch <- names(a$metadata)[!mapply(identical,a$metadata,b$metadata)]
  a2<-a;b2<-b;a2$metadata[ch]<-NULL;b2$metadata[ch]<-NULL
  cat(sprintf("%-28s ok=%s sigma=%s identique hors [%s] : %s\n",nom,a$ok,format(a$parametre_final$sigma_usp %||% NA,digits=8),paste(ch,collapse=","),identical(a2,b2)))
  if(!identical(a2,b2)) print(all.equal(a2,b2))
  invisible(list(a,b,e))
}
`%||%` <- function(a,b) if(is.null(a)) b else a
for (m in c("premium","reserve1","reserve2")) for (s in c(FALSE,TRUE)) test(paste(m,"manuel",s),m,s)
r<-test("premium date NULL","premium",FALSE,date="2019-01-01"); 
# date NULL et T NA
test("premium T NA","premium",FALSE,T=NA_real_)
# defaut interne
for (cible in c("usp_bootstrap","mw_bootstrap")) { env<-environment(run_engine); o<-get(cible,envir=env)
 assign(cible,function(...) stop("defaut injecte"),envir=env)
 z<-test(paste("defaut",cible), if(cible=="usp_bootstrap")"premium" else "reserve2",FALSE); str(z[[1]]$validation$erreur_r); print(identical(z[[1]]$validation$erreur_r,z[[2]]$validation$erreur_r)); assign(cible,o,envir=env)}
# erreurs d'usage : appel
for (k in list(list(B=NULL),list(B=5),list(alpha=NA),list(seed=1.5),list(methode="zz"),list(segment=99L),list(annexe="Z"),list(theta_equiv="a"))) { e<-r[[3]]; e[names(k)]<-k
 t<-try(do.call("run_engine",e),silent=TRUE); cat(names(k),":", if(inherits(t,"try-error")) paste("appel=",paste(deparse(conditionCall(attr(t,"condition")),nlines=1),collapse=""), "| msg:",substr(conditionMessage(attr(t,"condition")),1,110)) else paste("ok",t$ok),"\n")}
# avertissement R emis dans run_engine directement

# Script de mesure archive (avis d'actuary sur #670, 25/12/2026, tete 74674d9), verse tel
# quel sous cet en-tete. Hors CI. Le repertoire S contenait engine_v400.R (R/engine.R de
# l'etiquette v4.0.0) et les prototypes ecrits par prototypes_670.py : l'adapter pour rejouer.
S <- "/tmp/claude-0/s/598891991756/scratchpad/"
source("R/charger_moteur.R")
eng <- lapply(c(v400="engine_v400.R", tete="@", A="engine_A.R", Anaif="engine_A_naif.R", B="engine_B.R"), function(f){
  e <- new.env(parent=globalenv()); charger_moteur(if (f=="@") "R/engine.R" else paste0(S,f), e); sys.source("R/display_helpers.R", e); e})
ln <- read.csv("tests/donnees/donnees_ln.csv"); tr <- read.csv("tests/donnees/triangle_mw.csv")
tri <- as.matrix(tr[, setdiff(names(tr),"i")]); storage.mode(tri) <- "double"; tri <- unname(tri)
ap <- function(e, m, seg=1, ann="XIV", date="2026-12-31", nat=if (m=="premium") "brutes", ...) {
  L <- if (m=="reserve2") list(triangle=tri) else list(xt=ln$xt, yt=ln$yt)
  if (date=="2027-01-30" && m!="premium") L$cdd_qualifiante <- FALSE
  tryCatch(do.call(eng[[e]]$run_engine, c(L, list(methode=m, segment=seg, annexe=ann, date_reference=date, nature_donnees=nat, B=99), list(...))), error=function(x) x)}
net <- function(r, plus=NULL){ r$metadata[c("horodatage","duree_sec","version_R",plus)] <- NULL; r}
sg <- function(r) if (inherits(r,"error")) paste("ERREUR", conditionMessage(r)) else if (isTRUE(r$ok)) sprintf("%.10f", r$parametre_final$sigma_usp) else paste("refus:", substr(r$validation$erreurs[1],1,70))
M <- c("premium","reserve1","reserve2")
cat("== 1. XIV-1 FALSE / II-1 / XIV-2 TRUE : identical a la tete et a v4.0.0\n")
for (m in M) for (cas in list(list(1,"XIV",FALSE),list(1,"II",NULL),list(2,"XIV",TRUE),list(1,"II",TRUE))) {
  r <- lapply(names(eng), function(e) ap(e,m,cas[[1]],cas[[2]],activite_perequation=cas[[3]])); names(r) <- names(eng)
  stopifnot(all(vapply(r,function(x) isTRUE(x$ok),NA)))
  cat(m, cas[[2]], cas[[1]], format(cas[[3]]), "| A=tete", identical(net(r$A),net(r$tete)), "| B=tete strict", identical(net(r$B),net(r$tete)), "| B hors champ", identical(net(r$B,"etendue_perequation"),net(r$tete)), "| tete=v400", identical(net(r$tete),net(r$v400)), "| sigma tete=v400", identical(r$tete$parametre_final,r$v400$parametre_final),"\n")
  # objet 4.0.0 relu par A et B
  f <- tempfile(); saveRDS(r$v400,f); o <- readRDS(f)
  for (e in c("tete","A","B")) { h <- tempfile(fileext=".html")
    x <- tryCatch({p<-eng[[e]]$engine_parametre_standard(o); d<-eng[[e]]$engine_derogations(o); eng[[e]]$rapport_html(o,NULL,h,interactif=FALSE); sprintf("accepte (%d octets), trace identique a v4.0.0 %s", file.size(h), identical(p, eng$v400$engine_parametre_standard(o)))}, error=function(z) paste("REFUS", conditionMessage(z)))
    cat("    objet 4.0.0 ->", e, ":", x, "\n") }
}
cat("== 2. TRUE et absente en XIV-1\n")
for (m in M) for (e in names(eng)) cat(m,e,"| TRUE:",sg(ap(e,m,activite_perequation=TRUE)),"| TRUE+sigma:",substr(sg(ap(e,m,activite_perequation=TRUE,sigma_standard=.027)),1,30),"| absente:",substr(sg(ap(e,m)),1,40),"\n")
cat("== 3. entierement\n")
for (d in c("2026-12-31","2027-01-30")) for (m in M) for (n in if (m=="premium") c("brutes","nettes") else "nettes") {
  a <- ap("A",m,date=d,nat=n,activite_perequation="entierement"); b <- ap("B",m,date=d,nat=n,activite_perequation=TRUE,etendue_perequation="entiere")
  f <- ap("tete",m,date=d,nat=n,activite_perequation=FALSE); s <- ap("tete",m,date=d,nat=n,activite_perequation=FALSE,sigma_standard=if (m=="premium") .027 else .05)
  cat(d,m,n,"T",a$metadata$T,"c",a$parametre_final$credibilite,"sig_est",sprintf("%.10f",a$parametre_final$sigma_estime),"| A",sg(a),"| B",sg(b),"| FALSE",sg(f),"| ecart",sprintf("%.10f",a$parametre_final$sigma_usp-f$parametre_final$sigma_usp),"| = sigma saisi hors 2 champs", identical(net(a,c("activite_perequation","sigma_standard_saisi")),net(s,c("activite_perequation","sigma_standard_saisi"))),
   "| A relu par v400:", tryCatch({eng$v400$engine_parametre_standard(a);"accepte"},error=function(z) conditionMessage(z)), "\n")
  if (d=="2026-12-31") { ta <- eng$A$engine_table_tests(a); tf <- eng$tete$engine_table_tests(f); dc <- names(ta)[!mapply(identical,ta,tf)]; cat("   colonnes de tests differentes:",dc,"\n")
   for (k in dc) {i <- which(!mapply(identical,ta[[k]],tf[[k]])); print(data.frame(test=substr(ta$test[i],1,70),avant=tf[[k]][i],apres=ta[[k]][i]))}
   cat("   ecart var. relative", f$parametre_final$variation_relative, "->", a$parametre_final$variation_relative,"\n"); if (!is.null(a$ic_bootstrap)) print(rbind(f$ic_bootstrap,a$ic_bootstrap))
   dif <- names(a)[!mapply(identical, a[names(a)], f[names(a)])]; cat("   elements de l'objet differents:",dif,"\n") }
}
r <- ap("Anaif","premium",activite_perequation="entierement"); cat("naif trace:", tryCatch({eng$Anaif$engine_parametre_standard(r);"ok"},error=function(z) conditionMessage(z)),"\n")
r <- ap("A","premium",activite_perequation="entierement"); print(eng$A$engine_parametre_standard(r)[,1:2]); 
r <- ap("A","premium",activite_perequation="entierement",sigma_standard=.027); print(eng$A$engine_derogations(r))
r <- ap("A","premium",activite_perequation="entierement",sigma_standard=.05); print(eng$A$engine_derogations(r))

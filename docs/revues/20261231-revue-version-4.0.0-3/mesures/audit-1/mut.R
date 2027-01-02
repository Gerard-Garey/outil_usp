W <- "/tmp/claude-0/s/133555905580/scratchpad/aud762"
S0 <- readLines(file.path(W,"depot/tests/couverture_ic_sigma_mw_t8.R")); T0 <- readLines(file.path(W,"depot/tests/unitaires/test_outillage_mesure.R"))
i <- grep("extraire_defs <- function", T0); j <- i + grep("^  }$", T0[i:length(T0)])[1]-1
a <- grep("## --- \\(x\\)", T0); b <- grep("## --- Sorties de tranche", T0)
bloc <- c(T0[i:j], T0[a:(b-1)])
src <- file.path(W,"depot"); m <- file.path(W,"mutant"); unlink(m,TRUE); dir.create(m); file.copy(file.path(src,c("tests","R")), m, recursive=TRUE)
run <- function(nom, S=S0, inj=NULL) {
  writeLines(S, file.path(m,"tests/couverture_ic_sigma_mw_t8.R"))
  if(!is.null(inj)) { f <- file.path(m,inj[[1]]); old <- if(file.exists(f)) readLines(f); writeLines(c(old,inj[[2]]), f) }
  ko <- character(); n <- 0
  e <- new.env(parent=globalenv()); e$verifier <- function(l, x) { n <<- n+1; if(!isTRUE(tryCatch(x,error=function(z)FALSE))) ko <<- c(ko, substr(l,1,75)) }
  e$.tests <- file.path(m,"tests"); e$RACINE_DEPOT <- m
  r <- try(eval(parse(text=bloc), e), silent=TRUE); if(inherits(r,"try-error")) ko <- c(ko, paste("ERREUR", r))
  # controle 10 reel
  e2 <- e$extraire_defs(file.path(m,"tests/couverture_ic_sigma_mw_t8.R"), c("PROFILS","R_MAX","GRAINE_TRI","GRAINE_BOOT","PAS_PROFIL","GRAINE_ORA","GRAINE_PV","graine_tri","graine_boot","graine_ora","graine_pv_tri","graine_pv_boot","PLAGES","DECALAGE_LITTERAL","SCRIPT_REJEU","SCRIPT_DEPOT","litteraux_graines","PLAGE_C9_TRI","PLAGE_C9_BOOT","PLAGE_EXT_206","PLAGE_EXT_297LN","PLAGE_EXT_305"))
  e2$RACINE <- m; c10 <- NA; e2$controle <- function(id, ok, d) c10 <<- paste(if(ok)"OK" else "ECHEC", regmatches(d, regexpr("touche une plage : [^;]*", d)))
  k <- grep("^PLAGES <- local", S); k2 <- k + grep("^local\\(\\{", S[(k+1):length(S)])[1]; k3 <- k2 + grep("^\\}\\)", S[k2:length(S)])[1]-1
  eval(parse(text=S[k2:k3]), e2)
  cat("##", nom, ":", n, "verif,", length(ko), "echec(s) ; controle 10", c10, "\n"); for (z in ko) cat("    ", z, "\n")
  if(!is.null(inj)) { if(is.null(old)) unlink(f) else writeLines(old,f) }
}
mu <- function(x,y){ S <- sub(x,y,S0,fixed=TRUE); stopifnot(!identical(S,S0)); S }
run("sans mutation")
run("M1 toute PLAGE_ ecartee", mu("all(as.numeric(m[3:4]) == reserve)","TRUE"))
run("M2 any au lieu de all", mu("all(as.numeric(m[3:4]) == reserve)","any(as.numeric(m[3:4]) == reserve)"))
run("M3 inclusion", mu("all(as.numeric(m[3:4]) == reserve)","(as.numeric(m[3]) >= reserve[1] && as.numeric(m[4]) <= reserve[2])"))
run("M4 rejeu toutes valeurs", mu("all(as.numeric(m[2:3]) == bases_rejeu)","TRUE"))
run("M5 rejeu ligne vide (commentaire perdu)", mu("l[er] <- vapply(rj[er], `[`, \"\", 4L)","l[er] <- \"\""))
run("M6 rejeu non ancre", mu("[0-9]{1,5}L[[:space:]]*(#.*)?$","[0-9]{1,5}L(.*)$"))
run("M7 rejeu R_FIL libre", mu("[0-9]{1,5}L","[0-9]+L"))
run("M8 rejeu admis partout (appel)", mu("if (basename(f) == SCRIPT_REJEU) c(","if (TRUE) c("))
run("M9 rejeu sans condition de fichier (fonction)", mu("if (!is.null(bases_rejeu)) {","bases_rejeu <- c(387000000, 387500000); if (TRUE) {"))
run("M10 ligne PLAGE entiere effacee", mu("l[ec] <- sub(\"c\\\\([^)]*\\\\)\", \"\", l[ec])","l[ec] <- \"\""))
run("M11 PLAGE non ancre en fin", { S<-S0; q<-grep("^  motif <- ",S); S[q]<-sub("(#.*)?$","(.*)$",S[q],fixed=TRUE); S })
run("M12 reserve = min(M)", mu("reserve <- c(graine_tri(1, 0), max(M))","reserve <- c(min(M), max(M))"))
I <- "tests/couverture_ic_sigma_mw_imbrique_t8.R"; N <- "tests/nouveau.R"
run("I1 set.seed base jamais tiree, autre fichier", inj=list(N,"set.seed(387000000)"))
run("I2 set.seed 387000007", inj=list(N,"set.seed(387000007)"))
run("I3 rejeu dans un autre script", inj=list(N,"GRAINE_TRI_387 <- 387000000; GRAINE_BOOT_387 <- 387500000; R_FIL <- 20L"))
run("I4 SCRIPT_REJEU : autre graine", inj=list(I,"GRAINE_NEUVE <- 388000000"))
run("I5 SCRIPT_REJEU : seconde ligne identique", inj=list(I,"GRAINE_TRI_387 <- 387000000; GRAINE_BOOT_387 <- 387500000; R_FIL <- 99999L"))
run("I6 homonyme dans tests/unitaires", inj=list("tests/unitaires/couverture_ic_sigma_mw_imbrique_t8.R","GRAINE_TRI_387 <- 387000000; GRAINE_BOOT_387 <- 387500000; R_FIL <- 20L"))
run("I7 plage 387000000-393100000 declaree puis tiree par variable", inj=list(N,c("PLAGE_X <- c(387000000, 393100000)","set.seed(PLAGE_X[1]+1)")))

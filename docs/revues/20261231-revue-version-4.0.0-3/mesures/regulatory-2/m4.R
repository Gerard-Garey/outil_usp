setwd("/home/user/outil_usp"); source("R/charger_moteur.R"); charger_moteur()
# reserve no 1 : donnees brutes saisies a la place de nettes (C(2)(c)) ; excedent simple a priorite 100 par exercice
x <- c(100,108,115,121,130,138,149,160); y <- c(96,118,109,141,124,150,139,176)
z <- function(a,b) run_engine(a,b,methode="reserve1",segment=1,annexe="II",date_reference="2026-12-31",B=99)
b <- z(x,y); q <- z(.7*x,.7*y); n <- z(.95*x,pmin(y,1.05*x)); s <- function(r) r$parametre_final$sigma_usp
cat("brut",s(b)," quote-part 70 %",s(q)," excedent (plafond 105 % de x)",s(n),"\n"); cat("message sur la reassurance :", any(grepl("reassurance",b$validation$avertissements)), "\n")
br <- run_engine(x,y,methode="reserve1",segment=1,annexe="II",nature_donnees="brutes",date_reference="2026-12-31",B=99); cat(br$ok, br$validation$erreurs[1], "\n")
# balayage complet des declarations (table de l'annexe / acte / NP / CDD)
n <- 0; bad <- 0; per <- list(NULL,FALSE,TRUE,"entierement","en_partie")
for (k in seq_len(nrow(SEGMENTS))) for (dt in c("2020-01-01","2027-01-29","2027-01-30")) for (m in c("premium","reserve1","reserve2")) for (na in list("brutes","nettes")) for (np in list(NULL,TRUE,FALSE)) for (cd in list(NULL,TRUE,FALSE)) for (p in per) {
 A <- SEGMENTS$annexe[k]; g <- SEGMENTS$segment[k]; tab <- if (A=="II") ANNEXE_II else ANNEXE_XIV; new <- dt=="2027-01-30"; x1 <- A=="XIV" && g==1; ent <- identical(p,"entierement")
 if (m!="premium" && na=="brutes") next
 ref <- (x1 && (is.null(p) || isTRUE(p) || identical(p,"en_partie"))) || (m!="premium" && new && (is.null(cd) || isTRUE(cd))) || (m=="premium" && na=="nettes" && new && A=="II" && g %in% c(1,4,5) && is.null(np))
 sg <- if (m=="premium") { s0 <- if (x1 && ent) .027 else tab$sigma_prime_brut[g]; f <- if (na=="nettes" && A=="II" && g %in% c(1,4,5) && !(new && !isTRUE(np))) .8 else 1; s0*f } else if (x1 && ent) .05 else tab$sigma_reserve[g]
 r <- try(usp_parametre_standard(m, g, A, na, date_reference=dt, reassurance_np=np, cdd_qualifiante=cd, activite_perequation=p), silent=TRUE)
 n <- n+1; ok <- if (inherits(r,"try-error")) ref else !ref && abs(r$sigma_reglementaire-sg) < 1e-15; if (!ok) { bad <- bad+1; if (bad<4) cat("ECART",A,g,dt,m,na,format(p),format(np),format(cd),if (inherits(r,"try-error")) substr(r,1,200) else r$sigma_reglementaire,sg,"\n") } }
cat("declarations", n, "ecarts", bad, "\n")

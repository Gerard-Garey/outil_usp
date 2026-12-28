###############################################################################
#  tests/unitaires/test_perequation.R  --  SYSTEME DE PEREQUATION (art. 149)
#
#  Issue #634, ADR 0022 (accepte pour le fond et la forme le 29/11/2026) :
#  declaration activite_perequation de run_engine(), d'usp_parametre_standard()
#  et d'engine_valider_declarations(), exigee la ou le segment designe figure
#  dans SYSTEMES_PEREQUATION (segment 1 de l'annexe XIV), pour les trois
#  methodes, sous les deux textes applicables, sigma standard saisi ou non ;
#  TRUE : refus, precision demandee (#670) ; absente : refus ; FALSE : regle
#  inchangee ; ailleurs : consignee sans effet. Criteres d'acceptation 1 a 5
#  de l'ADR 0022 :
#    1. garde contre la comparaison vide : enumeration 3 methodes x 16
#       segments de SEGMENTS, non vide ; perequation_requise vraie pour XIV-1
#       seul ; table non NULL et non vide ;
#    2. cas negatifs executes : TRUE dans les trois methodes, avec et sans
#       sigma standard saisi ; declaration absente ; NA, "oui", c(TRUE,
#       FALSE) : refus de forme ;
#    3. identite : II-1 et XIV-2 avec TRUE = appel sans declaration, hors
#       metadata$activite_perequation et champs d'execution ; XIV-1 avec FALSE
#       : sigma standard de l'annexe XIV, sigma_USP identical() au melange de
#       la meme valeur saisie sans segment (meme bareme court) ;
#    4. trace : objet sans le champ refuse ; premiere ligne et trois dernieres
#       d'engine_parametre_standard() inchangees ;
#    5. table : applicable_du de chaque ligne anterieure ou egale a la
#       premiere date de TEXTES_APPLICABLES.
#  Issue #670, ADR 0024 (seconde partie du fichier) : trois etats declares,
#  FALSE, "entierement" (calcul avec l'ecart type de l'acte d'execution) et
#  "en_partie" (refus). Valeurs de sigma_USP controlees a la main, ecarts
#  exacts (m-40), equivalence avec un sigma saisi, table reellement lue,
#  avertissement, trace, cas negatifs executes.
#  B = 99 (minimum d'usage) : sigma_USP ne depend ni de B ni de la graine ;
#  les autres comparaisons sont des identites entre executions.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_perequation.R")

.racine634 <- if (exists("RACINE", inherits = TRUE)) RACINE else "."
.ln634 <- utils::read.csv(file.path(.racine634, "tests", "donnees", "donnees_ln.csv"))
.tri634 <- local({
  df <- utils::read.csv(file.path(.racine634, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m)
})
B634 <- 99
DATE269_634 <- "2027-01-30"
methodes634 <- c("premium", "reserve1", "reserve2")
# Appel complet d'une methode sur un segment, arguments supplementaires
# passes tels quels ; segment NULL : aucun segment designe.
appel634 <- function(methode, segment, annexe, ...) {
  base <- switch(methode,
    premium  = list(xt = .ln634$xt, yt = .ln634$yt, methode = "premium",
                    nature_donnees = "brutes", B = B634),
    reserve1 = list(xt = .ln634$xt, yt = .ln634$yt, methode = "reserve1", B = B634),
    reserve2 = list(methode = "reserve2", triangle = .tri634, B = B634))
  do.call(run_engine, c(base, list(segment = segment, annexe = annexe), list(...)))
}
sans634 <- function(r, champs = character(0)) {
  r$metadata[c("horodatage", "duree_sec", "version_R", champs)] <- NULL
  r
}
essai634 <- function(expr) tryCatch(expr, error = function(e) e)
nature634 <- function(m) if (m == "premium") "brutes" else NULL
# Refus d'un resultat : ok = FALSE, sans erreur R, metadata reduite, aucun
# parametre final.
refuse634 <- function(r, motif) {
  !inherits(r, "error") && identical(r$ok, FALSE) && is.null(r$parametre_final) &&
    identical(names(r$metadata), c("horodatage", "methode")) &&
    any(grepl(motif, r$validation$erreurs, fixed = TRUE))
}
MOTIF_TRUE634 <- "Declaration a preciser (activite_perequation = TRUE)"
MOTIF_ABSENTE634 <- "(activite_perequation absente)"

## --- Table SYSTEMES_PEREQUATION (criteres 1 et 5) ---------------------------
verifier("#634 SYSTEMES_PEREQUATION : table non NULL, au moins une ligne, colonnes annexe, segment, systeme, acte, applicable_du, puis sigma_primes et sigma_reserve (#670), seules numeriques avec segment ; ligne XIV-1, reglement d'execution (UE) 2015/2013, 2015-12-02",
         !is.null(SYSTEMES_PEREQUATION) && is.data.frame(SYSTEMES_PEREQUATION) &&
           nrow(SYSTEMES_PEREQUATION) > 0L &&
           identical(names(SYSTEMES_PEREQUATION),
                     c("annexe", "segment", "systeme", "acte", "applicable_du",
                       "sigma_primes", "sigma_reserve")) &&
           identical(names(Filter(is.numeric, SYSTEMES_PEREQUATION)),
                     c("segment", "sigma_primes", "sigma_reserve")) &&
           identical(SYSTEMES_PEREQUATION$annexe, "XIV") &&
           identical(SYSTEMES_PEREQUATION$segment, 1L) &&
           identical(SYSTEMES_PEREQUATION$acte, "reglement d'execution (UE) 2015/2013") &&
           identical(SYSTEMES_PEREQUATION$applicable_du, "2015-12-02") &&
           all(paste0(SYSTEMES_PEREQUATION$annexe, "-", SYSTEMES_PEREQUATION$segment) %in%
                 SEGMENTS$cle))
verifier("#634 SYSTEMES_PEREQUATION : applicable_du de chaque ligne, date valide, anterieure ou egale a la premiere date de TEXTES_APPLICABLES (regle non datee, ADR 0022, point 2)",
         {
           d <- as.Date(SYSTEMES_PEREQUATION$applicable_du, format = "%Y-%m-%d")
           borne <- min(as.Date(TEXTES_APPLICABLES$applicable_du, format = "%Y-%m-%d"))
           length(d) > 0L && !anyNA(d) && !is.na(borne) && all(d <= borne)
         })

## --- Enumeration de la regle : 3 methodes x 16 segments (critere 1) --------
# Deux textes applicables, declaration absente / TRUE / FALSE ; reserve sous
# "2026/269" : cdd_qualifiante = FALSE (exigee par ce texte, ADR 0019).
enum634 <- do.call(rbind, lapply(methodes634, function(m)
  data.frame(methode = m, annexe = SEGMENTS$annexe, segment = SEGMENTS$segment,
             cle = SEGMENTS$cle, stringsAsFactors = FALSE)))
verifier("#634 engine_valider_declarations(), 3 methodes x 16 segments x 2 textes x (absente, TRUE, FALSE) : ensemble enumere non vide (48 couples) ; perequation_requise vraie pour XIV-1 seul ; XIV-1 : absente et TRUE refusees, FALSE acceptee ; ailleurs : les trois acceptees, valeur consignee",
         {
           ok <- nrow(enum634) == 48L && length(unique(enum634$cle)) == 16L
           requis <- character(0)
           for (i in seq_len(nrow(enum634))) for (date in c(DATE_REFERENCE_TESTS, DATE269_634)) {
             m <- enum634$methode[i]; s <- enum634$segment[i]; a <- enum634$annexe[i]
             cdd <- if (m != "premium" && date == DATE269_634) FALSE else NULL
             v <- function(peq) engine_valider_declarations(m, s, a, nature634(m), date,
                                                            cdd_qualifiante = cdd,
                                                            activite_perequation = peq)
             x0 <- v(NULL); xt <- v(TRUE); xf <- v(FALSE)
             if (isTRUE(x0$perequation_requise)) requis <- union(requis, enum634$cle[i])
             ok <- ok && identical(x0$perequation_requise, xt$perequation_requise) &&
               identical(x0$perequation_requise, xf$perequation_requise) &&
               identical(x0$activite_perequation, NA) && identical(xt$activite_perequation, TRUE) &&
               identical(xf$activite_perequation, FALSE) && isTRUE(xf$ok) &&
               if (enum634$cle[i] == "XIV-1")
                 identical(x0$ok, FALSE) && identical(xt$ok, FALSE) && length(x0$erreurs) == 1L &&
                   length(xt$erreurs) == 1L && grepl(MOTIF_ABSENTE634, x0$erreurs, fixed = TRUE) &&
                   grepl(MOTIF_TRUE634, xt$erreurs, fixed = TRUE)
               else isTRUE(x0$ok) && isTRUE(xt$ok)
           }
           ok && identical(requis, "XIV-1")
         })
verifier("#634 engine_valider_declarations() : aucun segment designe (sigma standard saisi seul, limite P-6) : declaration sans objet, consignee, trois methodes",
         all(vapply(methodes634, function(m) {
           x <- engine_valider_declarations(m, NULL, "XIV", nature634(m), DATE_REFERENCE_TESTS,
                                            activite_perequation = TRUE)
           y <- engine_valider_declarations(m, NULL, "XIV", nature634(m), DATE_REFERENCE_TESTS)
           isTRUE(x$ok) && identical(x$perequation_requise, FALSE) &&
             identical(x$activite_perequation, TRUE) && isTRUE(y$ok)
         }, logical(1))))
verifier("#634 engine_valider_declarations() : valeur rendue, treize champs, les neuf de l'ADR 0019 en tete dans leur ordre, puis activite_perequation et perequation_requise, puis sigma_acte et avertissements (#670)",
         identical(names(engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS)),
                   c("ok", "erreurs", "date_reference", "texte_applicable", "reassurance_np",
                     "cdd_qualifiante", "np_requise", "cdd_requise", "facteur_np",
                     "activite_perequation", "perequation_requise",
                     "sigma_acte", "avertissements")))
verifier("#634 engine_valider_declarations() : date absente et declaration absente en XIV-1 : deux motifs, date en tete (regle independante de la date) ; date hors du domaine et TRUE : deux motifs",
         {
           a <- engine_valider_declarations("reserve1", 1, "XIV")
           b <- engine_valider_declarations("premium", 1, "XIV", "brutes", "2019-12-31",
                                            activite_perequation = TRUE)
           identical(a$ok, FALSE) && length(a$erreurs) == 2L &&
             grepl("^Date de reference du calcul non declaree", a$erreurs[1]) &&
             grepl(MOTIF_ABSENTE634, a$erreurs[2], fixed = TRUE) &&
             identical(a$perequation_requise, TRUE) &&
             identical(b$ok, FALSE) && length(b$erreurs) == 2L &&
             grepl("hors du domaine de l'outil : anterieure", b$erreurs[1], fixed = TRUE) &&
             grepl(MOTIF_TRUE634, b$erreurs[2], fixed = TRUE)
         })
verifier("#634 engine_valider_declarations() : message pour TRUE citant la moyenne ponderee (art. 149, paragraphes 3 et 4, second alinea ; m-43), le reglement d'execution (UE) 2015/2013 et la precision a donner ; message d'absence citant l'art. 149 et la forme attendue (#670)",
         {
           t <- engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS,
                                            activite_perequation = TRUE)$erreurs
           a <- engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS)$erreurs
           grepl("moyenne ponderee par les volumes (art. 149, paragraphes 3 et 4, second alinea", t, fixed = TRUE) &&
             grepl("indiquer \"entierement\" ou \"en_partie\"", t, fixed = TRUE) &&
             grepl("5 % pour le risque de reserve ; lecture retenue par l'outil)", t, fixed = TRUE) &&
             !grepl("hors du domaine", t, fixed = TRUE) &&
             grepl("2015/2013", t, fixed = TRUE) && grepl("segment 1 de l'annexe XIV", t, fixed = TRUE) &&
             grepl("sigma standard saisi compris", t, fixed = TRUE) &&
             grepl("art. 149, paragraphes 3 et 4", a, fixed = TRUE) &&
             grepl("2015/2013", a, fixed = TRUE) && grepl("declarer FALSE, \"entierement\" ou \"en_partie\"", a, fixed = TRUE)
         })

## --- Forme : refus sans conversion (critere 2) -----------------------------
decl_refusees634 <- list(NA, "oui", c(TRUE, FALSE), 1, 1L, "TRUE", structure(TRUE, a = 1),
                         NA_character_, "", "Entierement", "ENTIEREMENT", "enti\u00e8rement",
                         " entierement", "en partie", c("entierement", "en_partie"),
                         c("entierement", "entierement"), factor("entierement"), .027,
                         structure("entierement", names = "a"), list("entierement"),
                         character(0))
verifier("#634, #670 engine_valider_declarations() : NA, \"oui\", c(TRUE, FALSE), 1, 1L, \"TRUE\", logique ou chaine a attribut, NA_character_, \"\", casse, accent, blanc, vecteur, facteur, nombre, liste -> refus de forme seul (XIV-1, sans motif d'absence) et aussi hors de XIV-1 (II-1), valeur NA, sans erreur R",
         all(vapply(decl_refusees634, function(v) {
           x <- essai634(engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS,
                                                     activite_perequation = v))
           y <- essai634(engine_valider_declarations("reserve2", 1, "II", NULL, DATE_REFERENCE_TESTS,
                                                     activite_perequation = v))
           !inherits(x, "error") && !inherits(y, "error") &&
             identical(x$ok, FALSE) && length(x$erreurs) == 1L &&
             grepl("^Declaration non recevable \\(activite_perequation = ", x$erreurs) &&
             identical(x$activite_perequation, NA) &&
             identical(y$ok, FALSE) && length(y$erreurs) == 1L &&
             grepl("^Declaration non recevable \\(activite_perequation = ", y$erreurs) &&
             is.na(x$sigma_acte) && !length(x$avertissements)
         }, logical(1))) && length(decl_refusees634) == 21L)

## --- run_engine() : refus en XIV-1 (critere 2) -----------------------------
for (m in methodes634) {
  r <- list(
    vrai = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS,
                             activite_perequation = TRUE)),
    vrai_saisi = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS,
                                   activite_perequation = TRUE, sigma_standard = 0.027)),
    vrai_269 = essai634(appel634(m, 1, "XIV", date_reference = DATE269_634,
                                 cdd_qualifiante = if (m != "premium") FALSE,
                                 activite_perequation = TRUE)),
    absente = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS)),
    absente_saisi = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS,
                                      sigma_standard = 0.05)),
    na = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS,
                           activite_perequation = NA)),
    oui = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS,
                            activite_perequation = "oui")),
    deux = essai634(appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS,
                             activite_perequation = c(TRUE, FALSE))))
  verifier(sprintf("#634 run_engine(%s), XIV-1 : TRUE (sigma standard saisi ou non, textes \"2019/981\" et \"2026/269\") -> ok = FALSE, aucun sigma_USP, motif demandant de preciser, citant 149 et 2015/2013, en tete ; absente (sigma saisi ou non) -> refus ; NA, \"oui\", c(TRUE, FALSE) -> refus de forme ; sans erreur R",
                   m),
           refuse634(r$vrai, MOTIF_TRUE634) && refuse634(r$vrai_saisi, MOTIF_TRUE634) &&
             refuse634(r$vrai_269, MOTIF_TRUE634) &&
             grepl("149", r$vrai$validation$erreurs[1], fixed = TRUE) &&
             grepl("2015/2013", r$vrai$validation$erreurs[1], fixed = TRUE) &&
             refuse634(r$absente, MOTIF_ABSENTE634) && refuse634(r$absente_saisi, MOTIF_ABSENTE634) &&
             grepl(MOTIF_ABSENTE634, r$absente$validation$erreurs[1], fixed = TRUE) &&
             all(vapply(r[c("na", "oui", "deux")], refuse634, logical(1),
                        motif = "Declaration non recevable (activite_perequation = ")))
}

## --- usp_parametre_standard() appelee directement --------------------------
verifier("#634 usp_parametre_standard() appelee directement, XIV-1, trois methodes : TRUE ou absente -> erreur (sigma saisi compris) ; FALSE -> sigma de l'annexe XIV (0,05 primes, 0,057 reserve), activite_perequation FALSE, perequation_requise TRUE et sigma_acte NA (#670) rendus en fin de liste",
         all(vapply(methodes634, function(m) {
           p <- function(...) usp_parametre_standard(m, 1, "XIV", nature634(m),
                                                     date_reference = DATE_REFERENCE_TESTS, ...)
           f <- p(activite_perequation = FALSE)
           attendu <- if (m == "premium") ANNEXE_XIV$sigma_prime_brut[1] else ANNEXE_XIV$sigma_reserve[1]
           leve_erreur(p()) && leve_erreur(p(activite_perequation = TRUE)) &&
             leve_erreur(p(activite_perequation = TRUE, sigma_standard = 0.027)) &&
             leve_erreur(p(sigma_standard = 0.05)) &&
             identical(f$sigma_standard, attendu) && identical(f$sigma_reglementaire, attendu) &&
             identical(tail(names(f), 3L), c("activite_perequation", "perequation_requise", "sigma_acte")) &&
             identical(f$sigma_acte, NA_real_) &&
             identical(f$activite_perequation, FALSE) && identical(f$perequation_requise, TRUE)
         }, logical(1))) &&
           identical(usp_parametre_standard("premium", 2, "XIV", "brutes",
                                            date_reference = DATE_REFERENCE_TESTS,
                                            activite_perequation = TRUE)$sigma_standard,
                     ANNEXE_XIV$sigma_prime_brut[2]))

## --- Identites (critere 3) -------------------------------------------------
for (m in methodes634) for (lieu in list(c("II", "1"), c("XIV", "2"))) {
  a <- lieu[1]; s <- as.integer(lieu[2])
  sans_decl <- appel634(m, s, a, date_reference = DATE_REFERENCE_TESTS)
  avec_vrai <- appel634(m, s, a, date_reference = DATE_REFERENCE_TESTS, activite_perequation = TRUE)
  avec_faux <- appel634(m, s, a, date_reference = DATE_REFERENCE_TESTS, activite_perequation = FALSE)
  verifier(sprintf("#634 run_engine(%s), %s-%d : activite_perequation = TRUE ou FALSE -> resultat identical() a l'appel sans declaration, hors metadata$activite_perequation et champs d'execution ; valeur consignee (NA, TRUE, FALSE)",
                   m, a, s),
           isTRUE(sans_decl$ok) && isTRUE(avec_vrai$ok) && isTRUE(avec_faux$ok) &&
             identical(sans_decl$metadata$activite_perequation, NA) &&
             identical(avec_vrai$metadata$activite_perequation, TRUE) &&
             identical(avec_faux$metadata$activite_perequation, FALSE) &&
             identical(sans634(avec_vrai, "activite_perequation"),
                       sans634(sans_decl, "activite_perequation")) &&
             identical(sans634(avec_faux, "activite_perequation"),
                       sans634(sans_decl, "activite_perequation")))
}
# XIV-1 declaree non soumise : sigma standard de l'annexe XIV, sigma_USP
# identical() au melange de la meme valeur saisie sans segment (bareme court
# dans les deux cas, annexe XVII, section G(2)).
x1_faux634 <- lapply(stats::setNames(methodes634, methodes634), function(m)
  appel634(m, 1, "XIV", date_reference = DATE_REFERENCE_TESTS, activite_perequation = FALSE))
verifier("#634 run_engine(), XIV-1, activite_perequation = FALSE, trois methodes : ok, sigma standard de l'annexe XIV, metadata$activite_perequation FALSE place apres cdd_qualifiante ; sigma_USP identical() a celui du meme sigma saisi sans segment",
         all(vapply(methodes634, function(m) {
           r <- x1_faux634[[m]]
           attendu <- if (m == "premium") ANNEXE_XIV$sigma_prime_brut[1] else ANNEXE_XIV$sigma_reserve[1]
           libre <- appel634(m, NULL, "XIV", date_reference = DATE_REFERENCE_TESTS,
                             sigma_standard = attendu)
           n <- names(r$metadata)
           isTRUE(r$ok) && identical(r$metadata$activite_perequation, FALSE) &&
             identical(r$parametre_final$sigma_standard, attendu) &&
             identical(match("activite_perequation", n), match("cdd_qualifiante", n) + 1L) &&
             identical(n[match("activite_perequation", n) + 1L], "horodatage") &&
             isTRUE(libre$ok) &&
             identical(r$parametre_final$sigma_usp, libre$parametre_final$sigma_usp)
         }, logical(1))))

## --- Trace (critere 4) -----------------------------------------------------
verifier("#634 trace : objet sans metadata$activite_perequation, ou a champ de forme invalide (\"oui\", 0, c(TRUE, FALSE)), ou XIV-1 altere a TRUE ou NA : erreur d'engine_parametre_standard() et d'engine_derogations() ; objet intact : aucune erreur",
         all(vapply(x1_faux634, function(base) {
           alteres <- list(local({ r <- base; r$metadata$activite_perequation <- NULL; r }),
                           local({ r <- base; r$metadata$activite_perequation <- "oui"; r }),
                           local({ r <- base; r$metadata$activite_perequation <- 0; r }),
                           local({ r <- base; r$metadata$activite_perequation <- c(TRUE, FALSE); r }),
                           local({ r <- base; r$metadata$activite_perequation <- TRUE; r }),
                           local({ r <- base; r$metadata$activite_perequation <- NA; r }))
           !leve_erreur(engine_parametre_standard(base)) && !leve_erreur(engine_derogations(base)) &&
             all(vapply(alteres, function(r) leve_erreur(engine_parametre_standard(r)) &&
                          leve_erreur(engine_derogations(r)), logical(1)))
         }, logical(1))))
# Hors de XIV-1, la declaration n'est pas exigee : un champ absent relu comme
# "non declaree" ne leverait aucune erreur. Le refus d'un objet sans le champ
# n'est donc observable que la ; le message cite le champ et l'appelant.
hors634 <- c(lapply(stats::setNames(methodes634, paste0("II-1 ", methodes634)), function(m)
               appel634(m, 1, "II", date_reference = DATE_REFERENCE_TESTS)),
             list("XIV-2 reserve1 TRUE" = appel634("reserve1", 2, "XIV",
                                                   date_reference = DATE_REFERENCE_TESTS,
                                                   activite_perequation = TRUE)))
verifier("#634 trace : II-1 (trois methodes, non declaree) et XIV-2 (TRUE) sans metadata$activite_perequation : erreur \"<appelant> : metadata$activite_perequation absent : objet produit par une version anterieure ...\" (message complet, #671) d'engine_parametre_standard() et d'engine_derogations() ; objets intacts : aucune erreur",
         all(vapply(hors634, function(base) {
           sans <- base; sans$metadata$activite_perequation <- NULL
           message_de <- function(e) if (inherits(e, "error")) conditionMessage(e) else NA_character_
           isTRUE(base$ok) && "activite_perequation" %in% names(base$metadata) &&
             !leve_erreur(engine_parametre_standard(base)) && !leve_erreur(engine_derogations(base)) &&
             identical(message_de(essai634(engine_parametre_standard(sans))),
                       paste("engine_parametre_standard() : metadata$activite_perequation absent : objet produit",
                             "par une version anterieure de l'outil, sans ce champ. Relancer le",
                             "calcul avec run_engine().")) &&
             identical(message_de(essai634(engine_derogations(sans))),
                       paste("engine_derogations() : metadata$activite_perequation absent : objet produit",
                             "par une version anterieure de l'outil, sans ce champ. Relancer le",
                             "calcul avec run_engine()."))
         }, logical(1))))
verifier("#634 engine_parametre_standard() : ligne \"Activite soumise a un systeme de perequation (art. 149)\" apres celle de la CDD ; premiere ligne et trois dernieres inchangees ; XIV-1 FALSE : exigee pour ce segment ; II-1 non declaree, XIV-2 TRUE : sans effet hors du segment 1 de l'annexe XIV ; sans segment : aucun segment designe",
         {
           lib <- "Activite soumise a un systeme de perequation (art. 149)"
           cdd <- "Couverture pour developpements defavorables qualifiante (declaration)"
           lire <- function(r) engine_parametre_standard(r)
           dp <- lire(x1_faux634$premium); dr <- lire(x1_faux634$reserve2)
           d2 <- lire(appel634("premium", 1, "II", date_reference = DATE_REFERENCE_TESTS))
           d3 <- lire(appel634("reserve1", 2, "XIV", date_reference = DATE_REFERENCE_TESTS,
                               activite_perequation = TRUE))
           d4 <- lire(appel634("premium", NULL, "XIV", date_reference = DATE_REFERENCE_TESTS,
                               sigma_standard = 0.05, activite_perequation = FALSE))
           txt <- function(d) d$texte[d$grandeur == lib]
           place <- function(d) identical(match(lib, d$grandeur), match(cdd, d$grandeur) + 1L) &&
             is.na(d$valeur[d$grandeur == lib]) &&
             identical(tail(d$grandeur, 3), c("Bareme et facteur c applicables (annexe XVII, section G)",
                                              "Bareme et facteur c retenus", "Origine du bareme retenu"))
           all(vapply(list(dp, dr, d2, d3, d4), place, logical(1))) &&
             identical(dp$grandeur[1], "Nature declaree des donnees") &&
             identical(dr$grandeur[1], "Nature des donnees (exigence de la methode)") &&
             identical(txt(dp), "declaree non soumise ; exigee pour ce segment : sigma de l'annexe XIV") &&
             identical(txt(dr), "declaree non soumise ; exigee pour ce segment : sigma de l'annexe XIV") &&
             identical(txt(d2), "non declaree ; sans effet hors du segment 1 de l'annexe XIV") &&
             identical(txt(d3), "declaree soumise ; sans effet hors du segment 1 de l'annexe XIV") &&
             identical(txt(d4), "declaree non soumise ; sans effet : aucun segment designe")
         })

###############################################################################
#  Issue #670, ADR 0024 : activite entierement soumise, activite soumise en
#  partie. Quatre variantes : primes brutes, primes nettes, reserve no 1 et
#  no 2, aux deux dates (une par texte applicable). Les attendus des ecarts
#  types de l'acte (0,027 et 0,05) sont ecrits ici, non lus dans la table.
###############################################################################
VARIANTES670 <- list(
  "primes brutes" = list(methode = "premium", nature = "brutes", acte = 0.027, annexe = 0.05),
  "primes nettes" = list(methode = "premium", nature = "nettes", acte = 0.027, annexe = 0.05),
  "reserve no 1" = list(methode = "reserve1", nature = NULL, acte = 0.05, annexe = 0.057),
  "reserve no 2" = list(methode = "reserve2", nature = NULL, acte = 0.05, annexe = 0.057))
DATES670 <- c("2019/981" = DATE_REFERENCE_TESTS, "2026/269" = DATE269_634)
# Appel de run_engine() du moteur m sur une variante ; declaration NULL : non
# transmise. cdd_qualifiante = FALSE la ou le texte 2026/269 l'exige.
appel670 <- function(v, declaration, date = DATE_REFERENCE_TESTS, segment = 1, annexe = "XIV",
                     m = run_engine, ...) {
  a <- c(if (v$methode == "reserve2") list(triangle = .tri634) else
           list(xt = .ln634$xt, yt = .ln634$yt),
         list(methode = v$methode, segment = segment, annexe = annexe, B = B634,
              date_reference = date, nature_donnees = v$nature,
              activite_perequation = declaration),
         if (date == DATE269_634 && v$methode != "premium") list(cdd_qualifiante = FALSE))
  plus <- list(...)
  a[names(plus)] <- plus
  do.call(m, a)
}
abouti670 <- function(r) {
  s <- r$parametre_final$sigma_usp
  !inherits(r, "error") && isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
DEBUT_AVERT670 <- "Activite declaree entierement soumise a un systeme de perequation"
n_avert670 <- function(r) sum(startsWith(as.character(r$validation$avertissements), DEBUT_AVERT670))

r670 <- lapply(DATES670, function(d) lapply(VARIANTES670, function(v) list(
  entier = appel670(v, "entierement", d),
  faux = appel670(v, FALSE, d),
  entier_saisi = appel670(v, "entierement", d, sigma_standard = v$acte),
  faux_saisi = appel670(v, FALSE, d, sigma_standard = v$acte))))
# Parcours des huit couples (date, variante) ; f(resultats, variante, date).
parcours670 <- function(f) {
  k <- 0L; ok <- TRUE
  for (d in names(DATES670)) for (n in names(VARIANTES670)) {
    ok <- ok && isTRUE(f(r670[[d]][[n]], VARIANTES670[[n]], d)); k <- k + 1L
  }
  ok && k == 8L
}

## --- .engine_etat_perequation() (point 4 de l'ADR) ---------------------------
verifier("#670 .engine_etat_perequation() : cinq etats, argument (NULL : non declaree ; NA irrecevable) et champ relu (NA logique : non declaree ; NULL irrecevable) ; toute autre valeur NA_character_, vingt et une formes",
         {
           e <- .engine_etat_perequation
           v <- list(FALSE, TRUE, "entierement", "en_partie")
           n <- c("non_soumise", "soumise_sans_precision", "entierement", "en_partie")
           identical(vapply(v, e, ""), n) && identical(vapply(v, e, "", relu = TRUE), n) &&
             identical(e(NULL), "non_declaree") && identical(e(NA), NA_character_) &&
             identical(e(NA, relu = TRUE), "non_declaree") &&
             identical(e(NULL, relu = TRUE), NA_character_) &&
             identical(e(NA_character_, relu = TRUE), NA_character_) &&
             length(decl_refusees634) == 21L &&
             all(is.na(vapply(decl_refusees634, e, ""))) &&
             all(is.na(vapply(decl_refusees634[-1L], e, "", relu = TRUE)))
         })
verifier("#670 constantes : les trois etats definis sous les noms rendus par .engine_etat_perequation() ; libelle : activite de l'entreprise dans le segment, reassurance proportionnelle, provisions anciennes, date de reference (m-41, m-42), sans valeur de l'interface de programmation (S-4) ; exigences de donnees reprises mot pour mot dans l'avertissement",
         identical(sort(names(DEFINITIONS_ETATS_PEREQUATION)),
                   sort(vapply(list(FALSE, "entierement", "en_partie"), .engine_etat_perequation, ""))) &&
           all(vapply(c("activite de l'entreprise dans le segment 1 de l'annexe XIV",
                        "assurance frais medicaux et reassurance proportionnelle y afferente",
                        "provisions des contrats anciens comprises", "a la date de reference du calcul",
                        "reglement d'execution (UE) 2015/2013", "Zorgverzekeringswet"),
                      grepl, logical(1), x = LIBELLE_ACTIVITE_PEREQUATION, fixed = TRUE)) &&
           !any(grepl("FALSE|TRUE|\"|en_partie", c(LIBELLE_ACTIVITE_PEREQUATION,
                                                   DEFINITIONS_ETATS_PEREQUATION,
                                                   EXIGENCES_DONNEES_PEREQUATION))) &&
           grepl("annees retenues dans le calcul", EXIGENCES_DONNEES_PEREQUATION, fixed = TRUE) &&
           grepl("flux de ce systeme traites comme dans la mesure de volume",
                 EXIGENCES_DONNEES_PEREQUATION, fixed = TRUE) &&
           endsWith(FORMAT_AVERTISSEMENT_PEREQUATION, EXIGENCES_DONNEES_PEREQUATION))

## --- Enumeration : 640 cas (critere 8) ---------------------------------------
verifier("#670 engine_valider_declarations() et usp_parametre_standard(), 4 variantes x 16 segments x 2 textes x 5 etats : 640 cas ; seul XIV-1 est affecte ; sigma_acte et avertissement pour \"entierement\" en XIV-1 seulement ; ailleurs, tout champ hors activite_perequation identical() a la non-declaration",
         {
           etats <- list(NULL, FALSE, TRUE, "entierement", "en_partie")
           n <- 0L; ok <- TRUE; refuses <- character(0); actes <- 0L
           for (v in VARIANTES670) for (i in seq_len(nrow(SEGMENTS))) for (d in DATES670) {
             a <- list(v$methode, SEGMENTS$segment[i], SEGMENTS$annexe[i], nature_donnees = v$nature,
                       date_reference = d, reassurance_np = FALSE, cdd_qualifiante = FALSE)
             base <- do.call(engine_valider_declarations, a)
             p0 <- if (base$ok) do.call(usp_parametre_standard, a)
             for (k in seq_along(etats)) {
               n <- n + 1L
               ak <- c(a, list(activite_perequation = etats[[k]]))
               x <- do.call(engine_valider_declarations, ak)
               attendu <- if (is.null(etats[[k]])) NA else etats[[k]]
               ok <- ok && identical(x$activite_perequation, attendu)
               if (SEGMENTS$cle[i] == "XIV-1") {
                 acte <- identical(etats[[k]], "entierement")
                 ok <- ok && identical(x$ok, k %in% c(2L, 4L)) &&
                   identical(x$sigma_acte, if (acte) v$acte else NA_real_) &&
                   length(x$avertissements) == as.integer(acte)
                 if (acte) actes <- actes + 1L
                 if (!x$ok) refuses <- c(refuses, paste(k))
               } else {
                 h <- setdiff(names(x), "activite_perequation")
                 p <- do.call(usp_parametre_standard, ak)
                 hp <- setdiff(names(p), "activite_perequation")
                 ok <- ok && isTRUE(x$ok) && identical(x[h], base[h]) && is.na(x$sigma_acte) &&
                   !length(x$avertissements) && length(hp) > 15L && identical(p[hp], p0[hp])
               }
             }
           }
           ok && n == 640L && actes == 8L && identical(as.integer(table(refuses)), rep(8L, 3L))
         })

## --- Valeurs (criteres 1, 3, 4, 5, 15) ---------------------------------------
# Jugement partage avec les cas negatifs : r, resultat "entierement" ; f,
# resultat FALSE de la meme variante. sigma_USP refait a la main depuis le
# terme estime : lognormal, sigma(delta, gamma) x racine((T+1)/(T-1)) ;
# Merz-Wuthrich, racine(MSEP) / reserve.
juger670 <- function(r, f, v) {
  if (!abouti670(r) || !abouti670(f)) return("pas de sigma_USP")
  p <- r$parametre_final
  est <- if (v$methode == "reserve2") sqrt(r$msep$msep) / r$ajustement$reserve else
    r$ajustement$sigma * sqrt(9 / 7)
  if (!is.numeric(est) || length(est) != 1L || !is.finite(est)) return("terme estime illisible")
  c(if (!identical(p$sigma_standard, v$acte)) "sigma standard",
    if (!identical(f$parametre_final$sigma_standard, v$annexe)) "sigma standard de l'annexe",
    if (!identical(p$credibilite, 0.81) || !identical(r$metadata$bareme, "court")) "credibilite",
    if (abs(p$sigma_usp - (0.81 * est + 0.19 * v$acte)) > 1e-12) "formule",
    if (abs((p$sigma_usp - f$parametre_final$sigma_usp) - 0.19 * (v$acte - v$annexe)) > 1e-12)
      "ecart")
}
verifier("#670 run_engine(), XIV-1 \"entierement\", quatre variantes x deux textes : sigma standard identical() a 0,027 (primes, brutes et nettes) et 0,05 (reserves), c = 0,81 (bareme court), sigma_USP = c x terme estime + (1 - c) x ecart type de l'acte",
         parcours670(function(r, v, d) !length(juger670(r$entier, r$faux, v))))
SIGMA_USP670 <- list("primes brutes" = c(0.1018528021, 0.1062228021),
                     "primes nettes" = c(0.1018528021, 0.1062228021),
                     "reserve no 1" = c(0.1062228021, 0.1075528021),
                     "reserve no 2" = c(0.0271778536, 0.0285078536))
verifier("#670 sigma_USP, \"entierement\" et FALSE, T = 8, deux textes : valeurs de l'ADR 0024 a 1e-8 pres",
         all(vapply(names(DATES670), function(d) all(vapply(names(VARIANTES670), function(n) {
           s <- c(r670[[d]][[n]]$entier$parametre_final$sigma_usp,
                  r670[[d]][[n]]$faux$parametre_final$sigma_usp)
           length(s) == 2L && all(is.finite(s)) && all(abs(s - SIGMA_USP670[[n]]) < 1e-8)
         }, logical(1))), logical(1))))
verifier("#670 (m-40) ecarts de sigma_USP a T = 8, valeur de l'acte contre annexe XIV : -0,00437 en primes, -0,00133 en reserve no 1 et no 2, a 1e-12 pres, deux textes",
         parcours670(function(r, v, d) {
           e <- r$entier$parametre_final$sigma_usp - r$faux$parametre_final$sigma_usp
           length(e) == 1L && is.finite(e) &&
             abs(e - if (v$methode == "premium") -0.00437 else -0.00133) < 1e-12
         }))
verifier("#670 usp_parametre_standard() \"entierement\" : sigma_annexe reste celui de l'annexe XIV (0,05 ; 0,057), sigma_acte et sigma_reglementaire celui de l'acte, parametre remplace complete (paragraphe 3 en primes, 4 en reserve), reassurance_np sans effet (facteur 1)",
         all(vapply(VARIANTES670, function(v) all(vapply(DATES670, function(d) {
           p <- function(np) usp_parametre_standard(v$methode, 1, "XIV", v$nature, date_reference = d,
                                                    reassurance_np = np, cdd_qualifiante = FALSE,
                                                    activite_perequation = "entierement")
           x <- p(NULL); y <- p(TRUE)
           identical(x$sigma_annexe, v$annexe) && identical(x$sigma_acte, v$acte) &&
             identical(x$sigma_reglementaire, v$acte) && identical(x$sigma_standard, v$acte) &&
             identical(y$sigma_standard, v$acte) &&
             identical(x$facteur_np, if (identical(v$nature, "nettes")) 1 else NA_real_) &&
             endsWith(x$parametre_remplace, sprintf(
               ", valeur standard remplacee par celle de l'acte d'execution (art. 149, paragraphe %s)",
               if (v$methode == "premium") "3" else "4"))
         }, logical(1))), logical(1))))

## --- Equivalence avec sigma saisi a la valeur de l'acte (critere 19) --------
# L'avertissement ajoute est le dernier de validation$avertissements.
sans_avert670 <- function(r) {
  k <- startsWith(as.character(r$validation$avertissements), DEBUT_AVERT670)
  r$validation$avertissements <- r$validation$avertissements[!k]
  sans634(r, c("activite_perequation", "sigma_standard_saisi"))
}
verifier("#670 \"entierement\" = FALSE avec sigma saisi a la valeur de l'acte : objets identical(), hors activite_perequation, sigma_standard_saisi, champs d'execution et avertissement ajoute (dernier de la liste), quatre variantes x deux textes",
         parcours670(function(r, v, d) {
           abouti670(r$entier) && abouti670(r$faux_saisi) && n_avert670(r$entier) == 1L &&
             startsWith(tail(r$entier$validation$avertissements, 1L), DEBUT_AVERT670) &&
             length(unlist(sans_avert670(r$entier))) > 1000L &&
             identical(sans_avert670(r$entier), sans634(r$faux_saisi, c("activite_perequation",
                                                                        "sigma_standard_saisi"))) &&
             identical(r$entier$metadata$sigma_standard_saisi, FALSE) &&
             identical(r$faux_saisi$metadata$sigma_standard_saisi, TRUE)
         }))

## --- Table reellement lue, cas negatifs (criteres 2 et 22) ------------------
# Moteur recharge dans un environnement propre ; la substitution se pose dans
# environment(run_engine) (ADR 0016).
moteur670 <- function(...) {
  e <- new.env(parent = globalenv())
  charger_moteur(file.path(.racine634, "R", "engine.R"), dans = e)
  s <- list(...)
  for (n in names(s)) assign(n, s[[n]], envir = environment(e$run_engine))
  e$run_engine
}
table670 <- function(primes, reserve) {
  t <- SYSTEMES_PEREQUATION; t$sigma_primes <- primes; t$sigma_reserve <- reserve; t
}
verifier("#670 table reellement lue : sigma_primes porte de 0,027 a 0,030 dans environment(run_engine) -> sigma_USP des primes augmente de 0,19 x 0,003, reserve no 1 inchangee ; meme moteur recharge sans substitution : aucun ecart",
         {
           m <- moteur670(SYSTEMES_PEREQUATION = table670(0.03, 0.05)); m0 <- moteur670()
           d <- "2019/981"
           u <- function(n, f) appel670(VARIANTES670[[n]], "entierement", m = f)$parametre_final$sigma_usp -
             r670[[d]][[n]]$entier$parametre_final$sigma_usp
           e <- c(u("primes brutes", m), u("primes nettes", m), u("reserve no 1", m),
                  u("primes brutes", m0))
           length(e) == 4L && all(is.finite(e)) && all(abs(e[1:2] - 0.19 * 0.003) < 1e-12) &&
             identical(e[3:4], c(0, 0))
         })
verifier("#670 cas negatifs du jugement des valeurs : 0,027 et 0,05 permutes dans la table, colonnes confondues (0,05 partout), resultat FALSE pris pour \"entierement\", sigma_USP decale de 1e-9, resultat NULL : tous detectes ; reserve jugee par sigma standard, non par sa seule valeur",
         {
           f <- r670[["2019/981"]]
           permute <- moteur670(SYSTEMES_PEREQUATION = table670(0.05, 0.027))
           confondu <- moteur670(SYSTEMES_PEREQUATION = table670(0.05, 0.05))
           j <- function(n, r) juger670(r, f[[n]]$faux, VARIANTES670[[n]])
           decale <- f[["primes brutes"]]$entier
           decale$parametre_final$sigma_usp <- decale$parametre_final$sigma_usp + 1e-9
           detecte <- c(
             vapply(names(VARIANTES670), function(n)
               all(c("sigma standard", "ecart", "formule") %in%
                     j(n, appel670(VARIANTES670[[n]], "entierement", m = permute))), logical(1)),
             "sigma standard" %in% j("primes brutes", appel670(VARIANTES670[[1L]], "entierement",
                                                               m = confondu)),
             vapply(names(VARIANTES670), function(n) "sigma standard" %in% j(n, f[[n]]$faux),
                    logical(1)),
             identical(j("primes brutes", decale), c("formule", "ecart")),
             identical(j("primes brutes", NULL), "pas de sigma_USP"))
           # Piege : reserve no 1 "entierement" et primes FALSE ont le meme sigma_USP.
           meme <- abs(f[["reserve no 1"]]$entier$parametre_final$sigma_usp -
                         f[["primes brutes"]]$faux$parametre_final$sigma_usp) < 1e-12
           length(detecte) == 11L && all(detecte) && meme
         })

## --- Refus (criteres 6 et 10) ------------------------------------------------
MOTIF_PARTIE670 <- "(activite_perequation = \"en_partie\")"
for (n in names(VARIANTES670)) {
  v <- VARIANTES670[[n]]
  verifier(sprintf("#670 run_engine(%s), XIV-1 : \"en_partie\", TRUE et absence -> ok = FALSE, aucun sigma_USP, un seul motif, deux textes, sigma standard saisi ou non ; \"en_partie\" : moyenne ponderee, art. 149, choix de perimetre ; aucun avertissement de declaration",
                   n),
           {
             k <- 0L; ok <- TRUE
             for (d in DATES670) for (sig in list(NULL, v$acte))
               for (cas in list(list("en_partie", MOTIF_PARTIE670), list(TRUE, MOTIF_TRUE634),
                                list(NULL, MOTIF_ABSENTE634))) {
                 r <- essai634(appel670(v, cas[[1L]], d, sigma_standard = sig))
                 k <- k + 1L
                 ok <- ok && refuse634(r, cas[[2L]]) && length(r$validation$erreurs) == 1L &&
                   n_avert670(r) == 0L &&
                   (!identical(cas[[1L]], "en_partie") ||
                      startsWith(r$validation$erreurs, paste(
                        "Activite declaree soumise en partie seulement a un systeme de perequation",
                        "(activite_perequation = \"en_partie\") : pour le segment 1 de l'annexe XIV, le",
                        "parametre standard est alors la moyenne, ponderee")) &&
                      all(vapply(c("moyenne, ponderee par les mesures de volume",
                                   "art. 149, paragraphes 3 et 4, second alinea",
                                   "choix de perimetre de l'outil", "sigma standard saisi compris",
                                   "l'autorite de controle peut les exiger (art. 110 de la directive 2009/138/CE)."),
                                 grepl, logical(1), x = r$validation$erreurs, fixed = TRUE))) &&
                   !grepl("hors du domaine", r$validation$erreurs, fixed = TRUE)
               }
             ok && k == 12L
           })
}
verifier("#670 texte 2026/269, reserves no 1 et no 2, activite entierement soumise : cdd_qualifiante = TRUE refusee, absente refusee, FALSE acceptee",
         all(vapply(VARIANTES670[3:4], function(v) {
           u <- function(cdd) appel670(v, "entierement", DATE269_634, cdd_qualifiante = cdd)
           refuse634(u(TRUE), "(cdd_qualifiante = TRUE)") && refuse634(u(NULL), "(cdd_qualifiante absente)") &&
             abouti670(u(FALSE))
         }, logical(1))))

## --- Avertissement (critere 18) ----------------------------------------------
AVERT670 <- function(acte, annexe) paste0(
  "Activite declaree entierement soumise a un systeme de perequation : le parametre standard ",
  "reglementaire est l'ecart type de l'acte d'execution (", acte, "), non celui de l'annexe XIV (",
  annexe, ") (lecture retenue par l'outil) ; la ligne \"Effet de la declaration sur sigma_USP\" du ",
  "tableau \"Parametre standard remplace\" en indique l'effet. L'outil ne peut pas verifier cette ",
  "declaration : faite a tort, elle abaisse sigma_USP lorsque le parametre standard reglementaire ",
  "est retenu dans le melange et que le facteur de credibilite c est inferieur a 100 %. Exigences ",
  "retenues par l'outil, a la charge de l'entreprise : annees retenues dans le calcul relevant ",
  "toutes de ce regime, montants apres effets du systeme de perequation, flux de ce systeme ",
  "traites comme dans la mesure de volume a laquelle sigma_USP est applique.")
verifier("#670 avertissement, texte de l'ADR 0024 mot pour mot, dernier de validation$avertissements, une fois, sigma standard saisi ou non, quatre variantes x deux textes ; la ligne et le tableau qu'il nomme existent",
         parcours670(function(r, v, d) {
           t <- if (v$methode == "premium") AVERT670("0.027", "0.05") else AVERT670("0.05", "0.057")
           all(vapply(r[c("entier", "entier_saisi")], function(x)
             n_avert670(x) == 1L && identical(tail(x$validation$avertissements, 1L), t) &&
               "Effet de la declaration sur sigma_USP" %in% engine_parametre_standard(x)$grandeur,
             logical(1)))
         }) && any(grepl("\"Parametre standard remplace",
                         readLines(file.path(.racine634, "app.R"), warn = FALSE), fixed = TRUE)))
verifier("#670 FALSE en XIV-1 : validation sans avertissement de declaration, identical() a celle de \"entierement\" une fois l'avertissement retire (sigma saisi ou non)",
         parcours670(function(r, v, d) {
           sans <- function(x) { a <- x$validation; a$avertissements <- a$avertissements[
             !startsWith(a$avertissements, DEBUT_AVERT670)]; a }
           n_avert670(r$faux) == 0L && n_avert670(r$faux_saisi) == 0L &&
             length(r$faux$validation) > 3L && identical(sans(r$entier), r$faux$validation) &&
             identical(sans(r$entier_saisi), r$faux_saisi$validation)
         }))
verifier("#670 avertissement : valeurs inserees 0.027, 0.05 et 0.057 sous options(digits = 1 ou 15), scipen = -10 et OutDec = \",\" ; options restituees",
         {
           avant <- options()[c("digits", "scipen", "OutDec")]
           lire <- function(m) engine_valider_declarations(
             m, 1, "XIV", if (m == "premium") "brutes", DATE_REFERENCE_TESTS,
             activite_perequation = "entierement")$avertissements
           jeux <- list(list(digits = 1), list(digits = 15), list(scipen = -10), list(OutDec = ","))
           ok <- vapply(jeux, function(o) {
             old <- options(o); on.exit(options(old))
             # Temoin : l'option est bien lue par format() (digits = 15 : sans effet sur ces valeurs).
             temoin <- identical(o, list(digits = 15)) || !identical(format(0.027), "0.027")
             temoin && identical(lire("premium"), AVERT670("0.027", "0.05")) &&
               identical(lire("reserve1"), AVERT670("0.05", "0.057")) &&
               identical(lire("reserve2"), AVERT670("0.05", "0.057"))
           }, logical(1))
           length(ok) == 4L && all(ok) && identical(options()[c("digits", "scipen", "OutDec")], avant)
         })
verifier("#670 nature des donnees non declaree (primes) : le motif dit que l'ecart type de l'acte remplace le sigma brut de l'annexe pour une activite entierement soumise",
         {
           r <- appel670(VARIANTES670[[1L]], "entierement", nature_donnees = NULL)
           identical(r$ok, FALSE) && length(r$validation$erreurs) == 1L && n_avert670(r) == 0L &&
             endsWith(r$validation$erreurs, paste(
               "; pour une activite declaree entierement soumise a un systeme de perequation,",
               "l'ecart type de l'acte d'execution remplace le sigma brut de l'annexe ; aucune",
               "valeur par defaut."))
         })
# Resultats ok = FALSE d'une activite declaree "entierement" : l'avertissement
# renvoie a un tableau qu'ils n'ont pas. Le temoin "abouti" porte
# l'avertissement ; substitutions dans un moteur recharge (ADR 0016).
refus670 <- local({
  p <- VARIANTES670[["primes brutes"]]; r1 <- VARIANTES670[["reserve no 1"]]
  r2 <- VARIANTES670[["reserve no 2"]]
  tardif <- function(...) stop("defaut simule")
  yt_neg <- .ln634$yt; yt_neg[3L] <- -1
  tri_neg <- .tri634; tri_neg[2L, 1L] <- -1
  # Reserve chain-ladder totale negative : cumuls decroissants d'environ 5 % par an.
  tri_desc <- .tri634[, 1L] * outer(1 + 0.002 * (seq_len(nrow(.tri634)) %% 3),
                                    0.95^(seq_len(ncol(.tri634)) - 1L)) +
    0.001 * row(.tri634) * col(.tri634)
  tri_desc[is.na(.tri634)] <- NA
  e <- "entierement"
  list(
    donnees = list(r = appel670(p, e, yt = yt_neg), intercepte = FALSE),
    ajustement = list(r = appel670(p, e, yt = 0.7 * .ln634$xt), intercepte = FALSE),
    triangle = list(r = appel670(r2, e, triangle = tri_neg), intercepte = FALSE),
    msep = list(r = appel670(r2, e, triangle = tri_desc), intercepte = FALSE),
    declaration = list(r = appel670(r1, e, date_reference = NULL), intercepte = FALSE),
    defaut_primes = list(r = appel670(p, e, m = moteur670(usp_tests = tardif)), intercepte = TRUE),
    defaut_tardif = list(r = appel670(r1, e, m = moteur670(engine_plots_data = tardif)), intercepte = TRUE),
    defaut_mw = list(r = appel670(r2, e, m = moteur670(mw_tests = tardif)), intercepte = TRUE),
    defaut_mw_tardif = list(r = appel670(r2, e, m = moteur670(mw_plots_data = tardif)), intercepte = TRUE))
})
verifier("#670 avertissement absent de tout resultat ok = FALSE : donnees refusees, ajustement refuse (usp_valider_ajustement(), mw_valider_ajustement()), triangle refuse, date absente, defaut de calcul intercepte avant et pendant l'assemblage, deux branches ; temoins aboutis : present",
         length(refus670) == 9L && all(vapply(refus670, function(x)
           identical(x$r$ok, FALSE) && length(x$r$validation$erreurs) >= 1L &&
             identical(!is.null(x$r$validation$erreur_r), x$intercepte) &&
             n_avert670(x$r) == 0L, logical(1))) &&
           any(grepl("maximum de vraisemblance", refus670$ajustement$r$validation$erreurs, ignore.case = TRUE)) &&
           any(grepl("eserve chain-ladder", refus670$msep$r$validation$erreurs)) &&
           parcours670(function(r, v, d) n_avert670(r$entier) == 1L))

## --- Trace (criteres 12, 13, 22, 23) -----------------------------------------
LIGNE_ACTE670 <- "Ecart type de l'acte d'execution"
LIGNE_EFFET670 <- "Effet de la declaration sur sigma_USP"
verifier("#670 engine_parametre_standard() \"entierement\" : lignes de l'annexe (0,05 ; 0,057, jamais 0,027) puis de l'acte (0,027 ; 0,05) a la suite, textes de l'ADR ; ligne d'effet (1 - c) x ecart apres l'origine du sigma retenu, avant les trois dernieres ; sigma saisi : effet NA, \"sans objet\" ; premiere ligne en place",
         parcours670(function(r, v, d) {
           prime <- v$methode == "premium"
           juger <- function(x, saisi) {
             t <- engine_parametre_standard(x); g <- t$grandeur
             i <- grep("^sigma .* de l'annexe XIV$", g); j <- match(LIGNE_EFFET670, g)
             k <- match("Couverture pour developpements defavorables qualifiante (declaration)", g)
             effet <- t$valeur[j]
             length(i) == 1L && identical(g[i + 1L], LIGNE_ACTE670) &&
               identical(t$valeur[i], v$annexe) && identical(t$valeur[i + 1L], v$acte) &&
               identical(t$texte[i], "remplace par l'ecart type de l'acte d'execution") &&
               identical(t$texte[i + 1L], sprintf(paste0(
                 "reglement d'execution (UE) 2015/2013, article 1er, point %s ; art. 149, paragraphes %s et 5"),
                 if (prime) "a)" else "b)", if (prime) "3" else "4")) &&
               identical(t$texte[g == "sigma standard reglementaire"], "ecart type de l'acte d'execution") &&
               identical(t$valeur[g == "sigma standard reglementaire"], v$acte) &&
               identical(t$texte[g == "Activite soumise a un systeme de perequation (art. 149)"],
                         paste("declaree entierement soumise ; exigee pour ce segment : ecart type de",
                               "l'acte d'execution (lecture retenue par l'outil)")) &&
               identical(j, match("Origine du sigma standard retenu", g) + 1L) &&
               identical(j, length(g) - 3L) &&
               grepl("^Nature ", g[1L]) && !anyDuplicated(g) &&
               (if (saisi) is.na(effet) && identical(t$texte[j], "sans objet : sigma standard saisi")
                else is.na(t$texte[j]) && abs(effet - (if (prime) -0.00437 else -0.00133)) < 1e-12) &&
               (d == "2019/981" || prime ||
                  identical(t$texte[k], paste("declaree absente ; exigee sous ce texte : facteur de",
                                              "100 %, ecart type de l'acte d'execution")))
           }
           juger(r$entier, FALSE) && juger(r$entier_saisi, TRUE) &&
             !any(c(LIGNE_ACTE670, LIGNE_EFFET670) %in% engine_parametre_standard(r$faux)$grandeur)
         }))
# T = 10 : c = 1. (1 - 1) x (0,027 - 0,05) vaut -0, que l'affichage ecrirait
# "-0,0000" ; 1 / x distingue -0 de 0.
.dh670 <- new.env(parent = globalenv())
sys.source(file.path(.racine634, "R", "display_helpers.R"), envir = .dh670)
verifier("#670 T = 10 (c = 1) : effet de la declaration nul sans signe, affiche \"0,0000\" et non \"-0,0000\" ; sigma_USP identical() a FALSE ; bareme long saisi a T = 8 : effet au facteur c retenu (0,59)",
         {
           x10 <- c(98.10, 101.30, .ln634$xt); y10 <- c(71.05, 66.40, .ln634$yt)
           u <- function(p, m, ...) appel670(m, p, xt = x10, yt = y10, ...)
           effet <- function(r) { t <- engine_parametre_standard(r); t$valeur[t$grandeur == LIGNE_EFFET670] }
           ok <- vapply(VARIANTES670[c(1L, 3L)], function(v) {
             a <- u("entierement", v); b <- u(FALSE, v); t <- .dh670$table_parametre_standard(a)
             abouti670(a) && identical(a$parametre_final$credibilite, 1) &&
               identical(a$parametre_final$sigma_usp, b$parametre_final$sigma_usp) &&
               length(effet(a)) == 1L && effet(a) == 0 && 1 / effet(a) > 0 &&
               identical(t$Valeur[t$Grandeur == LIGNE_EFFET670], "0,0000")
           }, logical(1))
           # Temoin du piege : sans "+ 0", le signe se voit.
           moins_zero <- (1 - 1) * (.027 - .05)
           long <- effet(appel670(VARIANTES670[[1L]], "entierement", bareme = "long"))
           all(ok) && identical(.dh670$fmt_nb(moins_zero, 4), "-0,0000") && 1 / moins_zero < 0 &&
             length(long) == 1L && abs(long - 0.41 * (0.027 - 0.05)) < 1e-12
         })
verifier("#670 engine_derogations() \"entierement\" : sans saisie, aucune ligne sigma_standard ; sigma saisi a la valeur de l'acte (0,027 primes, 0,05 reserve) -> conforme TRUE, toujours signale ; a la valeur de l'annexe (0,05 ; 0,057) -> conforme FALSE",
         all(vapply(VARIANTES670, function(v) {
           d <- function(s) {
             x <- engine_derogations(appel670(v, "entierement", sigma_standard = s))
             x[x$parametre == "sigma_standard", ]
           }
           a <- d(v$acte); b <- d(v$annexe); z <- d(NULL)
           nrow(z) == 0L && nrow(a) == 1L && identical(a$conforme, TRUE) && nrow(b) == 1L &&
             identical(b$conforme, FALSE) &&
             identical(b$valeur_reglementaire, format(v$acte, decimal.mark = "."))
         }, logical(1))))
verifier("#670 trace, XIV-1 : champ \"entierement\" altere en TRUE, NA, \"en_partie\", \"oui\", NA_character_, FALSE ou retire -> erreur d'engine_parametre_standard() et d'engine_derogations() ; objet intact accepte, rapport fige compris, avec avertissement et ligne d'effet",
         all(vapply(names(VARIANTES670), function(n) {
           base <- r670[["2019/981"]][[n]]$entier
           alterer <- function(x) { r <- base; r$metadata["activite_perequation"] <- list(x); r }
           alteres <- c(lapply(list(TRUE, NA, "en_partie", "oui", NA_character_, FALSE), alterer),
                        list(local({ r <- base; r$metadata$activite_perequation <- NULL; r })))
           f <- tempfile(fileext = ".html")
           .dh670$rapport_html(base, NULL, f, interactif = FALSE)
           h <- paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
           length(alteres) == 7L && !leve_erreur(engine_parametre_standard(base)) &&
             !leve_erreur(engine_derogations(base)) &&
             all(vapply(alteres, function(r) leve_erreur(engine_parametre_standard(r)) &&
                          leve_erreur(engine_derogations(r)), logical(1))) &&
             grepl(DEBUT_AVERT670, h, fixed = TRUE) && grepl(LIGNE_EFFET670, h, fixed = TRUE)
         }, logical(1))))
# Hors de la table (critere 23, S-2) : cinq etats, un segment de chaque annexe
# et un sigma standard saisi sans segment. Les textes des trois etats deja
# admis sont figes ici ; l'identite a la table d'avant #670 est mesuree par
# tests/tableau_perequation_entiere.R.
LIEUX670 <- list(
  "II-1" = list(v = 1L, segment = 1, annexe = "II", sigma = NULL,
                effet = "sans effet hors du segment 1 de l'annexe XIV"),
  "XIV-2" = list(v = 3L, segment = 2, annexe = "XIV", sigma = NULL,
                 effet = "sans effet hors du segment 1 de l'annexe XIV"),
  "sans segment" = list(v = 4L, segment = NULL, annexe = "XIV", sigma = 0.07,
                        effet = "sans effet : aucun segment designe"))
for (nl in names(LIEUX670)) {
  l <- LIEUX670[[nl]]
  verifier(sprintf("#670 hors de la table, %s : cinq etats -> calcul, trace, derogations et rapport fige aboutissent ; resultat et table identical() a la non-declaration, hors le champ et le texte de sa ligne ; aucun avertissement",
                   nl),
           {
             etats <- list(NULL, FALSE, TRUE, "entierement", "en_partie")
             libelles <- c("non declaree", "declaree non soumise", "declaree soumise",
                           "declaree entierement soumise", "declaree soumise en partie seulement")
             rs <- lapply(etats, function(p) appel670(VARIANTES670[[l$v]], p, segment = l$segment,
                                                      annexe = l$annexe, sigma_standard = l$sigma))
             ts <- lapply(rs, engine_parametre_standard)
             i <- which(ts[[1L]]$grandeur == "Activite soumise a un systeme de perequation (art. 149)")
             ok <- length(rs) == 5L && length(i) == 1L
             for (k in seq_along(rs)) {
               f <- tempfile(fileext = ".html")
               .dh670$rapport_html(rs[[k]], NULL, f, interactif = FALSE)
               t <- ts[[k]]; t$texte[i] <- ts[[1L]]$texte[i]
               ok <- ok && abouti670(rs[[k]]) && n_avert670(rs[[k]]) == 0L && file.size(f) > 10000 &&
                 identical(rs[[k]]$metadata$activite_perequation,
                           if (is.null(etats[[k]])) NA else etats[[k]]) &&
                 identical(ts[[k]]$texte[i], paste(libelles[k], ";", l$effet)) &&
                 nrow(t) > 10L && identical(t, ts[[1L]]) &&
                 identical(engine_derogations(rs[[k]]), engine_derogations(rs[[1L]])) &&
                 identical(sans634(rs[[k]], "activite_perequation"),
                           sans634(rs[[1L]], "activite_perequation"))
             }
             ok
           })
}
# Objet de la forme de ceux que rendait la version 4.0.0 (champ logique),
# produit par le moteur courant et relu d'un fichier. Ce test NE PROUVE PAS la
# compatibilite avec les objets de v4.0.0 : le clone de la CI n'atteint pas
# l'etiquette ; elle est mesuree par tests/tableau_perequation_entiere.R.
verifier("#670 objet de meme forme qu'un objet 4.0.0 (champ logique FALSE, NA ou TRUE), relu d'un .rds par le moteur courant : trace, derogations et rapport fige acceptes (ne prouve pas la compatibilite avec 4.0.0 : tests/tableau_perequation_entiere.R)",
         {
           objets <- list(r670[["2019/981"]][["reserve no 1"]]$faux,
                          appel634("premium", 1, "II", date_reference = DATE_REFERENCE_TESTS),
                          appel634("reserve1", 2, "XIV", date_reference = DATE_REFERENCE_TESTS,
                                   activite_perequation = TRUE))
           length(objets) == 3L && all(vapply(objets, function(o) {
             f <- tempfile(); h <- tempfile(fileext = ".html"); saveRDS(o, f); x <- readRDS(f)
             .dh670$rapport_html(x, NULL, h, interactif = FALSE)
             is.logical(x$metadata$activite_perequation) && file.size(h) > 10000 &&
               is.data.frame(engine_parametre_standard(x)) && is.data.frame(engine_derogations(x))
           }, logical(1)))
         })

## --- Textes (criteres 14 et 25) ----------------------------------------------
# Texte d'un fichier R sur une ligne : marques de commentaire, guillemets et
# virgules de coupure retires, blancs reduits, sans accents ni casse.
texte670 <- function(lignes) {
  t <- paste(sub("^[[:space:]]*#+", "", lignes), collapse = " ")
  t <- gsub("\"[[:space:],]*\"", " ", gsub("\\\\\"", "", t))
  # Echappements \uXXXX du code lu (#736) : decodes, espaces insecables
  # ramenees a une espace.
  m <- gregexpr("\\\\u[0-9a-fA-F]{4}", t)
  regmatches(t, m) <- lapply(regmatches(t, m), function(v)
    vapply(v, function(s) intToUtf8(strtoi(substring(s, 3L), 16L)), ""))
  t <- gsub("\u00a0|\u202f", " ", t)
  t <- chartr("\u00e0\u00e2\u00e9\u00e8\u00ea\u00ee\u00f4\u00fb", "aaeeeiou", t)
  tolower(gsub("[[:space:]]+", " ", t))
}
# Liste "A proscrire" de regulatory (docs/revues/20261225-b6-perequation/
# regulatory-1-lecture-670.md, 2.3), moins une formulation : "ces ecarts-types
# peuvent etre remplaces", juste apres sigma prime, n'est pas cherchee ici
# (elle n'est fautive que dans ce contexte). Elle n'est donc pas controlee.
PROSCRITES670 <- c(
  "attribue(nt)? (pas )?de methode",
  "frais medicaux(?! et reass)",
  "dont les donnees sont fournies",
  "se lit sans (pont|interpretation)",
  "l'annexe xvii prevoit ce cas",
  "prescrit de m(e|\u00ea)ler",
  "impose a l'entreprise des parametres propres",
  "ecarts?[- ]types? (de|fixe par) l'art(icle|\\.) 149",
  # "hors du domaine" comme motif du refus de l'activite soumise
  "(perequation|activite soumise|soumise en partie)[^.;]{0,160}hors du domaine",
  "hors du domaine[^.;]{0,80}(perequation|activite soumise)",
  "volumes de meme definition")
trouver670 <- function(t) PROSCRITES670[vapply(PROSCRITES670, grepl, logical(1), x = t, perl = TRUE)]
verifier("#670 aucune formulation proscrite (regulatory, 2.3) dans R/ et app.R ; textes lus non vides ; chacune detectee dans une phrase qui la porte (cas negatifs)",
         {
           fichiers <- c(list.files(file.path(.racine634, "R"), "\\.R$", full.names = TRUE),
                         file.path(.racine634, "app.R"))
           textes <- vapply(fichiers, function(f)
             texte670(readLines(f, warn = FALSE, encoding = "UTF-8")), "")
           phrases <- c("# auquel ni l'art. 220 ni l'annexe XVII n'attribuent", "assurance (frais medicaux)",
                        "l'activite dont les donnees sont fournies", "la chaine se lit sans pont",
                        "L'annexe XVII prevoit ce cas", "le reglement prescrit de m\u00ealer 2,7 %",
                        "l'art. 149(5) impose a l'entreprise des param\u00e8tres propres",
                        "l'\u00e9cart-type de l'article 149", "activite soumise en partie : hors du domaine",
                        "hors du domaine : perequation", "volumes de meme definition")
           # Forme du code source (#736) : accents ecrits en echappements.
           echappees <- c("l'\\u00e9cart-type de l'article 149", "frais m\\u00e9dicaux du segment")
           phrases <- as.list(phrases); phrases[[1L]] <- c(phrases[[1L]], "# de methode")
           n <- vapply(textes, function(t) length(trouver670(t)), integer(1))
           length(fichiers) >= 4L && all(nchar(textes) > 1000) &&
             any(grepl("frais medicaux et reassurance proportionnelle", textes, fixed = TRUE)) &&
             length(phrases) == length(PROSCRITES670) &&
             all(mapply(function(p, m) m %in% trouver670(texte670(p)), phrases, PROSCRITES670)) &&
             all(grepl("\\u00e9", echappees, fixed = TRUE)) &&
             identical(vapply(echappees, function(p) length(trouver670(texte670(p))), integer(1),
                              USE.NAMES = FALSE), c(1L, 1L)) &&
             all(n == 0L)
         })
# Lecture de la declaration ou du champ dans un contexte logique : condition
# d'if, de while, premier argument de switch() ou d'ifelse(), argument de
# isTRUE(), isFALSE(), !, && et ||. Analyse de l'arbre syntaxique, non du texte.
# Une lecture est le symbole activite_perequation, x$activite_perequation,
# x[["activite_perequation"]] ou un symbole auquel l'une d'elles est affectee
# dans la meme expression de premier niveau (alias, de proche en proche). Les
# comparaisons par identical() et l'argument d'une autre fonction (dont
# .engine_etat_perequation()) ne sont pas des lectures logiques. Limites : un
# alias passe par une autre fonction ou par assign() n'est pas suivi.
lectures_logiques670 <- function(exprs) {
  CHAMP <- "activite_perequation"
  nom <- function(e) if (is.call(e) && is.name(e[[1L]])) as.character(e[[1L]]) else ""
  sous <- function(e) if (is.call(e) || is.pairlist(e) || is.expression(e))
    Filter(function(x) !identical(x, quote(expr = )), as.list(e)) else list()
  # Valeur qui peut etre la declaration elle-meme.
  est_lecture <- function(e, alias) {
    if (is.name(e)) return(as.character(e) %in% c(CHAMP, alias))
    if (nom(e) == "$") return(identical(as.character(e[[3L]]), CHAMP))
    if (nom(e) == "[[") return(length(e) >= 3L && identical(e[[3L]], CHAMP))
    if (nom(e) %in% c("(", "{")) return(length(e) > 1L && est_lecture(e[[length(e)]], alias))
    if (nom(e) == "if") return(any(vapply(as.list(e)[-(1:2)], est_lecture, logical(1), alias)))
    FALSE
  }
  # Condition : operateurs logiques et tests traverses, tout autre appel ferme.
  TRAVERSES <- c("(", "!", "&&", "||", "&", "|", "is.na", "isTRUE", "isFALSE", "is.null",
                 "any", "all", "xor", "==", "!=", "is.logical", "is.character", "as.logical")
  logique <- function(e, alias) est_lecture(e, alias) ||
    (nom(e) %in% TRAVERSES && any(vapply(as.list(e)[-1L], logique, logical(1), alias)))
  trouve <- character(0)
  for (racine in as.list(exprs)) {
    alias <- character(0)
    repeat {
      nouveaux <- character(0)
      chercher <- function(e) {
        if (nom(e) %in% c("<-", "=", "<<-") && length(e) == 3L && is.name(e[[2L]]) &&
            est_lecture(e[[3L]], alias)) nouveaux <<- c(nouveaux, as.character(e[[2L]]))
        for (x in sous(e)) chercher(x)
      }
      chercher(racine)
      if (!length(setdiff(nouveaux, alias))) break
      alias <- union(alias, nouveaux)
    }
    visiter <- function(e) {
      n <- nom(e)
      if (n %in% c("if", "while", "switch", "ifelse", "isTRUE", "isFALSE", "!", "&&", "||")) {
        lus <- if (n %in% c("&&", "||")) as.list(e)[-1L] else as.list(e)[2L]
        if (any(vapply(lus, logique, logical(1), alias)))
          trouve <<- c(trouve, substr(paste(deparse(e), collapse = " "), 1L, 120L))
      }
      for (x in sous(e)) visiter(x)
    }
    visiter(racine)
  }
  trouve
}
verifier("#670 un seul lecteur des valeurs admises : dans R/ et app.R, ni la declaration, ni le champ, ni un alias local n'est lu dans un contexte logique (if, while, switch(), isTRUE(), isFALSE(), !, &&, ||) ; \"en_partie\" compare dans .engine_etat_perequation() seule ; dix formes fautives detectees, cinq formes admises non relevees",
         {
           f <- c(list.files(file.path(.racine634, "R"), "\\.R$", full.names = TRUE),
                  file.path(.racine634, "app.R"))
           arbres <- lapply(f, parse, keep.source = FALSE, encoding = "UTF-8")
           moteur <- paste(deparse(arbres[[which(basename(f) == "engine.R")]]), collapse = "\n")
           fautives <- c(
             "g <- function(m) { peq <- m$activite_perequation; if (isTRUE(peq)) 1 }",
             "if (!is.na(m$activite_perequation)) 1",
             "isTRUE(m[[\"activite_perequation\"]])",
             "if (r$ok && m$activite_perequation) 1",
             "if (ps$activite_perequation) 1",
             "g <- function(activite_perequation) if (activite_perequation) 1",
             "g <- function(m) { a <- m$activite_perequation; b <- if (z) a else NA; if (b) 1 }",
             "switch(m$activite_perequation, a = 1)",
             "x <- m$activite_perequation == TRUE || y",
             "!m$activite_perequation")
           admises <- c(
             "if (identical(m$activite_perequation, FALSE)) 1",
             "g <- function(m) { e <- .engine_etat_perequation(m$activite_perequation); if (is.na(e)) 1 }",
             "run_engine(activite_perequation = v)",
             "if (engine_valider_declarations(m, activite_perequation = v)$ok) 1",
             "if (identical(nom, \"activite_perequation\")) 1")
           n <- function(t) length(lectures_logiques670(parse(text = t, keep.source = FALSE)))
           length(f) >= 4L && all(lengths(arbres) > 0L) &&
             grepl("activite_perequation", moteur, fixed = TRUE) &&
             all(vapply(fautives, n, 0L) >= 1L) && all(vapply(admises, n, 0L) == 0L) &&
             all(vapply(arbres, function(a) length(lectures_logiques670(a)), 0L) == 0L) &&
             lengths(regmatches(moteur, gregexpr("identical(v, \"en_partie\")", moteur, fixed = TRUE))) == 1L
         })

fin_fichier()

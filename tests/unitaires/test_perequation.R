###############################################################################
#  tests/unitaires/test_perequation.R  --  SYSTEME DE PEREQUATION (art. 149)
#
#  Issue #634, ADR 0022 (accepte pour le fond et la forme le 29/11/2026) :
#  declaration activite_perequation de run_engine(), d'usp_parametre_standard()
#  et d'engine_valider_declarations(), exigee la ou le segment designe figure
#  dans SYSTEMES_PEREQUATION (segment 1 de l'annexe XIV), pour les trois
#  methodes, sous les deux textes applicables, sigma standard saisi ou non ;
#  TRUE : refus, hors du domaine ; absente : refus ; FALSE : regle inchangee ;
#  ailleurs : consignee sans effet. Criteres d'acceptation 1 a 5 de l'ADR :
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
#  B = 99 (minimum d'usage) : aucune valeur de reference n'est lue ici,
#  seules des identites entre executions.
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
MOTIF_TRUE634 <- "(activite_perequation = TRUE) : calcul hors du domaine"
MOTIF_ABSENTE634 <- "(activite_perequation absente)"

## --- Table SYSTEMES_PEREQUATION (criteres 1 et 5) ---------------------------
verifier("#634 SYSTEMES_PEREQUATION : table non NULL, au moins une ligne, colonnes annexe, segment, systeme, acte, applicable_du, aucune colonne numerique hors segment ; ligne XIV-1, reglement d'execution (UE) 2015/2013, 2015-12-02",
         !is.null(SYSTEMES_PEREQUATION) && is.data.frame(SYSTEMES_PEREQUATION) &&
           nrow(SYSTEMES_PEREQUATION) > 0L &&
           identical(names(SYSTEMES_PEREQUATION),
                     c("annexe", "segment", "systeme", "acte", "applicable_du")) &&
           identical(names(Filter(is.numeric, SYSTEMES_PEREQUATION)), "segment") &&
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
verifier("#634 engine_valider_declarations() : valeur rendue, onze champs, les neuf de l'ADR 0019 en tete dans leur ordre, puis activite_perequation et perequation_requise",
         identical(names(engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS)),
                   c("ok", "erreurs", "date_reference", "texte_applicable", "reassurance_np",
                     "cdd_qualifiante", "np_requise", "cdd_requise", "facteur_np",
                     "activite_perequation", "perequation_requise")))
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
verifier("#634 engine_valider_declarations() : message de refus citant l'art. 149 (paragraphes 3 a 5) et le reglement d'execution (UE) 2015/2013 ; message d'absence citant l'art. 149 et la forme attendue",
         {
           t <- engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS,
                                            activite_perequation = TRUE)$erreurs
           a <- engine_valider_declarations("premium", 1, "XIV", "brutes", DATE_REFERENCE_TESTS)$erreurs
           grepl("art. 149, paragraphes 3 et 4", t, fixed = TRUE) &&
             grepl("art. 149, paragraphe 5", t, fixed = TRUE) &&
             grepl("2015/2013", t, fixed = TRUE) && grepl("segment 1 de l'annexe XIV", t, fixed = TRUE) &&
             grepl("sigma standard saisi compris", t, fixed = TRUE) &&
             grepl("art. 149, paragraphes 3 et 4", a, fixed = TRUE) &&
             grepl("2015/2013", a, fixed = TRUE) && grepl("declarer TRUE ou FALSE", a, fixed = TRUE)
         })

## --- Forme : refus sans conversion (critere 2) -----------------------------
decl_refusees634 <- list(NA, "oui", c(TRUE, FALSE), 1, 1L, "TRUE", structure(TRUE, a = 1))
verifier("#634 engine_valider_declarations() : NA, \"oui\", c(TRUE, FALSE), 1, 1L, \"TRUE\", logique a attribut -> refus de forme seul (XIV-1, sans motif d'absence) et aussi hors de XIV-1 (II-1), valeur NA, sans erreur R",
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
             grepl("^Declaration non recevable \\(activite_perequation = ", y$erreurs)
         }, logical(1))))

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
  verifier(sprintf("#634 run_engine(%s), XIV-1 : TRUE (sigma standard saisi ou non, textes \"2019/981\" et \"2026/269\") -> ok = FALSE, aucun sigma_USP, motif citant 149 et 2015/2013 en tete ; absente (sigma saisi ou non) -> refus ; NA, \"oui\", c(TRUE, FALSE) -> refus de forme ; sans erreur R",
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
verifier("#634 usp_parametre_standard() appelee directement, XIV-1, trois methodes : TRUE ou absente -> erreur (sigma saisi compris) ; FALSE -> sigma de l'annexe XIV (0,05 primes, 0,057 reserve), activite_perequation FALSE et perequation_requise TRUE rendus en fin de liste",
         all(vapply(methodes634, function(m) {
           p <- function(...) usp_parametre_standard(m, 1, "XIV", nature634(m),
                                                     date_reference = DATE_REFERENCE_TESTS, ...)
           f <- p(activite_perequation = FALSE)
           attendu <- if (m == "premium") ANNEXE_XIV$sigma_prime_brut[1] else ANNEXE_XIV$sigma_reserve[1]
           leve_erreur(p()) && leve_erreur(p(activite_perequation = TRUE)) &&
             leve_erreur(p(activite_perequation = TRUE, sigma_standard = 0.027)) &&
             leve_erreur(p(sigma_standard = 0.05)) &&
             identical(f$sigma_standard, attendu) && identical(f$sigma_reglementaire, attendu) &&
             identical(tail(names(f), 2L), c("activite_perequation", "perequation_requise")) &&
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
verifier("#634 trace : II-1 (trois methodes, non declaree) et XIV-2 (TRUE) sans metadata$activite_perequation : erreur \"<appelant> : metadata$activite_perequation absent ou invalide.\" d'engine_parametre_standard() et d'engine_derogations() ; objets intacts : aucune erreur",
         all(vapply(hors634, function(base) {
           sans <- base; sans$metadata$activite_perequation <- NULL
           message_de <- function(e) if (inherits(e, "error")) conditionMessage(e) else NA_character_
           isTRUE(base$ok) && "activite_perequation" %in% names(base$metadata) &&
             !leve_erreur(engine_parametre_standard(base)) && !leve_erreur(engine_derogations(base)) &&
             identical(message_de(essai634(engine_parametre_standard(sans))),
                       "engine_parametre_standard() : metadata$activite_perequation absent ou invalide.") &&
             identical(message_de(essai634(engine_derogations(sans))),
                       "engine_derogations() : metadata$activite_perequation absent ou invalide.")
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

fin_fichier()

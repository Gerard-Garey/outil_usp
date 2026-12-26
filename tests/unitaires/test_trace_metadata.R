###############################################################################
#  tests/unitaires/test_trace_metadata.R  --  RELECTURE DE res$metadata PAR
#  LES TRACES REGLEMENTAIRES : OBJET ANTERIEUR, OBJET ALTERE
#
#  Issue #671 (decision CV-28) : engine_parametre_standard(),
#  engine_derogations() et rapport_html() refusent un objet dont un champ
#  relu manque ; le message nomme la cause (objet produit par une version
#  anterieure de l'outil, sans ce champ) et la conduite (relancer le calcul
#  avec run_engine()). Un champ present mais non recevable a un autre message.
#    1. chaque champ retire : messages complets des trois fonctions ;
#    2. chaque champ non recevable, ou present de valeur NULL ;
#    3. objets de meme forme qu'un resultat de la version 4.0.0, acceptes par
#       les trois. Ce ne sont PAS des objets produits par la version 4.0.0 :
#       ils le sont par le moteur courant (la CI clone a faible profondeur,
#       l'etiquette v4.0.0 n'y est pas atteignable ; ADR 0024, S-5).
#  B = 99 (minimum d'usage) : aucune assertion ne depend de B ni de la graine.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_trace_metadata.R")

.racine671 <- if (exists("RACINE", inherits = TRUE)) RACINE else "."
source(file.path(.racine671, "R", "display_helpers.R"), local = TRUE)

.ln671 <- utils::read.csv(file.path(.racine671, "tests", "donnees", "donnees_ln.csv"))
.tri671 <- local({
  df <- utils::read.csv(file.path(.racine671, "tests", "donnees", "triangle_mw.csv"))
  m <- as.matrix(df[, setdiff(names(df), "i")]); storage.mode(m) <- "double"; unname(m)
})
methodes671 <- c("premium", "reserve1", "reserve2")
appel671 <- function(methode, annexe, ...) {
  base <- switch(methode,
    premium  = list(xt = .ln671$xt, yt = .ln671$yt, methode = "premium",
                    nature_donnees = "brutes"),
    reserve1 = list(xt = .ln671$xt, yt = .ln671$yt, methode = "reserve1"),
    reserve2 = list(methode = "reserve2", triangle = .tri671))
  do.call(run_engine, c(base, list(segment = 1, annexe = annexe, B = 99,
                                   date_reference = DATE_REFERENCE_TESTS), list(...)))
}
# Message d'erreur d'une expression, NA si elle n'en leve pas.
message671 <- function(expr) tryCatch({ expr; NA_character_ },
                                      error = function(e) conditionMessage(e))
rapport671 <- function(res) {
  f <- tempfile(fileext = ".html")
  on.exit(unlink(f))
  rapport_html(res, NULL, f, interactif = FALSE)
}
absent671 <- function(appelant, champ)
  paste0(appelant, " : metadata$", champ, " absent : objet produit par une version ",
         "anterieure de l'outil, sans ce champ. Relancer le calcul avec run_engine().")
invalide671 <- function(appelant, champ)
  paste0(appelant, " : metadata$", champ, " invalide : champ present mais non recevable ",
         "(objet altere).")
# Une valeur non recevable par champ relu.
champs671 <- list(sigma_standard_saisi = NA, bareme_saisi = "non",
                  date_reference = NA_character_, texte_applicable = 2019,
                  reassurance_np = "oui", cdd_qualifiante = c(TRUE, FALSE),
                  activite_perequation = "oui", n_fournies = 7.5)
# Fonction qui leve l'erreur dans rapport_html() : la premiere des deux traces
# qu'il appelle et qui lit le champ (la ligne du texte applicable, qui passe
# par engine_parametre_standard(), n'est pas lue sans texte_applicable).
appelant_rapport671 <- function(champ, valeur_absente) {
  if (champ == "n_fournies" || (champ == "texte_applicable" && valeur_absente))
    "engine_derogations()" else "engine_parametre_standard()"
}

r671 <- lapply(stats::setNames(methodes671, methodes671), appel671, annexe = "II")

verifier("#671 garde : trois objets intacts ok, les champs relus presents, les trois traces sans erreur",
         length(r671) == 3L && length(champs671) == 8L &&
           all(vapply(r671, function(r)
             isTRUE(r$ok) && all(names(champs671) %in% names(r$metadata)) &&
               is.na(message671(engine_parametre_standard(r))) &&
               is.na(message671(engine_derogations(r))) &&
               is.na(message671(rapport671(r))), logical(1))))

## --- 1. Champ absent : objet anterieur --------------------------------------
for (champ in names(champs671)) local({
  champ <- champ
  verifier(sprintf(paste("#671 objet sans metadata$%s (trois methodes) : cause et conduite",
                         "nommees par les traces et par rapport_html()"), champ),
           all(vapply(r671, function(r) {
             r$metadata[[champ]] <- NULL
             ps <- message671(engine_parametre_standard(r))
             # n_fournies n'est pas lu par engine_parametre_standard().
             ps_ok <- if (champ == "n_fournies") is.na(ps) else
               identical(ps, absent671("engine_parametre_standard()", champ))
             !champ %in% names(r$metadata) && ps_ok &&
               identical(message671(engine_derogations(r)),
                         absent671("engine_derogations()", champ)) &&
               identical(message671(rapport671(r)),
                         absent671(appelant_rapport671(champ, TRUE), champ))
           }, logical(1))))
})

## --- 2. Champ present mais non recevable : objet altere ----------------------
for (champ in names(champs671)) local({
  champ <- champ
  verifier(sprintf(paste("#671 metadata$%s present mais non recevable, ou present de valeur",
                         "NULL : message d'objet altere, distinct de l'objet anterieur"), champ),
           all(vapply(r671, function(r) {
             alteres <- list(local({ r$metadata[[champ]] <- champs671[[champ]]; r }),
                             local({ r$metadata[champ] <- list(NULL); r }))
             all(vapply(alteres, function(x) {
               ps <- message671(engine_parametre_standard(x))
               ps_ok <- if (champ == "n_fournies") is.na(ps) else
                 identical(ps, invalide671("engine_parametre_standard()", champ))
               rapport <- message671(rapport671(x))
               # Sans valeur a afficher (NULL ou NA), la ligne du texte
               # applicable n'appelle aucune trace : engine_derogations()
               # refuse alors la premiere.
               v <- x$metadata[[champ]]
               vide <- is.null(v) || (length(v) == 1L && is.na(v))
               champ %in% names(x$metadata) && ps_ok &&
                 identical(message671(engine_derogations(x)),
                           invalide671("engine_derogations()", champ)) &&
                 identical(rapport, invalide671(appelant_rapport671(champ, vide), champ))
             }, logical(1)))
           }, logical(1))))
})

## --- 3. Objets de meme forme qu'un resultat 4.0.0 ----------------------------
# Appels valables sous la version 4.0.0 : declaration FALSE en XIV-1, et aucune
# declaration hors XIV-1. Objets produits par le moteur courant, non par la
# version 4.0.0 (voir l'en-tete).
meme400 <- c(
  lapply(stats::setNames(methodes671, paste0("XIV-1 FALSE ", methodes671)), appel671,
         annexe = "XIV", activite_perequation = FALSE),
  stats::setNames(r671, paste0("II-1 ", methodes671)))
verifier("#671 objets de meme forme qu'un resultat 4.0.0 (XIV-1 declare FALSE, II-1 non declaree ; non produits par la version 4.0.0) : acceptes par les traces et par rapport_html()",
         length(meme400) == 6L && all(vapply(meme400, function(r)
           isTRUE(r$ok) &&
             is.logical(r$metadata$activite_perequation) &&
             nrow(engine_parametre_standard(r)) > 0L &&
             is.na(message671(engine_derogations(r))) &&
             is.na(message671(rapport671(r))), logical(1))))

fin_fichier()

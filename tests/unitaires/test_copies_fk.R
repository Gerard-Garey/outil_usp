###############################################################################
#  tests/unitaires/test_copies_fk.R  --  IDENTITE DES COPIES DES SIX FONCTIONS
#                         fk_* DES SCRIPTS DE MESURE (#658 ; decision CV-20,
#                         docs/revues/20261223-revue-version-4.0.0/)
#
#  Quatre scripts de mesure hors CI portent chacun une copie declaree de
#  fk_champ(), fk_num(), fk_membres(), fk_etats(), fk_etats_ok() et
#  fk_recalcul(), avec leurs commentaires. Ces copies restent ; ce fichier les
#  tient identiques. Les scripts sont lus (parse(), readLines()) et jamais
#  executes.
#
#  Deux comparaisons contre le premier script de FICHIERS_FK :
#    - expression (parse(keep.source = FALSE), commentaires et mise en forme
#      exclus), fonction par fonction : le code execute, et le nom de la
#      fonction qui differe ;
#    - texte, d'un seul bloc, de la ligne ANCRE_FK a la fin de fk_recalcul() :
#      les commentaires, que les scripts declarent copies avec le code et qui
#      enoncent la regle du recalcul. Le commentaire d'en-tete propre a chaque
#      script precede l'ancre, donc n'est pas compare.
#
#  Aucun autre fichier R de tests/, tests/unitaires/ compris, ne doit affecter
#  l'un des six noms par <-, =, <<- (donc aussi -> et ->>) ou assign(), quelle
#  que soit la valeur (cinquieme copie). Les autres voies (delayedAssign(),
#  base::`<-`(), list2env(), nom passe a assign() par une variable...) ne sont
#  pas relevees. Les noms cites dans des chaines ne sont pas des affectations.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_copies_fk.R")

NOMS_FK <- c("fk_champ", "fk_num", "fk_membres", "fk_etats", "fk_etats_ok", "fk_recalcul")
# Chemins relatifs a tests/ ; le premier sert de reference aux trois autres.
FICHIERS_FK <- c("calibration_mc_t8.R", "calibration_mc_mw_t8.R", "puissance_t8.R", "puissance_mw_t8.R")
ANCRE_FK <- "^# Champs d'une ligne de resultat"

# Affectations d'un des six noms, a toute profondeur de l'arbre syntaxique,
# quelle que soit la valeur : <-, = et <<- (parse() rend -> et ->> sous les formes
# <- et <<-), assign() et base::assign() au nom ecrit en clair, et elles seules ;
# liste de list(nom, valeur). Une affectation a gauche d'un appel (body(f) <- ...)
# n'est pas relevee.
affectations_fk <- function(expressions) {
  trouve <- list()
  noter <- function(nom, valeur) trouve[[length(trouve) + 1L]] <<- list(nom = nom, valeur = valeur)
  parcourir <- function(x) {
    if (is.call(x)) {
      op <- if (is.name(x[[1L]])) as.character(x[[1L]])
            else if (identical(x[[1L]], quote(base::assign))) "assign" else ""
      cible <- NULL; valeur <- NULL
      if (op %in% c("<-", "=", "<<-") && length(x) == 3L) {
        cible <- x[[2L]]; valeur <- x[[3L]]
      } else if (op == "assign") {
        a <- match.call(base::assign, x)   # arguments nommes dans le desordre
        cible <- a$x; valeur <- a$value
      }
      if ((is.name(cible) || is.character(cible)) && as.character(cible) %in% NOMS_FK)
        noter(as.character(cible), valeur)
    }
    if (is.call(x) || is.pairlist(x) || is.expression(x)) {
      elements <- as.list(x)
      for (i in seq_along(elements))
        # Argument vide (x[, 1], formel sans defaut) : rien a parcourir.
        if (!identical(elements[[i]], quote(expr = ))) parcourir(elements[[i]])
    }
  }
  parcourir(expressions)
  trouve
}
est_fonction <- function(v) is.call(v) && identical(v[[1L]], as.name("function"))

# Lignes d'un script : affectations des six noms et bloc de texte compare
# (NULL si l'ancre ou fk_recalcul() au premier niveau ne sont pas uniques).
analyser <- function(lignes) {
  affect <- affectations_fk(parse(text = lignes, keep.source = FALSE, encoding = "UTF-8"))
  ex <- parse(text = lignes, keep.source = TRUE, encoding = "UTF-8")
  sr <- attr(ex, "srcref")
  fin <- which(vapply(as.list(ex), function(e)
    is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("fk_recalcul")), logical(1)))
  ancre <- grep(ANCRE_FK, lignes)
  bloc <- if (length(fin) == 1L && length(ancre) == 1L && ancre < sr[[fin]][1L]) lignes[ancre:sr[[fin]][3L]]
  list(affect = affect, bloc = bloc)
}

# Controle d'un ensemble d'analyses nomme par chemin relatif a tests/. Rend
# defauts (vide : conforme) et les nombres de comparaisons effectuees.
controler_fk <- function(analyses) {
  defauts <- character(0); n_expr <- 0L; n_bloc <- 0L
  signaler <- function(...) defauts <<- c(defauts, sprintf(...))
  defs <- list()
  for (f in FICHIERS_FK) {
    a <- analyses[[f]]
    if (is.null(a)) { signaler("fichier absent : %s", f); next }
    for (nm in NOMS_FK) {
      v <- Filter(function(z) z$nom == nm, a$affect)
      if (!length(v)) signaler("fonction absente : %s dans %s", nm, f)
      else if (length(v) > 1L) signaler("fonction en double : %s dans %s (%d affectations)", nm, f, length(v))
      else if (!est_fonction(v[[1L]]$valeur)) signaler("pas une fonction : %s dans %s", nm, f)
      else defs[[f]][[nm]] <- v[[1L]]$valeur
    }
    if (is.null(a$bloc)) signaler("bloc de texte introuvable (ancre ou fk_recalcul) : %s", f)
  }
  ref <- FICHIERS_FK[1L]
  for (f in FICHIERS_FK[-1L]) {
    for (nm in NOMS_FK) {
      x <- defs[[ref]][[nm]]; y <- defs[[f]][[nm]]
      if (is.null(x) || is.null(y)) next
      n_expr <- n_expr + 1L
      if (!identical(x, y)) signaler("code different : %s de %s contre %s", nm, f, ref)
    }
    x <- analyses[[ref]]$bloc; y <- analyses[[f]]$bloc
    if (is.null(x) || is.null(y)) next
    n_bloc <- n_bloc + 1L
    if (!identical(x, y)) {
      n <- seq_len(max(length(x), length(y)))
      i <- which(is.na(x[n]) | is.na(y[n]) | x[n] != y[n])[1L]
      signaler("texte different : %s contre %s, a partir de la ligne %d du bloc", f, ref, i)
    }
  }
  for (f in setdiff(names(analyses), FICHIERS_FK)) {
    copies <- analyses[[f]]$affect
    if (length(copies))
      signaler("affectation hors des quatre scripts : %s dans %s",
               paste(unique(vapply(copies, `[[`, "", "nom")), collapse = ", "), f)
  }
  list(defauts = defauts, n_expr = n_expr, n_bloc = n_bloc)
}

# --- Depot --------------------------------------------------------------------
.dossier_tests <- file.path(RACINE, "tests")
.scripts <- list.files(.dossier_tests, pattern = "[.][Rr]$", recursive = TRUE)
LIGNES_FK <- lapply(stats::setNames(.scripts, .scripts),
                    function(f) readLines(file.path(.dossier_tests, f), warn = FALSE, encoding = "UTF-8"))
ANALYSES_FK <- lapply(LIGNES_FK, analyser)
BILAN_FK <- controler_fk(ANALYSES_FK)

verifier("fk : les quatre scripts sont lus, et d'autres fichiers R de tests/ sont balayes",
         all(FICHIERS_FK %in% .scripts) && length(setdiff(.scripts, FICHIERS_FK)) > 0L &&
           all(c("outils_tests.R", "unitaires/test_copies_fk.R") %in% .scripts))
verifier("fk : six fonctions presentes une fois par script, code et texte identiques, aucune copie ailleurs",
         if (!length(BILAN_FK$defauts)) TRUE else paste(BILAN_FK$defauts, collapse = " | "))
verifier("fk : 18 comparaisons de code (6 fonctions x 3 scripts) et 3 comparaisons de texte effectuees",
         identical(c(BILAN_FK$n_expr, BILAN_FK$n_bloc), c(18L, 3L)))

# --- Cas negatifs, en memoire (aucun fichier ecrit) ---------------------------
# Jeu de depart conforme, construit sur les lignes du script de reference mises
# aux quatre noms, et un cinquieme fichier sans copie : un ecart reel du depot
# ne fait echouer que les assertions ci-dessus.
L_REF <- LIGNES_FK[[FICHIERS_FK[1L]]]
BASE_FK <- stats::setNames(rep(list(analyser(L_REF)), length(FICHIERS_FK)), FICHIERS_FK)
BASE_FK[["autre_script.R"]] <- analyser("x <- 1")
# Controle du jeu de depart ou les lignes d'un fichier sont remplacees.
avec <- function(f, lignes) {
  a <- BASE_FK
  a[[f]] <- analyser(lignes)
  controler_fk(a)
}
# Indice de la seule ligne de x qui contient motif (sinon erreur : une
# modification qui ne s'applique pas rendrait le cas vide).
ligne_de <- function(x, motif) {
  i <- grep(motif, x, fixed = TRUE)
  if (length(i) != 1L) stop(sprintf("motif %s : %d ligne(s) au lieu d'une", motif, length(i)))
  i
}
remplacer <- function(x, motif, par) {
  i <- ligne_de(x, motif)
  x[i] <- sub(motif, par, x[i], fixed = TRUE)
  x
}
# TRUE, ou la liste obtenue, si les defauts ne sont pas exactement ceux attendus.
attendre <- function(r, attendus) {
  if (length(r$defauts) == length(attendus) && all(mapply(grepl, attendus, r$defauts, fixed = TRUE))) TRUE
  else paste(c("defauts obtenus :", r$defauts), collapse = " | ")
}

verifier("fk, cas negatifs : le jeu de depart en memoire est conforme (18 et 3 comparaisons)", {
  r <- controler_fk(BASE_FK)
  !length(r$defauts) && identical(c(r$n_expr, r$n_bloc), c(18L, 3L)) })
verifier("fk, cas negatif : corps de fk_num modifie dans une copie (code et texte signales)",
         attendre(avec("puissance_t8.R",
                       remplacer(L_REF, "if (is.null(v) || length(v) != 1L) NA_real_",
                                 "if (is.null(v) || length(v) != 2L) NA_real_")),
                  c("code different : fk_num de puissance_t8.R", "texte different : puissance_t8.R")))
verifier("fk, cas negatif : commentaire modifie dans une copie (texte seul signale, code identique)",
         attendre(avec("puissance_t8.R", remplacer(L_REF, "REECRITE", "RECOPIEE")),
                  "texte different : puissance_t8.R"))
verifier("fk, cas negatif : fonction manquante (fk_etats_ok)",
         attendre(avec("puissance_t8.R", L_REF[-ligne_de(L_REF, "fk_etats_ok <- function(x)")]),
                  c("fonction absente : fk_etats_ok dans puissance_t8.R", "texte different : puissance_t8.R")))
verifier("fk, cas negatif : fonction en double (meme imbriquee dans local())",
         attendre(avec("puissance_t8.R", c(L_REF, "local({ fk_num <- function(l, nm) 0 })")),
                  "fonction en double : fk_num dans puissance_t8.R"))
verifier("fk, cas negatif : pas une fonction dans l'un des quatre scripts",
         attendre(avec("puissance_t8.R", remplacer(L_REF, "fk_etats_ok <- function(x) all(", "fk_etats_ok <- all(")),
                  c("pas une fonction : fk_etats_ok dans puissance_t8.R", "texte different : puissance_t8.R")))
verifier("fk, cas negatif : bloc de texte introuvable (ancre modifiee, code identique)", {
  r <- avec("puissance_t8.R", remplacer(L_REF, "# Champs d'une ligne", "# Champ d'une ligne"))
  isTRUE(attendre(r, "bloc de texte introuvable (ancre ou fk_recalcul) : puissance_t8.R")) &&
    identical(c(r$n_expr, r$n_bloc), c(18L, 2L)) })
# Cinquieme copie : chaque forme d'affectation, hors des quatre scripts.
FORMES_FK <- c(
  "<-" = "fk_num <- function(l, nm) 1",
  "imbriquee dans local()" = "local({ fk_num <- function(l, nm) 1 })",
  "=" = "fk_num = function(l, nm) 1",
  "<<-" = "fk_num <<- function(l, nm) 1",
  "->" = "(function(l, nm) 1) -> fk_num",
  "->>" = "(function(l, nm) 1) ->> fk_num",
  "parentheses" = "fk_num <- (function(l) 1)",
  "chainee, nom en tete" = "fk_num <- fk_x <- function(l) 1",
  "chainee, nom ensuite" = "fk_x <- fk_num <- function(l) 1",
  "if" = "fk_num <- if (TRUE) function(l, nm) 1",
  "nom entre guillemets" = "\"fk_num\" <- function(l) 1",
  "valeur non fonction" = "fk_num <- NULL",
  "assign()" = "assign(\"fk_num\", function(x) x)",
  "base::assign(), arguments nommes" = "base::assign(value = function(x) x, x = \"fk_num\")")
for (.forme in names(FORMES_FK))
  verifier(sprintf("fk, cas negatif : affectation hors des quatre scripts, %s", .forme),
           attendre(avec("autre_script.R", FORMES_FK[[.forme]]),
                    "affectation hors des quatre scripts : fk_num dans autre_script.R"))
verifier("fk : un nom cite en chaine, en argument ou en champ n'est pas une affectation", {
  r <- avec("autre_script.R", c("noms <- c(\"fk_num\", \"fk_champ\")", "f(fk_num = 1)", "x$fk_num <- 2", "y <- fk_num(l, \"p\")"))
  !length(r$defauts) })
verifier("fk, cas negatif : script absent", {
  a <- BASE_FK; a[["puissance_mw_t8.R"]] <- NULL
  r <- controler_fk(a)
  isTRUE(attendre(r, "fichier absent : puissance_mw_t8.R")) && identical(c(r$n_expr, r$n_bloc), c(12L, 2L)) })
verifier("fk, cas negatif : aucun fichier (comparaison vide jamais conforme)", {
  r <- controler_fk(list())
  length(r$defauts) == length(FICHIERS_FK) && identical(c(r$n_expr, r$n_bloc), c(0L, 0L)) })

fin_fichier()

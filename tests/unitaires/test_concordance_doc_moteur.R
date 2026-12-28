###############################################################################
#  tests/unitaires/test_concordance_doc_moteur.R  --  EXTRACTION DES
#  CITATIONS ET DES DECOMPTES DU LATEX (issues #65, #75)
#
#  Teste les fonctions d'extraction de tests/concordance_doc_moteur.R sur des
#  chaines LaTeX construites en memoire, sans lire le document ni executer le
#  moteur (sauf les blocs de copies mutantes du .tex, qui executent le moteur une fois
#  pour toutes dans ce processus (#444), et ceux qui lancent le script en processus : copie du
#  depot a moteur mutant, locale C, --B 98) : \code{} imbriques, noms coupes en deux \code{}, commentaires,
#  desechappement, citations de fonction (qualifiees, internes, a joker,
#  avec arguments), nombres en lettres, registre des decomptes (phrase
#  verifiee, ecart, phrase introuvable, methode multiple), inventaire par
#  occurrence et classement des formulations (verifiee, exemptee, non
#  classee, exemption perimee ; issue #75 ; audit de #75 : verifiee a la
#  seule position d'un nombre capture, qualificatif intercale, nombre en
#  mode mathematique, nombres en lettres jusqu'a cent, risque residuel des
#  exemptions de provenance), grandeurs, familles, exemptions
#  nominatives (appliquee, ancree sur son contexte, perimee, jugee sans
#  paquet : issue #86), colonne "Cle MC" (issue #91 : cles, fins de rangee
#  \\, \\* et \\[..], rangee non terminee), seuil de B
#  (valider_B(), --B sous B_MIN = B_MIN_USAGE refuse), rubrique 7 et tableau de
#  tracabilite (issue #114 : presence, unicite, position apres \Usage,
#  fiches hors registre, registre confronte a des lignes du moteur
#  construites en memoire, rangees manquantes, en double ou non reconnues,
#  chemins cites inexistants, injections dans une copie du .tex),
#  verification positive des declarations hors_jeux et rangee a
#  \multicolumn hors de la premiere cellule (issue #121), locale C/POSIX,
#  "vingt et un" et compositions invalides (issue #113), garde de contexte
#  des decomptes ("un tableau de deux lignes", constat 4 de la fin d'E0b),
#  constantes et champs cites (issue #160 : noms recolles, classement des
#  identifiants en majuscules, definitions, champs poses, chemins de
#  champs, mentions historiques exemptees ; copie mutante du .tex et copie
#  du depot a moteur mutant), recapitulatif apres exemptions et
#  mode --strict (rapport juge sur une copie modifiee du .tex, dans ce
#  processus ; script lance en processus sur une copie du depot), ecart
#  compte au BILAN pour six categories (decompte du registre, prefixe hors de
#  GROUPES, registre de la rubrique 7, declarations hors_jeux, tableau de
#  tracabilite, chemin inexistant) et pour zero chemin lu, option inconnue
#  refusee (#709). Le decompte d'un nom de fonction ou d'une cle MC
#  introuvable, d'une constante et d'un champ introuvables (poses ensemble :
#  le decompte de l'un seul n'est pas controle) n'est vu que par le code 1 de
#  --strict.
#  Sans cas negatif sur leur ajout au decompte : formulations non classees ou
#  exemption de decompte perimee, tableau Cle MC introuvable, sans cle lue ou
#  a rangee non terminee, ecart de la rubrique 7 des fiches, tableau de
#  tracabilite introuvable, exemption perimee de nom, de constante ou de
#  champ, identifiant en majuscules non classe, entree perimee d'une liste
#  fermee. L'etat reel du depot n'est pas juge ici : c'est l'etape --strict
#  de la CI qui le fait (decision (a) du mainteneur sur l'audit de #65).
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_concordance_doc_moteur.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
cc <- new.env(parent = globalenv())
sys.source(file.path(.dossier, "..", "concordance_doc_moteur.R"), envir = cc)

tex <- c("Voir \\code{run\\_engine()} et \\code{.shapiro\\_sur()} ; % \\code{commente()}",
         "puis \\code{test\\_shapiro\\_}\\\\ \\code{francia()} et \\code{stats::shapiro.test()},",
         "\\code{usp\\_bareme\\_segment(segment, annexe)}, \\code{test\\_*()}, \\code{res\\$ok},",
         "\\code{x^{2}()} ; 100~\\% et \\code{mw\\_test\\_}",
         "\\code{ordonnee\\_origine()} sur deux lignes.")
codes <- cc$extraire_codes(tex)
cit <- cc$citations_fonctions(codes)

verifier("Commentaire LaTeX ignore (\\code{} apres %)",
         !any(grepl("commente", codes$brut)))
verifier("\\% echappe n'ouvre pas de commentaire",
         any(grepl("mw\\\\_test\\\\_ordonnee", codes$brut)))
verifier("Nom coupe en deux \\code{} (separes par \\\\) recolle",
         "test_shapiro_francia" %in% cit$nom)
verifier("Nom coupe sur deux lignes recolle, avec la ligne du debut",
         "mw_test_ordonnee_origine" %in% cit$nom && cit$ligne[cit$nom == "mw_test_ordonnee_origine"] == 4L)
verifier("Accolades imbriquees : le contenu s'arrete a l'accolade fermante appariee",
         "x^{2}()" %in% cc$desechapper(codes$brut))
verifier("Citations : interne, qualifiee, avec arguments, joker",
         all(c("run_engine", ".shapiro_sur", "stats::shapiro.test", "usp_bareme_segment", "test_*") %in% cit$nom))
verifier("\\code{} sans parenthese (champ) : pas une citation de fonction",
         !any(grepl("ok", cit$nom)) && "res$ok" %in% cc$desechapper(codes$brut))
verifier("Numeros de ligne des citations",
         identical(cit$ligne[match(c("run_engine", "stats::shapiro.test", "test_*"), cit$nom)], c(1L, 2L, 3L)))

## --- Statut d'un nom -------------------------------------------------------
env <- new.env(parent = globalenv())
env$ma_fonction <- function() NULL
defs <- data.frame(nom = c("lr", "outil"), fichier = c("engine.R", "outils_tests.R"), locale = c(TRUE, FALSE),
                   stringsAsFactors = FALSE)
verifier("statut_fonction : moteur, base, qualifiee, joker, locale, outil de test, introuvable",
         identical(c(cc$statut_fonction("ma_fonction", env), cc$statut_fonction("mean", env),
                     cc$statut_fonction("stats::var", env), cc$statut_fonction("ma_*", env),
                     cc$statut_fonction("lr", env, defs = defs), cc$statut_fonction("outil", env, defs = defs),
                     cc$statut_fonction("nexiste_pas_xyz", env), cc$statut_fonction("stats::nexiste_pas", env)),
                   c("moteur ou affichage", "R (chemin de recherche)", "paquet stats", "joker (1 fonction(s))",
                     "fonction locale (engine.R)", "outil de test (outils_tests.R)", "INTROUVABLE", "INTROUVABLE")))

## --- Nombres et decomptes --------------------------------------------------
verifier("nombre_fr : chiffres, lettres, composes",
         identical(vapply(c("50", "Dix-neuf", "une", "trente-deux", "vingt-et-un", "douzaine"), cc$nombre_fr, numeric(1)),
                   c(`50` = 50, `Dix-neuf` = 19, une = 1, `trente-deux` = 32, `vingt-et-un` = 21, douzaine = NA)))

registre <- list(
  list(id = "total", methode = "m", motif = "des (\\d+) lignes de la table auditable", champs = "lignes (total)"),
  list(id = "types", methode = "m",
       motif = paste0("(", cc$MOT_NOMBRE, ") entr\u00e9es, dont (", cc$MOT_NOMBRE, ") tests"),
       champs = c("lignes (total)", "type test")),
  list(id = "absente", methode = "m", motif = "phrase disparue (\\d+)", champs = "lignes (total)"))
doc <- c("Sur le jeu de contr\u00f4le, des 50~lignes de la",
         "table auditable ; \\textbf{Dix-neuf} entr\u00e9es, dont \\textbf{quinze} tests.",
         "Les six lignes sur base $u_t$ et 3~entr\u00e9es ailleurs.")
g <- list(m = c("lignes (total)" = 50, "type test" = 14))
v <- cc$verifier_decomptes(doc, g, registre)
verifier("Decompte sur deux lignes (espace insecable, retour a la ligne) : verifie, lignes 1 a 2",
         v$statut[v$assertion == "total"] == "ok" && v$ligne[v$assertion == "total"] == 1L &&
           v$ligne_fin[v$assertion == "total"] == 2L)
verifier("Nombres en lettres sous \\textbf{} : total 19 annonce contre 50 mesure -> ecart, 15 contre 14 -> ecart",
         identical(v$annonce[v$assertion == "types"], c(19, 15)) &&
           identical(v$statut[v$assertion == "types"], c("ECART", "ECART")))
verifier("Phrase du registre introuvable : statut INTROUVABLE",
         v$statut[v$assertion == "absente"] == "INTROUVABLE")
inv <- cc$inventaire_decomptes(doc)
verifier("Inventaire : 'N lignes' / 'N entrees' / 'N tests' en chiffres et en lettres, une ligne par occurrence",
         identical(inv$ligne, c(1L, 2L, 2L, 3L, 3L)) &&
           identical(inv$formulation, c("50 lignes", "Dix-neuf entr\u00e9es", "quinze tests", "six lignes", "3 entr\u00e9es")))

## --- Classement des formulations (issue #75) --------------------------------
doc75 <- c("Au total, des 50 lignes de la table auditable, et un test",
           "isol\u00e9 ; puis Treize de ces quinze",
           "tests reposent sur le bootstrap. Ailleurs, les deux tests pr\u00e9c\u00e9dents",
           "et enfin 51 lignes de tests pour la prime.")
reg75 <- list(
  list(id = "total", methode = "m", motif = paste0("des ", cc$N_, " lignes de la table auditable"),
       champs = "lignes (total)"),
  list(id = "boot", methode = c("m", "m2"), motif = paste0(cc$N_, " de ces ", cc$N_, " tests reposent"),
       champs = c("nature Monte-Carlo", "type test")))
ex75 <- list(list(id = "anaphore", contexte = "les deux tests pr\u00e9c\u00e9dents", motif = "a"),
             list(id = "perimee", contexte = "phrase disparue", motif = "b"))
g75 <- list(m = c("lignes (total)" = 50, "nature Monte-Carlo" = 13, "type test" = 15),
            m2 = c("nature Monte-Carlo" = 12, "type test" = 15))
inv75 <- cc$inventaire_decomptes(doc75)
verifier("Inventaire : formulation coupee par un retour a la ligne trouvee (l.2 a 3) ; 'un test' (singulier) ignore",
         identical(inv75$formulation, c("50 lignes", "quinze tests", "deux tests", "51 lignes")) &&
           identical(inv75$ligne, c(1L, 2L, 3L, 4L)) && identical(inv75$ligne_fin, c(1L, 3L, 3L, 4L)))
v75 <- cc$verifier_decomptes(doc75, g75, reg75)
verifier("Registre, methode multiple : une ligne par methode et par grandeur, prefixe de methode ; 13 contre 12 -> ecart",
         identical(v75$grandeur[v75$assertion == "boot"],
                   c("m : nature Monte-Carlo", "m : type test", "m2 : nature Monte-Carlo", "m2 : type test")) &&
           identical(v75$statut[v75$assertion == "boot"], c("ok", "ok", "ECART", "ok")) &&
           all(v75$ligne[v75$assertion == "boot"] == 2L) && all(v75$ligne_fin[v75$assertion == "boot"] == 3L))
cl75 <- cc$classer_formulations(doc75, v75, ex75)
verifier("Classement : verifiee (registre, y compris a cheval sur deux lignes), exemptee, NON CLASSEE",
         identical(cl75$formulations$statut, c("verifiee", "verifiee", "exemptee", "NON CLASSEE")) &&
           identical(cl75$formulations$par, c("total", "boot", "anaphore", NA)))
verifier("Classement : exemption de decompte perimee signalee",
         identical(cl75$perimees$id, "perimee"))
verifier("Classement : une phrase du registre introuvable ne couvre aucune formulation",
         identical(cc$classer_formulations(doc75, cc$verifier_decomptes(doc75, g75, reg75[2]), list())$formulations$statut,
                   c("NON CLASSEE", "verifiee", "NON CLASSEE", "NON CLASSEE")))
# Audit de #75, C3 : un nombre NON capture dans l'etendue d'une phrase du
# registre n'est pas verifie par elle (il l'etait auparavant, la phrase
# couvrant toute formulation commencant dans son etendue).
.doc_c3 <- "Des 50 lignes de la table auditable, dont 7 lignes fixes, on retient tout."
.reg_c3 <- list(list(id = "c3", methode = "m", motif = paste0("des ", cc$N_, " lignes de la table auditable, dont"),
                     champs = "lignes (total)"))
.v_c3 <- cc$verifier_decomptes(c(.doc_c3), list(m = c("lignes (total)" = 50)), .reg_c3)
.cl_c3 <- cc$classer_formulations(.doc_c3, .v_c3, list())
.reg_c3l <- list(list(id = "c3l", methode = "m",
                      motif = paste0("des ", cc$N_, " lignes de la table auditable, dont 7 lignes fixes"),
                      champs = "lignes (total)"))
.cl_c3l <- cc$classer_formulations(.doc_c3, cc$verifier_decomptes(.doc_c3, list(m = c("lignes (total)" = 50)), .reg_c3l),
                                   list())
verifier("C3 : verifiee seulement a la position d'un groupe capturant ; nombre non capture dans l'etendue d'une phrase -> NON CLASSEE",
         identical(.v_c3$pos_cap, 5L) &&
           identical(.cl_c3$formulations$formulation, c("50 lignes", "7 lignes")) &&
           identical(.cl_c3$formulations$statut, c("verifiee", "NON CLASSEE")) &&
           identical(.cl_c3l$formulations$statut, c("verifiee", "NON CLASSEE")))
verifier("C3 : registre dont le nombre de groupes capturants differe du nombre de champs -> erreur explicite",
         grepl("groupe(s) capturant(s)", tryCatch({
           cc$verifier_decomptes(.doc_c3, list(m = c("lignes (total)" = 50)),
                                 list(list(id = "x", methode = "m", motif = paste0("des ", cc$N_, " lignes"),
                                           champs = c("a", "b")))); ""
         }, error = function(e) conditionMessage(e)), fixed = TRUE))

## --- Audit de #75, C2 : qualificatif intercale, mode mathematique, cent ----
verifier("nombre_fr : jusqu'a cent (soixante-dix, soixante-et-onze, quatre-vingts, quatre-vingt-dix-neuf, cent)",
         identical(unname(vapply(c("soixante-dix", "soixante-et-onze", "quatre-vingts", "quatre-vingt",
                                   "quatre-vingt-un", "quatre-vingt-dix-neuf", "cent", "vingts"),
                                 cc$nombre_fr, numeric(1))),
                   c(70, 71, 80, 80, 81, 99, 100, NA)))
.doc_c2 <- c("On compte $6$ lignes, puis quatre-vingts lignes et quatre-vingt-dix-neuf entr\u00e9es ;",
             "les cinq autres lignes, les deux derni\u00e8res entr\u00e9es, les trois autres m\u00eames tests ;",
             "mais six grandes lignes et deux cents lignes ne sont pas lues.")
.inv_c2 <- cc$inventaire_decomptes(.doc_c2)
verifier("Inventaire C2 : $6$ lignes, quatre-vingts lignes, quatre-vingt-dix-neuf entrees, un ou deux qualificatifs intercales",
         identical(.inv_c2$formulation,
                   c("6 lignes", "quatre-vingts lignes", "quatre-vingt-dix-neuf entr\u00e9es", "cinq autres lignes",
                     "deux derni\u00e8res entr\u00e9es", "trois autres m\u00eames tests")) &&
           identical(unname(vapply(sub(" .*$", "", .inv_c2$formulation), cc$nombre_fr, numeric(1))),
                     c(6, 80, 99, 5, 2, 3)))
.id_r <- "prime : lignes de base r hors suites (p-value de Monte-Carlo)"
.reg_r <- Filter(function(a) identical(a$id, .id_r), cc$DECOMPTES)
.doc_r <- c("Les six autres lignes de la base \u00ab ratios bruts \u00bb ont leur p-value de Monte-Carlo dans tous les",
            "r\u00e9gimes ; elle n'est retenue qu'\u00e0 $\\hat\\pi_t$ variable.")
.g_r <- list(premium = c("base r hors suites" = 5, "base r hors suites avec p_mc" = 5))
.v_r <- cc$verifier_decomptes(.doc_r, .g_r, .reg_r)
.cl_r <- cc$classer_formulations(.doc_r, .v_r, list())
verifier("C2 : decompte faux apres un qualificatif intercale (six autres lignes, mesure 5) -> ECART sur les deux grandeurs, formulation verifiee",
         length(.reg_r) == 1L && identical(.v_r$annonce, c(6, 6)) && identical(.v_r$statut, c("ECART", "ECART")) &&
           identical(.cl_r$formulations$formulation, "six autres lignes") &&
           identical(.cl_r$formulations$statut, "verifiee"))
verifier("C2 : meme phrase juste (cinq), une ligne de base r hors suites sans p_mc -> ECART sur la seconde grandeur",
         identical(cc$verifier_decomptes(sub("six", "cinq", .doc_r),
                                         list(premium = c("base r hors suites" = 5, "base r hors suites avec p_mc" = 4)),
                                         .reg_r)$statut, c("ok", "ECART")))
# La grandeur compte les p_mc non NA, pas la nature de la p retenue : une
# ligne restituee en diagnostic (R15, #303) garde sa p_mc et n'a pas de nature_p.
verifier("grandeurs_moteur : lignes de base r hors test des suites, et parmi elles celles qui ont une p_mc (retenue ou non)",
         {
           lr <- list(list(base = "r", test = "Test des suites sur ratios bruts", nature_p = "exacte", p_mc = 0.5),
                      list(base = "r", test = "Grubbs sur ratios bruts", nature_p = "Monte-Carlo (bootstrap parametrique)", p_mc = 0.1),
                      list(base = "r", test = "sup-F sur ratios bruts", nature_p = NA_character_, p_mc = 0.2),
                      list(base = "r", test = "DW sur ratios bruts", nature_p = "asymptotique (x)", p_mc = NA_real_),
                      list(base = "z", test = "Grubbs", nature_p = "Monte-Carlo (bootstrap parametrique)", p_mc = 0.3))
           g <- cc$grandeurs_moteur(lr)
           isTRUE(all(unname(g[c("base r hors suites", "base r hors suites avec p_mc")]) == c(3, 2)))
         })
# Issue #111 (decision du mainteneur, critere "5 + 1 + 2") : des huit
# exemptions de provenance, deux restaient (provenance indirecte), avec leur
# risque residuel ecrit ; les six autres sont des phrases du registre.
# Issue #232 : celle de .fisher_combine() devient une phrase verifiee du
# registre (graphe d'appels du moteur) ; reste le noeud (q4) de M3.
# Issue #302 : les deux phrases sur .shapiro_sur() sortent du registre
# (une fonction, une entree) : quatre phrases directes de provenance.
verifier("Exemptions de provenance : une restante (noeud du schema), motif ecrivant le risque residuel (#111, #232)",
         sum(vapply(cc$EXEMPTES_DECOMPTES, function(e) grepl("risque residuel", e$motif, fixed = TRUE), logical(1))) == 1L &&
           sum(startsWith(vapply(cc$DECOMPTES, `[[`, "", "id"), "provenance : ")) == 4L &&
           sum(startsWith(vapply(cc$DECOMPTES, `[[`, "", "id"), "provenance indirecte : ")) == 1L &&
           !any(grepl("fisher", vapply(cc$EXEMPTES_DECOMPTES, `[[`, "", "contexte"), ignore.case = TRUE)))
# Issue #232 : appelants directs lus dans le graphe d'appels (all.names du
# corps), lignes servies comptees par famille et hors famille, phrase du
# graphe Merz-Wuthrich verifiee ; mutations "4 tests M1" et "2 tests M2"
# detectees.
verifier("appelants_directs (#232) : fonctions qui appellent f, f exclue, noms tries, non-fonctions ignorees",
         {
           e <- new.env()
           e$.f <- function(p) sum(p)
           e$b <- function(x) .f(x) + 1
           e$a <- function(x) { y <- .f(x); y }
           e$c <- function(x) x
           e$d <- 3
           identical(cc$appelants_directs(e, ".f"), c("a", "b")) &&
             identical(cc$appelants_directs(e, "absente"), character(0))
         })
# Point m5 de #317 : le schema Merz-Wuthrich porte la ligne de famille (#297)
# dans un noeud a part ; les noeuds M1 et M2 sont verifies hors cette ligne.
verifier("grandeurs_moteur (#317, m5) : 'famille Mk hors p de famille' exclut la seule ligne engine_p_famille ; noeuds M1 et M2 du registre y sont rattaches",
         {
           lg <- list(list(famille = "M1. a", fonction = "f1"), list(famille = "M1. a", fonction = "f2"),
                      list(famille = "M1. a", fonction = "engine_p_famille"),
                      list(famille = "M2. b", fonction = "engine_p_famille"),
                      list(famille = "LC. c", fonction = "engine_p_famille"))
           g <- cc$grandeurs_moteur(lg)
           ch <- function(id) cc$DECOMPTES[[which(vapply(cc$DECOMPTES, `[[`, "", "id") == id)]]$champs
           isTRUE(unname(g["famille M1"]) == 3) && isTRUE(unname(g["famille M1 hors p de famille"]) == 2) &&
             isTRUE(unname(g["famille M2 hors p de famille"]) == 0) &&
             isTRUE(unname(g["famille LC hors p de famille"]) == 0) &&
             identical(ch("Merz-Wuthrich : famille M1 (schema)"), "famille M1 hors p de famille") &&
             identical(ch("Merz-Wuthrich : famille M2 (schema)"), "famille M2 hors p de famille")
         })
verifier("grandeurs_moteur (#232) : lignes servies par un appelant, par famille et hors famille ; sans appelants, aucune grandeur",
         {
           lg <- list(list(famille = "M1. a", fonction = "f1"), list(famille = "M1. a", fonction = "f2"),
                      list(famille = "M1. a", fonction = "autre"), list(famille = "M2. b", fonction = "f1"),
                      list(famille = "M3. c", fonction = "autre"))
           g <- cc$grandeurs_moteur(lg, appelants = list(.fc = c("f1", "f2", "f_sans_ligne")))
           g0 <- cc$grandeurs_moteur(lg)
           isTRUE(unname(g["appel .fc famille M1"]) == 2) && isTRUE(unname(g["appel .fc hors M1"]) == 1) &&
             isTRUE(unname(g["appel .fc famille M2"]) == 1) && isTRUE(unname(g["appel .fc famille M3"]) == 0) &&
             isTRUE(unname(g["appel .fc hors M3"]) == 3) && !any(startsWith(names(g0), "appel ")) &&
             isTRUE(unname(g["appel .fc hors M1 tout en M2"]) == 1) &&
             isTRUE(unname(g["appel .fc hors M2 tout en M1"]) == 2) &&
             is.na(g[["appel .fc hors M3 tout en M1"]]) &&
             is.na(g[["appel .fc hors M1 tout en M3"]]) &&
             isTRUE(cc$grandeurs_moteur(lg, appelants = list(.fc = "f2"))[["appel .fc hors M1 tout en M3"]] == 0) &&
             is.na(cc$grandeurs_moteur(c(lg, list(list(famille = "M3. c", fonction = "f1"))),
                                       appelants = list(.fc = "f1"))[["appel .fc hors M1 tout en M2"]])
         })
.reg_fc <- Filter(function(a) startsWith(a$id, "provenance indirecte : "), cc$DECOMPTES)
.doc_fc <- c("% .fisher_combine() dessert quatre tests de M1 et un de M2 ; commentaire",
             "\\node[int] (fi)",
             "  {\\code{.fisher\\_combine()}\\\\ \\scriptsize dessert 3 tests M1 + 1 test M2};")
.g_fc <- list(reserve2 = c("appel .fisher_combine famille M1" = 3, "appel .fisher_combine hors M1 tout en M2" = 1))
verifier("Provenance indirecte (#232) : phrase du graphe trouvee et juste -> ok ; '4 tests M1' ou '2 tests M2' -> ECART",
         {
           v <- cc$verifier_decomptes(.doc_fc, .g_fc, .reg_fc)
           v4 <- cc$verifier_decomptes(sub("dessert 3 tests M1", "dessert 4 tests M1", .doc_fc, fixed = TRUE),
                                       .g_fc, .reg_fc)
           v2 <- cc$verifier_decomptes(sub("+ 1 test M2", "+ 2 tests M2", .doc_fc, fixed = TRUE), .g_fc, .reg_fc)
           cl <- cc$classer_formulations(.doc_fc, v, list())
           length(.reg_fc) == 1L && nrow(v) == 2L && all(v$statut == "ok") && identical(v$ligne, c(3L, 3L)) &&
             identical(v4$statut, c("ECART", "ok")) && identical(v2$statut, c("ok", "ECART")) &&
             identical(cl$formulations$statut, "verifiee")
         })
# Reprise de l'audit (#232) : la seconde capture ne lit plus "hors M1" mais
# les lignes servies en M2 si toutes les lignes servies hors M1 y sont ; une
# ligne servie passee de M2 a M3 fait un ecart.
verifier("Provenance indirecte (#232) : 3 lignes M1 + 1 ligne M3 servies contre '3 tests M1 + 1 test M2' -> ECART",
         {
           l13 <- c(lapply(1:3, function(i) list(famille = "M1. a", fonction = "f1")),
                    list(list(famille = "M3. c", fonction = "f1"), list(famille = "M2. b", fonction = "autre")))
           g13 <- cc$grandeurs_moteur(l13, appelants = list(.fisher_combine = "f1"))
           v13 <- cc$verifier_decomptes(.doc_fc, list(reserve2 = g13), .reg_fc)
           isTRUE(unname(g13["appel .fisher_combine hors M1"]) == 1) &&
             is.na(g13[["appel .fisher_combine hors M1 tout en M2"]]) && identical(v13$statut, c("ok", "ECART"))
         })
verifier("appelants_directs (#232) : garde par deparse() -- do.call, defaut d'argument, liste et alias -> arret",
         {
           arrete <- function(e) inherits(tryCatch(cc$appelants_directs(e, ".f"), error = function(err) err), "error")
           base_env <- function() { e <- new.env(); e$.f <- function(p) sum(p); e$a <- function(x) .f(x); e }
           e1 <- base_env(); e1$b <- function(x) do.call(".f", list(x))
           e2 <- base_env(); e2$b <- function(x, g = .f) g(x)
           e3 <- base_env(); e3$CAT <- list(k = list(stat = function(x) .f(x)))
           e4 <- base_env(); e4$fc <- e4$.f
           e0 <- base_env(); e0$c <- function(x) x
           arrete(e1) && arrete(e2) && arrete(e3) && arrete(e4) &&
             identical(cc$appelants_directs(e0, ".f"), "a") &&
             grepl("[a] differente de la recherche dans deparse() [a, b]",
                   tryCatch(cc$appelants_directs(e1, ".f"), error = conditionMessage), fixed = TRUE)
         })
# Issue #280 : garde de appelants_directs(). f n'est reconnu dans deparse()
# que comme identificateur entier (un nom plus long qui le contient n'arrete
# plus le script) ; un alias range dans une liste (deparse() n'en montre que
# le corps) arrete le script ; une chaine qui contient f l'arrete toujours
# (limite (b) ecrite, faux positif sans danger).
verifier("appelants_directs (#280) : nom plus long contenant f -> pas d'arret ; alias dans une liste -> arret ; f dans une chaine -> arret",
         {
           arrete <- function(e) inherits(tryCatch(cc$appelants_directs(e, ".f"), error = function(err) err), "error")
           base_env <- function() { e <- new.env(); e$.f <- function(p) sum(p); e$a <- function(x) .f(x); e }
           e1 <- base_env(); e1$.f2 <- function(p) p; e1$b <- function(x) .f2(x) + x.f + .f_bis(x)
           e2 <- base_env(); e2$CAT <- list(k = list(stat = e2$.f))
           e3 <- base_env(); e3$b <- function(x) paste("appel de", ".f")
           e4 <- base_env(); e4$b <- function(x) { y <- x; .f(y) }
           identical(cc$appelants_directs(e1, ".f"), "a") && identical(cc$appelants_textuels(e1, ".f"), "a") &&
             arrete(e2) && grepl("alias de .f : CAT", tryCatch(cc$appelants_directs(e2, ".f"), error = conditionMessage), fixed = TRUE) &&
             arrete(e3) && identical(cc$appelants_directs(e4, ".f"), c("a", "b"))
         })
verifier("Provenance indirecte (#232) : appelants de .fisher_combine() dans le moteur, dont .mw_fisher_x_max() sans ligne",
         {
           em <- new.env(parent = globalenv())
           sys.source(file.path(.dossier, "..", "..", "R", "engine.R"), envir = em)
           identical(cc$appelants_directs(em, ".fisher_combine"),
                     c(".mw_fisher_x_max", "mw_test_courbure", "mw_test_exposant_variance",
                       "mw_test_homogeneite_f", "mw_test_ordonnee_origine"))
         })
verifier("grandeurs_moteur (#111) : lignes par fonction, compte commun des fonctions sur z et u (NA s'ils different)",
         {
           l5 <- lapply(rep(cc$FONCTIONS_Z_ET_U, each = 2), function(f) list(fonction = f))
           g <- cc$grandeurs_moteur(c(l5, list(list(fonction = "test_lm_complet"), list(fonction = "test_lm_complet"))))
           g2 <- cc$grandeurs_moteur(l5[-1])
           g3 <- cc$grandeurs_moteur(list(list(test = "sans champ fonction")))
           isTRUE(unname(g["fonction test_lm_complet"]) == 2) && isTRUE(unname(g["fonction stat_dw"]) == 2) &&
             isTRUE(unname(g["fonctions z et u (compte commun)"]) == 2) &&
             is.na(g2[["fonctions z et u (compte commun)"]]) &&
             isTRUE(unname(g3["fonctions z et u (compte commun)"]) == 0) &&
             !any(startsWith(names(g3), "fonction "))
         })
.reg_p <- Filter(function(a) startsWith(a$id, "provenance : "), cc$DECOMPTES)
.doc_p <- c("\\code{test\\_lm\\_complet()} & LN & Student sur la constante, Student sur la",
            "pente, Fisher global, $R^2$~: \\textbf{trois entr\u00e9es issues d'un seul appel} \\\\",
            "\\caption{Hypoth\u00e8se H1. \\code{test\\_lm\\_complet()} alimente \\textbf{trois}",
            "entr\u00e9es de la table des tests}.",
            "Une fonction, plusieurs tests & \\code{test\\_lm\\_complet()} (3 entr\u00e9es),",
            "\\code{stat\\_dw()}, \\code{test\\_runs()},",
            "\\code{stat\\_supF()}, \\code{stat\\_cusum()} et \\code{test\\_grubbs()} (2 entr\u00e9es",
            "chacune, sur $z_t$)")
.g_p <- list(premium = c("fonction test_lm_complet" = 3,
                         "fonctions z et u (compte commun)" = 2))
.g_p$reserve1 <- .g_p$premium
verifier("Provenance (#111) : quatre phrases trouvees et justes -> ok ; compte commun NA -> ECART ; 'quatre' pour 3 -> ECART",
         {
           v <- cc$verifier_decomptes(.doc_p, .g_p, .reg_p)
           g_na <- .g_p; g_na$premium["fonctions z et u (compte commun)"] <- NA_real_
           v_na <- cc$verifier_decomptes(.doc_p, g_na, .reg_p)
           v4 <- cc$verifier_decomptes(sub("(3 entr", "(4 entr", .doc_p, fixed = TRUE), .g_p, .reg_p)
           length(.reg_p) == 4L && nrow(v) == 8L && all(v$statut == "ok") &&
             identical(v_na$statut[v_na$grandeur == "premium : fonctions z et u (compte commun)"], "ECART") &&
             identical(sort(unique(v4$statut[grepl("tableau des portees", v4$assertion) &
                                               grepl("test_lm_complet", v4$assertion)])), "ECART")
         })
verifier("Registre et exemptions du script : identifiants uniques, motif ecrit pour chaque exemption",
         !anyDuplicated(vapply(cc$DECOMPTES, `[[`, "", "id")) &&
           !anyDuplicated(vapply(cc$EXEMPTES_DECOMPTES, `[[`, "", "id")) &&
           all(nzchar(vapply(cc$EXEMPTES_DECOMPTES, `[[`, "", "motif"))))
verifier("grandeurs_moteur : base, variante, suites, grandeur rivee, sans objet, p exacte hors base r, famille x type, res$controles",
         {
           lg <- list(list(famille = "E. x", type = "test", base = "z", test = "Test des suites (x)", p_exacte = 0.5),
                      list(famille = "E. x", type = "test", base = "r", test = "Test des suites sur ratios bruts",
                           p_exacte = 0.5, detail = "a. CONTROLE SANS OBJET ICI : b"),
                      list(famille = "E. x", type = "diagnostic", base = "commun", variante = "secondaire",
                           detail = "Grandeur rivee par l'estimation : c", p_exacte = NA_real_))
           g <- cc$grandeurs_moteur(lg, controles = list(list(famille = "A. y"), list(famille = "H. z")))
           isTRUE(all(unname(g[c("base z", "base r", "variante secondaire", "lignes du test des suites",
                                 "grandeur rivee", "detail sans objet ici", "p exacte hors base r",
                                 "famille E. type test", "famille E. type diagnostic",
                                 "controles (total)", "controles famille H.")]) ==
                        c(1, 1, 1, 2, 1, 1, 1, 2, 1, 2, 1)))
         })
verifier("grandeurs_moteur : p exacte hors base r retenue, lignes non applicables a volumes constants (#59)",
         {
           lg <- list(list(base = "z", p_exacte = 0.5, nature_p = "exacte"),
                      list(base = "commun", p_exacte = 0.5, nature_p = "Monte-Carlo (bootstrap parametrique)"),
                      list(base = "r", p_exacte = 0.5, nature_p = "exacte"),
                      list(base = "commun", type = "non applicable",
                           detail = "volumes x_t constants a la tolerance relative TOL_DELTA_BORD = 1e-06 pres"),
                      list(base = "commun", type = "non applicable", detail = "autre motif ; volumes x_t constants a la tolerance relative"))
           g <- cc$grandeurs_moteur(lg)
           isTRUE(all(unname(g[c("p exacte hors base r", "p exacte hors base r retenue",
                                 "non applicable volumes constants")]) == c(2, 1, 1)))
         })
.reg_59 <- Filter(function(a) grepl("(#59)", a$id, fixed = TRUE), cc$DECOMPTES)
.doc_59 <- c("(fiche \\ref{fiche:position-delta}), et treize lignes d'\\code{usp\\_tests()} sont restitu\u00e9es",
             "\u00ab~non applicable~\u00bb, sans verdict")
verifier("Registre (#59) : treize lignes non applicables, mesurees sur les deux executions a volumes constants",
         length(.reg_59) == 1L &&
           identical(cc$verifier_decomptes(.doc_59, list(premium_vc = c("non applicable volumes constants" = 13),
                                                          reserve1_vc = c("non applicable volumes constants" = 12)),
                                           .reg_59)$statut, c("ok", "ECART")))
verifier("grandeurs_code : tailles des catalogues et lignes Merz-Wuthrich sur residus",
         identical(cc$grandeurs_code(list(USP_CATALOGUE_MC = list(a = 1, b = 2), MW_CATALOGUE_MC = list(c = 3),
                                          .MW_LIGNES_RESIDUS = list(M1 = "u", M2 = c("v", "w")))),
                   c("catalogue USP" = 2L, "catalogue MW" = 1L, "lignes MW sur residus" = 3L)))

## --- Familles --------------------------------------------------------------
verifier("familles_produites : champ famille a toute profondeur, sans doublon",
         identical(cc$familles_produites(list(tests = list(list(famille = "B. x"), list(famille = "B. x")),
                                              controles = list(list(famille = "A. y")))),
                   c("B. x", "A. y")))

## --- Exemptions nominatives (decision Q-O3) --------------------------------
doc_ex <- c("\\code{R/engine.R} & Contenu &",
            "Toute primitive Shiny (\\code{input\\$}, \\code{reactive()},",
            "\\code{render*()}) \\\\", "Ligne sans rapport.", "Autre ligne.",
            "Ailleurs, \\code{reactive()} cite hors du tableau.")
cit_ex <- cc$citations_fonctions(cc$extraire_codes(doc_ex))
st_ex <- c(reactive = "INTROUVABLE", "render*" = "INTROUVABLE")
ex_reg <- list(list(nom = "reactive", contexte = "Toute primitive Shiny", fenetre = 2L, motif = "m1"),
               list(nom = "render*", contexte = "Toute primitive Shiny", fenetre = 2L, motif = "m2"),
               list(nom = "shinyApp", contexte = "Toute primitive Shiny", fenetre = 2L, motif = "m3"))
ex <- cc$appliquer_exemptions(cit_ex, st_ex, doc_ex, ex_reg)
verifier("Exemption appliquee : reactive() l.2 et render*() l.3 (contexte a la ligne precedente) exemptees",
         identical(ex$exemptees$nom, c("reactive", "render*")) && identical(ex$exemptees$ligne, 2:3) &&
           identical(ex$exemptees$motif, c("m1", "m2")))
verifier("Exemption ancree sur son contexte : reactive() hors de la fenetre du contexte (l.6) reste un ecart",
         identical(ex$ecarts$nom, "reactive") && identical(ex$ecarts$lignes, "6"))
verifier("Exemption perimee (aucune citation introuvable correspondante) signalee",
         identical(ex$perimees$nom, "shinyApp"))
ex2 <- cc$appliquer_exemptions(cit_ex, c(reactive = "moteur ou affichage", "render*" = "INTROUVABLE"),
                               doc_ex, ex_reg[1:2])
verifier("Exemption d'un nom devenu trouvable : perimee, pas d'ecart pour ce nom",
         identical(ex2$perimees$nom, "reactive") && !nrow(ex2$ecarts))
# Issue #86 : un nom exempte est juge sans consulter les paquets. Simule avec
# tools (installe avec R, non attache par Rscript) a la place de shiny :
# file_ext() et le joker file_* ne sont trouves que dans le paquet.
.env86 <- new.env(parent = globalenv())
.ex86 <- list(list(nom = "file_ext", contexte = "x", fenetre = 0L, motif = "m"),
              list(nom = "file_*", contexte = "x", fenetre = 0L, motif = "m"))
.st86 <- cc$statuts_citations(c("file_ext", "file_*", "md5sum"), .env86, paquets = "tools", exemptions = .ex86)
.st86_sans <- cc$statuts_citations(c("file_ext", "file_*"), .env86, paquets = "tools", exemptions = list())
verifier("Issue #86 (temoin) : sans exemption, file_ext() et file_*() sont trouves dans le paquet tools",
         identical(.st86_sans[["file_ext"]], "paquet tools") && startsWith(.st86_sans[["file_*"]], "joker ("))
verifier("Issue #86 : nom et joker exemptes juges sans paquet (INTROUVABLE), nom non exempte trouve dans le paquet",
         identical(unname(.st86), c("INTROUVABLE", "INTROUVABLE", "paquet tools")))
verifier("Liste EXEMPTES_CODE du script, objet fonction : reactive et render*, motif de la colonne Interdit",
         identical(vapply(cc$exemptions_objet("fonction"), `[[`, "", "nom"), c("reactive", "render*")) &&
           all(grepl("Interdit", vapply(cc$exemptions_objet("fonction"), `[[`, "", "motif"))))
verifier("Issue #160 : chaque exemption de EXEMPTES_CODE a un objet fonction, constante ou champ ; celles de constante et de champ sont des mentions historiques",
         all(vapply(cc$EXEMPTES_CODE, function(e) e$objet %in% c("fonction", "constante", "champ"), NA)) &&
           all(grepl("^mention historique", vapply(c(cc$exemptions_objet("constante"), cc$exemptions_objet("champ")),
                                                   `[[`, "", "motif"))))
verifier("Issue #160 : exemptions_objet() -- une exemption sans champ objet est une exemption de fonction",
         identical(length(cc$exemptions_objet("fonction", list(list(nom = "f"), list(nom = "K", objet = "constante")))), 1L))

## --- Colonne "Cle MC" de l'index des fonctions (issue #91) ----------------
doc_mc <- c("\\code{A} & x \\\\",
            "\\begin{longtable}{ll}",
            "\\textbf{Test} & \\textbf{Cl\u00e9 MC} \\\\",
            "\\endfirsthead",
            "\\multicolumn{2}{l}{\\textit{Suite page suivante}} \\\\",
            "\\endlastfoot",
            "\\multicolumn{2}{l}{\\textbf{Hypothèse H1}} \\\\",
            "\\midrule",
            "Student & \\code{test\\_intercept()} (Dallal \\& Wilkinson) & \\code{Intercept} \\\\",
            "Spearman & \\code{stats::cor.test()} & \\code{SpearVol} /",
            "\\code{SpearTps} \\\\",
            "TOST & \\code{test\\_tost\\_intercept()} & --- \\\\",
            "\\multicolumn{2}{l}{\\textbf{Méthode Merz--Wüthrich --- M1}} \\\\",
            "Pente & \\code{.mw\\_lm\\_intra()} & \\code{Intercept} \\\\",
            "Bootstrap & \\code{mw\\_bootstrap()} & toutes les clés ci-dessus \\\\",
            "\\end{longtable}")
cles_mc <- cc$cles_mc_index(doc_mc)
verifier("cles_mc_index : cles de la derniere colonne apres \\endlastfoot, methode de l'intertitre, ligne exacte",
         identical(cles_mc$cle, c("Intercept", "SpearVol", "SpearTps", "Intercept")) &&
           identical(cles_mc$methode, c("USP", "USP", "USP", "MW")) &&
           identical(cles_mc$ligne, c(9L, 10L, 11L, 14L)))
verifier("cles_mc_index : NULL si le tableau a en-tete Cle MC est absent",
         is.null(cc$cles_mc_index(doc_mc[-3])))
.cat_mc <- list(USP = c("Intercept", "SpearVol", "SpearTps"), MW = c("PenteIntra", "Origine"))
e_mc <- cc$verifier_cles_mc(cles_mc, .cat_mc)
verifier("Issue #91 : cle USP (Intercept) citee sous un intertitre Merz--Wuthrich signalee, avec son catalogue d'origine",
         identical(e_mc$cle, "Intercept") && identical(e_mc$ligne, 14L) &&
           identical(e_mc$motif, "absente du catalogue MW (cle du catalogue USP)"))
verifier("verifier_cles_mc : cle hors de toute section signalee ; aucune cle, aucun ecart",
         identical(cc$verifier_cles_mc(data.frame(ligne = 1L, cle = "SW", methode = NA_character_,
                                                  stringsAsFactors = FALSE), .cat_mc)$motif,
                   "hors de toute section de methode") &&
           !nrow(cc$verifier_cles_mc(cles_mc[0, ], .cat_mc)))
verifier("cles_mc_index : toutes les rangees terminees -> attribut non_terminee a NA",
         identical(attr(cles_mc, "non_terminee"), NA_integer_))
# Audit R3 : une rangee terminee par \\[2pt] ou \\* ne doit pas fusionner
# avec la suivante (la cle MW mal placee etait alors avalee en silence).
.doc_esp <- doc_mc
.doc_esp[14] <- "Pente & \\code{.mw\\_lm\\_intra()} & \\code{Intercept} \\\\[2pt]"
.doc_esp[12] <- "TOST & \\code{test\\_tost\\_intercept()} & --- \\\\*"
.cles_esp <- cc$cles_mc_index(.doc_esp)
verifier("Fin de rangee \\\\[2pt] et \\\\* reconnues : memes cles, cle USP sous M1 (l.14) toujours signalee",
         identical(.cles_esp$cle, cles_mc$cle) && identical(.cles_esp$methode, cles_mc$methode) &&
           identical(cc$verifier_cles_mc(.cles_esp, .cat_mc)$ligne, 14L) &&
           is.na(attr(.cles_esp, "non_terminee")))
.doc_nt <- doc_mc
.doc_nt[15] <- "Bootstrap & \\code{mw\\_bootstrap()} & \\code{Origine}"
verifier("Rangee non terminee avant \\end{longtable} signalee (attribut non_terminee = ligne de debut)",
         identical(attr(cc$cles_mc_index(.doc_nt), "non_terminee"), 15L))

## --- Seuil de B (structure de la table des tests dependante de B) ---------
.err <- function(expr) tryCatch({ expr; NA_character_ }, error = function(e) conditionMessage(e))
verifier("B_MIN = B_MIN_USAGE = 99, lu dans R/engine.R (minimum admis par run_engine(), au-dessus de length(usp_b) > 20)",
         identical(cc$B_MIN, 99L) && identical(cc$B_MIN, as.integer(B_MIN_USAGE)) && cc$B_MIN > 20L)
verifier("valider_B : 99 et \"999\" acceptes, renvoyes en entier",
         identical(cc$valider_B(99), 99L) && identical(cc$valider_B("999"), 999L))
verifier("valider_B : 98 et 20 refuses, message citant B_MIN_USAGE, la condition de l'IC et la ligne perdue",
         grepl("B >= B_MIN_USAGE = 99 requis", .err(cc$valider_B(98)), fixed = TRUE) &&
           grepl("B >= B_MIN_USAGE = 99 requis", .err(cc$valider_B(20)), fixed = TRUE) &&
           grepl("length(usp_b) > 20", .err(cc$valider_B(98)), fixed = TRUE) &&
           grepl("Largeur relative de l'IC bootstrap 90%", .err(cc$valider_B("1")), fixed = TRUE))
verifier("valider_B : valeurs non entieres refusees (abc, 25.5, vide)",
         all(grepl("entier attendu", c(.err(cc$valider_B("abc")), .err(cc$valider_B("25.5")),
                                       .err(cc$valider_B(""))), fixed = TRUE)))

## --- Mode --strict sur des copies mutantes du .tex (rapport en processus, #444) ----
.racine <- normalizePath(file.path(.dossier, "..", ".."))
.lancer_concordance <- function(...) {
  ancien <- setwd(.racine); on.exit(setwd(ancien))
  sortie <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                     c("tests/concordance_doc_moteur.R", ...), stdout = TRUE, stderr = TRUE))
  list(code = if (is.null(attr(sortie, "status"))) 0L else attr(sortie, "status"), sortie = sortie)
}
# Copies mutantes du .tex jugees DANS CE PROCESSUS (issue #444) : le rapport de
# concordance (concordance_executer()) est appele avec un moteur et des
# executions de run_engine() construits une seule fois (env_concordance(),
# objets_moteur_concordance()), au lieu d'un Rscript --strict par copie
# (~32 s chacun, dont plus de la moitie dans trois run_engine() a B = 99). Le
# rapport est le meme que celui du processus fils (verifie a la creation de ce
# bloc : sortie identique, octet pour octet, sur le .tex versionne et sur une
# copie mutante, issue #444). Le
# code de sortie du mode --strict est repris de n_ecarts (1 si au moins un
# ecart) ; l'appel reel de quit(status = 1) du programme principal reste
# couvert par la copie mutante du depot (#160, plus bas), lancee en
# processus, et par l'etape --strict de la CI.
.conc <- new.env()
.juger_tex <- function(fichier_tex) {
  if (is.null(.conc$objets)) {
    .conc$env <- cc$env_concordance(.racine)
    .conc$objets <- cc$objets_moteur_concordance(cc$B_MIN, .racine)
  }
  sortie <- character(0)
  n <- NA_integer_
  sortie <- utils::capture.output(
    n <- suppressWarnings(cc$concordance_executer(strict = TRUE, B = cc$B_MIN, fichier_tex = fichier_tex,
                                                  racine = .racine, env = .conc$env, objets = .conc$objets)))
  list(code = if (!is.na(n) && n > 0L) 1L else 0L, sortie = sortie)
}
.tex_mutant <- tempfile(fileext = ".tex")
writeLines(c(readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8"),
             "Mutant : \\code{fonction\\_inventee\\_xyz()}."), .tex_mutant, useBytes = TRUE)
r_mut <- .juger_tex(.tex_mutant)
unlink(.tex_mutant)
verifier("--strict echoue (code 1) sur un nom invente dans une copie du .tex, signale comme ecart non exempte",
         r_mut$code == 1L && any(grepl("^    fonction_inventee_xyz\\(\\) ", r_mut$sortie)) &&
           any(grepl("non exempte", r_mut$sortie)))
verifier("Recapitulatif de la section 1 sur la copie mutante : 1 nom INTROUVABLE non exempte",
         any(grepl("^  INTROUVABLE non exempte +1$", r_mut$sortie)))
# Issue #91 : regression reelle (e2eabea) reinjectee dans une copie du .tex,
# la cle MW PenteIntra remplacee par la cle USP Intercept sur la ligne M1,
# rangee terminee par \\[2pt] (essai A de l'audit R3 : fin de rangee avec
# espacement, qui fusionnait auparavant avec la rangee suivante).
.tex_91 <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.k91 <- grep("& \\code{PenteIntra} \\\\", .tex_91, fixed = TRUE)
.tex_mutant <- tempfile(fileext = ".tex")
writeLines(sub("& \\code{PenteIntra} \\\\", "& \\code{Intercept} \\\\[2pt]", .tex_91, fixed = TRUE),
           .tex_mutant, useBytes = TRUE)
r_91 <- .juger_tex(.tex_mutant)
unlink(.tex_mutant)
verifier("Issue #91 : --strict echoue (code 1) sur la cle USP Intercept injectee a la ligne M1 (fin \\\\[2pt]) d'une copie du .tex",
         length(.k91) == 1L && r_91$code == 1L &&
           any(grepl(sprintf("^    l\\.%-5d Intercept +absente du catalogue MW \\(cle du catalogue USP\\)$", .k91),
                     r_91$sortie)))
# Issue #75 : deux injections dans une meme copie du .tex (un seul appel du
# script) -- un decompte faux dans une phrase du registre ("Les <nombre>
# tests d'hypothese reposent tous" -> "Les onze", mesure 12 depuis #312, le
# nombre ecrit par le document n'etant pas suppose : "treize" tant que le
# .tex n'a pas suivi #312) et une formulation nouvelle ni
# verifiee ni exemptee (l'exemple de faux negatif de l'ancien en-tete,
# "51 lignes de tests pour la prime").
.tex_75 <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.rx75 <- "Les [[:alpha:]-]+ tests d'hypoth\u00e8se reposent tous"
.k75 <- grep(.rx75, .tex_75)
.tex_mutant <- tempfile(fileext = ".tex")
.k75r <- grep("Les quatre autres lignes de la base", .tex_75, fixed = TRUE)
writeLines(c(sub("Les quatre autres lignes de la base", "Les six autres lignes de la base",
                 sub(.rx75, "Les onze tests d'hypoth\u00e8se reposent tous", .tex_75), fixed = TRUE),
             "Mutant : on compte 51~lignes de tests pour la prime.",
             "Mutant : puis $6$ lignes et quatre-vingts lignes.",
             "Mutant : le lecteur refuse un tableau de deux lignes."), .tex_mutant, useBytes = TRUE)
r_75 <- .juger_tex(.tex_mutant)
unlink(.tex_mutant)
verifier("Issue #75 : --strict echoue (code 1) sur un decompte faux injecte dans une phrase du registre (annonce 11, mesure 12)",
         length(.k75) == 1L && r_75$code == 1L &&
           any(grepl(sprintf("^    \\[ECART +\\] l\\.%-5d Merz-Wuthrich : tests reposant sur le bootstrap +nature Monte-Carlo +annonce 11 +mesure 12$",
                             .k75), r_75$sortie)))
verifier("Issue #75 : formulations injectees ni verifiees ni exemptees signalees NON CLASSEES (51 lignes, $6$ lignes, quatre-vingts lignes), les autres restant classees",
         any(grepl(sprintf("^    l\\.%-5d 51 lignes ", length(.tex_75) + 1L), r_75$sortie)) &&
           any(grepl(sprintf("^    l\\.%-5d 6 lignes ", length(.tex_75) + 2L), r_75$sortie)) &&
           any(grepl(sprintf("^    l\\.%-5d quatre-vingts lignes ", length(.tex_75) + 2L), r_75$sortie)) &&
           any(grepl("^  ECART -- 3 formulation\\(s\\) ni verifiee\\(s\\)", r_75$sortie)))
verifier("Garde de contexte (constat 4 de la fin d'E0b) : --strict ne compte pas \"un tableau de deux lignes\" injecte comme ecart, et le rapporte exempte par la garde",
         any(grepl(sprintf("^      l\\.%-5d deux lignes +\\[garde : dimension d'un tableau ou d'un fichier\\]", length(.tex_75) + 3L),
                   r_75$sortie)) &&
           !any(grepl(sprintf("^    l\\.%-5d deux lignes ", length(.tex_75) + 3L), r_75$sortie)))
# Mesure 4 depuis le retrait de Ljung-Box (1) sur ratios bruts (#303) : DWr,
# supFr, CUSUMr et Grubbsr.
verifier("Audit de #75, C2 : --strict signale le decompte faux injecte apres un qualificatif intercale (six autres lignes, mesure 4)",
         length(.k75r) == 1L &&
           any(grepl(sprintf("^    \\[ECART +\\] l\\.%-5d prime : lignes de base r hors suites .* base r hors suites +annonce 6 +mesure 4$",
                             .k75r), r_75$sortie)))
r_b98 <- .lancer_concordance("--B", "98")
verifier("--B 98 refuse par le script lance (code 1, erreur explicite, moteur non execute)",
         r_b98$code == 1L && any(grepl("--B = 98 refuse", r_b98$sortie, fixed = TRUE)) &&
           !any(grepl("^=== 2", r_b98$sortie)))
# Options de ligne de commande (revue de version, 8 m-2 ; #709) : une faute de
# frappe etait ignoree et le mode rapport rendait 0.
r_opt <- .lancer_concordance("--strcit")
verifier("8 m-2 : option inconnue (--strcit) refusee par le script lance (code non nul, message), moteur non execute",
         r_opt$code != 0L && any(grepl("argument inconnu : --strcit", r_opt$sortie, fixed = TRUE)) &&
           !any(grepl("^=== ", r_opt$sortie)))
## --- Une garde par categorie d'ecart (revue de version, N8-4 ; #709) -----------
# Un code 1 sur une copie mutante ne dit pas quelles categories ont compte : le
# BILAN de la copie est compare a celui du .tex versionne (quel que soit ce
# dernier), avec une faute pour chacune de six categories ; retirer l'addition
# de l'une d'elles au decompte change la difference. Le decompte faux compte
# pour deux (la phrase du registre porte deux grandeurs). Les autres additions
# au decompte ne sont pas exercees ici (voir l'en-tete du fichier).
.bilan <- function(r) as.integer(sub("^BILAN : ([0-9]+) ecart.*$", "\\1", grep("^BILAN : ", r$sortie, value = TRUE)))
.tex_709 <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.juger_lignes <- function(l) {
  f <- tempfile(fileext = ".tex"); on.exit(unlink(f))
  writeLines(l, f, useBytes = TRUE)
  .juger_tex(f)
}
r_ref <- .juger_lignes(.tex_709)
# Trois fautes dans le .tex : decompte faux dans une phrase du registre ;
# rangee de tracabilite sans renvoi ; chemin cite inexistant.
.m709 <- sub(.rx75, "Les onze tests d'hypoth\u00e8se reposent tous", .tex_709)
.kp <- grep("(\\ref{fiche:student-pente}) &", .m709, fixed = TRUE)
.m709[.kp] <- sub("issue221-J2.md", "issue221-J9.md", .m709[.kp], fixed = TRUE)
.k709 <- grep("(\\ref{fiche:jarque-bera}) &", .m709, fixed = TRUE)
.k709 <- .k709[.k709 > grep("\\label{tab:tracabilite-puissance}", .m709, fixed = TRUE)[1L]][1L]
.m709 <- append(.m709, "Rang\u00e9e sans renvoi & x & --- \\\\", after = .k709 - 1L)
# Trois fautes hors du .tex : prefixe de famille retire de GROUPES, nom de ligne
# perime au registre de la rubrique 7, jeux de la verification positive vides.
.groupes_ini <- .conc$env$GROUPES
.registre_ini <- cc$REGISTRE_RUBRIQUE7
.hors_jeux_ini <- .conc$objets$hors_jeux
.n_hj <- sum(vapply(.registre_ini, function(r) !is.null(r$hors_jeux), logical(1)))
.i_reg <- which(vapply(.registre_ini, function(r) is.null(r$hors_jeux), logical(1)))[1L]
.conc$env$GROUPES <- .groupes_ini[names(.groupes_ini) != "M1"]
cc$REGISTRE_RUBRIQUE7[[.i_reg]]$tests <- c(.registre_ini[[.i_reg]]$tests, "Ligne perimee (709)")
.conc$objets$hors_jeux <- .hors_jeux_ini[0L, , drop = FALSE]
r_709 <- tryCatch(.juger_lignes(.m709), finally = {
  .conc$env$GROUPES <- .groupes_ini
  cc$REGISTRE_RUBRIQUE7 <- .registre_ini
  .conc$objets$hors_jeux <- .hors_jeux_ini
})
.ecart <- function(rx) any(grepl(rx, r_709$sortie))
verifier("N8-4 concordance : les six categories sont signalees sur la copie mutante",
         .ecart("^    \\[ECART +\\] .*annonce 11 +mesure") && .ecart("^  ECART -- prefixe\\(s\\) non declare") &&
           .ecart("^  ECART -- 1 ecart\\(s\\) du registre REGISTRE_RUBRIQUE7") &&
           .ecart(sprintf("^  ECART -- %d ecart\\(s\\) des declarations hors_jeux", .n_hj)) &&
           .ecart("^  ECART -- 1 ecart\\(s\\) du tableau de tracabilite") &&
           .ecart("^  ECART -- 1 chemin\\(s\\) cite\\(s\\) inexistant"))
verifier("N8-4 concordance : chacune des six categories est comptee au BILAN (difference avec le .tex versionne)",
         {
           attendu <- 6L + .n_hj
           obtenu <- .bilan(r_709) - .bilan(r_ref)
           if (.n_hj > 0L && identical(obtenu, as.integer(attendu))) TRUE
           else sprintf("difference de BILAN %s, attendue %d", obtenu, attendu)
         })
# 8 m-3 : les chemins du tableau de tracabilite ne sont plus ecrits en \code{}
# (la comparaison ne porte plus sur rien).
.deb <- grep("\\label{tab:tracabilite-puissance}", .tex_709, fixed = TRUE)[1L]
.fin <- grep("\\end{longtable}", .tex_709, fixed = TRUE); .fin <- .fin[.fin > .deb][1L]
.m_vide <- .tex_709
.m_vide[.deb:.fin] <- gsub("\\\\code\\{([^{}]*(?:/|\\.(?:R|md|csv|rds|tex|pdf))[^{}]*)\\}", "\\\\texttt{\\1}",
                           .m_vide[.deb:.fin], perl = TRUE)
r_vide <- .juger_lignes(.m_vide)
verifier("8 m-3 : aucun chemin lu dans le tableau de tracabilite -> ecart compte (code 1)",
         r_vide$code == 1L && any(grepl("cites dans la sous-section : 0 ", r_vide$sortie, fixed = TRUE)) &&
           any(grepl("ECART -- aucun chemin de fichier lu", r_vide$sortie, fixed = TRUE)) &&
           identical(.bilan(r_vide) - .bilan(r_ref), 1L))
# Natures des p retenues (#44, reprise) : exacte, sous le modele auxiliaire
# pondere (MCO avant #215), Monte-Carlo, asymptotique et sans p retenue partitionnent les lignes.
# Lignes construites en memoire (une par nature), et table du moteur sur les
# donnees de test (usp_tests() a bootstrap fictif, sans run_engine()).
verifier("grandeurs_moteur : les cinq categories de nature partitionnent les lignes (somme = total)",
         {
           cinq <- c("nature exacte", "nature modele auxiliaire pondere", "nature Monte-Carlo",
                     "nature asymptotique", "sans p-value retenue")
           lg <- lapply(c("exacte", "sous le modele auxiliaire pondere : loi de Student (poids estimes), marge fixee a priori",
                          "Monte-Carlo (bootstrap parametrique)", "asymptotique (motif)", NA),
                        function(n) list(nature_p = n, type = "test", famille = "B."))
           g <- cc$grandeurs_moteur(lg)
           xs <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
           ys <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
           fx <- usp_ajuster(xs, ys); so <- .stats_bootstrapables(fx$x, fx$y, fx$z, fx$pi)
           # delta_equiv = 150 (rho = 0.52 < 1) : la ligne TOST reste un test a
           # p retenue sous le modele auxiliaire pondere ; a la marge par
           # defaut, elle est un diagnostic depuis #298 (regle R14).
           tt <- usp_tests(fx, list(stats_obs = as.list(so), p_mc = so * 0 + 0.5,
                                    err_mc = so * 0 + 0.01), methode = "premium",
                           delta_equiv = 150)
           g2 <- cc$grandeurs_moteur(tt)
           all(g[cinq] == 1) && sum(g[cinq]) == g[["lignes (total)"]] &&
             sum(g2[cinq]) == g2[["lignes (total)"]] && g2[["nature modele auxiliaire pondere"]] >= 1
         })
# Issue #114 : rubrique 7 "Pertinence et puissance a faible T" et tableau de
# tracabilite, sur des chaines LaTeX en memoire.
.t7 <- c("\\newcommand{\\Pertinence}{\\item[7.]}",          # 1  definition : ignoree
         "\\begin{fiche}{A}", "\\label{fiche:a}%",            # 2-3
         "\\Cadre x", "\\Usage u", "\\Pertinence p",          # 4-6  rubrique 7 apres \Usage
         "\\end{fiche}",                                      # 7
         "\\begin{fiche}{B}", "\\label{fiche:b}%",            # 8-9
         "\\Usage u \\PertinenceX", "\\end{fiche}",           # 10-11 \PertinenceX : autre macro
         "\\begin{fiche}{C}", "\\label{fiche:c}%",            # 12-13
         "\\Pertinence p", "\\Usage u", "\\end{fiche}",       # 14-16 rubrique 7 avant \Usage
         "\\begin{fiche}{D}", "\\label{fiche:d}%",            # 17-18
         "\\Usage u", "\\Pertinence p", "\\Pertinence q",     # 19-21 rubrique 7 deux fois
         "\\end{fiche}",                                      # 22
         "\\begin{fiche}{E}", "Sans label", "\\Usage",        # 23-25 fiche sans label nomme
         "\\Pertinence", "\\end{fiche}",                      # 26-27
         "% \\Pertinence commentee", "\\Pertinence hors fiche", # 28-29
         "\\begin{fiche}{F}", "\\label{fiche:f}%")            # 30-31 fiche non terminee
.f7 <- cc$fiches_rubrique7(.t7)
verifier("Issue #114 : fiches_rubrique7() lit label, nombre de \\Pertinence et position par rapport a \\Usage",
         identical(.f7$label, c("fiche:a", "fiche:b", "fiche:c", "fiche:d", NA)) &&
           identical(.f7$n_pertinence, c(1L, 0L, 1L, 2L, 1L)) &&
           identical(.f7$apres_usage, c(TRUE, FALSE, FALSE, TRUE, TRUE)) &&
           identical(.f7$ligne_pertinence, c(6L, NA, 14L, 20L, 26L)))
verifier("Issue #114 : \\Pertinence hors fiche signale (definition \\newcommand et commentaire exceptes), fiche non terminee signalee",
         identical(attr(.f7, "hors_fiche"), 29L) && identical(attr(.f7, "non_terminee"), 30L))
.e7 <- cc$verifier_rubrique7(.f7, c("fiche:a", "fiche:b", "fiche:c", "fiche:z"))
.a_motif <- function(e, label, rx, ligne = NULL)
  any((if (is.na(label)) is.na(e$label) else e$label %in% label) & grepl(rx, e$motif) &
        (if (is.null(ligne)) TRUE else e$ligne %in% ligne))
verifier("Issue #114 : fiche de test sans rubrique 7 (fiche du registre) signalee",
         .a_motif(.e7, "fiche:b", "^rubrique 7 absente de la fiche$", 8L))
verifier("Issue #114 : rubrique 7 sur une fiche hors du registre (diagnostic) signalee",
         .a_motif(.e7, "fiche:d", "hors du registre", 20L))
verifier("Issue #114 : rubrique 7 avant \\Usage signalee",
         .a_motif(.e7, "fiche:c", "avant \\\\Usage", 14L))
verifier("Issue #114 : rubrique 7 presente deux fois signalee",
         .a_motif(.e7, "fiche:d", "presente 2 fois", 20L))
verifier("Issue #114 : rubrique 7 dans une fiche sans label nomme, hors fiche, fiche non terminee, label du registre introuvable",
         .a_motif(.e7, NA, "sans label nomme", 26L) && .a_motif(.e7, NA, "hors de tout environnement", 29L) &&
           .a_motif(.e7, NA, "non termine", 30L) && .a_motif(.e7, "fiche:z", "introuvable dans le document"))
verifier("Issue #114 : aucune autre signalisation (fiche:a conforme ; 8 ecarts au total)",
         !any(.e7$label %in% "fiche:a") && nrow(.e7) == 8L)
verifier("Issue #114 : fiche sans \\Usage portant la rubrique 7 signalee",
         .a_motif(cc$verifier_rubrique7(cc$fiches_rubrique7(c("\\begin{fiche}{G}", "\\label{fiche:g}", "\\Pertinence",
                                                              "\\end{fiche}")), "fiche:g"),
                  "fiche:g", "sans \\\\Usage", 3L))

.tt <- c("\\subsection{Tracabilite}", "\\label{tab:tracabilite-puissance}",                         # 1-2
         "Script \\code{tests/concordance\\_doc\\_moteur.R}, sortie \\code{docs/tableaux/}\\newline",  # 3
         "\\code{absent\\_114.md} ; \\code{tests/} puis \\code{docs/} ; \\code{p\\_min}.",             # 4
         "\\begin{longtable}{lll}", "\\textbf{Test (fiche)} & a & b \\\\", "\\endhead",                # 5-7
         "\\bottomrule", "\\endlastfoot",                                                              # 8-9
         "\\multicolumn{3}{l}{\\textbf{M\\'ethode}} \\\\", "\\midrule",                                # 10-11
         "A (\\ref{fiche:a}) & \\code{f()} & \\code{tests/outils\\_tests.R} \\\\",                     # 12
         "B, variante (\\ref{fiche:b}) & x & --- \\\\",                                                # 13
         "B (\\ref{fiche:b}) & x & --- \\\\*",                                                         # 14
         "Sans renvoi & x & --- \\\\",                                                                 # 15
         "C (\\ref{fiche:c})", "& x & \\code{tests/inexistant\\_114.R} \\\\[2pt]",                     # 16-17
         "Non terminee (\\ref{fiche:d}) & x",                                                          # 18
         "\\end{longtable}")                                                                           # 19
.rg <- cc$lignes_tracabilite(.tt)
verifier("Issue #114 : lignes_tracabilite() lit une rangee par fiche (fins \\\\, \\\\* et \\\\[..], rangee sur deux lignes), intertitre ignore",
         identical(.rg$label, c("fiche:a", "fiche:b", "fiche:b", "fiche:c")) &&
           identical(.rg$ligne, c(12L, 13L, 14L, 16L)) &&
           identical(attr(.rg, "non_reconnues"), 15L) && identical(attr(.rg, "non_terminee"), 18L))
.etr <- cc$verifier_tracabilite(.rg, c("fiche:a", "fiche:c", "fiche:e"))
verifier("Issue #114 : rangee en double signalee",
         .a_motif(.etr, "fiche:b", "citee par 2 rangees", 14L))
verifier("Issue #114 : rangee manquante (fiche a rubrique 7 sans rangee) signalee",
         .a_motif(.etr, "fiche:e", "sans rangee"))
verifier("Issue #114 : rangee pour une fiche sans rubrique 7, rangee sans renvoi et rangee non terminee signalees",
         .a_motif(.etr, "fiche:b", "sans rubrique 7", 13L) && .a_motif(.etr, NA, "Nom \\(\\\\ref", 15L) &&
           .a_motif(.etr, NA, "non terminee", 18L) && nrow(.etr) == 5L &&
           !any(.etr$label %in% c("fiche:a", "fiche:c")))
verifier("Issue #114 : lignes_tracabilite() renvoie NULL sans le label du tableau",
         is.null(cc$lignes_tracabilite(.tt[-2L])))
.ch <- cc$chemins_tracabilite(.tt)
verifier("Issue #114 : chemins cites dans la sous-section, coupe en deux \\code{} recolle, texte intercale non recolle, champs et fonctions exclus",
         identical(.ch$chemin, c("tests/concordance_doc_moteur.R", "docs/tableaux/absent_114.md", "tests/", "docs/",
                                 "tests/outils_tests.R", "tests/inexistant_114.R")) &&
           identical(.ch$ligne, c(3L, 3L, 4L, 4L, 12L, 17L)))
.mq <- cc$verifier_chemins(.ch, .racine)
verifier("Issue #114 : fichier cite inexistant signale, fichiers et dossiers existants acceptes",
         identical(.mq$chemin, c("docs/tableaux/absent_114.md", "tests/inexistant_114.R")))

.reg <- list(list(label = "fiche:a", tests = c("A1", "A2")),
             list(label = "fiche:b", tests = "B", hors_jeux = "motif"),
             list(label = "fiche:c", tests = "C"),
             list(label = "fiche:d", tests = "D"))
.lm <- data.frame(test = c("A1", "A2", "B", "C", "X", "Z"),
                  type = c("test", "diagnostic", "diagnostic", "diagnostic", "test", "diagnostic"),
                  stringsAsFactors = FALSE)
.er <- cc$verifier_registre_rubrique7(.lm, .reg)
verifier("Issue #114 : registre au moteur -- ligne de type test sans fiche, nom perime, fiche sans ligne de type test signales ; hors_jeux accepte",
         .a_motif(.er, NA, "rattachee a aucune fiche") && .er$test[is.na(.er$label)] == "X" &&
           .a_motif(.er, "fiche:d", "produit par aucune execution") &&
           .a_motif(.er, "fiche:c", "aucune ligne de type test") && nrow(.er) == 3L)
.lm$type[.lm$test == "B"] <- "test"
.reg[[4L]]$tests <- c("D", "A1")
.lm <- rbind(.lm, data.frame(test = "D", type = "diagnostic", stringsAsFactors = FALSE))
.er2 <- cc$verifier_registre_rubrique7(.lm, .reg)
verifier("Issue #114 : registre au moteur -- declaration hors_jeux perimee et ligne rattachee a deux fiches signalees",
         .a_motif(.er2, "fiche:b", "hors_jeux perimee") && .a_motif(.er2, "fiche:a, fiche:d", "plusieurs fiches"))
.labs <- vapply(cc$REGISTRE_RUBRIQUE7, `[[`, character(1), "label")
.noms <- unlist(lapply(cc$REGISTRE_RUBRIQUE7, `[[`, "tests"))
verifier("Issue #114 : registre REGISTRE_RUBRIQUE7 -- 38 fiches (53 decidees le 27/09/2026, moins fiche:fisher-global, diagnostic depuis #169, mw:m5sw, mw:m5li, diagnostics depuis #245, fiche:ljung-box-ratios-bruts, ligne retiree par #303, fiche:shapiro-wilk-sans-royston, ligne retiree, fiche:cramer-von-mises et fiche:kolmogorov-smirnov, diagnostics par decision depuis #302, fiche:breusch-pagan-1979, fiche:white, fiche:goldfeld-quandt, fiche:brown-forsythe et fiche:smirnov, diagnostics par decision depuis #299, fiche:rosner-esd, diagnostic par decision depuis #304, mw:m4ros, diagnostic depuis #300, mw:m3runs, diagnostic par decision depuis #312 ; fiche:bartels, ajoutee par #48, retiree par #659, diagnostic par decision), labels et noms uniques",
         length(.labs) == 38L && !"fiche:bartels" %in% .labs &&
           !"Test de Bartels (rangs de von Neumann)" %in% .noms &&
           !any(c("fiche:ljung-box-ratios-bruts", "fiche:shapiro-wilk-sans-royston", "fiche:cramer-von-mises",
                  "fiche:kolmogorov-smirnov", "fiche:breusch-pagan-1979", "fiche:white",
                  "fiche:goldfeld-quandt", "fiche:brown-forsythe", "fiche:smirnov",
                  "fiche:rosner-esd", "mw:m4ros", "mw:m3runs") %in% .labs) &&
           !"Test des suites sur les residus de Mack" %in% .noms &&
           !any(c("Ljung-Box (retard 1)", "Box-Pierce (retard 2)") %in% .noms) &&
           !anyDuplicated(.labs) && !anyDuplicated(.noms) &&
           all(grepl("^(fiche|mw):[a-z0-9-]+$", .labs)) && sum(startsWith(.labs, "mw:")) == 12L)
# #300 : la ligne de Rosner sur residus de Mack est un diagnostic par
# decision (Q-D1-Fi-7) ; mw:m4gr porte le nouveau nom de la ligne M4.
verifier("T300 registre REGISTRE_RUBRIQUE7 sans mw:m4ros ni sa ligne ; mw:m4gr -> ligne M4 renommee",
         !"mw:m4ros" %in% .labs && !"Cellules aberrantes multiples (ESD generalise)" %in% .noms &&
           identical(Filter(function(r) r$label == "mw:m4gr", cc$REGISTRE_RUBRIQUE7)[[1]]$tests,
                     "Cellule aberrante du triangle (residus studentises externes)"))
# T245-7 : les deux fiches M5 (diagnostics depuis #245) ne sont plus au
# registre, ni par leur label ni par le nom de leur ligne.
verifier("T245-7 registre REGISTRE_RUBRIQUE7 sans mw:m5sw ni mw:m5li ni leurs lignes",
         !any(c("mw:m5sw", "mw:m5li") %in% .labs) &&
           !any(c("Shapiro-Wilk sur les residus de Mack", "Lilliefors sur les residus de Mack") %in% .noms))
verifier("Issue #114 : jeu J2 lu dans test_controles_numeriques.R (T = 8)",
         { j <- cc$lire_jeu_j2(.racine); length(j$x) == 8L && length(j$y) == 8L })

# Issue #114 : injections dans une copie du .tex, un seul appel du script
# --strict, lignes conservees (remplacement de contenu, pas d'insertion) :
# rubrique 7 retiree d'une fiche de test (RESET), ajoutee a un diagnostic
# (R2), deplacee avant \Usage (Durbin-Watson), doublee (Mann-Kendall) ; rangee
# Lilliefors remplacee par un double de la rangee Jarque-Bera ; fichier cite
# inexistant (issue221-J2.md -> issue221-J9.md sur la rangee de la pente ;
# rangee Fisher retiree par #169). White et Goldfeld-Quandt, d'abord visees
# ici, sont des diagnostics par decision depuis #299 (plus de \Pertinence) :
# les injections portent sur Durbin-Watson et Mann-Kendall.
.tex_114 <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.bornes <- function(lab) {
  d <- grep(sprintf("\\label{%s}", lab), .tex_114, fixed = TRUE)
  f <- grep("\\end{fiche}", .tex_114, fixed = TRUE); c(d - 1L, f[f > d][1L])
}
.dans <- function(lab, rx) { b <- .bornes(lab); k <- grep(rx, .tex_114); k[k > b[1L] & k < b[2L]] }
.m <- .tex_114
.k_reset <- .dans("fiche:reset", "^\\\\Pertinence\\s*$"); .m[.k_reset] <- ""
.b_r2 <- .bornes("fiche:r2"); .m[.b_r2[2L] - 1L] <- paste(.m[.b_r2[2L] - 1L], "\\Pertinence")
.k_white <- .dans("fiche:durbin-watson", "^\\\\Pertinence\\s*$"); .k_white_h <- .dans("fiche:durbin-watson", "^\\\\Hzero")
.m[.k_white] <- ""; .m[.k_white_h] <- paste(.m[.k_white_h], "\\Pertinence")
.k_gq <- .dans("fiche:mann-kendall", "^\\\\Pertinence\\s*$"); .m[.k_gq] <- "\\Pertinence \\Pertinence"
.k_li <- grep("(\\ref{fiche:lilliefors}) &", .tex_114, fixed = TRUE)
.k_jb <- grep("(\\ref{fiche:jarque-bera}) &", .tex_114, fixed = TRUE)
.m[.k_li] <- .tex_114[.k_jb]
.k_fi <- grep("(\\ref{fiche:student-pente}) &", .tex_114, fixed = TRUE)
.m[.k_fi] <- sub("issue221-J2.md", "issue221-J9.md", .m[.k_fi], fixed = TRUE)
.tex_mutant <- tempfile(fileext = ".tex")
writeLines(.m, .tex_mutant, useBytes = TRUE)
r_114 <- .juger_tex(.tex_mutant)
unlink(.tex_mutant)
.sortie_a <- function(ligne, label, rx) {
  lig <- gsub("?", "\\?", sprintf("%-5s", if (is.na(ligne)) "?" else ligne), fixed = TRUE)
  any(grepl(sprintf("^    l\\.%s %-34s %s", lig, label, rx), r_114$sortie))
}
verifier("Issue #114 : injections localisees dans la copie du .tex (une ligne chacune)",
         all(lengths(list(.k_reset, .k_white, .k_white_h, .k_gq, .k_li, .k_jb, .k_fi)) == 1L) &&
           !is.na(.b_r2[2L]) && .m[.k_fi] != .tex_114[.k_fi])
verifier("Issue #114 : --strict echoue (code 1) sur les injections de rubrique 7 et du tableau",
         r_114$code == 1L)
verifier("Issue #114 : --strict signale la fiche de test privee de rubrique 7 (RESET)",
         .sortie_a(.bornes("fiche:reset")[1L], "fiche:reset", "rubrique 7 absente de la fiche$"))
verifier("Issue #114 : --strict signale la rubrique 7 sur un diagnostic (R2)",
         .sortie_a(.b_r2[2L] - 1L, "fiche:r2", "rubrique 7 sur une fiche hors du registre"))
verifier("Issue #114 : --strict signale la rubrique 7 avant \\Usage (Durbin-Watson) et en double (Mann-Kendall)",
         .sortie_a(.k_white_h, "fiche:durbin-watson", "rubrique 7 avant \\\\Usage") &&
           .sortie_a(.k_gq, "fiche:mann-kendall", "rubrique 7 presente 2 fois"))
verifier("Issue #114 : --strict signale le tableau -- rangee en double, rangee manquante, rangee d'une fiche sans rubrique 7, fiche a rubrique 7 sans rangee",
         .sortie_a(max(.k_li, .k_jb), "fiche:jarque-bera", "fiche citee par 2 rangees") &&
           .sortie_a(NA, "fiche:lilliefors", "fiche a rubrique 7 sans rangee") &&
           .sortie_a(grep("(\\ref{fiche:reset}) &", .tex_114, fixed = TRUE), "fiche:reset", "rangee pour une fiche sans rubrique 7") &&
           .sortie_a(NA, "fiche:r2", "fiche a rubrique 7 sans rangee"))
verifier("Issue #114 : --strict signale le fichier cite inexistant (issue221-J9.md), et lui seul",
         any(grepl(sprintf("^    l\\.%-5d docs/tableaux/20261008-issue221-J9\\.md$", .k_fi), r_114$sortie)) &&
           any(grepl("^  ECART -- 1 chemin\\(s\\) cite\\(s\\) inexistant\\(s\\)", r_114$sortie)))

## --- Issue #113 : "vingt et un" non compose, compositions invalides ---------
verifier("Issue #113 : nombre_fr() lit les graphies traditionnelle et rectifiee (vingt et un, vingt et une, soixante et onze, trente-et-un)",
         identical(unname(vapply(c("vingt et un", "Vingt  et une", "soixante et onze", "trente-et-un", "soixante-dix-sept",
                                   "quatre-vingt-onze", "quatre-vingt-une"), cc$nombre_fr, numeric(1))),
                   c(21, 21, 71, 31, 77, 91, 81)))
verifier("Issue #113 : compositions invalides lues NA (dix-dix, cent-cent, deux-trois, quatre-vingt-et-un, soixante-onze), plus additionnees",
         all(is.na(vapply(c("dix-dix", "cent-cent", "deux-trois", "quatre-vingt-et-un", "soixante-onze", "vingt et deux"),
                          cc$nombre_fr, numeric(1)))))
verifier("Issue #113 : table des graphies valides -- chaque entier de 1 a 100 au moins une fois, aucune graphie en double",
         all(1:100 %in% cc$NOMBRES_FR_VALIDES) && !anyDuplicated(names(cc$NOMBRES_FR_VALIDES)) &&
           all(cc$NOMBRES_FR_VALIDES %in% 1:100))
.doc_113 <- c("On compte vingt et une lignes, puis soixante et onze entr\u00e9es ;",
              "mais deux et trois tests, et dix-dix lignes.")
.inv_113 <- cc$inventaire_decomptes(.doc_113)
verifier("Issue #113 : inventaire -- vingt et une lignes lu 21 (et non une lignes lu 1), soixante et onze entrees lu 71",
         identical(.inv_113$formulation[1:2], cc$vers_utf8(c("vingt et une lignes", "soixante et onze entr\u00e9es"))) &&
           identical(unname(vapply(sub(" [^ ]+$", "", .inv_113$formulation[1:2]), cc$nombre_fr, numeric(1))), c(21, 71)))
verifier("Issue #113 : inventaire -- un et de coordination ne soude pas deux nombres (trois tests) ; composition invalide inventoriee entiere, lue NA",
         identical(.inv_113$formulation[3:4], c("trois tests", "dix-dix lignes")) &&
           is.na(cc$nombre_fr("dix-dix")))
verifier("Issue #113 : MOT_NOMBRE en ASCII (motifs du registre non corrompus sous une locale C)",
         !grepl("[^ -~]", cc$MOT_NOMBRE, perl = TRUE))

verifier("Issue #113 (reprise, C2) : quatre-vingt et une, cent vingt et un, cent deux inventories entiers et lus NA (plus lus 1, 21, 2) ; cent tests lu 100",
         {
           .d <- "quatre-vingt et une lignes ; cent vingt et un tests ; cent deux lignes ; cent tests."
           .i <- cc$inventaire_decomptes(.d)
           identical(.i$formulation, c("quatre-vingt et une lignes", "cent vingt et un tests", "cent deux lignes", "cent tests")) &&
             identical(unname(vapply(sub(" [^ ]+$", "", .i$formulation), cc$nombre_fr, numeric(1))), c(NA, NA, NA, 100))
         })

## --- Issue #113 : locale C/POSIX ------------------------------------------
# Les fonctions d'extraction, appliquees au .tex versionne dans un processus
# lance sous LC_ALL=C, rendent les memes objets qu'ici ; ecrire() y sort les
# octets UTF-8. Le processus fils ne lance pas le moteur (quelques secondes).
.extraction_113 <- function(env, tex) {
  v <- env$verifier_decomptes(tex, list())
  list(codes = env$extraire_codes(tex), inv = env$inventaire_decomptes(tex), v = v,
       cl = env$classer_formulations(tex, v), mc = env$cles_mc_index(tex), f7 = env$fiches_rubrique7(tex),
       tr = env$lignes_tracabilite(tex), ch = env$chemins_tracabilite(tex),
       cm = env$citations_majuscules(env$extraire_codes(tex)), chc = env$chemins_champs(env$extraire_codes(tex)),
       n = vapply(c("vingt et un", "quatre-vingt-dix-neuf", "dix-dix"), env$nombre_fr, numeric(1)))
}
.tex_113 <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.ref_113 <- .extraction_113(cc, .tex_113)
.rds_113 <- tempfile(fileext = ".rds"); .r_113 <- tempfile(fileext = ".R")
writeLines(c(sprintf("cc <- new.env(); sys.source(%s, envir = cc)", deparse(file.path(.racine, "tests", "concordance_doc_moteur.R"))),
             sprintf("tex <- readLines(%s, warn = FALSE, encoding = 'UTF-8')",
                     deparse(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"))),
             paste(".extraction_113 <-", paste(deparse(.extraction_113), collapse = "\n")),
             sprintf("saveRDS(.extraction_113(cc, tex), %s)", deparse(.rds_113)),
             "cc$ecrire('Cl\\u00e9 MC : entr\\u00e9es\\n')"), .r_113)
.lc_113 <- Sys.getenv("LC_ALL", unset = NA)
Sys.setenv(LC_ALL = "C")
.sortie_113 <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), .r_113, stdout = TRUE, stderr = TRUE))
if (is.na(.lc_113)) Sys.unsetenv("LC_ALL") else Sys.setenv(LC_ALL = .lc_113)
.obj_113 <- if (file.exists(.rds_113)) readRDS(.rds_113) else NULL
unlink(c(.rds_113, .r_113))
verifier("Issue #113 : sous LC_ALL=C, extraction du .tex versionne sans erreur (citations, decomptes, cles MC, rubrique 7, tracabilite)",
         is.null(attr(.sortie_113, "status")) && !is.null(.obj_113))
verifier("Issue #113 : sous LC_ALL=C, memes objets d'extraction que dans ce processus",
         !is.null(.obj_113) && isTRUE(all.equal(.obj_113, .ref_113)) &&
           nrow(.obj_113$inv) > 0L && nrow(.obj_113$mc) > 0L && nrow(.obj_113$tr) > 0L)
verifier("Issue #113 : sous LC_ALL=C, ecrire() sort les octets UTF-8 (pas de <U+00E9>)",
         identical(charToRaw(.sortie_113[length(.sortie_113)]), charToRaw(cc$vers_utf8("Cl\u00e9 MC : entr\u00e9es"))))

## --- Issue #121 : verification positive des declarations hors_jeux --------
.reg_121 <- list(list(label = "fiche:a", tests = "A", hors_jeux = "m", t_positif = 10L),
                 list(label = "fiche:b", tests = "B", hors_jeux = "m", t_positif = 20L),
                 list(label = "fiche:c", tests = "C", hors_jeux = "m"),
                 list(label = "fiche:d", tests = "D", t_positif = 10L),
                 list(label = "fiche:e", tests = "E", hors_jeux = "m", t_positif = 30L),
                 list(label = "fiche:f", tests = "F"))
.ls_121 <- data.frame(T = c(10L, 10L, 20L), test = c("A", "B", "B"), type = c("test", "test", "diagnostic"),
                      stringsAsFactors = FALSE)
.eh <- cc$verifier_hors_jeux_positifs(.ls_121, .reg_121)
verifier("Issue #121 : hors_jeux verifie (type test a T = 10) sans ecart ; entree ordinaire sans t_positif sans ecart",
         !any(.eh$label %in% c("fiche:a", "fiche:f")))
verifier("Issue #121 : hors_jeux infirme (ligne non de type test sur le jeu T = 20, meme si elle l'est a T = 10) signale",
         .a_motif(.eh, "fiche:b", "infirmee.*T = 20$"))
verifier("Issue #121 : hors_jeux sans t_positif, t_positif sans hors_jeux, jeu non execute signales ; 4 ecarts au total",
         .a_motif(.eh, "fiche:c", "sans t_positif") && .a_motif(.eh, "fiche:d", "sans hors_jeux") &&
           .a_motif(.eh, "fiche:e", "T = 30 non execute") && nrow(.eh) == 4L)
.hj <- Filter(function(r) !is.null(r$hors_jeux), cc$REGISTRE_RUBRIQUE7)
verifier("Issue #121 : registre -- Cox-Stuart t_positif = 10, Anscombe-Glynn t_positif = 20, toute entree hors_jeux a un t_positif",
         identical(vapply(.hj, `[[`, "", "label"), c("fiche:cox-stuart", "fiche:anscombe-glynn-aplatissement")) &&
           identical(vapply(.hj, function(r) as.integer(r$t_positif), 1L), c(10L, 20L)) &&
           grepl("au plus tot a T = 10", cc$MOTIF_COX_STUART_T8, fixed = TRUE))
# #302 : Anscombe-Glynn n'est de type test qu'a pi_t constant ; son entree
# hors_jeux est verifiee sur le jeu synthetique a volumes constants
# (volumes_constants = TRUE), les lignes de ce jeu etant distinguees par la
# colonne volumes_constants de lignes_synth (FALSE si elle manque).
.ag <- Filter(function(r) r$label == "fiche:anscombe-glynn-aplatissement", cc$REGISTRE_RUBRIQUE7)
.ls_302 <- data.frame(T = c(20L, 20L), test = "Aplatissement (Anscombe-Glynn, T >= 20)",
                      type = c("non applicable", "test"), volumes_constants = c(FALSE, TRUE),
                      stringsAsFactors = FALSE)
verifier("Issue #302 : entree Anscombe-Glynn a volumes constants ; verification positive sur le seul jeu a volumes constants",
         isTRUE(.ag[[1]]$volumes_constants) && grepl("a pi_t constant seulement", cc$MOTIF_ANSCOMBE_T8, fixed = TRUE) &&
           !nrow(cc$verifier_hors_jeux_positifs(.ls_302, .ag)) &&
           .a_motif(cc$verifier_hors_jeux_positifs(.ls_302[1, ], .ag), "fiche:anscombe-glynn-aplatissement",
                    "T = 20 non execute") &&
           .a_motif(cc$verifier_hors_jeux_positifs(transform(.ls_302, type = "non applicable"), .ag),
                    "fiche:anscombe-glynn-aplatissement", "infirmee.*T = 20$") &&
           # Sans colonne volumes_constants, toutes les lignes sont lues FALSE.
           !nrow(cc$verifier_hors_jeux_positifs(.ls_121, .reg_121[1])))
verifier("Issue #302 : jeu_synthetique(T, volumes_constants = TRUE) -- volumes constants, memes ratios",
         with(cc$jeu_synthetique(20, volumes_constants = TRUE), all(x == 100) && length(y) == 20L) &&
           isTRUE(all.equal(with(cc$jeu_synthetique(20, TRUE), y / x), with(cc$jeu_synthetique(20), y / x),
                            tolerance = 1e-14)) &&
           identical(cc$jeu_synthetique(10), cc$jeu_synthetique(10, volumes_constants = FALSE)))
verifier("Issue #121 : jeu_synthetique() deterministe, de taille T, ratios deux a deux distincts",
         identical(cc$jeu_synthetique(10), cc$jeu_synthetique(10)) && length(cc$jeu_synthetique(20)$y) == 20L &&
           !anyDuplicated(with(cc$jeu_synthetique(20), y / x)))
# Moteur execute (methode prime, B = B_MIN_USAGE, ~2 s par jeu) : Cox-Stuart
# de type test sur le jeu synthetique T = 10, pas T = 9 (p_min = 0,125) ; la
# declaration est confirmee a T = 10 et infirmee si t_positif valait 9.
.lignes_synth <- do.call(rbind, lapply(c(9L, 10L), function(Tn) {
  j <- cc$jeu_synthetique(Tn)
  r <- run_engine(xt = j$x, yt = j$y, methode = "premium", segment = 1, annexe = "II", B = B_MIN_USAGE,
                  nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
  data.frame(T = Tn, test = vapply(r$tests, function(t) t$test, ""), type = vapply(r$tests, function(t) t$type, ""),
             stringsAsFactors = FALSE)
}))
.cox <- Filter(function(r) r$label == "fiche:cox-stuart", cc$REGISTRE_RUBRIQUE7)
.cox9 <- .cox; .cox9[[1]]$t_positif <- 9L
verifier("Issue #121 : moteur -- Cox-Stuart de type test sur le jeu synthetique T = 10 (declaration confirmee), pas a T = 9 (infirmee)",
         !nrow(cc$verifier_hors_jeux_positifs(.lignes_synth, .cox)) &&
           .a_motif(cc$verifier_hors_jeux_positifs(.lignes_synth, .cox9), "fiche:cox-stuart", "infirmee.*T = 9$"))
# #302 : moteur execute a T = 20 -- Anscombe-Glynn de type test sur le jeu
# synthetique a volumes constants (pi_t constant), non applicable sur le jeu
# a volumes croissants (pi_t variable, delta estime interieur).
.ag_synth <- do.call(rbind, lapply(c(FALSE, TRUE), function(vc) {
  j <- cc$jeu_synthetique(20L, volumes_constants = vc)
  r <- run_engine(xt = j$x, yt = j$y, methode = "premium", segment = 1, annexe = "II", B = B_MIN_USAGE,
                  nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
  data.frame(T = 20L, test = vapply(r$tests, function(t) t$test, ""), type = vapply(r$tests, function(t) t$type, ""),
             volumes_constants = vc, stringsAsFactors = FALSE)
}))
verifier("Issue #302 : moteur -- Anscombe-Glynn de type test sur le jeu synthetique T = 20 a volumes constants, non applicable a volumes croissants",
         !nrow(cc$verifier_hors_jeux_positifs(.ag_synth, .ag)) &&
           identical(.ag_synth$type[.ag_synth$test == "Aplatissement (Anscombe-Glynn, T >= 20)"],
                     c("non applicable", "test")))

# Reprise (audit de R6) : meme regle dans cles_mc_index() -- une rangee de
# donnees avec \multicolumn intermediaire n'est plus prise pour un
# intertitre : sa cle est lue (et controlee) et la methode de section ne
# change pas.
.doc_mc3 <- append(doc_mc, "\\code{g()} & \\multicolumn{1}{l}{x} & \\code{Bidon} \\\\", after = 9L)
.cles3 <- cc$cles_mc_index(.doc_mc3)
verifier("Reprise R6 : cles_mc_index() lit la cle d'une rangee a \\multicolumn intermediaire (Bidon, USP, l.10), signalee hors catalogue ; methodes suivantes inchangees",
         identical(.cles3$cle, c("Intercept", "Bidon", "SpearVol", "SpearTps", "Intercept")) &&
           identical(.cles3$methode, c("USP", "USP", "USP", "USP", "MW")) &&
           identical(.cles3$ligne[2], 10L) &&
           identical(cc$verifier_cles_mc(.cles3, .cat_mc)$cle, c("Bidon", "Intercept")))
verifier("Reprise R6 : cles_mc_index() -- intertitre precede d'un filet sur la meme ligne toujours reconnu (methode MW)",
         {
           .d <- doc_mc; .d[13] <- paste("\\midrule", .d[13])
           identical(cc$cles_mc_index(.d)$methode, cles_mc$methode)
         })

## --- Issue #121 : rangee a \multicolumn hors de la premiere cellule --------
.tt121 <- c("\\label{tab:tracabilite-puissance}", "\\begin{longtable}{lll}", "\\endlastfoot",   # 1-3
            "\\multicolumn{3}{l}{\\textbf{M\\'ethode}} \\\\",                                  # 4 intertitre
            "\\midrule \\multicolumn{3}{l}{\\textbf{Autre}} \\\\",                             # 5 intertitre apres filet
            "A (\\ref{fiche:a}) & \\multicolumn{2}{l}{fusion} \\\\",                            # 6 rangee valide
            "Sans renvoi & \\multicolumn{2}{l}{fusion} \\\\",                                  # 7 non reconnue
            "\\end{longtable}")
.rg121 <- cc$lignes_tracabilite(.tt121)
verifier("Issue #121 : rangee a \\multicolumn hors de la premiere cellule lue (fiche:a) ou signalee non reconnue ; intertitres (avec ou sans filet en tete) ignores",
         identical(.rg121$label, "fiche:a") && identical(.rg121$ligne, 6L) &&
           identical(attr(.rg121, "non_reconnues"), 7L))

## --- Garde de contexte des decomptes (constat 4 de la fin d'E0b) ----------
.doc_g <- c("Le lecteur refuse un tableau de deux lignes ; un fichier de 3~lignes ;",
            "un tableau \u00e0 deux lignes ; la table compte deux lignes ;",
            "un tableau de deux entr\u00e9es ; des 50 lignes de la table auditable.")
.reg_g <- list(list(id = "total", methode = "m", motif = paste0("des ", cc$N_, " lignes de la table auditable"),
                    champs = "lignes (total)"))
.cl_g <- cc$classer_formulations(.doc_g, cc$verifier_decomptes(.doc_g, list(m = c("lignes (total)" = 50)), .reg_g),
                                 list())
.gid <- cc$GARDES_DECOMPTES[[1]]$id
verifier("Reprise R6 (C1) : garde de contexte a travers un retour a la ligne (un tableau / de deux lignes) et avec blancs multiples",
         {
           .d <- c("Le lecteur refuse un tableau", "de deux lignes ; un fichier  de 3 lignes.")
           .c <- cc$classer_formulations(.d, cc$verifier_decomptes(.d, list(m = c("lignes (total)" = 50)), .reg_g), list())
           identical(.c$formulations$statut, c("exemptee", "exemptee")) && identical(.c$formulations$par, rep(.gid, 2))
         })
verifier("Garde de contexte : tableau de deux lignes, fichier de 3 lignes, tableau a deux lignes exemptes par la garde",
         identical(.cl_g$formulations$statut[1:3], rep("exemptee", 3)) && identical(.cl_g$formulations$par[1:3], rep(.gid, 3)))
verifier("Garde de contexte : vrais decomptes conserves -- la table compte deux lignes NON CLASSEE, tableau de deux entrees NON CLASSEE, 50 lignes verifiee",
         identical(.cl_g$formulations$formulation[4:6], cc$vers_utf8(c("deux lignes", "deux entr\u00e9es", "50 lignes"))) &&
           identical(.cl_g$formulations$statut[4:6], c("NON CLASSEE", "NON CLASSEE", "verifiee")))
.reg_g2 <- list(list(id = "dim", methode = "m", motif = paste0("un tableau de ", cc$N_, " lignes"),
                     champs = "lignes (total)"))
.cl_g2 <- cc$classer_formulations(.doc_g, cc$verifier_decomptes(.doc_g, list(m = c("lignes (total)" = 2)), .reg_g2), list())
verifier("Garde de contexte : une formulation verifiee par le registre le reste (la garde ne s'applique qu'aux non classees) ; une garde ne perime pas",
         identical(.cl_g2$formulations$statut[1], "verifiee") &&
           !nrow(cc$classer_formulations("Rien ici.", cc$verifier_decomptes("Rien ici.", list(), .reg_g), list())$perimees))

## --- Issue #160 : constantes et champs cites -------------------------------
.doc160 <- c("Seuil \\code{TOLERANCE\\_CONFORME\\_}\\newline\\code{SIGMA} et",                       # 1
             "\\code{SEUIL\\_PUISSANCE\\_}\\allowbreak\\code{PENTE} ; \\code{OK}, \\code{NA},",         # 2
             "\\code{USP\\_CATALOGUE\\_MC\\$CoxStuart}, \\code{MOTIF\\_MC\\_*}, \\code{N/A}, \\code{R/engine.R},",
             "\\code{DW}, \\code{B}, \\code{XYZQ}, \\code{FRAG\\_} seul, \\code{CONSTANTE\\_INVENTEE\\_XYZ},",
             "\\code{ANNEXE\\_II[1, ]} et \\code{SEGMENTS}.",                                            # 5
             "Champs \\code{\\$a \\ \\$b} et \\code{res\\$x\\$y}, \\code{usp\\_noyau()\\$obj},",         # 6
             "\\code{input\\$}, \\code{input\\$x}, \\code{.Machine\\$integer.max}, \\code{metadata\\$champ\\_invente}.")
.cm160 <- cc$citations_majuscules(cc$extraire_codes(.doc160))
verifier("Issue #160 : citations_majuscules() -- noms coupes par \\newline (l.770 du .tex) et \\allowbreak (l.3215) recolles, chemin et indice retires, joker garde, N/A et R/engine.R ignores",
         identical(.cm160$nom, c("TOLERANCE_CONFORME_SIGMA", "SEUIL_PUISSANCE_PENTE", "OK", "NA", "USP_CATALOGUE_MC",
                                 "MOTIF_MC_*", "DW", "B", "XYZQ", "FRAG_", "CONSTANTE_INVENTEE_XYZ", "ANNEXE_II",
                                 "SEGMENTS")) &&
           identical(.cm160$ligne, c(1L, 2L, 2L, 2L, 3L, 3L, 4L, 4L, 4L, 4L, 4L, 5L, 5L)))
.const160 <- data.frame(nom = c("TOLERANCE_CONFORME_SIGMA", "SEUIL_PUISSANCE_PENTE", "USP_CATALOGUE_MC", "MOTIF_MC_A",
                                "ANNEXE_II", "SEGMENTS"),
                        fichier = c(rep("R/engine.R", 5), "tests/outils_tests.R"), stringsAsFactors = FALSE)
.cl160 <- cc$classer_majuscules(.cm160, .const160, cles = "DW", arguments = "B")
verifier("Issue #160 : classer_majuscules() -- constantes definies verifiees (avec leur fichier), verdict et litteral hors controle, cle MC et argument verifies, nom invente INTROUVABLE, identifiant sans souligne inconnu et fragment seul NON CLASSE",
         identical(.cl160$statut, c("verifie", "verifie", "hors controle", "hors controle", "verifie", "verifie", "verifie",
                                    "verifie", "NON CLASSE", "NON CLASSE", "INTROUVABLE", "verifie", "verifie")) &&
           identical(.cl160$categorie[c(6, 7, 8, 10)], c("constante (joker)", "cle de catalogue Monte-Carlo",
                                                         "argument de run_engine()", "fragment non recolle")) &&
           identical(.cl160$ou[c(1, 13)], c("R/engine.R", "tests/outils_tests.R")))
.cm160p <- cc$citations_majuscules(cc$extraire_codes("\\code{.MW\\_LIGNES\\_RESIDUS}, \\code{.Random.seed}, \\code{.Machine\\$integer.max}."))
verifier("Issue #160 : constante interne a point initial (.MW_LIGNES_RESIDUS, l.9461 du .tex) citee et jugee ; .Random.seed et .Machine ne sont pas des identifiants en majuscules",
         identical(.cm160p$nom, ".MW_LIGNES_RESIDUS") &&
           identical(cc$classer_majuscules(.cm160p, data.frame(nom = ".MW_LIGNES_RESIDUS", fichier = "R/engine.R",
                                                                stringsAsFactors = FALSE))$statut, "verifie") &&
           identical(cc$classer_majuscules(.cm160p, .const160)$statut, "INTROUVABLE"))
verifier("Issue #160 : classer_majuscules() -- mutant : constante retiree des definitions (ANNEXE_II) et joker sans correspondant INTROUVABLES",
         identical(cc$classer_majuscules(.cm160, .const160[-(4:5), ], "DW", "B")$statut[c(6, 12)],
                   c("INTROUVABLE", "INTROUVABLE")))
.f160 <- tempfile(fileext = ".R")
writeLines(c("A_B <- 1", "  C_D <- 2", "E_F = 3", "minus <- 4", "G_H<-function() 1",
             "f <- function(x, arg_formel = 1) {",
             "  out <- list(champ_liste = 1, b = x[, 1])",
             "  out$champ_dollar <- 2",
             "  out[[\"champ_crochets\"]] <- 3",
             "  out$niv1$niv2 <- 4",
             "  structure(out, class = \"k\")",
             "}"), .f160)
verifier("Issue #160 : definitions_constantes() -- affectations de premier niveau en majuscules seulement (pas d'indentation, pas de minuscules)",
         identical(cc$definitions_constantes(.f160)$nom, c("A_B", "E_F", "G_H")))
.po160 <- cc$champs_poses(.f160)
verifier("Issue #160 : champs_poses() -- noms de list() et structure(), x$nom <-, x[[\"nom\"]] <-, chemin x$a$b <- ; arguments formels et argument vide exclus",
         all(c("champ_liste", "b", "champ_dollar", "champ_crochets", "niv1", "niv2", "class") %in% .po160) &&
           !any(c("arg_formel", "x", "out") %in% .po160))
unlink(.f160)
verifier("Issue #160 : noms_recursifs() -- noms a toute profondeur, colonnes de data.frame comprises, sans doublon",
         identical(cc$noms_recursifs(list(a = 1, b = list(c = 2, a = data.frame(e = 1)), 3)), c("a", "b", "c", "e")))
.ch160 <- cc$chemins_champs(cc$extraire_codes(.doc160))
verifier("Issue #160 : chemins_champs() -- enumeration $a \\ $b decoupee, chemin a deux segments, racine appel de fonction, racine constante, input$ seul ignore",
         identical(.ch160$segment, c("CoxStuart", "a", "b", "x", "y", "obj", "x", "integer.max", "champ_invente")) &&
           identical(.ch160$racine, c("USP_CATALOGUE_MC", "", "", "res", "res", "usp_noyau()", "input", ".Machine", "metadata")) &&
           identical(.ch160$ligne, c(3L, 6L, 6L, 6L, 6L, 6L, 7L, 7L, 7L)))
.oc160 <- list(USP_CATALOGUE_MC = list(CoxStuart = 1))
.ra160 <- c(input = "r", .Machine = "r"); .ho160 <- c(b = "r", obj = "r")
verifier("Issue #160 : classer_champs() -- cle d'une constante, objet run_engine(), hors objets admis par la liste fermee et pose, racines exemptees, champ invente INTROUVABLE",
         identical(cc$classer_champs(.ch160, c("a", "x", "y"), c("b", "obj"), .oc160, .ra160, .ho160)$statut,
                   c("cle d'une constante", "objet run_engine()", "hors objets (liste fermee)", "objet run_engine()",
                     "objet run_engine()", "hors objets (liste fermee)", "racine exemptee", "racine exemptee", "INTROUVABLE")))
verifier("Issue #160 : classer_champs() -- mutants : champ y retire de l'objet et du moteur, cle CoxStuart retiree de la constante : INTROUVABLES",
         identical(cc$classer_champs(.ch160, c("a", "x"), c("b", "obj"), list(USP_CATALOGUE_MC = list(Autre = 1)),
                                     .ra160, .ho160)$statut[c(1, 5)],
                   c("INTROUVABLE", "INTROUVABLE")))
# Audit de #160, C2 (mutant A) : un champ absent des objets construits mais
# encore pose ailleurs dans le moteur n'est admis que s'il est dans la liste
# fermee ; un nom de la liste qui n'est plus pose est INTROUVABLE.
verifier("Audit de #160, C2 : champ absent des objets, pose dans R/engine.R mais hors de CHAMPS_HORS_OBJETS (b) INTROUVABLE ; nom de la liste plus pose (obj) INTROUVABLE",
         identical(cc$classer_champs(.ch160, c("a", "x", "y"), c("b", "obj"), .oc160, .ra160, c(obj = "r"))$statut[3],
                   "INTROUVABLE") &&
           identical(cc$classer_champs(.ch160, c("a", "x", "y"), "b", .oc160, .ra160, .ho160)$statut[6], "INTROUVABLE"))
verifier("Audit de #160, C2 : liste CHAMPS_HORS_OBJETS du script -- 20 champs (avertissements_lecture, #518), chacun avec sa raison ; erreur_sigma n'y est pas",
         length(cc$CHAMPS_HORS_OBJETS) == 20L && all(nzchar(cc$CHAMPS_HORS_OBJETS)) && !anyDuplicated(names(cc$CHAMPS_HORS_OBJETS)) &&
           !"erreur_sigma" %in% names(cc$CHAMPS_HORS_OBJETS))
# Audit de #160, C3 : racine commencant par une majuscule et non constante
# chargee -- segments non juges, la racine l'est par le controle a).
.ch_c3 <- cc$chemins_champs(cc$extraire_codes("\\code{COUL\\$trait} et \\code{CAS\\$x}."))
verifier("Audit de #160, C3 : COUL$trait et CAS$x (racines non chargees) -- segments non juges, pas de faux $trait INTROUVABLE",
         identical(cc$classer_champs(.ch_c3, character(0), character(0), .oc160, .ra160, .ho160)$statut,
                   c("racine non jugee", "racine non jugee")))
.tex160 <- c("Le rep\u00e8re \\code{VIEUX\\_REPERE} retir\u00e9 \u00e0 l'issue~\\#1.",
             "Ailleurs \\code{VIEUX\\_REPERE} cite comme existant.",
             "Champ \\code{\\$vieux\\_champ} supprim\u00e9.",
             "\\code{metadata\\$vieux\\_champ} actuel.",
             "\\code{K\\_OK} et \\code{res\\$present} ; \\code{ZZQ}.")
.env160 <- new.env()
.env160$K_OK <- 1; .env160$USP_CATALOGUE_MC <- list(); .env160$MW_CATALOGUE_MC <- list()
.env160$run_engine <- function(B, T) NULL
.ex160 <- list(list(nom = "VIEUX_REPERE", objet = "constante", contexte = "retir\u00e9 \u00e0 l'issue", fenetre = 0L, motif = "m"),
               list(nom = "$vieux_champ", objet = "champ", contexte = "supprim\u00e9", fenetre = 0L, motif = "m"),
               list(nom = "$jamais", objet = "champ", contexte = "x", fenetre = 0L, motif = "m"),
               list(nom = "reactive", objet = "fonction", contexte = "x", fenetre = 0L, motif = "m"))
.v160 <- cc$verifier_constantes_champs(.tex160, data.frame(nom = "K_OK", fichier = "R/engine.R", stringsAsFactors = FALSE),
                                       list(list(present = 1)), character(0), .env160, .ex160)
verifier("Issue #160 : mention historique exemptee dans son contexte (constante l.1, champ l.3), la meme hors de son contexte reste un ecart (l.2, l.4)",
         identical(.v160$ex_const$exemptees$ligne, 1L) && identical(.v160$ex_const$ecarts$nom, "VIEUX_REPERE") &&
           identical(.v160$ex_const$ecarts$lignes, "2") && identical(.v160$ex_champs$exemptees$ligne, 3L) &&
           identical(.v160$ex_champs$ecarts$nom, "$vieux_champ") && identical(.v160$ex_champs$ecarts$lignes, "4"))
verifier("Issue #160 : exemption de champ sans effet perimee ; exemption de fonction jamais jugee par le controle 6 ; identifiant inconnu ZZQ non classe",
         identical(.v160$ex_champs$perimees$nom, "$jamais") && !nrow(.v160$ex_const$perimees) &&
           identical(.v160$non_classes$nom, "ZZQ"))
# Audit de #160, C1 : aucun champ introuvable (les mentions historiques
# disparues du document) -- pas de plantage, exemption de champ perimee.
.v160c1 <- tryCatch(cc$verifier_constantes_champs("\\code{K\\_OK} et \\code{res\\$present}.",
                                                  data.frame(nom = "K_OK", fichier = "R/engine.R", stringsAsFactors = FALSE),
                                                  list(list(present = 1)), character(0), .env160, .ex160),
                    error = function(e) conditionMessage(e))
verifier("Audit de #160, C1 : aucun champ introuvable -- verifier_constantes_champs() ne plante pas, aucun ecart de champ",
         is.list(.v160c1) && !nrow(.v160c1$ex_champs$ecarts) && !nrow(.v160c1$ex_champs$exemptees))
verifier("Audit de #160, C1 : aucun champ introuvable -- les exemptions de champ en deviennent perimees ($vieux_champ, $jamais)",
         is.list(.v160c1) && identical(.v160c1$ex_champs$perimees$nom, c("$vieux_champ", "$jamais")))
# Listing des exemptions de constante et de champ dans le rapport (issue #458) :
# aucune n'existe dans EXEMPTES_CODE (seules les exemptions de fonction), ce
# mecanisme latent n'est atteint que par une exemption posee ici, dans une copie
# du .tex et dans EXEMPTES_CODE de l'environnement cc (restaure aussitot).
.exemptes_ini <- cc$EXEMPTES_CODE
.tex_ex <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.tex_mutant <- tempfile(fileext = ".tex")
writeLines(c(.tex_ex,
             "Mutant : \\code{VIEUX\\_REPERE\\_AUDIT} retir\u00e9 \u00e0 l'issue.",
             "Mutant : \\code{res\\$vieux\\_champ\\_audit} supprim\u00e9."), .tex_mutant, useBytes = TRUE)
cc$EXEMPTES_CODE <- c(.exemptes_ini,
                      list(list(nom = "VIEUX_REPERE_AUDIT", objet = "constante", contexte = "retir\u00e9 \u00e0 l'issue",
                                fenetre = 0L, motif = "motif constante audit"),
                           list(nom = "$vieux_champ_audit", objet = "champ", contexte = "supprim\u00e9",
                                fenetre = 0L, motif = "motif champ audit")))
r_ex <- tryCatch(.juger_tex(.tex_mutant), finally = {cc$EXEMPTES_CODE <- .exemptes_ini; unlink(.tex_mutant)})
verifier("Issue #458 : exemption de constante listee avec son nom, sa ligne et son motif, sans ecart",
         any(grepl("^    Exemptees nommement \\(EXEMPTES_CODE, objet constante, 1 citation\\(s\\), pas des ecarts\\) :$", r_ex$sortie)) &&
           any(grepl(sprintf("^      VIEUX_REPERE_AUDIT +ligne %-5d motif constante audit$", length(.tex_ex) + 1L), r_ex$sortie)) &&
           !any(grepl("VIEUX_REPERE_AUDIT.*non exemptee|introuvable\\(s\\) non exemptee\\(s\\)", r_ex$sortie)))
verifier("Issue #458 : exemption de champ listee avec son nom, sa ligne et son motif, sans ecart",
         any(grepl("^    Exemptes nommement \\(EXEMPTES_CODE, objet champ, 1 citation\\(s\\), pas des ecarts\\) :$", r_ex$sortie)) &&
           any(grepl(sprintf("^      \\$vieux_champ_audit +ligne %-5d motif champ audit$", length(.tex_ex) + 2L), r_ex$sortie)) &&
           !any(grepl("introuvable\\(s\\) non exempte\\(s\\)", r_ex$sortie)))
verifier("Issue #458 : EXEMPTES_CODE de l'environnement cc restaure apres la mesure",
         identical(cc$EXEMPTES_CODE, .exemptes_ini))
# Audit de #160, C4 : identifiants en casse mixte sans souligne.
.cm_c4 <- cc$citations_majuscules(cc$extraire_codes(
  "\\code{CoxStuart}, \\code{Inf}, \\code{CleInventeeMixte}, \\code{B\\_effectif}, \\code{Rmd}."))
verifier("Audit de #160, C4 : casse mixte -- cle MC (CoxStuart) verifiee, litteral (Inf) hors controle, nom inconnu NON CLASSE ; B_effectif (champ) non capture",
         identical(.cm_c4$nom, c("CoxStuart", "Inf", "CleInventeeMixte", "Rmd")) &&
           identical(cc$classer_majuscules(.cm_c4, .const160, cles = "CoxStuart")$statut,
                     c("verifie", "hors controle", "NON CLASSE", "NON CLASSE")))
# Audit de #160, C5 : entrees perimees des listes fermees.
.ch_c5 <- cc$classer_champs(cc$chemins_champs(cc$extraire_codes("\\code{\\$h1} \\code{\\$h2} \\code{\\$h3}")),
                            noms_objets = "h2", poses = c("h1", "h2"), racines = c(.Machine = "r"),
                            hors_objets = c(h1 = "r", h2 = "r", h3 = "r", h4 = "r"))
.pl_c5 <- cc$perimees_listes(data.frame(nom = c("OK", "SEGMENTS"), stringsAsFactors = FALSE), .ch_c5,
                             noms_objets = "h2", poses = c("h1", "h2"),
                             hors = list(list(categorie = "v", noms = c("OK", "ALERTE"), motif = "m")),
                             sans_souligne = c("SEGMENTS", "CAS"), racines = c(.Machine = "r"),
                             hors_objets = c(h1 = "r", h2 = "r", h3 = "r", h4 = "r"))
verifier("Audit de #160, C5 : perimees -- nom hors controle et constante sans souligne plus cites, racine exemptee plus citee, champ de la liste plus cite, retrouve dans les objets, plus pose",
         identical(paste(.pl_c5$liste, .pl_c5$nom, .pl_c5$motif),
                   c("MAJUSCULES_HORS_CONTROLE ALERTE plus cite", "CONSTANTES_SANS_SOULIGNE CAS plus cite",
                     "RACINES_EXEMPTEES .Machine plus citee", "CHAMPS_HORS_OBJETS h4 plus cite",
                     "CHAMPS_HORS_OBJETS h2 retrouve dans les objets run_engine() construits",
                     "CHAMPS_HORS_OBJETS h3 plus pose par R/engine.R", "CHAMPS_HORS_OBJETS h4 plus pose par R/engine.R")) &&
           identical(.ch_c5$statut, c("hors objets (liste fermee)", "objet run_engine()", "INTROUVABLE")))

# --strict sur une copie mutante du .tex (un appel du script) : constante et
# champ inventes signales ; nom existant coupe par \newline admis ; constante
# retiree du moteur (REP_PAS_KKT) citee comme existante signalee, sans ligne
# de mention historique puisque plus rien n'est exempte. Le mecanisme
# d'exemption historique n'est plus exerce par le .tex reel : il l'est sur
# entrees synthetiques (verifier_constantes_champs() et .ex160, plus haut).
.tex_160 <- readLines(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), warn = FALSE, encoding = "UTF-8")
.n160 <- length(.tex_160)
.tex_mutant <- tempfile(fileext = ".tex")
writeLines(c(.tex_160,
             "Mutant : \\code{CONSTANTE\\_INVENTEE\\_XYZ} et \\code{metadata\\$champ\\_invente}.",
             "Mutant : \\code{TOL\\_DELTA\\_}\\newline\\code{BORD} existe.",
             "Mutant : \\code{REP\\_PAS\\_KKT} cite comme existant.",
             "Mutant : \\code{COUL\\$trait} et \\code{CleInventeeMixte}."), .tex_mutant, useBytes = TRUE)
r_160 <- .juger_tex(.tex_mutant)
unlink(.tex_mutant)
verifier("Issue #160 : --strict echoue (code 1) sur une copie du .tex citant CONSTANTE_INVENTEE_XYZ et metadata$champ_invente, nommes avec leur ligne",
         r_160$code == 1L &&
           any(grepl(sprintf("^    CONSTANTE_INVENTEE_XYZ +ligne\\(s\\) %d$", .n160 + 1L), r_160$sortie)) &&
           any(grepl(sprintf("^    \\$champ_invente +ligne\\(s\\) %d$", .n160 + 1L), r_160$sortie)))
verifier("Issue #160 : --strict -- REP_PAS_KKT, constante retiree du moteur, citee comme existante : signalee sur la seule ligne injectee, aucune mention historique exemptee ; TOL_DELTA_BORD coupe par \\newline admis",
         any(grepl(sprintf("^    REP_PAS_KKT +ligne\\(s\\) %d$", .n160 + 3L), r_160$sortie)) &&
           !any(grepl("mention historique|objet constante|objet champ", r_160$sortie)) &&
           !any(grepl("^    TOL_DELTA_(BORD)? +ligne\\(s\\)|non recolle", r_160$sortie)))
verifier("Audit de #160, C3 et C4 : --strict -- COUL et CleInventeeMixte non classes, sans faux $trait introuvable",
         any(grepl(sprintf("^    l\\.%-5d COUL +identifiant sans souligne$", .n160 + 4L), r_160$sortie)) &&
           any(grepl(sprintf("^    l\\.%-5d CleInventeeMixte +identifiant sans souligne$", .n160 + 4L), r_160$sortie)) &&
           !any(grepl("^    \\$trait ", r_160$sortie)))

# --strict sur une copie mutante du depot (moteur modifie) : la constante
# TOL_EX_AEQUO et le champ kkt_au_moins_un de res$ajustement renommes dans
# R/engine.R (le moteur reste executable) ; le .tex versionne, qui les cite,
# doit faire echouer la concordance et les nommer.
.depot160 <- tempfile("depot160_")
dir.create(file.path(.depot160, "R"), recursive = TRUE)
dir.create(file.path(.depot160, "tests", "unitaires"), recursive = TRUE)
dir.create(file.path(.depot160, "docs", "latex"), recursive = TRUE)
invisible(file.copy(file.path(.racine, c("app.R", "DESCRIPTION")), .depot160))
invisible(file.copy(file.path(.racine, "R", c("engine.R", "charger_moteur.R", "display_helpers.R")), file.path(.depot160, "R")))
invisible(file.copy(list.files(file.path(.racine, "tests"), pattern = "[.]R$", full.names = TRUE), file.path(.depot160, "tests")))
invisible(file.copy(file.path(.racine, "tests", "donnees"), file.path(.depot160, "tests"), recursive = TRUE))
invisible(file.copy(file.path(.racine, "tests", "unitaires", "test_controles_numeriques.R"), file.path(.depot160, "tests", "unitaires")))
invisible(file.copy(file.path(.racine, "docs", "tableaux"), file.path(.depot160, "docs"), recursive = TRUE))
invisible(file.copy(file.path(.racine, "docs", "latex", "doc_tests_usp.tex"), file.path(.depot160, "docs", "latex")))
.moteur160 <- readLines(file.path(.racine, "R", "engine.R"), warn = FALSE, encoding = "UTF-8")
.moteur160 <- gsub("\\bkkt_au_moins_un\\b", "kkt_au_moins_un_mutant", gsub("\\bTOL_EX_AEQUO\\b", "TOL_EX_AEQUO_MUTANT", .moteur160))
# Mutant A de l'audit (C2) : erreur_sigma retire de res$ajustement (encore pose
# par usp_condition_premier_ordre()) ; influence_motif (CHAMPS_HORS_OBJETS)
# n'est plus pose par engine_plots_data().
.k_a <- grep("erreur_sigma = cpo$erreur_sigma", .moteur160, fixed = TRUE)
.k_f <- grep("fit$erreur_sigma,", .moteur160, fixed = TRUE)
.k_i <- grep("pd$influence_motif <-", .moteur160, fixed = TRUE)
.moteur160 <- sub("erreur_sigma = cpo$erreur_sigma", "erreur_sigma_retire = cpo$erreur_sigma", .moteur160, fixed = TRUE)
.moteur160 <- sub("fit$erreur_sigma,", "fit$erreur_sigma_retire,", .moteur160, fixed = TRUE)
.moteur160 <- sub("pd$influence_motif <-", "pd$influence_motif_retire <-", .moteur160, fixed = TRUE)
writeLines(.moteur160, file.path(.depot160, "R", "engine.R"), useBytes = TRUE)
.r_moteur160 <- local({
  ancien <- setwd(.depot160); on.exit(setwd(ancien))
  s <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("tests/concordance_doc_moteur.R", "--strict"),
                                stdout = TRUE, stderr = TRUE))
  list(code = if (is.null(attr(s, "status"))) 0L else attr(s, "status"), sortie = s)
})
unlink(.depot160, recursive = TRUE)
verifier("Issue #160 : --strict echoue (code 1) sur une copie du depot dont le moteur a perdu la constante TOL_EX_AEQUO et le champ kkt_au_moins_un, tous deux nommes",
         .r_moteur160$code == 1L &&
           any(grepl("^    TOL_EX_AEQUO +ligne\\(s\\) [0-9]", .r_moteur160$sortie)) &&
           any(grepl("^    \\$kkt_au_moins_un +ligne\\(s\\) [0-9]", .r_moteur160$sortie)) &&
           any(grepl("^BILAN : [0-9]+ ecart\\(s\\) \\(mode strict\\)", .r_moteur160$sortie)))
verifier("Audit de #160, C2 (mutant A) : --strict -- erreur_sigma retire de res$ajustement (encore pose ailleurs dans le moteur) signale INTROUVABLE",
         length(.k_a) == 1L && length(.k_f) == 1L && .r_moteur160$code == 1L &&
           any(grepl("^    \\$erreur_sigma +ligne\\(s\\) [0-9]", .r_moteur160$sortie)))
verifier("Audit de #160, C5 : --strict -- influence_motif plus pose par le moteur : INTROUVABLE et entree de CHAMPS_HORS_OBJETS perimee",
         length(.k_i) == 1L &&
           any(grepl("^    \\$influence_motif +ligne\\(s\\) [0-9]", .r_moteur160$sortie)) &&
           any(grepl("^    CHAMPS_HORS_OBJETS +influence_motif +plus pose par R/engine.R$", .r_moteur160$sortie)))

# Aucune assertion sur l'etat reel du depot (--strict sur le .tex versionne,
# recapitulatif apres exemptions, exemptions perimees) : elle ferait echouer
# test_unitaires.R sur un ecart de concordance, et sauter en CI l'etape de
# reproductibilite qui la suit. Ce controle est porte par l'etape
# "Concordance documentation <-> moteur (--strict)" de ci.yml, qui s'execute
# meme apres un echec des tests (issue #65, decision (a) du mainteneur).

fin_fichier()

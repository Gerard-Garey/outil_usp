###############################################################################
#  tests/unitaires/test_patcher_reference.R  --  PATCH CHIRURGICAL (issue #32)
#
#  Teste patcher_objets() de tests/patcher_reference.R sur des objets
#  construits a la main, sans reference ni moteur : un vecteur de textes qui
#  franchit la longueur 1 (1 -> 2, 2 -> 1) doit etre patche comme le
#  remplacement d'un seul vecteur, et les controles existants (invariant
#  "aucune valeur numerique posee", ecarts non designes, juges au seuil de la
#  non-regression) ne doivent pas etre affaiblis.
#
#  Reference : l'objet recalcule lui-meme. Un patch accepte dont tous les
#  chemins differents sont designes doit rendre un objet identical() au
#  resultat recalcule.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_patcher_reference.R")

# Le patcher est source dans un environnement dedie : ses fonctions,
# outils_tests.R et le moteur que celui-ci charge n'atteignent pas
# l'environnement global. DOSSIER_TESTS, construit comme le chemin de
# outils_unitaires.R, rend le chargement independant du repertoire courant.
.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
patcher_env <- new.env(parent = globalenv())
patcher_env$DOSSIER_TESTS <- file.path(.dossier, "..")
sys.source(file.path(patcher_env$DOSSIER_TESTS, "patcher_reference.R"), envir = patcher_env)

# Patch silencieux : renvoie l'objet patche, ou la condition d'erreur si le
# patch est refuse.
patcher <- function(avant, apres, motifs) {
  r <- NULL
  utils::capture.output(r <- tryCatch(patcher_env$patcher_objets(avant, apres, motifs)$patche,
                                      error = function(e) e))
  r
}
refuse <- function(r) inherits(r, "error")

## --- Cas de l'issue #32, a l'identique -------------------------------------
avant <- list(validation = list(avertissements = "a"))
apres <- list(validation = list(avertissements = c("a", "b")))
verifier("Issue #32 : avertissements 'a' -> c('a','b') patche a l'identique du recalcule",
         { r <- patcher(avant, apres, "avertissements"); !refuse(r) && identical(r, apres) })

## --- 1 -> 2 et 2 -> 1 au milieu d'autres entrees ---------------------------
# Les entrees voisines (numeriques) restent en place : le vecteur remplace
# garde sa position dans son conteneur.
obj <- function(avt) list(validation = list(ok = TRUE, erreurs = character(0),
                                            avertissements = avt, T = 8L),
                          sigma = 0.123456789)
verifier("1 -> 2 : vecteur remplace en entier, position et voisins conserves",
         { r <- patcher(obj("a"), obj(c("a", "b")), "avertissements")
           !refuse(r) && identical(r, obj(c("a", "b"))) })
verifier("2 -> 1 : vecteur remplace en entier, position et voisins conserves",
         { r <- patcher(obj(c("a", "b")), obj("a"), "avertissements")
           !refuse(r) && identical(r, obj("a")) })
verifier("3 -> 1 (chaine nouvelle) : vecteur remplace en entier",
         { r <- patcher(obj(c("a", "b", "c")), obj("z"), "avertissements")
           !refuse(r) && identical(r, obj("z")) })

## --- Cas inchanges : sans franchissement de la longueur 1 -------------------
verifier("Vecteur inchange : seul le texte designe ailleurs est patche",
         { a <- obj(c("a", "b")); b <- a; b$validation$erreurs <- "e"
           r <- patcher(a, b, "erreurs"); !refuse(r) && identical(r, b) })
verifier("2 -> 3 (sans franchissement) : patch feuille a feuille inchange",
         { r <- patcher(obj(c("a", "b")), obj(c("a", "b", "c")), "avertissements")
           !refuse(r) && identical(r, obj(c("a", "b", "c"))) })

## --- Controles non affaiblis ------------------------------------------------
verifier("Vecteur numerique 1 -> 2 : refuse (invariant, aucune valeur numerique posee)",
         { a <- list(x = 1); b <- list(x = c(1, 2)); refuse(patcher(a, b, "x")) })
verifier("Vecteur numerique 2 -> 1 : refuse (invariant, aucune valeur numerique posee)",
         { a <- list(x = c(1, 2)); b <- list(x = 3); refuse(patcher(a, b, "x")) })
verifier("Motif ne designant que le chemin nu : chemins indexes laisses, patch refuse",
         refuse(patcher(obj("a"), obj(c("a", "b")), "avertissements$")))
verifier("Vecteur de textes porteur d'un attribut 1 -> 2 : refuse (l'attribut cache un nombre)",
         { a <- list(x = "a"); b <- list(x = structure(c("a", "b"), note = 3.14))
           refuse(patcher(a, b, "x")) })

## --- Derive de plateforme non designee (issue #14, seuil TOLERANCE) --------
# Le tri des grandeurs differentes suit le comparateur unique de
# outils_tests.R : une derive sous le seuil 1e-6 n'est pas un ecart et reste
# a sa valeur de reference ; au-dela, non designee, elle fait refuser le patch.
verifier("Derive de 5e-7 non designee : patch accepte, valeur de reference conservee",
         { a <- list(t = "a", x = 0.3); b <- list(t = "b", x = 0.3 * (1 + 5e-7))
           r <- patcher(a, b, "^t$"); !refuse(r) && identical(r, list(t = "b", x = 0.3)) })
verifier("Ecart de 2e-6 non designe : patch refuse",
         { a <- list(t = "a", x = 0.3); b <- list(t = "b", x = 0.3 * (1 + 2e-6))
           refuse(patcher(a, b, "^t$")) })

## --- Formes de chemins : vecteur nomme, vecteur imbrique ------------------
verifier("Vecteur nomme 1 -> 2 : c(x='a') -> c(x='a', y='b') patche a l'identique du recalcule",
         { a <- list(v = c(x = "a")); b <- list(v = c(x = "a", y = "b"))
           r <- patcher(a, b, "v"); !refuse(r) && identical(r, b) })
verifier("Vecteur imbrique tests[[2]]$av 1 -> 2 : patche a l'identique du recalcule",
         { mk <- function(av) list(tests = list(list(av = "z", p = 0.5), list(av = av, p = 0.25)))
           r <- patcher(mk("a"), mk(c("a", "b")), "av")
           !refuse(r) && identical(r, mk(c("a", "b"))) })

## --- Entrees nommees ajoutees : rang du resultat recalcule (#257) -----------
# Deux booleens inseres avant le dernier element d'un conteneur (cas de
# bootstrap$cumuls_retires et bootstrap$plafond_cumuls, avant p_min_mc) :
# poses puis replaces a leur rang, voisins numeriques au bit pres.
mk257 <- function(...) list(sigma = 0.1, bootstrap = c(list(B = 99, p = 0.25), list(...),
                                                        list(p_min_mc = c(a = NA_real_, b = 0.01))))
verifier("Booleens ajoutes avant le dernier element : patche a l'identique du recalcule, ordre compris (#257)",
         { a <- mk257(); b <- mk257(r = FALSE, q = FALSE)
           r <- patcher(a, b, c("bootstrap\\$r$", "bootstrap\\$q$"))
           !refuse(r) && identical(r, b) && identical(names(r$bootstrap), c("B", "p", "r", "q", "p_min_mc")) })
verifier("Booleen ajoute avec une derive non designee sous le seuil : derive laissee a la reference (#257)",
         { a <- mk257(); b <- mk257(r = TRUE); b$bootstrap$p <- 0.25 * (1 + 5e-7)
           r <- patcher(a, b, "bootstrap\\$r$")
           e <- mk257(r = TRUE)
           !refuse(r) && identical(r, e) })
verifier("Booleen ajoute et entrees preexistantes permutees : refuse (aucune permutation absorbee, constat 1 de l'audit de #257)",
         { a <- list(b = list(x = 1.5, y = 2.5, z = 3.5))
           b <- list(b = list(y = 2.5, x = 1.5, c = TRUE, z = 3.5))
           refuse(patcher(a, b, "c$")) &&
             refuse(patcher(a, list(b = list(y = 2.5, x = 1.5, z = 3.5)), "x$")) })
verifier("Nombre ajoute avant le dernier element : refuse (invariant, aucune valeur numerique posee)",
         refuse(patcher(mk257(), mk257(n = 3), "bootstrap\\$n$")))

## --- Sous-liste ajoutee au milieu d'un conteneur (#280) ---------------------
# Avant #280, seul le parent de la feuille ajoutee etait reordonne : une
# sous-liste ajoutee avant le dernier element restait en fin de conteneur et
# le patch etait refuse (structure). Chaque conteneur qui recoit une entree
# ajoutee, a tout niveau, est desormais replace au rang du recalcule.
verifier("Sous-liste ajoutee avant le dernier element : patche a l'identique du recalcule, ordre compris (#280)",
         { b <- mk257(s = list(x = "t", y = TRUE))
           r <- patcher(mk257(), b, "bootstrap\\$s\\$")
           !refuse(r) && identical(r, b) && identical(names(r$bootstrap), c("B", "p", "s", "p_min_mc")) })
verifier("Sous-liste a deux niveaux ajoutee au milieu, et a la racine : patchees a l'identique du recalcule (#280)",
         { b <- mk257(s = list(x = "t", u = list(y = TRUE, z = NA)))
           r <- patcher(mk257(), b, "bootstrap\\$s\\$")
           a8 <- list(s = 0.1, t = "a"); b8 <- list(s = 0.1, n = list(c = "u"), t = "a")
           r8 <- patcher(a8, b8, "^n\\$")
           !refuse(r) && identical(r, b) && !refuse(r8) && identical(r8, b8) })
verifier("Sous-liste ajoutee portant un nombre : refuse (invariant) ; avec entrees preexistantes permutees : refuse (#280)",
         { a <- list(b = list(x = 1.5, y = 2.5, z = 3.5))
           b <- list(b = list(y = 2.5, x = 1.5, n = list(c = TRUE), z = 3.5))
           refuse(patcher(mk257(), mk257(s = list(x = "t", n = 3)), "bootstrap\\$s\\$")) &&
             refuse(patcher(a, b, "\\$n\\$")) })

## --- Un cas negatif par garde de refus (revue de version, N8-4 ; #709) ------
# Les gardes du patch se recouvrent (un refus non opere par l'une l'est souvent
# par la suivante) : chaque cas est juge sur le MESSAGE de la garde visee, pour
# que son retrait fasse echouer le test meme si le patch reste refuse.
motif_refus <- function(expr, limite = 5) {
  # Limite de temps : sans sa garde finale, decouper() boucle sans avancer.
  setTimeLimit(elapsed = limite, transient = TRUE)
  on.exit(setTimeLimit(elapsed = Inf))
  r <- NULL
  utils::capture.output(r <- tryCatch({ expr; "(aucun refus)" }, error = conditionMessage))
  r
}
refus_dit <- function(texte, expr) {
  r <- motif_refus(expr)
  if (grepl(texte, r, fixed = TRUE)) TRUE else r
}
P <- function(avant, apres, motifs) patcher_env$patcher_objets(avant, apres, motifs)
dp <- patcher_env$decouper

verifier("N8-4 patcher : chemin commencant par un crochet -> Chemin illisible",
         refus_dit("Chemin illisible : [1]", dp("[1]")))
verifier("N8-4 patcher : suite de chemin sans $ ni crochet -> Chemin illisible",
         refus_dit("Chemin illisible : a[\"x\"]b", dp("a[\"x\"]b")))
verifier("N8-4 patcher : pas non decoupable (crochet sans indice) -> Chemin illisible",
         refus_dit("Chemin illisible : a[x]", dp("a[x]")))
verifier("N8-4 patcher : suppressions melant noms et indices -> refus",
         refus_dit("Suppressions melangeant noms et indices",
                   patcher_env$retirer_lot(c(a = "1", b = "2"), list("a", 2L))))
# Deux feuilles sous le meme chemin aplati : un nom contenant $.
amb <- list(`a$b` = "x", a = list(b = "y"))
verifier("N8-4 patcher : chemins ambigus dans la reference -> refus",
         refus_dit("Chemins ambigus dans le reference : a$b", P(amb, list(t = "z"), "t")))
verifier("N8-4 patcher : chemins ambigus dans le resultat recalcule -> refus",
         refus_dit("Chemins ambigus dans le resultat recalcule : a$b", P(list(t = "z"), amb, "t")))
verifier("N8-4 patcher : motif qui ne filtre rien, a cote d'un motif utile -> refus",
         refus_dit("Motif sans correspondance", P(list(t = "a"), list(t = "b"), c("^t$", "zzz"))))
verifier("N8-4 patcher : chemin mal decoupe (nom contenant $, sans ambiguite) -> refus",
         refus_dit("Chemin mal interprete : a$b", P(list(`a$b` = "x"), list(`a$b` = "y"), "a")))
verifier("N8-4 patcher : ecart non designe -> refus par la garde des ecarts non imputables",
         refus_dit("ne sont pas imputables a la derive", P(list(t = "a", x = 0.3), list(t = "b", x = 0.4), "^t$")))
verifier("N8-4 patcher : nombre designe -> refus par l'invariant (aucune valeur numerique posee)",
         refus_dit("Un changement de resultat numerique n'est pas patchable", P(list(x = 1), list(x = 2), "x")))
verifier("N8-4 patcher : vecteur qui change de forme avec un attribut -> refus du vecteur", {
  s <- utils::capture.output(r <- tryCatch(P(list(x = "a"), list(x = structure(c("a", "b"), note = 3.14)), "x"),
                                           error = conditionMessage))
  # "REFUS" est imprime avant stop() et la garde des attributs refuserait
  # ensuite : le motif de l'arret est juge aussi.
  any(grepl("^REFUS -- le vecteur x poserait", s)) && is.character(r) && grepl("n.est pas patchable", r)
})
vsn <- patcher_env$valeur_sans_nombre
verifier("N8-4 patcher : valeur_sans_nombre() refuse NaN, Inf, vecteur vide, attribut ; admet NA, NULL, noms",
         !vsn(NaN) && !vsn(c(NA_real_, NaN)) && !vsn(Inf) && !vsn(character(0)) &&
           !vsn(structure("a", note = 1)) && !vsn(1) && vsn(NA_real_) && vsn(NULL) && vsn(c(a = "x")))

# Gardes posterieures a l'application : assigner() est remplacee, le temps d'un
# cas, par une version fautive.
avec_assigner <- function(f, expr) {
  vraie <- patcher_env$assigner
  on.exit(patcher_env$assigner <- vraie)
  patcher_env$assigner <- f(vraie)
  expr
}
a2 <- list(t = "a", u = "b"); b2 <- list(t = "z", u = "b")
verifier("N8-4 patcher : une feuille non designee bouge a l'application -> refus",
         avec_assigner(function(v) function(o, pas, valeur) { o <- v(o, pas, valeur); o$u <- "altere"; o },
                       refus_dit("grandeur(s) non designee(s) ont bouge", P(a2, b2, "^t$"))))
verifier("N8-4 patcher : un attribut change a l'application -> refus",
         avec_assigner(function(v) function(o, pas, valeur) { o <- v(o, pas, valeur); attr(o, "marque") <- "m"; o },
                       refus_dit("Les attributs de l'objet patche", P(a2, b2, "^t$"))))
verifier("N8-4 patcher : une grandeur designee non posee -> refus",
         avec_assigner(function(v) function(o, pas, valeur) o,
                       refus_dit("grandeur(s) designee(s) n'ont pas ete posees", P(a2, b2, "^t$"))))
verifier("N8-4 patcher : entrees preexistantes permutees -> refus par la verification de structure",
         refus_dit("La structure du fichier patche differe",
                   P(list(b = list(x = 1.5, y = 2.5)), list(b = list(y = 2.5, x = 1.5, c = TRUE)), "c$")))
verifier("N8-4 patcher : classe ajoutee au recalcule, non portee par le patch -> non-regression rouge, refus",
         refus_dit("Le patch ne rend pas la non-regression verte",
                   P(list(t = "a", s = list(u = "b")), list(t = "z", s = structure(list(u = "b"), class = "k")),
                     "^t$")))

# Programme principal : le script copie dans un depot temporaire, avec un
# outils_tests.R factice (le vrai, puis des cas et un dossier de references
# detournes). tests/reference/ du depot n'est ni lu ni ecrit.
local({
  racine <- normalizePath(file.path(patcher_env$DOSSIER_TESTS, ".."), winslash = "/")
  d <- tempfile("patch_"); dir.create(file.path(d, "tests", "reference"), recursive = TRUE)
  d <- normalizePath(d, winslash = "/")
  on.exit(unlink(d, recursive = TRUE))
  file.copy(file.path(racine, "tests", "patcher_reference.R"), file.path(d, "tests"))
  writeLines(c(sprintf(".ici <- setwd(%s); source(\"tests/outils_tests.R\"); setwd(.ici)", deparse(racine)),
               sprintf("DOSSIER_REF <- %s", deparse(file.path(d, "tests", "reference"))),
               "CAS <- list(juste = NULL, sans_ref = NULL)",
               sprintf("executer_cas <- function(nom) readRDS(%s)", deparse(file.path(d, "calcul.rds")))),
             file.path(d, "tests", "outils_tests.R"))
  ref <- file.path(d, "tests", "reference", "juste.rds")
  objet <- list(t = "a", x = 0.5)
  # compress = FALSE : toute reecriture par le script (compresse) change le md5.
  remettre <- function() saveRDS(objet, ref, version = 3, compress = FALSE)
  remettre()
  md5 <- unname(tools::md5sum(ref))
  saveRDS(list(t = "b", x = 0.5), file.path(d, "calcul.rds"))
  lancer <- function(...) {
    owd <- setwd(d); on.exit(setwd(owd))
    o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                  c("tests/patcher_reference.R", shQuote(c(...))), stdout = TRUE, stderr = TRUE))
    s <- attr(o, "status")
    list(code = if (is.null(s)) 0L else s, sortie = o)
  }
  refuse_par <- function(texte, ...) {
    r <- lancer(...)
    if (r$code == 1L && any(grepl(texte, r$sortie, fixed = TRUE)) && identical(unname(tools::md5sum(ref)), md5))
      TRUE else paste(c(r$code, utils::tail(r$sortie, 3L)), collapse = " | ")
  }
  verifier("N8-4 patcher (Rscript) : aucun cas -> refus",
           refuse_par("Indiquer exactement un cas", "--motif", "t"))
  verifier("N8-4 patcher (Rscript) : deux cas -> refus",
           refuse_par("Indiquer exactement un cas", "juste", "sans_ref", "--motif", "t", "--ecrire"))
  verifier("N8-4 patcher (Rscript) : cas inconnu -> refus",
           refuse_par("Cas inconnu : inconnu", "inconnu", "--motif", "t", "--ecrire"))
  verifier("N8-4 patcher (Rscript) : aucun motif -> refus",
           refuse_par("Aucun motif", "juste", "--ecrire"))
  verifier("N8-4 patcher (Rscript) : reference absente -> refus",
           refuse_par("Reference absente", "sans_ref", "--motif", "t", "--ecrire"))
  verifier("N8-4 patcher (Rscript) : sans --ecrire, essai a blanc, reference intacte", {
    r <- lancer("juste", "--motif", "^t$")
    r$code == 0L && any(grepl("Essai a blanc", r$sortie)) && identical(unname(tools::md5sum(ref)), md5)
  })
  verifier("N8-4 patcher (Rscript) : --ecrire avec une grandeur a patcher -> reference ecrite (temoin)", {
    r <- lancer("juste", "--motif", "^t$", "--ecrire")
    ok <- r$code == 0L && identical(readRDS(ref), list(t = "b", x = 0.5))
    remettre()
    ok
  })
  verifier("N8-4 patcher (Rscript) : --ecrire sans grandeur a patcher -> fichier non reecrit", {
    saveRDS(objet, file.path(d, "calcul.rds"))
    r <- lancer("juste", "--motif", "^t$", "--ecrire")
    r$code == 0L && any(grepl("fichier non reecrit", r$sortie)) && identical(unname(tools::md5sum(ref)), md5)
  })
})

fin_fichier()

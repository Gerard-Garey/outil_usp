###############################################################################
#  tests/unitaires/test_entetes_triangle.R  --  EN-TETES DES ANNEES DE
#  DEVELOPPEMENT D'UN TRIANGLE (#718)
#
#  engine_lire_triangle(), CSV et classeur : en-tetes tous numeriques admis si
#  leur pas est constant et strictement positif, refuses sinon (fichier sans
#  ligne d'en-tete, dont la premiere annee d'accident etait perdue sans
#  qu'aucun message en dise la cause) ; millesimes : avertissement de lecture ; colonne
#  d'annees d'accident sous un autre en-tete que i, refusee ; colonne en plus
#  (total, primes...) refusee, contrepartie et limites figees ; ordre des refus.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_entetes_triangle.R")

TRA <- readLines(file.path(RACINE, "tests", "donnees", "triangle_mw_trapeze.csv"))
TRI <- readLines(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
sans_i <- function(l) sub("^[^,]*,", "", l)
titrer <- function(l, h) c(paste(c("i", h), collapse = ","), l[-1L])
lire <- function(l) {
  f <- tempfile(fileext = ".csv"); on.exit(unlink(f)); writeLines(l, f)
  engine_lire_triangle(engine_lire_csv(f))
}
# Texte d'actuary, mot pour mot.
motif <- function(cites) sprintf(paste("En-tetes des annees de developpement (%s) : ces nombres ne forment pas une suite strictement croissante a pas constant. La ligne 1 est toujours lue comme l'en-tete.",
  "Si elle porte des montants, ajouter une ligne d'en-tete au-dessus, par exemple i, j0, j1, j2, ... (sans i si le fichier n'a pas de colonne d'annees d'accident).",
  "Sinon, verifier que les colonnes sont dans l'ordre et qu'aucune ne manque ni n'est en double, puis corriger les en-tetes, par exemple 0, 1, 2, ... ou 12, 24, 36, ..."), cites)
MILLESIMES <- "Colonnes titrees par des millesimes : elles sont lues comme annees de developpement ; verifier que le triangle n'est pas transpose."
ref <- lire(TRA)
verifier("Trapeze et triangle du depot : lus, sans avertissement de lecture",
         isTRUE(ref$ok) && identical(dim(ref$triangle), c(8L, 6L)) && isTRUE(lire(TRI)$ok) &&
           identical(ref$avertissements_lecture, character(0)))

admis <- list("0 a 5" = 0:5, "1 a 6" = 1:6, "12, 24... 72" = 12 * 1:6, "6, 18... 66" = 6 + 12 * 0:5, "0.5 a 5.5" = 0:5 + 0.5,
              "0.1 a 0.6 (pas au dernier bit pres)" = c("0.1", "0.2", "0.3", "0.4", "0.5", "0.6"), "j0 a j5" = paste0("j", 0:5),
              "\"5+\" en dernier" = c(0:4, "5+"), "texte et montants" = c("300", "960", "abc", "2020", "2290", "2400"),
              "\"Inf\" en troisieme" = c(0, 1, "Inf", 3:5), "un en-tete vide" = c(0, 1, "", 3:5), "textes identiques" = rep("dev", 6))
for (n in names(admis))
  verifier(sprintf("En-tetes admis, avec et sans colonne i : %s, triangle identique", n),
           identical(lire(titrer(TRA, admis[[n]])), ref) && identical(lire(sans_i(titrer(TRA, admis[[n]]))), ref))
verifier("Tolerance du pas, 1e-9 en relatif : 1e10 puis 1e10 + 1 admis, ecart relatif de 1e-8 refuse",
         isTRUE(lire(titrer(TRA, c("0", "10000000000", "20000000001", "30000000001", "40000000001", "50000000001")))$ok) &&
           !lire(titrer(TRA, c("1000", "2000", "3000.00001", "4000", "5000", "6000")))$ok)
verifier("En-tetes 0.1 a 0.6 : le pas n'est constant qu'a la tolerance pres (cas non trivial)",
         { d <- diff(as.numeric(admis[["0.1 a 0.6 (pas au dernier bit pres)"]])); max(d) > min(d) })

refuses <- list("decroissants" = 5:0, "egaux" = rep(500, 6), "annee sautee" = c(12, 24, 48, 60, 72, 84), "repetes (0, 1, 1, 2, 3, 4)" = c(0, 1, 1:4),
                "montants" = c(300, 962.71, 1564.43, 2025.44, 2296.1, 2450), "pas a 1e-6 pres" = c("0", "1", "2.000001", "3", "4", "5"),
                "millesime saute" = c(2017:2021, 2023))
cites <- function(h) paste0(paste(utils::head(h, 5L), collapse = ", "), " et 1 autre(s)")
for (n in names(refuses))
  verifier(sprintf("En-tetes refuses, avec et sans colonne i, cites tels que recus : %s", n),
           {
             r <- lire(titrer(TRA, refuses[[n]])); s <- lire(sans_i(titrer(TRA, refuses[[n]])))
             identical(r$erreurs, motif(cites(refuses[[n]]))) && identical(r, s) && identical(r$ok, FALSE) &&
               is.null(r$triangle) && identical(c(r$avertissements, r$avertissements_lecture), character(0))
           })
verifier("Fichier sans ligne d'en-tete, colonne i absente ou gardee : trapeze, refus au motif des en-tetes ; triangle carre, refus d'avant #718 (derniere colonne vide sous un en-tete)",
         identical(lire(sans_i(TRA)[-1L])$erreurs, motif(cites(strsplit(sans_i(TRA)[2L], ",")[[1L]]))) &&
           identical(lire(TRA[-1L])$erreurs, motif("1, 300, 962.71, 1564.43, 2025.44 et 2 autre(s)")) &&
           all(vapply(list(sans_i(TRI)[-1L], TRI[-1L]), function(l) startsWith(lire(l)$erreurs, "Colonne(s) vide(s) portant un en-tete dans le triangle"), NA)))
verifier("Colonne de fin vide sans en-tete, retiree avant la regle : sans en-tete, refus ; en-tetes 0 a 5, lu",
         startsWith(lire(paste0(sans_i(TRA)[-1L], ","))$erreurs, "En-tetes des annees de developpement (") &&
           identical(lire(paste0(titrer(TRA, 0:5), ",")), ref))

# Nombre de colonnes : le pas demande deux en-tetes ; en deca de cinq colonnes,
# D(2)(c) refuse un triangle aux en-tetes admis.
dev <- function(k, h) lire(vapply(strsplit(titrer(TRA, h), ",", fixed = TRUE), function(z) paste(z[seq_len(k + 1L)], collapse = ","), ""))$erreurs
verifier("Une colonne de developpement : aucun pas, refus de D(2)(c) ; deux colonnes : 0, 1 de meme, 960, 300 au motif des en-tetes",
         any(startsWith(dev(1L, c(300, 1:5)), "D(2)(c)")) && any(startsWith(dev(2L, 0:5), "D(2)(c)")) &&
           identical(dev(2L, c(960, 300, 1:4)), motif("960, 300")))

# Ordre des refus : ceux d'avant #718 l'emportent, sauf cellules et geometrie.
sauf <- c(300, 960, 1500, 2020, 2290, 2400)
bytes718 <- local({ d <- utils::read.csv(text = titrer(TRA, sauf), check.names = FALSE); n <- "\xe9"; Encoding(n) <- "bytes"; names(d)[7L] <- n; d })
verifier("Ordre : colonne i en double, valeurs de i, ligne vide intercalee, en-tete \"bytes\" et ligne 1 vide l'emportent sur le motif des en-tetes",
         startsWith(lire(sub("^i,300", "i,I", titrer(TRA, sauf)))$erreurs, "En-tete de la colonne i present plusieurs fois") &&
           startsWith(lire(sub("^3,", "9,", titrer(TRA, sauf)))$erreurs, "Colonne i ") &&
           startsWith(lire(append(titrer(TRA, sauf), ",,,,,,", 4L))$erreurs, "Ligne(s) vide(s) intercalee(s)") &&
           grepl("bytes", engine_lire_triangle(bytes718)$erreurs, fixed = TRUE) &&
           identical(lire(c(",,,,,,", titrer(TRA, sauf)))$erreurs, MOTIF_LIGNE1_VIDE))
verifier("Ordre : le motif des en-tetes l'emporte sur une cellule non numerique et sur les refus de mw_valider_triangle()",
         {
           txt <- function(h) sub("^2,[^,]*", "2,abc", titrer(TRA, h)); neg <- function(h) sub("^2,", "2,-", titrer(TRA, h))
           startsWith(lire(txt(0:5))$erreurs, "Cellule(s) non numerique(s)") && !lire(neg(0:5))$ok &&
             identical(lire(txt(sauf))$erreurs, motif(cites(sauf))) && identical(lire(neg(sauf))$erreurs, motif(cites(sauf)))
         })

verifier("Motif des en-tetes : en-tetes cites echappes",
         {
           d <- utils::read.csv(text = titrer(TRA, sauf), check.names = FALSE); names(d)[2L] <- "\t300"
           identical(engine_lire_triangle(d)$erreurs, motif("\\t300, 960, 1500, 2020, 2290 et 1 autre(s)"))
         })

# Colonne d'annees d'accident sous un autre en-tete que i. Texte d'actuary, mot
# pour mot.
motif_annees <- function(k, de, a) sprintf("Colonne %d du fichier : des entiers qui se suivent, de %d a %d, sur toutes les lignes, sous un en-tete vide ou sans chiffre. Cette colonne semble porter des annees, non des montants. Si ce sont les annees d'accident, lui donner l'en-tete i, ou la retirer si le fichier a deja une colonne i. Si ce sont les annees de developpement, le triangle est transpose : le fournir avec une ligne par annee d'accident. Si ce sont des montants, lui donner un en-tete d'annee de developpement, par exemple j0 pour la premiere.", k, de, a)
# Lignes l (colonne i en tete) ou la colonne d'annees porte titre et valeurs v ;
# place : au lieu de i, apres i, ou en derniere colonne sans i.
annees <- function(l, titre, v, place = "i") {
  v <- c(titre, v); h <- sub("^[^,]*,", "", l)
  switch(place, i = paste(v, h, sep = ","), apres = paste(sub(",.*$", "", l), v, h, sep = ","), fin = paste(h, v, sep = ","))
}
CAS_ANNEES <- list(
  "annee, 1 a 8" = list(1L, "annee", 1:8, "i"), "en-tete vide, 1 a 8" = list(1L, "", 1:8, "i"),
  "annee, 2017 a 2024" = list(1L, "annee", 2017:2024, "i"), "en-tete vide, 2017 a 2024" = list(1L, "", 2017:2024, "i"),
  "i puis annee, 2017 a 2024" = list(2L, "annee", 2017:2024, "apres"), "annee en derniere colonne, 2017 a 2024" = list(NA, "annee", 2017:2024, "fin"))
for (n in names(CAS_ANNEES)) for (geo in c("trapeze", "carre"))
  verifier(sprintf("Colonne d'annees, %s : %s, refusee au seul motif dedie, a sa position", geo, n), {
    k <- CAS_ANNEES[[n]]; l <- if (geo == "trapeze") TRA else TRI
    r <- lire(annees(l, k[[2L]], k[[3L]], k[[4L]]))
    pos <- if (is.na(k[[1L]])) length(strsplit(l[1L], ",")[[1L]]) else k[[1L]]
    identical(r$erreurs, motif_annees(pos, min(k[[3L]]), max(k[[3L]]))) && !r$ok && is.null(r$triangle) && !length(r$avertissements_lecture)
  })
verifier("Colonne d'annees : remede du motif, en-tete i, trapeze lu ; colonne retiree quand i existe deja, de meme",
         identical(lire(annees(TRA, "i", 2017:2024)), ref) && identical(lire(sans_i(annees(TRA, "annee", 2017:2024))), ref))
verifier("Triangle carre transpose, premiere colonne \"dev\" de 0 a 7 : refuse, le motif dit que le triangle est transpose",
         {
           m <- do.call(rbind, strsplit(paste0(TRI[-1L], ",$"), ",", fixed = TRUE))[, 2:9]
           r <- lire(c(paste(c("dev", 1:8), collapse = ","), paste(0:7, apply(t(m), 1L, paste, collapse = ","), sep = ",")))
           identical(r$erreurs, motif_annees(1L, 0L, 7L)) && !r$ok && is.null(r$triangle) &&
             grepl("Si ce sont les annees de developpement, le triangle est transpose :", r$erreurs, fixed = TRUE)
         })
verifier("Colonne d'annees sous \"ann<E9>e\" en Windows-1252 et sous \"ann\u00e9e\" en UTF-8 : refusee, sans erreur",
         {
           f <- tempfile(fileext = ".csv"); g <- tempfile(fileext = ".csv"); l <- annees(TRA, "annXe", 2017:2024)
           o <- charToRaw(paste0(paste(l, collapse = "\n"), "\n")); k <- match(charToRaw("X"), o)
           writeBin(c(o[seq_len(k - 1L)], as.raw(0xe9), o[-seq_len(k)]), f)
           writeBin(c(o[seq_len(k - 1L)], as.raw(c(0xc3, 0xa9)), o[-seq_len(k)]), g)
           identical(engine_lire_triangle(engine_lire_csv(f))$erreurs, motif_annees(1L, 2017L, 2024L)) &&
             identical(engine_lire_triangle(engine_lire_csv(g))$erreurs, motif_annees(1L, 2017L, 2024L))
         })
verifier("Colonne d'annees, position dans le fichier : colonne vide retiree devant elle, comptee",
         identical(lire(paste0(",", annees(TRA, "annee", 2017:2024, "apres")))$erreurs, motif_annees(3L, 2017L, 2024L)))
montants <- function(v, h) vapply(seq_along(TRA), function(k) sub("^([^,]*),[^,]*,", sprintf("\\1,%s,", c(h, v)[k]), TRA[k]), "")
verifier("Montants 10 a 17 dans la premiere colonne de developpement : lus sous j0, 0 ou annee0 ; refuses sous \"dev\"",
         isTRUE(lire(montants(10:17, "j0"))$ok) && isTRUE(lire(montants(10:17, "annee0"))$ok) &&
           isTRUE(lire(titrer(montants(10:17, "j0"), 0:5))$ok) &&
           identical(lire(montants(10:17, "dev"))$erreurs, motif_annees(2L, 10L, 17L)))
verifier("Hors de la regle : colonne sans chiffre a pas de 2, decroissante, non entiere, ou a une cellule vide : jamais le motif de la colonne d'annees",
         all(vapply(list(2 * 1:8, 8:1, 1:8 + 0.5, c(1:7, ""), c("", 2:8), rep(5, 8)), function(v) {
           r <- lire(annees(TRA, "annee", v)); !any(startsWith(r$erreurs, "Colonne 1 du fichier")) }, NA)))
verifier("Moins de cinq lignes : la regle ne s'applique pas (refus de mw_valider_triangle()) ; cinq lignes : elle s'applique",
         {
           p <- function(n) c(paste(c("annee", paste0("j", seq_len(n) - 1L)), collapse = ","),
                              vapply(seq_len(n), function(a) paste(c(a, 100 * (1:(n - a + 1)) + a, rep("", a - 1L)), collapse = ","), ""))
           identical(lire(p(5L))$erreurs, motif_annees(1L, 1L, 5L)) && !lire(p(4L))$ok && !any(startsWith(lire(p(4L))$erreurs, "Colonne 1 du fichier"))
         })
verifier("Ordre : une cellule non numerique l'emporte sur la colonne d'annees ; en-tete vide puis montants : la colonne d'annees est citee ; deux colonnes d'annees : la premiere seule est citee",
         startsWith(lire(sub(",311", ",abc", annees(TRA, "annee", 1:8)))$erreurs, "Cellule(s) non numerique(s)") &&
           identical(lire(annees(titrer(TRA, sauf), "", 1:8))$erreurs, motif_annees(1L, 1L, 8L)) &&
           identical(lire(annees(annees(TRA, "annee", 1:8), "exercice", 2017:2024, "apres"))$erreurs, motif_annees(1L, 1L, 8L)))

# Colonne en plus (total, primes, charge ultime...) : motif d'actuary, mot pour mot.
motif_plus <- function(pos) sprintf("Colonne(s) %s du fichier : une valeur sur toutes les lignes, sous un en-tete vide ou sans chiffre, alors que d'autres en-tetes portent un chiffre. Dans un triangle, seule la premiere annee de developpement est renseignee sur toutes les lignes. Si une de ces colonnes porte autre chose qu'une annee de developpement (total, primes, charge ultime, annees...), la retirer. Si elle porte bien les cumuls d'une annee de developpement, lui donner un en-tete avec son numero, par exemple j0 pour la premiere.", pos)
# Colonne (titre, valeurs v) ajoutee apres la colonne k de l (en fin par defaut) ;
# projete : cellules vides remplies par le dernier cumul de la ligne, majore de
# 10 par annee, la ou ou(i, j) est vrai ; partout par defaut.
morceaux <- function(l) { m <- do.call(rbind, strsplit(paste0(l, ",$"), ",", fixed = TRUE)); m[, -ncol(m)] }
recoller <- function(m) apply(m, 1L, paste, collapse = ",")
ajouter <- function(l, titre, v, k = ncol(morceaux(l))) { m <- morceaux(l); recoller(cbind(m[, seq_len(k)], c(titre, v), m[, -seq_len(k)], deparse.level = 0)) }
projete <- function(l, ou = function(i, j) TRUE) {
  m <- morceaux(l)
  for (i in 2:nrow(m)) { d <- max(which(m[i, ] != "")); for (j in seq_len(ncol(m))[-seq_len(d)])
    if (ou(i - 2L, j - 2L)) m[i, j] <- format(as.numeric(m[i, d]) + 10 * (j - d), digits = 15) }
  recoller(m)
}
total <- function(l) { m <- morceaux(l)[-1L, -1L]; format(rowSums(array(suppressWarnings(as.numeric(m)), dim(m)), na.rm = TRUE), digits = 15, trim = TRUE) }
N <- function(k) c("N", paste0("N+", seq_len(k)))
PRIMES <- c(5000, 5200, 5100, 5400, 5600, 5500, 5900, 6100); ULTIME <- c(2499, 2706, 2796, 2876, 2856, 2705, 1981, 1213)
NON_SUIVIES <- c(2015, 2017:2023)
suivante <- function(i, j) i + j == 8L
REFUS_PLUS <- list(
  "Total en fin" = list("8", ajouter(TRA, "Total", total(TRA))), "Primes en fin" = list("8", ajouter(TRA, "Primes", PRIMES)),
  "Primes apres i" = list("2", ajouter(TRA, "Primes", PRIMES, 1L)), "Primes avant i" = list("1", paste(c("Primes", PRIMES), TRA, sep = ",")),
  "Provisions au milieu" = list("5", ajouter(TRA, "Provisions", PRIMES, 4L)), "Ultime en fin" = list("8", ajouter(TRA, "Ultime", ULTIME)),
  "en-tete vide en fin" = list("8", ajouter(TRA, "", ULTIME)), "Total et Primes" = list("8, 9", ajouter(ajouter(TRA, "Total", total(TRA)), "Primes", PRIMES)),
  "en-tetes 0 a 5 et Total" = list("8", ajouter(titrer(TRA, 0:5), "Total", total(TRA))), "sans colonne i, Total" = list("7", sans_i(ajouter(TRA, "Total", total(TRA)))),
  "N, N+1... et Total : N cite aussi" = list("2, 8", ajouter(titrer(TRA, N(5)), "Total", total(TRA))),
  "annee non consecutive" = list("1", annees(TRA, "annee", NON_SUIVIES)), "annee decroissante" = list("1", annees(TRA, "annee", 2024:2017)),
  "triangle carre et Total" = list("10", ajouter(TRI, "Total", total(TRI))), "triangle carre, Primes apres i" = list("2", ajouter(TRI, "Primes", PRIMES, 1L)),
  "contrepartie : N, N+1..., projete" = list("2", titrer(projete(TRA), N(5))), "contrepartie : j0 a j4, ultime, projete" = list("7", titrer(projete(TRA), c(paste0("j", 0:4), "ultime"))),
  "contrepartie : N, N+1..., diagonale suivante projetee" = list("2", titrer(projete(TRA, suivante), N(5))),
  "contrepartie : triangle carre, N, N+1..., projete" = list("2", titrer(projete(TRI), N(7))))
for (n in names(REFUS_PLUS))
  verifier(sprintf("Colonne en plus, %s : refusee au seul motif dedie, a ses positions", n),
           { r <- lire(REFUS_PLUS[[n]][[2L]])
             identical(r$erreurs, motif_plus(REFUS_PLUS[[n]][[1L]])) && !r$ok && is.null(r$triangle) && !length(r$avertissements_lecture) })
verifier("Colonne en plus, positions dans le fichier : colonne vide retiree devant elle, comptee ; six colonnes : cinq citees",
         identical(lire(paste0(",", ajouter(TRA, "Total", total(TRA))))$erreurs, motif_plus("9")) &&
           identical(lire(Reduce(function(l, h) ajouter(l, h, PRIMES), letters[1:6], TRA))$erreurs, motif_plus("8, 9, 10, 11, 12 et 1 autre(s)")))
verifier("Colonne en plus, remedes du motif : colonne retiree, ou en-tete avec son numero : triangle lu, identique",
         {
           p <- lire(projete(TRA))
           isTRUE(p$ok) && identical(lire(sans_i(annees(TRA, "annee", NON_SUIVIES))), ref) &&
             identical(lire(titrer(projete(TRA), c("j0", N(5)[-1L]))), p) &&
             identical(lire(sub("ultime", "j5", titrer(projete(TRA), c(paste0("j", 0:4), "ultime")))), p)
         })
LUS_PLUS <- list("N, N+1..." = N(5), "j0 a j4, ultime" = c(paste0("j", 0:4), "ultime"), "0 a 4, ultime" = c(0:4, "ultime"), "tous sans chiffre" = letters[1:6],
                 "premier vide" = c("", 1:5), "vide au milieu" = c(0, 1, "", 3:5))
for (n in names(LUS_PLUS))
  verifier(sprintf("Triangle juste a en-tetes sans chiffre, avec et sans colonne i : %s, lu, identique", n),
           identical(lire(titrer(TRA, LUS_PLUS[[n]])), ref) && identical(lire(sans_i(titrer(TRA, LUS_PLUS[[n]]))), ref))
verifier("Triangle carre a en-tetes N, N+1... : lu, identique", identical(lire(titrer(TRI, N(7))), lire(TRI)))
verifier("Valeurs projetees sous des en-tetes tous avec, ou tous sans chiffre (diagonale suivante, tout le triangle, derniere colonne) : lues, avec l'avertissement de la diagonale (#491)",
         all(vapply(list(projete(TRA, suivante), projete(TRA), projete(TRA, function(i, j) j == 5L), projete(TRI)), function(l) {
           r <- lire(l); s <- lire(titrer(l, letters[seq_len(ncol(morceaux(l)) - 1L)]))
           isTRUE(r$ok) && identical(r, s) && identical(r$triangle, { m <- morceaux(l)[-1L, -1L]; x <- array(suppressWarnings(as.numeric(m)), dim(m)); x }) &&
             length(r$avertissements_lecture) == 1L && startsWith(r$avertissements_lecture, "Cellule(s) renseignee(s) sous la diagonale")
         }, NA)))
verifier("Matrice et data.frame sans en-tetes propres, remplis partout : lus (tous les en-tetes sont absents)",
         { m <- lire(projete(TRA))$triangle; isTRUE(engine_lire_triangle(m)$ok) && isTRUE(engine_lire_triangle(as.data.frame(m))$ok) })
# Limites figees : une septieme colonne est lue ; avertissement de la diagonale
# ou aucun. Une regle etendue a l'un de ces cas change le document et le tableau.
LIMITES_PLUS <- list("Total 2024" = list(1L, ajouter(TRA, "Total 2024", total(TRA))), "Colonne8" = list(1L, ajouter(TRA, "Colonne8", total(TRA))),
                     "annee1" = list(1L, annees(TRA, "annee1", 2017:2024)), "Total, une case vide" = list(1L, ajouter(TRA, "Total", c(total(TRA)[1:7], ""))),
                     "Ultime sur les deux premieres lignes" = list(0L, ajouter(TRA, "Ultime", c(ULTIME[1:2], rep("", 6)))),
                     "en-tetes tous sans chiffre et Total" = list(1L, ajouter(titrer(TRA, letters[1:6]), "Total", total(TRA))),
                     "en-tetes tous sans chiffre, annee non consecutive" = list(1L, annees(titrer(TRA, letters[1:6]), "annee", NON_SUIVIES)))
for (n in names(LIMITES_PLUS))
  verifier(sprintf("Limite figee, colonne en plus non reconnue : %s", n),
           { r <- lire(LIMITES_PLUS[[n]][[2L]]); isTRUE(r$ok) && identical(dim(r$triangle), c(8L, 7L)) && identical(length(r$avertissements_lecture), LIMITES_PLUS[[n]][[1L]]) })
verifier("Colonne en plus : cinq lignes, la regle s'applique ; quatre, non (refus de mw_valider_triangle())",
         {
           p <- function(n) c(paste(c(paste0("j", seq_len(n - 1L) - 1L), "Total"), collapse = ","),
                              vapply(seq_len(n), function(a) paste(c(100 * seq_len(min(n - 1L, n - a + 1L)) + a, rep("", max(0L, a - 2L)), 900 + 7 * a), collapse = ","), ""))
           identical(lire(p(5L))$erreurs, motif_plus("5")) && !lire(p(4L))$ok && !any(startsWith(lire(p(4L))$erreurs, "Colonne(s)"))
         })
verifier("Colonne en plus : il faut deux colonnes pleines ; une seule cellule projetee y suffit ; Total seule colonne pleine (j0 a une case vide) : refus de mw_valider_triangle()",
         {
           une <- function(l) lire(projete(l, function(i, j) i == 7L && j == 1L))
           trou <- lire(sub("^(3),[^,]*", "\\1,", ajouter(TRA, "Total", total(TRA))))
           identical(une(titrer(TRA, N(5)))$erreurs, motif_plus("2")) && isTRUE(une(TRA)$ok) &&
             !trou$ok && length(trou$erreurs) == 1L && startsWith(trou$erreurs, "Cellule observee manquante")
         })
verifier("Ordre : cellule non numerique, puis colonne d'annees, puis colonne en plus, puis mw_valider_triangle()",
         {
           t_ <- ajouter(TRA, "Total", total(TRA)); a <- ajouter(annees(TRA, "annee", 1:8), "Total", total(TRA)); neg <- function(l) sub("^2,", "2,-", l)
           startsWith(lire(sub("^2,[^,]*", "2,abc", t_))$erreurs, "Cellule(s) non numerique(s)") &&
             identical(lire(a)$erreurs, motif_annees(1L, 1L, 8L)) && identical(lire(sub("^annee", "i", a))$erreurs, motif_plus("8")) &&
             !lire(neg(TRA))$ok && identical(lire(neg(t_))$erreurs, motif_plus("8"))
         })

# Millesimes.
mil <- lire(titrer(TRI, 2017:2024))
verifier("Millesimes : triangle identique, avertissement mot pour mot dans avertissements_lecture et dans avertissements, une fois ; bornes 1900 et 2100",
         identical(mil$triangle, lire(TRI)$triangle) && identical(mil$avertissements_lecture, MILLESIMES) &&
           identical(mil$avertissements, c(lire(TRI)$avertissements, MILLESIMES)) &&
           identical(lire(titrer(TRA, 1900:1905))$avertissements_lecture, MILLESIMES) &&
           identical(lire(titrer(TRA, 2095:2100))$avertissements_lecture, MILLESIMES) &&
           identical(lire(titrer(TRA, 1899:1904)), ref) && identical(lire(titrer(TRA, 2096:2101)), ref))
verifier("Millesimes et cellule sous la diagonale : les deux avertissements de lecture ; refus en aval : aucun",
         {
           r <- lire(sub(",$", ",999", titrer(TRI, 2017:2024))); z <- lire(sub("^2,", "2,-", titrer(TRI, 2017:2024)))
           length(r$avertissements_lecture) == 2L && startsWith(r$avertissements_lecture[1L], "Cellule(s) renseignee(s) sous la diagonale") &&
             identical(r$avertissements_lecture[2L], MILLESIMES) && !z$ok && !length(z$avertissements_lecture) &&
             !(MILLESIMES %in% z$avertissements)
         })

# Classeur : en-tetes en cellules texte (ecrivain du moteur) puis nombre.
if (nzchar(Sys.which("zip"))) {
  xlsx <- function(l, nombres) {
    f <- tempfile(fileext = ".xlsx"); d <- tempfile("x718_"); on.exit(unlink(c(f, d), recursive = TRUE))
    engine_ecrire_xlsx(utils::read.csv(text = l, check.names = FALSE), f)
    if (nombres) {
      utils::unzip(f, exdir = d); unlink(f); p <- file.path(d, "xl", "worksheets", "sheet1.xml")
      x <- paste(readLines(p, warn = FALSE), collapse = "\n")
      y <- gsub("(<c r=\"[A-Z]+1\") t=\"inlineStr\"><is><t>([0-9.]+)</t></is></c>", "\\1><v>\\2</v></c>", x)
      if (identical(x, y)) stop("aucun en-tete converti en nombre")
      writeLines(y, p, useBytes = TRUE)
      od <- setwd(d); utils::zip(f, list.files(".", recursive = TRUE, all.files = TRUE), flags = "-r9Xq"); setwd(od)
    }
    engine_lire_triangle(engine_lire_xlsx(f))
  }
  for (nombres in c(FALSE, TRUE))
    verifier(sprintf("Classeur, en-tetes en cellules %s : memes refus, admissions et avertissement qu'en CSV", if (nombres) "nombre" else "texte"),
             identical(xlsx(titrer(TRA, 0:5 + 0.5), nombres), ref) &&
               identical(xlsx(sans_i(TRA)[-1L], nombres), lire(sans_i(TRA)[-1L])) &&
               identical(xlsx(titrer(TRA, rep(500, 6)), nombres)$erreurs, motif(cites(rep(500, 6)))) &&
               identical(xlsx(titrer(TRI, 2017:2024), nombres), mil))
  verifier("Classeur : colonne d'annees sous \"annee\" ou sous une cellule d'en-tete vide (lue \"V<k>\"), meme refus qu'en CSV",
           {
             vide <- function(l) { d <- utils::read.csv(text = l, check.names = FALSE); names(d)[1L] <- ""; f <- tempfile(fileext = ".xlsx")
               engine_ecrire_xlsx(d, f); r <- engine_lire_xlsx(f); unlink(f); r }
             lu <- vide(annees(TRA, "annee", 2017:2024))
             identical(xlsx(annees(TRA, "annee", 2017:2024), FALSE)$erreurs, motif_annees(1L, 2017L, 2024L)) &&
               identical(names(lu)[1L], "V1") && identical(engine_lire_triangle(lu)$erreurs, motif_annees(1L, 2017L, 2024L))
           })
  for (n in names(REFUS_PLUS))
    verifier(sprintf("Classeur, colonne en plus, %s : meme refus qu'en CSV", n),
             identical(xlsx(REFUS_PLUS[[n]][[2L]], FALSE), lire(REFUS_PLUS[[n]][[2L]])))
  verifier("Classeur : triangles justes a en-tetes sans chiffre, et limites, lus comme en CSV",
           all(vapply(LUS_PLUS, function(h) identical(xlsx(titrer(TRA, h), FALSE), ref), NA)) &&
             all(vapply(LIMITES_PLUS, function(k) identical(xlsx(k[[2L]], FALSE), lire(k[[2L]])), NA)))
} else cat("  [saute] classeurs (#718) : commande zip absente\n")
verifier("Matrice et data.frame sans en-tetes propres (V1, V2...) : lus",
         isTRUE(engine_lire_triangle(ref$triangle)$ok) && isTRUE(engine_lire_triangle(as.data.frame(ref$triangle))$ok))

fin_fichier()

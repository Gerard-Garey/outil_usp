###############################################################################
#  tests/unitaires/test_integrite_classeur.R  --  INTEGRITE DE L'ARCHIVE D'UN
#  CLASSEUR (#719)
#
#  engine_lire_xlsx() : taille et CRC-32 des parties lues, partie en double
#  (meme nom, ou meme nom a la casse pres), archive incomplete ou malformee :
#  refus motives. CRC-32 compare a des valeurs publiees et a la fin de fichier
#  gzip ecrite par R (zlib). Archives construites octet par octet : ni commande
#  zip, ni paquet.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_integrite_classeur.R")

# --- CRC-32 -------------------------------------------------------------------
hexa <- function(crc) paste(rev(as.character(crc)), collapse = "")
# Fin d'un fichier gzip : CRC-32 puis taille, calcules par zlib (RFC 1952).
crc_zlib <- function(o) {
  f <- tempfile(); on.exit(unlink(f)); con <- gzfile(f, "wb"); writeBin(o, con); close(con)
  z <- readBin(f, "raw", file.size(f)); z[length(z) - 7:4]
}
suite <- function(n) as.raw((seq_len(n) * 7919) %/% 13 %% 256)
CONNUS <- list("cbf43926" = charToRaw("123456789"), "00000000" = raw(0), "e8b7be43" = charToRaw("a"),
               "414fa339" = charToRaw("The quick brown fox jumps over the lazy dog"),
               "190a55ad" = raw(32), "ff6cab0b" = as.raw(rep(255, 32)))
for (h in names(CONNUS))
  verifier(sprintf("CRC-32 : valeur connue %s (%d octets)", h, length(CONNUS[[h]])), identical(hexa(.crc32(CONNUS[[h]])), h))
LONGUEURS <- c(1:70, 4092, 4093, 65535, 1e6 + 1)
verifier("CRC-32 : egal a celui de zlib pour 74 longueurs, de 1 a 1 000 001 octets ; suites toutes differentes",
         {
           z <- lapply(LONGUEURS, function(n) crc_zlib(suite(n)))
           length(z) == 74L && !anyDuplicated(vapply(z, hexa, "")) &&
             identical(lapply(LONGUEURS, function(n) .crc32(suite(n))), z)
         })
verifier("CRC-32 : un seul bit change, somme differente (chaque bit de 40 octets)",
         { o <- suite(40); s <- .crc32(o)
           all(vapply(0:319, function(b) { x <- o; k <- b %/% 8 + 1; x[k] <- xor(x[k], as.raw(2^(b %% 8))); !identical(.crc32(x), s) }, NA)) })

# --- Archives forgees -----------------------------------------------------------
le <- function(x, k) as.raw(x %/% 256^(seq_len(k) - 1) %% 256)
# parties : liste nommee de vecteurs raw, sans compression. inscrits : taille ou
# crc a inscrire a la place du vrai, par nom de partie. forme : "simple",
# "descripteur" (bit 3, somme et tailles nulles dans l'en-tete local), "zip64".
archive <- function(parties, inscrits = list(), forme = "simple", noms = names(parties), avant = raw(0), apres = raw(0), commentaire = raw(0)) {
  corps <- avant; central <- raw(0); n64 <- 2^32 - 1
  for (i in seq_along(parties)) {
    o <- parties[[i]]; nom <- charToRaw(noms[i]); ici <- length(corps); x <- inscrits[[noms[i]]]
    crc <- if (is.null(x$crc)) crc_zlib(o) else x$crc
    t <- if (is.null(x$taille)) length(o) else x$taille
    d <- forme == "descripteur"; z <- forme == "zip64"
    commun <- c(le(if (d) 8 else 0, 2), le(0, 2), le(0, 2), le(33, 2))
    tailles <- if (z) le(c(n64), 4) else NULL
    champ <- if (z) c(le(1, 2), le(24, 2), le(t, 8), le(length(o), 8), le(ici, 8)) else raw(0)
    local64 <- if (z) c(le(1, 2), le(16, 2), le(t, 8), le(length(o), 8)) else raw(0)
    corps <- c(corps, as.raw(c(0x50, 0x4b, 3, 4)), le(20, 2), commun,
               if (d) raw(12) else c(crc, if (z) c(tailles, tailles) else c(le(length(o), 4), le(t, 4))),
               le(length(nom), 2), le(length(local64), 2), nom, local64, o,
               if (d) c(as.raw(c(0x50, 0x4b, 7, 8)), crc, le(length(o), 4), le(t, 4)))
    central <- c(central, as.raw(c(0x50, 0x4b, 1, 2)), le(20, 2), le(20, 2), commun, crc,
                 if (z) c(tailles, tailles) else c(le(length(o), 4), le(t, 4)),
                 le(length(nom), 2), le(length(champ), 2), le(0, 2), le(0, 2), le(0, 2), le(0, 4),
                 if (z) tailles else le(ici, 4), nom, champ)
  }
  n <- length(parties); debut <- length(corps); corps <- c(corps, central); z <- forme == "zip64"
  if (z) corps <- c(corps, as.raw(c(0x50, 0x4b, 6, 6)), le(44, 8), le(45, 2), le(45, 2), le(0, 4), le(0, 4), le(n, 8), le(n, 8),
                    le(length(central), 8), le(debut, 8), as.raw(c(0x50, 0x4b, 6, 7)), le(0, 4), le(debut + length(central), 8), le(1, 4))
  c(corps, as.raw(c(0x50, 0x4b, 5, 6)), le(0, 4), if (z) as.raw(rep(255, 4)) else c(le(n, 2), le(n, 2)),
    if (z) as.raw(rep(255, 8)) else c(le(length(central), 4), le(debut, 4)), le(length(commentaire), 2), commentaire, apres)
}
lire <- function(o) {
  f <- tempfile(fileext = ".xlsx"); on.exit(unlink(f)); writeBin(o, f)
  tryCatch(engine_lire_xlsx(f), error = identity)
}
F0 <- file.path(RACINE, "tests", "donnees", "classeurs", "poste-windows", "xlsxwriter-defaut_series_temoin.xlsx")
P <- local({
  d <- tempfile("p719_"); on.exit(unlink(d, recursive = TRUE)); utils::unzip(F0, exdir = d)
  n <- list.files(d, recursive = TRUE, all.files = TRUE)
  stats::setNames(lapply(file.path(d, n), function(f) readBin(f, "raw", file.size(f))), n)
})
FE <- "xl/worksheets/sheet1.xml"; SS <- "xl/sharedStrings.xml"
ref <- engine_lire_xlsx(F0)
verifier("Classeur de reference : 8 annees, tableau non vide ; quatre parties lues presentes ; contenu cible unique",
         identical(dim(ref), c(8L, 4L)) && identical(ref$xt[1L], 104.2) &&
           all(c("xl/workbook.xml", "xl/_rels/workbook.xml.rels", FE, SS) %in% names(P)) &&
           length(grepRaw("<v>104.2</v>", P[[FE]], all = TRUE)) == 1L && length(grepRaw("<t>xt</t>", P[[SS]], all = TRUE)) == 1L)

# Formes legitimes.
SAINES <- list(
  "sans compression" = archive(P), "descripteur de donnees (bit 3), somme et tailles nulles dans l'en-tete local" = archive(P, forme = "descripteur"),
  "ZIP64" = archive(P, forme = "zip64"), "commentaire d'archive" = archive(P, commentaire = charToRaw("un commentaire")),
  "ZIP64 et commentaire" = archive(P, forme = "zip64", commentaire = charToRaw("un commentaire")),
  "octets nuls apres l'archive" = archive(P, apres = raw(512)), "octets avant l'archive" = archive(P, avant = charToRaw("#!\n")),
  "entree de dossier repetee" = archive(c(list("xl/" = raw(0)), P, list("xl/" = raw(0)))),
  "nom de partie accentue" = archive(c(P, list("xl/media/\u00e9.png" = suite(9)))),
  "partie non lue de contenu altere" = archive(P, list("xl/styles.xml" = list(crc = raw(4)))))
for (n in names(SAINES)) verifier(sprintf("Archive admise, tableau identique : %s", n), identical(lire(SAINES[[n]]), ref))
verifier("Descripteur de donnees : l'en-tete local de la feuille porte bien une somme et des tailles nulles",
         { o <- SAINES[[2L]]; k <- grepRaw(charToRaw(FE), o, all = TRUE) - 30L
           k <- k[vapply(k, function(j) identical(o[j + 0:3], as.raw(c(0x50, 0x4b, 3, 4))), NA)]
           length(k) == 1L && identical(o[k + 14:25], raw(12)) })

# Refus : motif attendu en entier.
altere <- function(constat) sprintf(TEXTE_REFUS_ALTERE, constat)
double <- function(cle) sprintf("Classeur illisible : l'archive contient deux fois la partie %s (meme nom, a la casse pres) ; rien ne dit laquelle porte les bonnes valeurs. Enregistrer de nouveau le classeur depuis un tableur, puis verifier les valeurs.", cle)
refuse <- function(r, motif) inherits(r, "usp_refus_lecture") && identical(conditionMessage(r), motif)
# Contenu change a longueur egale, somme inscrite de l'original.
alterer <- function(partie, de, vers) {
  k <- grepRaw(de, P[[partie]], fixed = TRUE); q <- P; v <- charToRaw(vers)
  if (length(k) != 1L || length(v) != nchar(de)) stop("alteration non posee : ", partie)
  q[[partie]][k - 1L + seq_along(v)] <- v
  list(altere = archive(q, stats::setNames(list(list(crc = crc_zlib(P[[partie]]))), partie)), coherent = archive(q))
}
somme <- function(partie) altere(sprintf("la partie %s n'a pas la somme de controle (CRC-32) inscrite dans l'archive", partie))
ALTERES <- list(
  "feuille, 104.2 change en 904.2" = c(list(partie = FE), alterer(FE, "<v>104.2</v>", "<v>904.2</v>")),
  "chaines partagees, xt change en zt" = c(list(partie = SS), alterer(SS, "<t>xt</t>", "<t>zt</t>")),
  "xl/workbook.xml, nom de la feuille" = c(list(partie = "xl/workbook.xml"), alterer("xl/workbook.xml", "<sheet name=\"", "<sheet nane=\"")),
  "relations, type de la relation" = c(list(partie = "xl/_rels/workbook.xml.rels"),
                                       alterer("xl/_rels/workbook.xml.rels", "relationships/styles\"", "relationships/stylex\"")))
for (n in names(ALTERES)) {
  a <- ALTERES[[n]]
  verifier(sprintf("Un octet altere, refus : %s ; le meme contenu a somme juste est lu", n),
           refuse(lire(a$altere), somme(a$partie)) && is.data.frame(lire(a$coherent)))
}
verifier("Sans le controle, 104.2 altere serait lu 904.2 : tableau du contenu altere, a somme juste",
         identical(lire(ALTERES[[1L]]$coherent)$xt[1L], 904.2))
verifier("Somme inscrite altere, contenu sain : refus",
         refuse(lire(archive(P, stats::setNames(list(list(crc = raw(4))), FE))), somme(FE)))
faux_taille <- function(e) archive(P, stats::setNames(list(list(taille = length(P[[FE]]) + e)), FE), forme = "descripteur")
verifier("Taille inscrite trop grande d'un octet, contenu et somme justes : refus a la taille ; trop petite : contenu coupe par R, refus a la somme",
         refuse(lire(faux_taille(1)), altere(sprintf("la partie %s compte %d octet(s), et non %d comme l'archive l'indique", FE, length(P[[FE]]), length(P[[FE]]) + 1L))) &&
           refuse(lire(faux_taille(-1)), somme(FE)))
q <- P; k <- grepRaw("<v>104.2</v>", q[[FE]]); q[[FE]][k + 3L] <- charToRaw("9")
double_de <- function(p, nom) archive(c(P, stats::setNames(list(p), nom)))
verifier("Partie en double : la feuille, la table des styles, un double de meme contenu : refus nommant la partie",
         refuse(lire(double_de(q[[FE]], FE)), double(FE)) && refuse(lire(double_de(P[["xl/styles.xml"]], "xl/styles.xml")), double("xl/styles.xml")) &&
           refuse(lire(double_de(P[[FE]], FE)), double(FE)))
for (nom in c("xl/worksheets/Sheet1.xml", "XL/WORKSHEETS/SHEET1.XML", "xl/worksheets/./sheet1.xml", "xl//worksheets/sheet1.xml", "xl\\worksheets\\sheet1.xml"))
  verifier(sprintf("Deux noms de la meme partie a la casse ou a l'ecriture pres (%s) : refus", nom), refuse(lire(double_de(q[[FE]], nom)), double(FE)))
verifier("Deux noms differents : sheet1.xml et sheet10.xml, lu", identical(lire(double_de(q[[FE]], "xl/worksheets/sheet10.xml")), ref))
verifier("Table des chaines en double : motif d'avant #719, sharedStrings.xml et SharedStrings.xml : motif du double",
         grepl("en contient plusieurs", conditionMessage(lire(double_de(P[[SS]], SS))), fixed = TRUE) &&
           refuse(lire(double_de(P[[SS]], "xl/SharedStrings.xml")), double("xl/sharedstrings.xml")))

# Archives malformees.
o0 <- archive(P); fin0 <- length(o0) - 21L
poser <- function(p, v, o = o0) { o[p - 1L + seq_along(v)] <- as.raw(v); o }
central0 <- grepRaw(as.raw(c(0x50, 0x4b, 1, 2)), o0)[1L]
REPERTOIRE <- altere("le repertoire de l'archive ne se lit pas en entier")
MALFORMEES <- list(
  "fichier coupe a la moitie" = list(o0[seq_len(length(o0) %/% 2)], altere("la fin de l'archive manque")),
  "fichier coupe dans son dernier enregistrement" = list(o0[seq_len(length(o0) - 1L)], altere("la fin de l'archive manque")),
  "signature de fin effacee" = list(poser(fin0, 0), altere("la fin de l'archive manque")),
  "nombre de parties trop petit" = list(poser(fin0 + 8, c(3, 0, 3, 0)), REPERTOIRE),
  "nombre de parties trop grand" = list(poser(fin0 + 8, c(255, 255, 255, 255)), REPERTOIRE),
  "taille du repertoire nulle" = list(poser(fin0 + 12, raw(4)), REPERTOIRE),
  "taille du repertoire demesuree" = list(poser(fin0 + 12, rep(255, 4)), REPERTOIRE),
  "signature d'une entree effacee" = list(poser(central0, 0), REPERTOIRE),
  "longueur de nom demesuree" = list(poser(central0 + 28, c(255, 255)), REPERTOIRE),
  "position du repertoire fausse" = list(poser(fin0 + 16, rep(255, 4)), altere("l'archive ne s'ouvre pas")),
  "en-tete local de la premiere partie efface" = list(poser(1, 0), altere("la partie xl/workbook.xml n'a pas pu etre extraite de l'archive")),
  "ZIP64, position de fin fausse" = list({ z <- SAINES[["ZIP64"]]; poser(length(z) - 21 - 12, rep(255, 8), z) }, REPERTOIRE),
  "ZIP64, champ de taille absent" = list({ z <- SAINES[["ZIP64"]]; k <- max(grepRaw(charToRaw(FE), z, all = TRUE)); poser(k + nchar(FE), c(2, 0), z) },
                                          altere("l'archive n'a pas pu etre extraite en entier, et la feuille a lire manque")),
  "ZIP64, 2^40 parties annoncees" = list({ z <- SAINES[["ZIP64"]]; poser(length(z) - 97 + 32, c(0, 0, 0, 0, 0, 1, 0, 0), z) }, REPERTOIRE))
for (n in names(MALFORMEES))
  verifier(sprintf("Archive malformee, refus motive : %s", n), {
    refuse(lire(MALFORMEES[[n]][[1L]]), MALFORMEES[[n]][[2L]])
  })
verifier("Fichier qui n'est pas une archive (vide, texte, dossier, absent) : erreur ordinaire d'avant #719",
         {
           f <- tempfile()
           all(vapply(list(lire(raw(0)), lire(charToRaw("t,xt,yt\n1,2,3\n")), tryCatch(engine_lire_xlsx(tempdir()), error = identity),
                           tryCatch(engine_lire_xlsx(f), error = identity)),
                      function(r) inherits(r, "error") && !inherits(r, "usp_refus_lecture") &&
                        identical(conditionMessage(r), "Classeur illisible : aucune feuille trouvee."), NA))
         })
# Un octet sur 11 de l'archive, altere tour a tour. "sans" : nom de partie
# altere au repertoire, donc classeur sans feuille (erreur ordinaire). "nom",
# sous Windows seulement (mesure : R 4.3.3) : l'octet altere rend un nom de
# partie du repertoire central invalide en UTF-8, et utils::unzip(exdir) leve
# une erreur R ordinaire, au message traduit, au lieu d'un refus du moteur.
# Admise car le fichier est rejete sans qu'aucun tableau soit rendu.
verifier("Archive de quatre parties, un octet altere sur 11 : tableau identique, refus motive, classeur sans feuille ou, sous Windows, nom non UTF-8 rejete, jamais une autre lecture",
         {
           o <- archive(P[c("xl/workbook.xml", "xl/_rels/workbook.xml.rels", FE, SS)])
           # Octets de chaque nom au repertoire (signature PK 1 2 : longueur en
           # 28, nom a partir de 46).
           noms <- lapply(grepRaw(as.raw(c(0x50, 0x4b, 1, 2)), o, fixed = TRUE, all = TRUE),
                          function(k) k + 45L + seq_len(as.integer(o[k + 28L]) + 256L * as.integer(o[k + 29L])))
           nom_non_utf8 <- function(x, i) any(vapply(noms, function(p) i %in% p && !validUTF8(rawToChar(x[p])), NA))
           v <- vapply(seq(1, length(o), by = 11), function(i) {
             x <- o; x[i] <- xor(x[i], as.raw(255)); r <- suppressWarnings(lire(x))
             if (identical(r, ref)) "lu" else if (inherits(r, "usp_refus_lecture")) "refus" else
               if (inherits(r, "error") && identical(conditionMessage(r), "Classeur illisible : aucune feuille trouvee.")) "sans" else
                 if (.Platform$OS.type == "windows" && identical(class(r), c("simpleError", "error", "condition")) &&
                     identical(conditionCall(r), quote(utils::unzip(chemin, exdir = d))) && nom_non_utf8(x, i)) "nom" else "AUTRE" }, "")
           identical(lire(o), ref) && length(v) > 300L && all(v %in% c("lu", "refus", "sans", "nom")) && sum(v == "refus") > 250L && any(v == "lu")
         })

# Neutralite aux options et a la locale. Essais faits hors de verifier(), qui
# intercepte les avertissements : sous warn = 2, celui d'une extraction arretee
# serait une erreur.
essais <- function() lapply(c(SAINES[c(1L, 8L)], list(ALTERES[[1L]]$altere, double_de(q[[FE]], "xl/worksheets/Sheet1.xml"),
                                                      MALFORMEES[[1L]][[1L]], poser(1, 0))), lire)
ATTENDU <- essais()
R_OPTIONS <- local({ a <- options(scipen = -10, digits = 3, warn = 2, encoding = "latin1"); on.exit(options(a)); essais() })
R_LOCALE <- local({ a <- Sys.getlocale("LC_CTYPE"); on.exit(Sys.setlocale("LC_CTYPE", a)); Sys.setlocale("LC_CTYPE", "C"); essais() })
verifier("Neutre aux options (scipen, digits, warn, encoding) et a la locale C : deux tableaux et quatre refus motives, identiques",
         identical(ATTENDU[[1L]], ref) && sum(vapply(ATTENDU, inherits, NA, "usp_refus_lecture")) == 4L &&
           identical(R_OPTIONS, ATTENDU) && identical(R_LOCALE, ATTENDU))

fin_fichier()

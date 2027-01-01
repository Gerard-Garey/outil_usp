###############################################################################
#  tests/outils_classes_simulees.R  --  CLASSES DE PAQUETS ABSENTS, SIMULEES
#  (issue #732) : zoo, xts et integer64 (bit64), sans dependance
#
#  Lu par tests/unitaires/test_series_ts.R, tests/tableau_series_ts.R et
#  tests/tableau_parametres_entier64.R (#771).
#  Deux situations, que le moteur distingue :
#    - paquet non charge (objet relu d'un .rds) : l'objet n'a que ses attributs
#      et ses bits, sans aucune methode. simuler_zoo(), simuler_xts() et
#      simuler_integer64() rendent ces objets ;
#    - paquet charge : ses methodes S3 sont inscrites. avec_methodes() inscrit,
#      le temps d'une expression, les methodes reduites ci-dessous.
#  METHODES_ZOO ne retient que ce qui arretait l'ancien moteur : "[" garde la
#  classe et l'index, c() refuse deux index zoo qui se recouvrent.
#  METHODES_INTEGER64 imite les regles de bit64 (4.8.6, semantique par defaut) :
#  +, -, * et ^ rendent un integer64, / et les fonctions mathematiques un
#  double ; un double place a gauche perd ses decimales, de meme qu'a droite de
#  +, - et des comparaisons.
#  Accord verifie une fois, le 31/12/2026, contre zoo, xts et bit64 (B = 99,
#  jeu donnees_ln.csv) : objets identiques (bits et attributs) ; meme issue de
#  l'ancien moteur pour deux series zoo, deux series xts et des integer64, une
#  ou deux series (sigma_USP egal au bit, memes lignes, types et verdicts).
#  Limite : une seule serie zoo ou xts, methodes posees, n'est pas reproduite.
###############################################################################

simuler_zoo <- function(v, debut = 2010L)
  structure(v, index = seq(as.integer(debut), length.out = length(v)), class = "zoo")
simuler_xts <- function(v, debut = 2010L) {
  m <- as.matrix(v)
  jours <- as.Date(sprintf("%d-12-31", seq(as.integer(debut), length.out = nrow(m))))
  structure(m, index = structure(as.numeric(jours) * 86400, tzone = "UTC", tclass = "Date"),
            class = c("xts", "zoo"))
}
# Entiers (en doubles, exacts) codes sur 64 bits, petit-boutiste ; NA : le plus
# petit entier. Dimensions et noms gardes.
simuler_integer64 <- function(v) {
  a <- attributes(v)
  v <- as.double(v); absent <- is.na(v); v[absent] <- 0
  haut <- floor(v / 2^32); bas <- v - haut * 2^32
  bas <- ifelse(bas >= 2^31, bas - 2^32, bas)
  haut[absent] <- -2^31
  # -2^31 n'est pas un entier de R : NA_integer_, dont les bits sont les siens.
  mots <- suppressWarnings(as.integer(rbind(bas, haut)))
  o <- readBin(writeBin(mots, raw(), endian = "little"), "double", length(v), endian = "little")
  attributes(o) <- a
  class(o) <- "integer64"
  o
}
lire_integer64 <- function(v) {
  mots <- readBin(writeBin(as.vector(unclass(v)), raw(), endian = "little"), "integer", 2L * length(v),
                  endian = "little")
  mots <- matrix(ifelse(is.na(mots), -2^31, mots), 2L)
  o <- mots[2L, ] * 2^32 + ifelse(mots[1L, ] < 0, mots[1L, ] + 2^32, mots[1L, ])
  o[mots[2L, ] == -2^31 & mots[1L, ] == 0] <- NA    # bas nul, haut minimal
  o
}

METHODES_ZOO <- list(
  "[" = list(zoo = function(x, i, ...) {
    a <- attributes(x); v <- as.vector(unclass(x))[i]
    if (!is.null(a$dim)) dim(v) <- c(length(v), 1L)
    structure(v, index = a$index[i], class = a$class)
  }),
  "c" = list(zoo = function(...) {
    index <- unlist(lapply(list(...), attr, "index"))
    if (anyDuplicated(index)) stop("indexes overlap", call. = FALSE)
    unlist(lapply(list(...), as.vector))
  }, xts = function(...) unlist(lapply(list(...), as.vector))))
METHODES_INTEGER64 <- local({
  en_double <- function(v) if (inherits(v, "integer64")) lire_integer64(v) else as.vector(v)
  arrondi <- function(v) simuler_integer64(trunc(v))
  list(
    "as.double" = list(integer64 = function(x, ...) lire_integer64(x)),
    "[" = list(integer64 = function(x, i, ...) structure(as.vector(unclass(x))[i], class = "integer64")),
    "c" = list(integer64 = function(...) {
      l <- list(...)
      simuler_integer64(trunc(unlist(lapply(l, en_double))))
    }),
    "is.na" = list(integer64 = function(x) is.na(lire_integer64(x))),
    "is.finite" = list(integer64 = function(x) !is.na(lire_integer64(x))),
    "is.infinite" = list(integer64 = function(x) rep(FALSE, length(x))),
    "mean" = list(integer64 = function(x, ...) arrondi(mean(lire_integer64(x)))),
    "Ops" = list(integer64 = function(e1, e2) {
      f <- get(.Generic)
      if (missing(e2)) return(arrondi(f(en_double(e1))))
      a <- trunc(en_double(e1)); b <- en_double(e2)
      if (!.Generic %in% c("*", "/", "^")) b <- trunc(b)
      r <- f(a, b)
      if (.Generic %in% c("+", "-", "*", "^")) simuler_integer64(round(r)) else r
    }),
    "Math" = list(integer64 = function(x, ...) get(.Generic)(lire_integer64(x), ...)),
    "Summary" = list(integer64 = function(..., na.rm = FALSE)
      arrondi(do.call(.Generic, c(lapply(list(...), en_double), na.rm = na.rm)))))
})
# Methodes S3 inscrites le temps d'evaluer expr, puis retirees. Refuse si l'une
# existe deja (vrai paquet charge) : elle serait remplacee, puis perdue.
avec_methodes <- function(methodes, expr) {
  table <- get(".__S3MethodsTable__.", envir = .BaseNamespaceEnv, inherits = FALSE)
  noms <- unlist(lapply(names(methodes), function(g) paste(g, names(methodes[[g]]), sep = ".")))
  deja <- noms[vapply(noms, exists, NA, envir = table, inherits = FALSE)]
  if (length(deja)) stop("methode(s) deja inscrite(s) : ", paste(deja, collapse = ", "))
  on.exit(rm(list = intersect(noms, ls(table, all.names = TRUE)), envir = table))
  for (g in names(methodes)) for (cl in names(methodes[[g]]))
    registerS3method(g, cl, methodes[[g]][[cl]], envir = baseenv())
  force(expr)
}
# Serie de classe ts a l'attribut tsp pose sans controle : attr<- et structure()
# refusent des bornes non finies ; une serie serialisee ou forgee peut en porter.
forger_tsp <- function(v, bornes) {
  o <- stats::ts(v, start = 2010)
  octets <- serialize(o, NULL, xdr = FALSE)
  avant <- writeBin(c(2010, 2010 + length(v) - 1, 1), raw(), endian = "little")
  k <- which(vapply(seq_len(length(octets) - 23L), function(i) identical(octets[i:(i + 23L)], avant), NA))
  if (length(k) != 1L) stop("attribut tsp introuvable dans la serie")
  octets[k:(k + 23L)] <- writeBin(as.double(bornes), raw(), endian = "little")
  unserialize(octets)
}

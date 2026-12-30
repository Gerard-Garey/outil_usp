###############################################################################
#  tests/unitaires/test_lecture_csv.R  --  LECTURE D'UN FICHIER CSV (#717)
#
#  engine_lire_csv(), seule fonction du moteur qui ouvre un CSV de donnees, et
#  usp_lire_vecteur() / usp_charger(), qui l'emploient :
#    1. fichiers sains (CSV du depot, exports de l'outil, formes legitimes) :
#       tableau identical() a celui de la recette que l'application appliquait
#       avant #717, ecrite ici en clair ;
#    2. refus motives (classe usp_refus_lecture) : chaque fichier fautif est un
#       fichier sain altere d'une seule chose, la plupart a partir de la sixieme
#       ligne, au-dela des cinq que read.csv() regarde ; le motif rendu est
#       celui de la faute, et lui seul ;
#    3. series en vecteur (constat N1-1) ;
#    4. independance des options de session ; erreurs ordinaires.
#  L'application et le README sont verifies par test_application.R.
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_lecture_csv.R")

recette <- function(f) suppressWarnings(utils::read.csv(
  f, colClasses = "character", blank.lines.skip = FALSE, check.names = FALSE,
  na.strings = character(0), row.names = NULL))
# Octets d'un fichier : chaine (ecrite telle quelle) ou vecteur raw.
fichier <- function(o) {
  f <- tempfile(fileext = ".csv")
  writeBin(if (is.raw(o)) o else charToRaw(o), f)
  f
}
octets <- function(...) do.call(c, lapply(list(...), function(x) if (is.raw(x)) x else charToRaw(x)))
en_lignes <- function(l) paste0(paste(l, collapse = "\n"), "\n")
# Motif d'un refus de lecture ; NA si la lecture aboutit, "erreur ordinaire" si
# l'erreur n'est pas de classe usp_refus_lecture.
motif <- function(expr) tryCatch({ expr; NA_character_ },
  usp_refus_lecture = conditionMessage, error = function(e) "erreur ordinaire")
lu_comme_avant <- function(f) {
  d <- engine_lire_csv(f)
  nrow(d) > 0L && ncol(d) > 0L && all(vapply(d, is.character, NA)) && identical(d, recette(f))
}

## --- 1. Fichiers sains ---------------------------------------------------------
csv_depot <- list.files(file.path(RACINE, c("tests/donnees", "docs/revues")), "\\.csv$",
                        recursive = TRUE, full.names = TRUE)
verifier("engine_lire_csv() : les CSV du depot, lus comme avant #717 (cinq de tests/donnees, d'autres de docs/revues)",
         sum(dirname(csv_depot) == file.path(RACINE, "tests/donnees")) >= 5L && length(csv_depot) >= 9L &&
           all(vapply(csv_depot, lu_comme_avant, NA)))
ln <- utils::read.csv(file.path(RACINE, "tests", "donnees", "donnees_ln.csv"))
tri <- utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw.csv"))
exports <- list(series = ln, triangle = tri,
                trapeze = utils::read.csv(file.path(RACINE, "tests", "donnees", "triangle_mw_trapeze.csv")),
                grille = data.frame(t = 1:8, xt = c(1/3, 1e-300, NA, 2001, 0.1, 5e-324, 1e300, 7), yt = pi * 1:8),
                note = cbind(ln, note = c("tuyau de 5\"", "a, b", "\"\"", "", NA, "d'un an", "a\tb", "x")))
verifier("engine_lire_csv() : exports d'engine_ecrire_csv() lus comme avant #717, valeurs rendues au bit, note a guillemets et a virgules comprise",
         length(exports) == 5L && all(vapply(exports, function(d) {
           f <- fichier(""); engine_ecrire_csv(d, f); l <- engine_lire_csv(f)
           nombres <- vapply(d, is.numeric, NA)
           lu_comme_avant(f) && identical(names(l), names(d)) && any(nombres) &&
             identical(unname(lapply(l[nombres], as.numeric)), unname(lapply(d[nombres], as.numeric))) &&
             (is.null(d$note) || identical(l$note, ifelse(is.na(d$note), "", d$note)))
         }, NA)))
base <- c("t,xt,yt", sprintf("%d,%s,%s", ln$t, format(ln$xt), format(ln$yt)))
sains <- list(
  "fins de ligne CRLF" = gsub("\n", "\r\n", en_lignes(base), fixed = TRUE),
  "fins de ligne CR" = gsub("\n", "\r", en_lignes(base), fixed = TRUE),
  "derniere ligne sans fin de ligne" = paste(base, collapse = "\n"),
  "lignes vides en fin de fichier" = paste0(en_lignes(base), "\n\n"),
  "ligne faite de blancs en fin de fichier" = paste0(en_lignes(base), "  \t \n"),
  "ligne vide intercalee, gardee" = en_lignes(append(base, "", 7L)),
  "colonne de fin vide sans en-tete" = en_lignes(paste0(base, ",")),
  "ligne de separateurs en fin de fichier" = en_lignes(c(base, ",,")),
  "ligne 1 faite de separateurs" = en_lignes(c(",,", base)),
  "marque d'ordre des octets UTF-8" = octets(as.raw(c(0xef, 0xbb, 0xbf)), en_lignes(base)),
  "en-tete en Windows-1252" = octets("t,xt,yt,ann", as.raw(0xe9), "e\n", en_lignes(paste0(base[-1L], ",2020"))),
  "cellules entre guillemets, virgule comprise" = en_lignes(paste0(base, c(",note", rep(",\"a, b\"", 8L)))),
  "guillemet double dans une cellule citee" = en_lignes(paste0(base, c(",note", rep(",\"tuyau de 5\"\"\"", 8L)))),
  "barre oblique inverse avant le guillemet fermant" = en_lignes(paste0(base, c(",note", rep(",\"C:\\\"", 8L)))),
  "cellule NA" = en_lignes(sub("121.28", "NA", base, fixed = TRUE)),
  "blancs autour des cellules" = en_lignes(gsub(",", " , ", base, fixed = TRUE)))
for (n in names(sains))
  verifier(sprintf("engine_lire_csv() : %s, lu comme avant #717", n), lu_comme_avant(fichier(sains[[n]])))
verifier("engine_lire_csv() : fichier compresse gzip, lu comme avant #717 ; octet nul trouve dans son texte",
         {
           f <- tempfile(fileext = ".csv"); g <- tempfile(fileext = ".csv")
           compresser <- function(o, f) { con <- gzfile(f, "wb"); on.exit(close(con)); writeBin(o, con) }
           compresser(charToRaw(en_lignes(base)), f); compresser(octets(en_lignes(base), as.raw(0), "\n"), g)
           lu_comme_avant(f) && identical(engine_lire_csv(f), engine_lire_csv(fichier(en_lignes(base)))) &&
             grepl(sprintf("octet nul (octet %d du fichier)", nchar(en_lignes(base)) + 1L), motif(engine_lire_csv(g)), fixed = TRUE)
         })
verifier("engine_lire_csv() : lignes vides gardees, en fin de fichier comme au milieu",
         nrow(engine_lire_csv(fichier(sains[["lignes vides en fin de fichier"]]))) == 10L &&
           identical(engine_lire_csv(fichier(sains[["ligne vide intercalee, gardee"]]))$t[7L], ""))

## --- 2. Refus motives -------------------------------------------------------------
DEBUTS <- c(nul = "Fichier CSV illisible : octet nul (octet ",
            impair = "Fichier CSV illisible : nombre impair de guillemets doubles (ligne(s) ",
            etendu = "Fichier CSV illisible : une cellule entre guillemets s'etend sur plusieurs lignes,",
            longueur = "Fichier CSV illisible : la ligne ",
            ligne1 = "Ligne 1 du fichier sans aucune valeur")
avec_note <- paste0(base, c(",note", rep(",stable", 8L)))
modifier <- function(l, k, de, vers) { l[k] <- sub(de, vers, l[k], fixed = TRUE); l }
nl <- modifier(avec_note, 7L, "stable", "\"deux\nlignes\"")
sans_t <- sub("^[^,]*,", "", avec_note)
fautifs <- list(
  "guillemet isole, ligne 6" = list("impair", modifier(avec_note, 6L, "stable", "5\" tuyau"), "(ligne(s) 6 du fichier)"),
  "guillemet isole, derniere ligne" = list("impair", modifier(avec_note, 9L, "stable", "5\" tuyau"), "(ligne(s) 9 du fichier)"),
  "trois guillemets isoles" = list("impair", modifier(modifier(modifier(avec_note, 3L, "stable", "5\""), 6L, "stable", "6\""),
                                                      8L, "stable", "7\""), "(ligne(s) 3, 6, 8 du fichier)"),
  "deux guillemets isoles, sans colonne t : annees 3 a 5 perdues au milieu" =
    list("etendu", modifier(modifier(sans_t, 3L, "stable", "5\" tuyau"), 6L, "stable", "6\" tuyau"), "a partir de la ligne 3 du fichier"),
  "deux guillemets isoles, lignes 7 et 9" =
    list("etendu", modifier(modifier(avec_note, 7L, "stable", "5\""), 9L, "stable", "6\""), "a partir de la ligne 7 du fichier"),
  "titre de colonne sur deux lignes" = list("etendu", modifier(avec_note, 1L, "note", "\"note\ninterne\""), "a partir de la ligne 1 du fichier"),
  "note de deux lignes, ligne 7" = list("etendu", nl, "a partir de la ligne 7 du fichier"),
  "virgule decimale, ligne 7" = list("longueur", modifier(base, 7L, "121.28", "121,28"), "(ligne(s) 7 : 4)"),
  "virgule decimale, ligne 3" = list("longueur", modifier(base, 3L, "102.25", "102,25"), "(ligne(s) 3 : 4)"),
  "valeur manquante, ligne 8" = list("longueur", modifier(base, 8L, "132.40,", ""), "(ligne(s) 8 : 2)"),
  "sept lignes trop longues, cinq citees" =
    list("longueur", c(base[1:2], paste0(base[3:9], ",1")), "(ligne(s) 3 : 4, 4 : 4, 5 : 4, 6 : 4, 7 : 4 et 2 autre(s))"),
  "separateur point-virgule, virgule decimale" =
    list("longueur", chartr(".,", ",;", base), "la ligne 1 du fichier compte 1 valeur(s)"),
  "ligne 1 vide" = list("ligne1", c("", base), MOTIF_LIGNE1_VIDE),
  "ligne 1 faite de blancs" = list("ligne1", c("  \t", base), MOTIF_LIGNE1_VIDE))
fautifs_octets <- list(
  "ligne 1 vide apres la marque UTF-8" = list("ligne1", octets(as.raw(c(0xef, 0xbb, 0xbf)), en_lignes(c("", base))), MOTIF_LIGNE1_VIDE),
  "octet nul dans un nombre, ligne 6" = list("nul", octets(en_lignes(base[1:5]), "5,118", as.raw(0), ".41,88.96\n", en_lignes(base[7:9])),
                                           sprintf("(octet %d du fichier)", nchar(en_lignes(base[1:5])) + 6L)),
  "texte UTF-16" = list("nul", octets(as.raw(c(0xff, 0xfe)), as.raw(rbind(as.integer(charToRaw(en_lignes(base))), 0L))),
                        "(octet 4 du fichier)"))
verifier("engine_lire_csv() : fichiers sains dont derivent les fautifs, acceptes",
         all(vapply(list(base, avec_note, sans_t), function(l) lu_comme_avant(fichier(en_lignes(l))), NA)))
rendus <- list()
for (n in c(names(fautifs), names(fautifs_octets))) {
  k <- if (n %in% names(fautifs)) fautifs[[n]] else fautifs_octets[[n]]
  m <- motif(engine_lire_csv(fichier(if (is.raw(k[[2L]])) k[[2L]] else en_lignes(k[[2L]]))))
  rendus[[n]] <- names(DEBUTS)[startsWith(m, DEBUTS)]
  verifier(sprintf("engine_lire_csv() : %s, refuse par son motif", n),
           identical(rendus[[n]], k[[1L]]) && grepl(k[[3L]], m, fixed = TRUE) && !grepl("[^ -~]", m))
}
verifier("engine_lire_csv() : chacun des cinq motifs de refus est rendu par au moins un fichier",
         setequal(unlist(rendus), names(DEBUTS)))
verifier("engine_lire_csv() : le motif d'une note de deux lignes renvoie au classeur .xlsx",
         grepl("une note de deux lignes n'est pas admise dans un CSV : la mettre sur une seule ligne, ou enregistrer le tableau en classeur .xlsx.",
               motif(engine_lire_csv(fichier(en_lignes(nl)))), fixed = TRUE))
verifier("engine_lire_csv() : ces fichiers etaient lus sans erreur par read.csv() seul, huit annees reduites a cinq pour deux guillemets isoles",
         nrow(recette(fichier(en_lignes(fautifs[[4L]][[2L]])))) == 5L &&
           nrow(recette(fichier(en_lignes(fautifs[["virgule decimale, ligne 7"]][[2L]])))) == 9L)
# Octet nul au-dela du premier bloc lu (2^20 octets).
gros <- octets(en_lignes(c("t,xt,yt", rep("1,100,60", 120000L))), "2,10", as.raw(0), "1,60\n")
verifier("engine_lire_csv() : octet nul trouve au-dela du premier bloc de lecture",
         length(gros) > 2^20 && grepl(sprintf("(octet %d du fichier)", length(gros) - 5L), motif(engine_lire_csv(fichier(gros))), fixed = TRUE))

## --- 3. Series en vecteur (N1-1) -----------------------------------------------------
xs <- c("104", "102", "109", "115", "118", "121.28", "132.40", "131.22")
ys <- c("69", "77", "83", "95", "89", "70.22", "78.89", "117.37")
fx <- fichier(en_lignes(c("x", xs))); fy <- fichier(en_lignes(c("y", ys)))
fxv <- fichier(en_lignes(c("x", sub(".", ",", xs, fixed = TRUE))))
fyv <- fichier(en_lignes(c("y", sub(".", ",", ys, fixed = TRUE))))
verifier("usp_charger() : serie en colonne, huit annees lues ; avec dec = \",\" et sep = \";\", memes valeurs",
         identical(usp_charger(fx, fy)[c("x", "T")], list(x = as.numeric(xs), T = 8L)) &&
           identical(usp_charger(fxv, fyv, sep = ";", dec = ","), usp_charger(fx, fy)))
verifier("usp_lire_vecteur() : virgule decimale a partir de la septieme ligne, refusee avec le chemin et les lignes (onze annees avant #717)",
         {
           m <- motif(usp_lire_vecteur(fxv))
           startsWith(m, sprintf("Lecture de %s : %s", fxv, DEBUTS[["longueur"]])) &&
             grepl("(ligne(s) 7 : 2, 8 : 2, 9 : 2)", m, fixed = TRUE) &&
             identical(motif(usp_charger(fx, fyv)), motif(usp_lire_vecteur(fyv)))
         })
verifier("usp_lire_vecteur() : guillemet isole, champ etendu et octet nul refuses comme par engine_lire_csv()",
         identical(vapply(list(en_lignes(c(xs[1:6], "132.40\"", "131.22")), en_lignes(c(xs[1:5], "\"121.28", "132.40\"", "131.22")),
                               octets(en_lignes(xs[1:6]), "13", as.raw(0), "2.40\n")), function(o) {
             f <- fichier(o); m <- motif(usp_lire_vecteur(f))
             names(DEBUTS)[startsWith(sub(sprintf("Lecture de %s : ", f), "", m, fixed = TRUE), DEBUTS)]
           }, ""), c("impair", "etendu", "nul")))
verifier("usp_lire_vecteur() : lignes vides de tete admises ; serie en ligne sous ses annees, precedee de six lignes de blancs, lue comme sans elles (annees et valeurs lues bout a bout avant #717)",
         {
           l <- c("2017,2018,2019,2020,2021", "1,2,3,4,5")
           identical(usp_lire_vecteur(fichier(en_lignes(c("", xs)))), as.numeric(xs)) &&
             identical(usp_lire_vecteur(fichier(en_lignes(l))), as.numeric(1:5)) &&
             identical(usp_lire_vecteur(fichier(en_lignes(c(rep("  ", 6L), l)))), as.numeric(1:5))
         })

## --- 4. Options de session, erreurs ordinaires, unicite de la lecture -----------------------
f_opt <- fichier(octets("t,xt,yt,ann", as.raw(c(0xc3, 0xa9)), "e\n", paste(paste0(base[-1L], ",2020"), collapse = "\n")))
verifier("engine_lire_csv() : meme tableau sous options(encoding, OutDec, scipen, warn = 2), options restituees, apres une lecture comme apres un refus",
         {
           d <- engine_lire_csv(f_opt)
           ancien <- options(encoding = "latin1", OutDec = ",", scipen = -20, warn = 2)
           posees <- options()[c("encoding", "OutDec", "scipen", "warn")]
           d2 <- tryCatch(engine_lire_csv(f_opt), error = identity)
           m2 <- motif(engine_lire_csv(fichier(en_lignes(fautifs[["virgule decimale, ligne 7"]][[2L]]))))
           apres <- options()[c("encoding", "OutDec", "scipen", "warn")]
           options(ancien)
           nrow(d) == 8L && identical(d, d2) && identical(posees, apres) &&
             identical(m2, motif(engine_lire_csv(fichier(en_lignes(fautifs[["virgule decimale, ligne 7"]][[2L]])))))
         })
# Lectures faites hors de verifier(), qui tait les avertissements.
f_court <- fichier("t,xt,yt\n1,100,60")
ancien <- options(warn = 2)
court_r <- tryCatch(utils::read.csv(f_court), error = function(e) "erreur")
court <- tryCatch(engine_lire_csv(f_court), error = function(e) "erreur")
options(ancien)
verifier("engine_lire_csv() : fichier court sans fin de ligne finale, lu sous options(warn = 2), qui fait de l'avertissement de read.csv() une erreur",
         identical(court_r, "erreur") && identical(court, data.frame(t = "1", xt = "100", yt = "60")))
verifier("engine_lire_csv() : marque UTF-8 au-dessus d'une ligne 1 vide ou remplie, meme lecture sous LC_CTYPE = C",
         {
           f1 <- fichier(sains[["marque d'ordre des octets UTF-8"]]); f2 <- fichier(fautifs_octets[["ligne 1 vide apres la marque UTF-8"]][[2L]])
           loc <- Sys.getlocale("LC_CTYPE"); invisible(Sys.setlocale("LC_CTYPE", "C"))
           r <- tryCatch(list(lu_comme_avant(f1), motif(engine_lire_csv(f2))), finally = Sys.setlocale("LC_CTYPE", loc))
           identical(r, list(TRUE, MOTIF_LIGNE1_VIDE))
         })
verifier("engine_lire_csv() : fichier absent, chemin non recevable et fichier vide, erreurs ordinaires et non refus motives",
         identical(motif(engine_lire_csv(tempfile())), "erreur ordinaire") &&
           identical(motif(engine_lire_csv(NA_character_)), "erreur ordinaire") &&
           identical(motif(engine_lire_csv(c(fx, fy))), "erreur ordinaire") &&
           identical(motif(engine_lire_csv(fichier(raw(0)))), "erreur ordinaire"))
# Fonctions du moteur qui appellent une lecture de tableau par R.
LECTURES <- c("read.csv", "read.csv2", "read.table", "read.delim", "read.delim2", "count.fields", "scan")
env_moteur <- environment(run_engine)
fonctions <- Filter(function(n) is.function(get(n, envir = env_moteur)), ls(env_moteur, all.names = TRUE))
lectrices <- Filter(function(n) any(LECTURES %in% all.names(body(get(n, envir = env_moteur)))), fonctions)
verifier("moteur : engine_lire_csv() seule appelle une lecture de tableau de R (read.csv(), count.fields()...)",
         length(fonctions) > 100L && identical(lectrices, "engine_lire_csv"))

fin_fichier()

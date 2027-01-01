###############################################################################
#  tests/unitaires/test_rapport_html.R  --  RAPPORT FIGE (issue #53)
#
#  rapport_html(), encoder_base64(), texte_formule() (R/display_helpers.R) et
#  engine_empreinte() (R/engine.R).
#  Proprietes verifiees : document HTML autonome (DOCTYPE, UTF-8, aucune
#  ressource externe), tests retenus dans la section principale et tests
#  exclus en annexe avec leur verdict, empreintes presentes, stables et
#  sensibles aux donnees, celle du resultat identique pour le meme calcul
#  (trace, entiers ou doubles, options, locale, .rds ; issue #731), formule propre a chaque methode, etat global
#  (.Random.seed, options) inchange ; graphiques d'influence et note sans
#  erreur ni "NA" quand les distances de Cook sont non finies (issue #153) ;
#  profil et reperes du LR sur delta a NA restitues sans erreur (issue #161) ;
#  niveau des bandes du QQ-plot lu dans plots_data$qq_enveloppe, repere
#  asymptotique du profil de delta hors de la legende et dans le cadre,
#  legende et libelle du repere hors de la ligne en delta estime, libelle
#  contraste (issue #162) ; vue Detail : commentaire du moteur long replie
#  sans texte retire, colonne Fonction (champ fonction, #111), commentaire du
#  moteur dans l'annexe des tests exclus, texte entier dans le rapport fige
#  (issue #178) ; ligne "P-values Monte-Carlo" de l'en-tete
#  (texte_p_mc_regime(), issue #240, Q-A4-12 (B)) : V3b arret a la cible et a
#  B_max, V1 au bord et a volumes constants, objet sans p_mc_regime, reserve2 ;
#  graine du flux (metadata$seed_flux_regime) dans valeurs_generateur() et
#  l'en-tete, absente en reserve2 ; rapport sur les sept references nettoyees
#  (sans horodatage, duree_sec ni version_R), tiret dans ces lignes (#263) ;
#  mention de la granularite effective en V3b arrete a B_max seulement
#  (#254), qui renvoie a la colonne "granularite MC" du detail des tests ;
#  colonne "granularite MC" lue dans bootstrap$granularite_stat, comparee a
#  la statistique Monte-Carlo de chaque ligne relevee dans add() (#285) ;
#  p-values sous 1e-4 en trois chiffres significatifs, jamais "0,0000"
#  pour une p-value non nulle, p = 0 rendu "0,0000", frontiere de 1e-4 sans
#  saut (fmt_p(), #323) ; tiret pour une marge theta_equiv ou delta_equiv absente ;
#  virgule decimale des nombres affiches (.num_fr(), fmt_*(), notes, rapport
#  fige ; issue #236) ; regle des verdicts (html_regle_verdicts(), alpha du
#  resultat) en tete de la section des tests du rapport, absente de la
#  section des controles, colonne Sens des tableaux de synthese et de detail,
#  texte du resultat perime, entrees comparees et noms des exports (#725) ;
#  date de reference du calcul et
#  texte applicable dans l'en-tete, lus dans res$metadata, et lignes des
#  declarations en section 4 (issue #504, ADR 0019) ; trapeze I > J (#567,
#  etape 6 de S6) : second point J - 1 du graphique des facteurs (sigma
#  direct), legendes lues dans plots_data$usage_sigma, axe des sigma_j
#  etendu, carre inchange ; texte_formule() du trapeze (texte (t4)), carre a
#  l'octet.
#  References : RFC 4648, section 10 (vecteurs de test base64) ; regle de
#  selection de l'onglet Tests (filtrer_selection).
#  La branche PNG est exercee partout ou capabilities("png") est vrai ; la
#  branche plotly seulement si le paquet est installe (la CI l'installe, #391).
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_rapport_html.R")

.racine <- if (exists("RACINE", inherits = TRUE)) RACINE else
           if (file.exists("R/engine.R")) "." else if (file.exists("../R/engine.R")) ".." else "../.."
source(file.path(.racine, "R", "display_helpers.R"), local = TRUE)

lire <- function(f) { t <- rawToChar(readBin(f, "raw", file.info(f)$size)); Encoding(t) <- "UTF-8"; t }
# Les motifs non ASCII sont ecrits en echappements \uXXXX (chaines marquees
# UTF-8), comme les libelles de display_helpers.R : un litteral accentue est
# lu dans l'encodage natif et, sous LC_CTYPE=POSIX, grepl() echoue
# ("regular expression is invalid UTF-8").
compte <- function(txt, motif) lengths(regmatches(txt, gregexpr(motif, txt, fixed = TRUE)))
# Extrait de txt, de la premiere occurrence de debut a la premiere occurrence
# de fin qui la suit.
entre <- function(txt, debut, fin) {
  i <- regexpr(debut, txt, fixed = TRUE)
  if (i < 0) return("")
  reste <- substr(txt, i, nchar(txt))
  j <- regexpr(fin, reste, fixed = TRUE)
  if (j < 0) return("")
  substr(reste, 1, j + nchar(fin) - 1)
}
# Ligne <tr> de la table qui porte le test `nom` (repere par son balisage).
ligne_de <- function(section, nom) {
  lignes <- regmatches(section, gregexpr("<tr>.*?</tr>", section, perl = TRUE))[[1]]
  lignes[grepl(paste0(">", .echap_html(nom), "</span>"), lignes, fixed = TRUE)]
}

xt <- c(104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)
yt <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 117.37)
tri <- unname(as.matrix(utils::read.csv(file.path(.racine, "tests", "donnees",
                                                  "triangle_mw.csv"))[, -1]))
res_ln <- run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, B = 99,
                     nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
res_mw <- run_engine(methode = "reserve2", triangle = tri, segment = 1, B = 99,
                     date_reference = DATE_REFERENCE_TESTS)
idt <- identite_code(.racine)
png_ok <- isTRUE(capabilities("png"))
if (!png_ok) cat("  [saute] capabilities(\"png\") vaut FALSE : la branche sans graphique est exercee a la place des PNG.\n")

## --- Encodage base64 (RFC 4648, section 10) -----------------------------------
verifier("base64 : 'Man' -> 'TWFu' (exemple canonique)",
         identical(encoder_base64(charToRaw("Man")), "TWFu"))
verifier("base64 : vecteurs de la RFC 4648 (f, fo, foo, foob, fooba, foobar, vide)",
         identical(vapply(c("f", "fo", "foo", "foob", "fooba", "foobar"),
                          function(s) encoder_base64(charToRaw(s)), character(1), USE.NAMES = FALSE),
                   c("Zg==", "Zm8=", "Zm9v", "Zm9vYg==", "Zm9vYmE=", "Zm9vYmFy")) &&
         identical(encoder_base64(raw(0)), ""))
verifier("base64 : octets extremes 00 et FF",
         identical(encoder_base64(as.raw(c(0, 0, 0))), "AAAA") &&
         identical(encoder_base64(as.raw(c(255, 255, 255))), "////"))

## --- Empreintes (engine_empreinte) --------------------------------------------
e1 <- engine_empreinte(res_ln); e2 <- engine_empreinte(res_ln)
verifier("Empreintes : md5 de 32 caracteres hexadecimaux, donnees et resultat",
         all(grepl("^[0-9a-f]{32}$", c(e1$donnees, e1$resultat))))
verifier("Empreintes : stables pour un meme res", identical(e1, e2))
x2 <- xt; x2[1] <- 104.21
e3 <- engine_empreinte(run_engine(xt = x2, yt = yt, methode = "premium", segment = 1, B = 99,
                                  nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS))
verifier("Empreintes : changent si xt[1] change (donnees et resultat)",
         e3$donnees != e1$donnees && e3$resultat != e1$resultat)
verifier("Empreintes : stables entre deux run_engine() a graine egale (hors horodatage)",
         identical(engine_empreinte(run_engine(xt = xt, yt = yt, methode = "premium",
                                               segment = 1, B = 99,
                                               nature_donnees = "brutes",
                                               date_reference = DATE_REFERENCE_TESTS))[c("donnees", "resultat")],
                   e1[c("donnees", "resultat")]))
verifier("Empreintes : texte canonique en %.17g, recalculable",
         grepl("1;104.2;68.969999999999999", e1$texte_donnees, fixed = TRUE) && {
           f <- tempfile(); writeBin(charToRaw(e1$texte_donnees), f)
           identical(unname(as.character(tools::md5sum(f))), e1$donnees) })
verifier("Empreintes : triangle Merz-Wuthrich, cellules non observees ecrites NA",
         grepl("^triangle;8;8\n", engine_empreinte(res_mw)$texte_donnees) &&
         grepl(";NA\n", engine_empreinte(res_mw)$texte_donnees, fixed = TRUE))

res_refus <- run_engine(xt = c(1, NA, 3, 4), yt = c(1, 2, 3, 4), methode = "premium",
                        segment = 1, B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
e_refus <- engine_empreinte(res_refus)
verifier("Empreintes : resultat refuse (ok = FALSE), donnees NA, empreinte md5 de l'objet refuse, stable",
         !isTRUE(res_refus$ok) && is.na(e_refus$donnees) && is.na(e_refus$texte_donnees) &&
         grepl("^[0-9a-f]{32}$", e_refus$resultat) &&
         identical(engine_empreinte(run_engine(xt = c(1, NA, 3, 4), yt = c(1, 2, 3, 4),
                                               methode = "premium", segment = 1, B = 99,
                                               nature_donnees = "brutes",
                                               date_reference = DATE_REFERENCE_TESTS)),
                   e_refus))

## --- Empreinte du resultat : la meme pour le meme calcul (#731) ---------------
# ancienne731() : recette d'avant #731 (saveRDS version 3). Elle sert de cas
# negatif : elle doit changer la ou l'empreinte ne change plus, ce qui prouve
# que la situation est bien exercee.
emp731 <- function(o) engine_empreinte(o)$resultat
ancienne731 <- function(o) {
  o$metadata[c("horodatage", "duree_sec")] <- NULL
  f <- tempfile(); on.exit(unlink(f)); saveRDS(o, f, version = 3, compress = FALSE)
  unname(as.character(tools::md5sum(f)))
}
md5_ok731 <- function(...) all(grepl("^[0-9a-f]{32}$", c(...)))
int731 <- utils::read.csv(file.path(.racine, "tests", "donnees", "donnees_ln_interieur.csv"))
calc_int731 <- function() run_engine(xt = int731$xt, yt = int731$yt, methode = "premium", segment = 1L,
                                     B = 99, nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
res_int731 <- calc_int731()

# 1. Trace du QQ-plot, delta interieur. L'objet trace est un calcul neuf :
# engine_empreinte() lit les valeurs, ce qui defait aussi la forme interne du
# vecteur trie ; appelee avant le trace, elle viderait le cas negatif.
emp_int731 <- emp731(res_int731)
trace731 <- calc_int731(); av731 <- ancienne731(trace731)
opt_base731 <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
plot_qqnorm(trace731$plots_data)
invisible(grDevices::dev.off()); options(opt_base731)
ap731 <- ancienne731(trace731)
verifier("Empreinte #731 : meme empreinte apres plot_qqnorm() a delta interieur",
         isTRUE(res_int731$ok) && res_int731$ajustement$delta > 0 && res_int731$ajustement$delta < 1 &&
           md5_ok731(emp_int731) && identical(emp731(trace731), emp_int731))
verifier("Empreinte #731, cas negatif : le trace change l'empreinte par saveRDS version 3",
         md5_ok731(av731, ap731) && ap731 != av731)

# 2. Arguments et donnees en entiers ou en doubles.
xe731 <- c(104, 102, 109, 114, 118, 121, 132, 131); ye731 <- c(68, 76, 83, 95, 88, 70, 78, 117)
calc_type731 <- function(type) run_engine(xt = type(xe731), yt = type(ye731), methode = "premium",
                                          segment = type(1), B = type(99), seed = type(123),
                                          nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
ent731 <- calc_type731(as.integer); dbl731 <- calc_type731(as.double)
verifier("Empreinte #731 : meme empreinte, donnees, segment, B et graine en entiers ou en doubles",
         isTRUE(ent731$ok) && isTRUE(dbl731$ok) && md5_ok731(emp731(ent731)) &&
           identical(emp731(ent731), emp731(dbl731)))
verifier("Empreinte #731, cas negatif : les deux objets ne sont pas identical() et saveRDS les distingue",
         !identical(ent731$metadata, dbl731$metadata) && ancienne731(ent731) != ancienne731(dbl731))

# 3. Relecture d'un .rds, versions 2 et 3.
for (v in 2:3) {
  f <- tempfile(fileext = ".rds"); saveRDS(res_int731, f, version = v); relu731 <- readRDS(f); unlink(f)
  verifier(sprintf("Empreinte #731 : meme empreinte apres relecture d'un .rds de version %d", v),
           identical(relu731, res_int731) && md5_ok731(emp731(relu731)) && identical(emp731(relu731), emp_int731))
}
neuf731 <- calc_int731(); f <- tempfile(); saveRDS(neuf731, f, version = 2); relu731 <- readRDS(f); unlink(f)
verifier("Empreinte #731, cas negatif : un .rds de version 2 change l'empreinte par saveRDS version 3",
         identical(relu731, neuf731) && ancienne731(relu731) != ancienne731(neuf731) &&
           identical(emp731(relu731), emp731(neuf731)))

# 4. Locales C et UTF-8 (LC_CTYPE), calcul refait sous chacune ; texte accentue
# ajoute a l'objet, marque UTF-8 ou latin1.
sous_ctype731 <- function(loc, expr) {
  avant <- Sys.getlocale("LC_CTYPE"); on.exit(suppressWarnings(Sys.setlocale("LC_CTYPE", avant)))
  if (!nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) return(NULL)
  force(expr)
}
releve731 <- function() {
  o <- calc_int731(); a <- o; a$note <- "\u00e9cart"
  list(utf8 = l10n_info()[["UTF-8"]], simple = emp731(o), accent = emp731(a), ancienne = ancienne731(o))
}
sous_c731 <- sous_ctype731("C", releve731())
sous_u731 <- NULL
for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8", "UTF-8", ".UTF-8")) {
  u <- sous_ctype731(loc, releve731())
  if (!is.null(u) && isTRUE(u$utf8)) { sous_u731 <- u; break }
}
if (is.null(sous_u731)) {
  cat("  [saute] empreinte #731 : aucune locale UTF-8 disponible.\n")
} else {
  verifier("Empreinte #731 : meme empreinte sous les locales C et UTF-8, texte accentue compris",
           isFALSE(sous_c731$utf8) && md5_ok731(sous_c731$simple, sous_c731$accent) &&
             identical(sous_c731[c("simple", "accent")], sous_u731[c("simple", "accent")]) &&
             identical(sous_c731$simple, emp_int731) && sous_c731$accent != sous_c731$simple)
  verifier("Empreinte #731, cas negatif : la locale change l'empreinte par saveRDS version 3",
           sous_c731$ancienne != sous_u731$ancienne)
}
l1_731 <- iconv("\u00e9cart", "UTF-8", "latin1")
verifier("Empreinte #731 : un meme texte marque UTF-8 ou latin1 a la meme empreinte",
         Encoding(l1_731) == "latin1" && identical(emp731(list(a = l1_731)), emp731(list(a = "\u00e9cart"))) &&
           emp731(list(a = "\u00e9cart")) != emp731(list(a = "ecart")))

# 5. Options de la session, restituees, erreur comprise ; objet non modifie.
for (sc in c(999, -10)) {
  avant <- options(scipen = sc, digits = 15, OutDec = ","); pose <- options()[c("scipen", "digits", "OutDec")]
  e <- emp731(res_int731); apres <- options()[c("scipen", "digits", "OutDec")]
  leve <- inherits(try(engine_empreinte(list(a = quote(x))), silent = TRUE), "try-error")
  apres_err <- options()[c("scipen", "digits", "OutDec")]; options(avant)
  verifier(sprintf("Empreinte #731 : meme empreinte sous scipen = %g, options restituees, erreur comprise", sc),
           identical(e, emp_int731) && pose$scipen == sc && leve &&
             identical(apres, pose) && identical(apres_err, pose))
}
verifier("Empreinte #731 : l'objet du moteur n'est pas modifie, champs d'execution compris", {
  temoin <- unserialize(serialize(res_int731, NULL)); emp731(res_int731)
  identical(res_int731, temoin) && !is.null(res_int731$metadata$horodatage) &&
    !is.null(res_int731$metadata$duree_sec) })
verifier("Empreinte #731 : horodatage et duree sans effet, un autre champ de metadata en a un", {
  o <- res_int731; o$metadata$horodatage <- "autre"; o$metadata$duree_sec <- -1
  p <- res_int731; p$metadata$version_R <- "autre"
  identical(emp731(o), emp_int731) && emp731(p) != emp_int731 })

# 6. Deux resultats differents ne se confondent pas. Le temoin copie refait la
# meme empreinte ; chaque variante la change.
variantes731 <- list(
  "un nombre, d'un ulp" = function(o) { o$ajustement$sigma <- o$ajustement$sigma * (1 + 2^-52); o },
  "un tirage du bootstrap" = function(o) { o$bootstrap$stats_boot[1] <- o$bootstrap$stats_boot[1] + 1e-9; o },
  "un detail de test" = function(o) { o$tests[[1]]$detail <- paste0(o$tests[[1]]$detail, "."); o },
  "un verdict NA" = function(o) { o$tests[[1]]$verdict <- NA_character_; o },
  "un nom de champ" = function(o) { names(o$tests[[1]])[1] <- "autre"; o },
  "la classe" = function(o) { class(o) <- "autre"; o },
  "un attribut ajoute" = function(o) { attr(o$tests, "note") <- "x"; o },
  "un champ retire" = function(o) { o$jackknife <- NULL; o },
  "un champ NULL ajoute" = function(o) { o["vide"] <- list(NULL); o })
stopifnot(all(c("tests", "jackknife", "ajustement", "bootstrap") %in% names(res_int731)),
          all(c("detail", "verdict") %in% names(res_int731$tests[[1]])), is.numeric(res_int731$ajustement$sigma))
for (nm in names(variantes731)) {
  o <- variantes731[[nm]](res_int731)
  verifier(sprintf("Empreinte #731 : %s change l'empreinte", nm),
           !identical(o, res_int731) && md5_ok731(emp731(o)) && emp731(o) != emp_int731)
}
paires731 <- list(
  "NA entier et NaN" = list(NA_integer_, NaN), "NA et NaN" = list(NA_real_, NaN),
  "NA logique et NA entier" = list(NA, NA_integer_), "TRUE et 1" = list(TRUE, 1),
  "1 et \"1\"" = list(1, "1"), "NA texte et \"NA\"" = list(NA_character_, "NA"),
  "NA texte et \"\"" = list(NA_character_, ""), "Inf et -Inf" = list(Inf, -Inf),
  "vecteur et liste" = list(c(1, 2), list(1, 2)), "ordre" = list(c(1, 2), c(2, 1)),
  "NULL et vecteur vide" = list(NULL, numeric(0)), "vides de types differents" = list(numeric(0), character(0)),
  "nomme et non nomme" = list(c(a = 1), 1), "noms" = list(c(a = 1), c(b = 1)),
  "dimensions" = list(matrix(1:4, 2), matrix(1:4, 1)),
  "deux textes et un texte sur deux lignes" = list(c("a", "1:b"), "a\n1:b"),
  "imbrication" = list(list(list(1), 2), list(list(1, 2))))
for (nm in names(paires731)) {
  p <- lapply(paires731[[nm]], function(v) list(a = v))
  verifier(sprintf("Empreinte #731 : %s, deux empreintes", nm),
           !identical(p[[1]], p[[2]]) && md5_ok731(emp731(p[[1]]), emp731(p[[2]])) && emp731(p[[1]]) != emp731(p[[2]]))
}
verifier("Empreinte #731 : confondus par construction, entier et double egaux, NA entier et NA double, 0 et -0, ordre des attributs", {
  a <- structure(1, u = 1, v = 2); b <- structure(1, v = 2, u = 1)
  identical(emp731(list(a = 1L)), emp731(list(a = 1))) &&
    identical(emp731(list(a = NA_integer_)), emp731(list(a = NA_real_))) &&
    identical(emp731(list(a = 0)), emp731(list(a = -0))) &&
    !identical(names(attributes(a)), names(attributes(b))) && identical(emp731(list(a = a)), emp731(list(a = b))) })
verifier("Empreinte #731 : fonction, environnement, symbole et complexe refuses en nommant le type",
         all(vapply(list(mean, globalenv(), quote(x), 1i), function(v)
           grepl(sprintf("type '%s' non prevu", typeof(v)),
                 tryCatch(engine_empreinte(list(a = v))$resultat, error = conditionMessage), fixed = TRUE), logical(1))))
verifier("Empreinte #731 : statut rendu et texte du rapport disent la recette employee",
         grepl("texte canonique de l'objet", e1$statut[["resultat"]], fixed = TRUE) &&
           grepl("depend de la plateforme", e1$statut[["resultat"]], fixed = TRUE) &&
           !grepl("saveRDS", e1$statut[["resultat"]], fixed = TRUE) && {
             f <- tempfile(fileext = ".html"); rapport_html(res_ln, NULL, f, interactif = FALSE, identite = idt); h <- lire(f); unlink(f)
             grepl("Texte canonique de l'objet entier", h, fixed = TRUE) && !grepl("saveRDS", h, fixed = TRUE) })

## --- Rapport fige, branche PNG, methode lognormale ----------------------------
tb <- engine_table_tests(res_ln)
s <- selection_defaut(tb)
# Selection personnalisee, comme dans l'onglet Personnalisation : un test
# principal retire ; pour un test calcule aussi sur les ratios bruts, la ligne
# z_t decochee (elle est donc exclue) et la ligne "ratios bruts", decochee par
# defaut, cochee (elle est donc retenue) : deux lignes, deux cases (#724).
i_retire <- which(tb$variante == "principale" & tb$base == "commun")[1]
s$garde[i_retire] <- FALSE
i_z <- which(tb$base == "z" & tb$variante == "principale")[1]
nom_r <- tb$test[tb$base == "r" & startsWith(tb$test, tb$test[i_z])][1]
i_r <- match(nom_r, tb$test)
s$garde[i_z] <- FALSE
s$garde[i_r] <- TRUE
retenu <- filtrer_selection(tb, s)

f_png <- tempfile(fileext = ".html")
set.seed(11); graine0 <- .Random.seed; option0 <- getOption("usp.graphiques_base")
r_png <- rapport_html(res_ln, s, f_png, interactif = FALSE, identite = idt)
verifier("Rapport : etat global inchange (.Random.seed, option usp.graphiques_base)",
         identical(graine0, .Random.seed) && identical(option0, getOption("usp.graphiques_base")))
h <- lire(f_png)
verifier("Rapport : fichier cree, commence par <!DOCTYPE html>",
         file.exists(f_png) && identical(substr(h, 1, 15), "<!DOCTYPE html>"))
verifier("Rapport : UTF-8 declare et octets UTF-8 valides",
         grepl("<meta charset=\"utf-8\">", h, fixed = TRUE) && validUTF8(h))
verifier("Rapport PNG : aucune reference externe (src=\"http, href=\"http)",
         compte(h, "src=\"http") == 0 && compte(h, "href=\"http") == 0)
n_graphes <- sum(vapply(.graphiques_rapport(res_ln), function(o) length(o$g), integer(1))) + 1L
if (png_ok) {
  verifier("Rapport PNG : mode png, une image base64 par graphique (calibration comprise)",
           r_png$mode == "png" && compte(h, "src='data:image/png;base64,") == n_graphes)
  verifier("Rapport PNG : chaque image est un PNG (signature iVBORw0KGgo en base64)",
           compte(h, "src='data:image/png;base64,iVBORw0KGgo") == n_graphes &&
           compte(h, "Graphique indisponible") == 0)
} else {
  verifier("Rapport sans peripherique PNG : bandeau explicite, aucune image",
           r_png$mode == "aucun" && grepl("Graphiques non produits", h, fixed = TRUE) &&
           compte(h, "<img") == 0)
}
verifier("Rapport : aucun script dans la branche PNG", compte(h, "<script") == 0)

principal <- entre(h, "<section id='section-tests-retenus'>", "</section>")
annexe <- entre(h, "<section id='section-annexe-exclus'>", "</section>")
verifier("Rapport : encadre de personnalisation avec le nombre de lignes du moteur",
         grepl(sprintf("Le moteur a calcul\u00e9 %d lignes", nrow(tb)), principal, fixed = TRUE) &&
         grepl("sans effet sur le calcul", principal, fixed = TRUE))
# Legende des natures du rapport fige (#120) : la nature "approx. n fini"
# (NATURE_APPROX_N_FINI) y est nommee, dans la couleur de son badge.
verifier("Rapport : legende des natures, nature 'approx. n fini' nommee dans la couleur du badge (#120)",
         grepl("<b style='color:#6E2C00'>approx. n fini</b> (Anscombe-Glynn, T &gt;= 20)",
               principal, fixed = TRUE) &&
         grepl("color:#6E2C00", badge_nature(NATURE_APPROX_N_FINI), fixed = TRUE))
# Legende de la hierarchie (#181) : rang de la p non simulee et absence de
# repli quand la p Monte-Carlo manque.
verifier("Rapport : legende 'exacte > Monte-Carlo > p non simulee', aucun repli sur la p non simulee (#181)",
         grepl(paste("&gt; p non simul\u00e9e (<b style='color:#B9770E'>asymptotique</b> ou",
                     "<b style='color:#6E2C00'>approx. n fini</b>)."), principal, fixed = TRUE) &&
         grepl(paste("Quand la p Monte-Carlo manque, la p non simul\u00e9e n'est jamais retenue",
                     "\u00e0 sa place : sauf p exacte, la ligne ne porte aucune",
                     "p-value retenue."), principal, fixed = TRUE))
verifier("Rapport : chaque test retenu est dans la section principale, pas en annexe",
         all(vapply(tb$test[retenu], function(n) length(ligne_de(principal, n)) >= 1 &&
                      !length(ligne_de(annexe, n)), logical(1))))
verifier("Rapport : chaque test exclu est en annexe, pas dans la section principale",
         all(vapply(tb$test[!retenu], function(n) length(ligne_de(annexe, n)) == 1 &&
                      !length(ligne_de(principal, n)), logical(1))))
verifier("Rapport : annexe = une ligne par test exclu, avec son verdict et sa p retenue",
         compte(annexe, "<tr><td>") == sum(!retenu) &&
         all(vapply(which(!retenu), function(k) {
           l <- ligne_de(annexe, tb$test[k])
           grepl(badge_verdict(tb$verdict[k]), l, fixed = TRUE) &&
             grepl(paste0("<td>", fmt_p(tb$p_retenue[k]), "</td>"), l, fixed = TRUE)
         }, logical(1))))
verifier("Rapport : motifs d'exclusion (test retire ; ligne z_t decochee, ligne ratios cochee ; aucun motif de base, #724)",
         grepl("test non conserv\u00e9", ligne_de(annexe, tb$test[i_retire]), fixed = TRUE) &&
         grepl("test non conserv\u00e9", ligne_de(annexe, tb$test[i_z]), fixed = TRUE) &&
         compte(h, "base retenue pour ce test") == 0 &&
         length(ligne_de(principal, nom_r)) == 2)   # synthese et detail
verifier("Rapport : empreintes des donnees, du resultat et du code presentes",
         all(vapply(c(e1$donnees, e1$resultat, idt$md5_engine),
                    function(x) grepl(x, h, fixed = TRUE), logical(1))) &&
         identical(r_png$empreintes, e1[c("donnees", "resultat")]))
# Deux empreintes du code (#397, ADR 0009 annote le 02/11/2026) : moteur et
# chargeur, chacune egale au md5 des octets de son fichier, chacune sous un
# libelle qui nomme le fichier ; l'identite reste hors de run_engine().
verifier("Rapport : deux empreintes du code, md5 de R/engine.R et de R/charger_moteur.R (#397)",
         identical(idt$md5_engine, unname(as.character(tools::md5sum(file.path(.racine, "R", "engine.R"))))) &&
         identical(idt$md5_chargeur, unname(as.character(tools::md5sum(file.path(.racine, "R", "charger_moteur.R"))))) &&
         !identical(idt$md5_engine, idt$md5_chargeur) &&
         compte(h, paste0("<code>", idt$md5_engine, "</code>")) == 1 &&
         compte(h, paste0("<code>", idt$md5_chargeur, "</code>")) == 1 &&
         compte(h, "Code du moteur (R/engine.R)") == 1 &&
         compte(h, "Chargeur du moteur (R/charger_moteur.R)") == 1)
verifier("Rapport : chaque libelle est sur la ligne de son empreinte (#397)",
         grepl(paste0("Code du moteur \\(R/engine.R\\)</td><td><code>", idt$md5_engine, "</code>"), h) &&
         grepl(paste0("Chargeur du moteur \\(R/charger_moteur.R\\)</td><td><code>", idt$md5_chargeur, "</code>"), h))
verifier("Rapport : sans identite, les deux empreintes du code sont des tirets (#397)", {
  f_sans <- tempfile(fileext = ".html")
  rapport_html(res_ln, NULL, f_sans, interactif = FALSE)
  h_sans <- lire(f_sans)
  grepl("Chargeur du moteur (R/charger_moteur.R)</td><td><code>\u2013</code>", h_sans, fixed = TRUE) &&
    grepl("Code du moteur (R/engine.R)</td><td><code>\u2013</code>", h_sans, fixed = TRUE)
})
# Identite d'un ancien format (sans md5_chargeur, sans md5_engine ni releve) :
# les quatre empreintes passent par .ou_tiret(), une chaine de longueur 1 ;
# aucune erreur de data.frame (4 et 3 lignes), un tiret a la place (#397).
verifier("Rapport : identite sans md5_chargeur (ou sans md5_engine) : produit sans erreur, tiret a la place de l'empreinte absente (#397)", {
  vers <- list(list(version = "2.0.0", md5_engine = "abc123", releve = "x"),
               list(version = "2.0.0", md5_chargeur = "def456", releve = "x"),
               list(version = "2.0.0"))
  vapply(vers, function(id) {
    f_id <- tempfile(fileext = ".html")
    ok <- tryCatch({ rapport_html(res_ln, NULL, f_id, interactif = FALSE, identite = id); TRUE },
                   error = function(e) FALSE)
    h_id <- if (ok) lire(f_id) else ""; unlink(f_id)
    ok &&
      identical(grepl("Chargeur du moteur (R/charger_moteur.R)</td><td><code>\u2013</code>", h_id, fixed = TRUE),
                is.null(id$md5_chargeur)) &&
      identical(grepl("Code du moteur (R/engine.R)</td><td><code>\u2013</code>", h_id, fixed = TRUE),
                is.null(id$md5_engine)) &&
      (is.null(id$md5_chargeur) || grepl("<code>def456</code>", h_id, fixed = TRUE)) &&
      (is.null(id$md5_engine) || grepl("<code>abc123</code>", h_id, fixed = TRUE))
  }, logical(1)) |> all()
})
verifier("Rapport : horodatage du calcul et version DESCRIPTION restitues",
         grepl(format(res_ln$metadata$horodatage, "%Y-%m-%d %H:%M:%S"), h, fixed = TRUE) &&
         grepl(paste0("<td>", idt$version, "</td>"), h, fixed = TRUE))
verifier("Rapport : donnees lues dans res (x_t et y_t du calcul), virgule decimale (#236)",
         grepl("<td>1</td><td>104,2</td><td>68,97</td>", h, fixed = TRUE) &&
         grepl("<td>7</td><td>132,4</td><td>78,89</td>", h, fixed = TRUE))
verifier("Rapport lognormal : formule avec le facteur sqrt((T+1)/(T-1))",
         grepl("sqrt((T+1)/(T-1))", texte_formule(res_ln), fixed = TRUE) &&
         grepl(.echap_html(texte_formule(res_ln)), h, fixed = TRUE))
# Repere de profondeur (issue #499) : texte et seuil poses par le moteur seul,
# restitues deux fois : une fois dans la liste de la section 3
# (res$validation$avertissements), une fois dans le bandeau de la section 5
# (champ repere_profondeur, html_repere_profondeur()) ; l'ancien bandeau de fin de document (avertissement_T(), seuil T >= 15 propre
# a l'affichage) est retire. T = 8 (res_ln) : present ; T = 12 (res_12_12,
# memes 12 annees que res_12 ci-dessous) : absent.
rep_499 <- "lois asymptotiques peu fiables"
av_499 <- res_ln$validation$avertissements[grepl(rep_499, res_ln$validation$avertissements, fixed = TRUE)]
verifier("Rapport, T = 8 : repere de profondeur du moteur deux fois (liste de la section 3, bandeau de la section 5), texte du moteur avec la phrase de non-rejet ; plus d'avertissement_T() (#499)",
         length(av_499) == 1L && compte(h, rep_499) == 2L &&
           compte(entre(h, "<h2 id='controles'>", "<h2 id='parametre'>"), rep_499) == 1L &&
           compte(entre(h, "<h2 id='tests-retenus'>", "</section>"), rep_499) == 1L &&
           grepl("elle ne permet pas de la rejeter.", av_499, fixed = TRUE) &&
           grepl(.txt(av_499), entre(h, "<h2 id='controles'>", "<h2 id='parametre'>"), fixed = TRUE) &&
           !exists("avertissement_T") && !grepl("Profondeur suffisante", h, fixed = TRUE))
# Echappement HTML des colonnes textuelles du moteur : fait une seule fois,
# dans table_detail_groupe() / table_synthese_groupe(), source commune de
# l'onglet Tests et du rapport (H1 du TOST = "|a| < Delta ...").
i_tost <- which(grepl("^\\|a\\| < Delta", tb$H1))[1]
det_tost <- table_detail_groupe(tb[i_tost, , drop = FALSE])
verifier("table_detail_groupe() : H0 et H1 echappes (|a| &lt; Delta, |a| &gt;= Delta), balise du test conservee",
         !is.na(i_tost) && startsWith(det_tost$H1, "|a| &lt; Delta") &&
         startsWith(det_tost$H0, "|a| &gt;= Delta") &&
         startsWith(det_tost$Test, "<span style=") &&
         grepl("|a| &lt; Delta", html_table(det_tost), fixed = TRUE))
verifier("table_synthese_groupe() : badges non echappes, texte echappe",
         {
           sy <- table_synthese_groupe(tb)
           all(startsWith(sy$Verdict, "<span style=")) && !any(grepl("&lt;span", unlist(sy), fixed = TRUE))
         })
verifier("Rapport : pas de double echappement (&amp;lt; / &amp;gt; absents), H1 du TOST echappe une fois",
         compte(h, "&amp;lt;") == 0 && compte(h, "&amp;gt;") == 0 &&
         grepl("|a| &lt; Delta", h, fixed = TRUE))
# Type et motif d'une ligne (#124) : lus dans tb$type, tb$inoperant (#129,
# point 3) et tb$commentaire (engine_table_tests()), restitues par table_detail_groupe() (colonnes Type
# et "Motif / commentaire") et, pour les lignes autres que "test", sous le
# badge de table_synthese_groupe() ; memes fonctions dans le rapport fige.
det_all <- table_detail_groupe(tb); sy_all <- table_synthese_groupe(tb)
i_fis <- grep("^Test de Fisher", tb$test)[1]
i_inop <- which(tb$inoperant)[1]
verifier("table_detail_groupe() : colonnes Type et Motif / commentaire, motif echappe (Fisher diagnostic, J1, #169)",
         all(c("Type", "Motif / commentaire") %in% names(det_all)) &&
         !is.na(i_fis) && identical(tb$type[i_fis], "diagnostic") &&
         identical(det_all$Type[i_fis], "diagnostic") &&
         grepl("porte la meme p (F = t^2)", det_all[["Motif / commentaire"]][i_fis], fixed = TRUE))
verifier("table_detail_groupe() : toute ligne INFO a un motif (aucun tiret)",
         all(det_all[["Motif / commentaire"]][tb$verdict == "INFO"] != "\u2013"))
verifier("Type : test inoperant (R1) distingue du diagnostic, en detail et sous le badge de synthese",
         !is.na(i_inop) && identical(type_ligne(tb)[i_inop], "test inop\u00e9rant") &&
         identical(det_all$Type[i_inop], "test inop\u00e9rant") &&
         grepl("test inop\u00e9rant</span>", sy_all$Verdict[i_inop], fixed = TRUE) &&
         all(!grepl("<br>", sy_all$Verdict[tb$type == "test"], fixed = TRUE)))
# Source du type "test inoperant" (#129, point 3, constat 1 de l'audit) : le
# champ inoperant, non le prefixe du commentaire. Table alteree pour separer
# les deux lectures, qui coincident sur des donnees reelles.
verifier("Type : test inoperant lu dans tb$inoperant, non dans le prefixe TEST INOPERANT",
         {
           tb1 <- tb; tb1$commentaire[i_inop] <- "sans prefixe"
           tb2 <- tb; tb2$inoperant[i_inop] <- FALSE
           identical(type_ligne(tb1)[i_inop], "test inopérant") &&
             identical(type_ligne(tb2)[i_inop], "diagnostic")
         })
verifier("Rapport : motif de la ligne Fisher restitue dans la section des tests retenus",
         retenu[i_fis] &&
         grepl("porte la meme p (F = t^2)",
               paste(ligne_de(principal, tb$test[i_fis]), collapse = ""), fixed = TRUE))
verifier("Garde : table sans colonnes type ni commentaire -> tirets, aucun libelle sous le badge",
         {
           tb0 <- tb; tb0$type <- NULL; tb0$commentaire <- NULL
           d0 <- table_detail_groupe(tb0); s0 <- table_synthese_groupe(tb0)
           all(d0$Type == "\u2013") && all(d0[["Motif / commentaire"]] == "\u2013") &&
             !any(grepl("<br>", s0$Verdict, fixed = TRUE))
         })
tb_vc <- engine_table_tests(run_engine(xt = rep(100, 8), yt = yt, methode = "premium",
                                       segment = 1, B = 99, nature_donnees = "brutes",
                                       date_reference = DATE_REFERENCE_TESTS))
i_r13 <- which(tb_vc$type == "non applicable" & startsWith(tb_vc$commentaire, "volumes x_t constants"))
verifier("Volumes constants (R13) : 14 lignes non applicables (ligne Student ajoutee, #423), type et motif restitues",
         length(i_r13) == 14 &&
         all(table_detail_groupe(tb_vc)$Type[i_r13] == "non applicable") &&
         all(startsWith(table_detail_groupe(tb_vc)[["Motif / commentaire"]][i_r13], "volumes x_t constants")) &&
         all(grepl("non applicable</span>", table_synthese_groupe(tb_vc)$Verdict[i_r13], fixed = TRUE)))
# Tableau "Robustesse du calibrage" : non filtre, comme l'onglet Calibration.
cle_ln <- vapply(tb$famille, function(f) groupe_de(f)$cle, character(1))
s_rob <- selection_defaut(tb); s_rob$garde[cle_ln == "ROB"] <- FALSE
f_rob <- tempfile(fileext = ".html")
rapport_html(res_ln, s_rob, f_rob, interactif = FALSE, identite = idt)
h_rob <- lire(f_rob)
sec_rob <- entre(h_rob, "<section id='section-robustesse'>", "</section>")
verifier("Rapport : tableau Robustesse du calibrage = table_robustesse(), meme si les diagnostics ROB sont deselectionnes",
         any(cle_ln == "ROB") &&
         identical(sec_rob, entre(h, "<section id='section-robustesse'>", "</section>")) &&
         compte(sec_rob, "<tr><td>") == sum(cle_ln == "ROB") &&
         all(vapply(tb$test[cle_ln == "ROB"], function(n)
           grepl(paste0("<td>", .echap_html(n), "</td>"), sec_rob, fixed = TRUE) &&
             length(ligne_de(entre(h_rob, "<section id='section-annexe-exclus'>", "</section>"), n)) == 1,
           logical(1))))
verifier("Rapport : selection NULL = selection par defaut",
         {
           f <- tempfile(fileext = ".html")
           r <- rapport_html(res_ln, NULL, f, interactif = FALSE, identite = idt)
           r$n_retenus == sum(filtrer_selection(tb, selection_defaut(tb)))
         })
# Selection par defaut et "Tout conserver" (#724) : une case par ligne. Les
# lignes sur ratios bruts sont des variantes principales, decochees par defaut ;
# toutes cochees, les 54 lignes sont retenues et restituees.
i_ratios <- which(tb$base == "r" & tb$variante == "principale")
verifier("selection_defaut() : les lignes sur ratios bruts (variantes principales, il y en a) sont decochees, 47 lignes retenues sur 54 (#724)",
         length(i_ratios) == 5L && !any(selection_defaut(tb)$garde[i_ratios]) &&
           nrow(tb) == 54L && sum(filtrer_selection(tb, selection_defaut(tb))) == 47L)
s_tout <- selection_defaut(tb); s_tout$garde <- TRUE
f_tout <- tempfile(fileext = ".html")
# Un meme libelle peut porter plusieurs lignes (une par famille : p de famille) :
# chaque libelle doit avoir deux fois (synthese, detail) son nombre de lignes.
r_tout <- rapport_html(res_ln, s_tout, f_tout, interactif = FALSE, identite = idt)
h_tout <- lire(f_tout)
p_tout <- entre(h_tout, "<section id='section-tests-retenus'>", "</section>")
verifier("Rapport : toutes les cases cochees = 54 lignes retenues et 54 rendues (synthese et detail), aucune en annexe (#724)",
         sum(filtrer_selection(tb, s_tout)) == 54L && r_tout$n_retenus == 54L &&
           all(vapply(unique(tb$test), function(n) length(ligne_de(p_tout, n)) == 2L * sum(tb$test == n),
                      logical(1))) &&
           grepl("Aucun test exclu : toutes les lignes calcul\u00e9es sont restitu\u00e9es.", h_tout, fixed = TRUE))
verifier("Rapport : refus explicite sur un resultat refuse ou une selection d'un autre resultat",
         leve_erreur(rapport_html(run_engine(xt = xt[1:4], yt = yt[1:4], methode = "premium",
                                             segment = 1, B = 99, nature_donnees = "brutes",
                                             date_reference = DATE_REFERENCE_TESTS),
                                  NULL, tempfile())) &&
         leve_erreur(rapport_html(res_ln, selection_defaut(engine_table_tests(res_mw)), tempfile())))

## --- Rapport fige, Merz-Wuthrich ----------------------------------------------
f_mw <- tempfile(fileext = ".html")
r_mw <- rapport_html(res_mw, NULL, f_mw, interactif = FALSE, identite = idt)
hm <- lire(f_mw)
tbm <- engine_table_tests(res_mw); rm <- filtrer_selection(tbm, selection_defaut(tbm))
# Repere de profondeur Merz-Wuthrich (issue #499) : I + 1 = 8 < 10, texte du
# moteur deux fois (liste de la section 3, bandeau de la section 5), avec la
# phrase de non-rejet.
avm_499 <- res_mw$validation$avertissements[grepl("estimateurs de variance tres bruites",
                                                  res_mw$validation$avertissements, fixed = TRUE)]
verifier("Rapport MW, I + 1 = 8 : repere de profondeur du moteur deux fois (liste de la section 3, bandeau de la section 5), phrase de non-rejet (#499)",
         nrow(tri) == 8L && length(avm_499) == 1L &&
           compte(hm, "estimateurs de variance tres bruites") == 2L &&
           compte(entre(hm, "<h2 id='controles'>", "<h2 id='parametre'>"), "estimateurs de variance tres bruites") == 1L &&
           compte(entre(hm, "<h2 id='tests-retenus'>", "</section>"), "estimateurs de variance tres bruites") == 1L &&
           grepl("elle ne permet pas de la rejeter.", avm_499, fixed = TRUE) &&
           grepl(.txt(avm_499), entre(hm, "<h2 id='controles'>", "<h2 id='parametre'>"), fixed = TRUE) &&
           compte(hm, "Profondeur T = 8") == 0L)
verifier("Rapport MW : triangle du calcul restitue (virgule decimale, #236), cellules non observees en tiret",
         grepl("<td>2766,61</td>", hm, fixed = TRUE) && grepl("<td>\u2013</td>", hm, fixed = TRUE))
verifier("Rapport MW : exclus par defaut en annexe avec leur verdict",
         any(!rm) && all(vapply(which(!rm), function(k)
           grepl(badge_verdict(tbm$verdict[k]),
                 ligne_de(entre(hm, "<section id='section-annexe-exclus'>", "</section>"), tbm$test[k]),
                 fixed = TRUE), logical(1))))
# Depuis #245, la ligne M5 Lilliefors est un diagnostic : ni nature_p ni
# verdict de test ; elle n'a plus le badge 'approx. n fini' (#120).
verifier("Rapport MW : M5 Lilliefors (variante secondaire, en annexe), diagnostic INFO sans badge 'approx. n fini' (#245)",
         {
           lg <- ligne_de(entre(hm, "<section id='section-annexe-exclus'>", "</section>"),
                          "Lilliefors sur les residus de Mack")
           length(lg) == 1L && nzchar(lg) && grepl(badge_verdict("INFO"), lg, fixed = TRUE) &&
             !grepl(badge_nature(NATURE_APPROX_N_FINI), lg, fixed = TRUE)
         })
verifier("Rapport MW : formule racine(MSEP) / R, sans facteur de taille finie",
         grepl("racine(MSEP) / R", texte_formule(res_mw), fixed = TRUE) &&
         !grepl("(T+1)/(T-1)", texte_formule(res_mw), fixed = TRUE) &&
         grepl(.echap_html(texte_formule(res_mw)), hm, fixed = TRUE))
verifier("Rapport MW : tableau Robustesse du calibrage avec tous les diagnostics M6",
         {
           cle_mw <- vapply(tbm$famille, function(f) groupe_de(f)$cle, character(1))
           sec <- entre(hm, "<section id='section-robustesse'>", "</section>")
           any(cle_mw == "M6") && compte(sec, "<tr><td>") == sum(cle_mw == "M6") &&
             all(vapply(tbm$test[cle_mw == "M6"], function(n)
               grepl(paste0("<td>", .echap_html(n), "</td>"), sec, fixed = TRUE), logical(1)))
         })
verifier("Rapport MW : aucune reference externe, empreintes presentes",
         compte(hm, "src=\"http") == 0 && compte(hm, "href=\"http") == 0 &&
         grepl(engine_empreinte(res_mw)$donnees, hm, fixed = TRUE))
if (png_ok)
  verifier("Rapport MW PNG : une image par graphique",
           compte(hm, "src='data:image/png;base64,iVBORw0KGgo") ==
             sum(vapply(.graphiques_rapport(res_mw), function(o) length(o$g), integer(1))) + 1L)

# Onglet M5 de reserve2 en pleine largeur (#582) : la legende verticale de
# plot_boot_sigma() prend 198 px a la zone de trace ; en demi-cellule, la zone de
# trace de mw_boot tombait a 64 px. Aucun graphique de demi-largeur dans le
# groupe M5 (pas de demi-ligne vide), dans la structure du rapport et dans la
# cellule rendue (classe "cel plein").
.m5_mw <- Filter(function(o) grepl("^M5", o$titre), .graphiques_rapport(res_mw))
verifier("Rapport MW : groupe M5, QQ-plot et distribution bootstrap (420 px chacun) en cellules pleines (#582)",
         length(.m5_mw) == 1L && length(.m5_mw[[1]]$g) == 2L &&
           all(vapply(.m5_mw[[1]]$g, function(g) isTRUE(g$plein), NA)) &&
           identical(vapply(.m5_mw[[1]]$g, function(g) g$h, 0), c(420, 420)) &&
           (!png_ok || all(vapply(.m5_mw[[1]]$g, function(g)
             identical(.graphique(g, "png")[[1]], "<div class='cel plein'>"), NA))))

## --- Citation reglementaire sous chaque groupe (issue #92) --------------------
# Source : annexe XVII, point B(2)(g) i. a iv. (methode du risque de primes) et
# point C(2)(e) i. a iv. (methode du risque de reserve no 1) ; D(2)(h) pour
# Merz-Wuthrich. L'application (onglet Tests) et le rapport fige citent le
# seul point de la methode appliquee, lu dans le champ famille du moteur par
# groupe_de() ; repli sur GROUPES$ref pour les groupes sans citation (F., G.,
# M4 a M6). Valeurs attendues ressaisies ici (double saisie).
res_r1 <- run_engine(xt = xt, yt = yt, methode = "reserve1", segment = 1, annexe = "II",
                     B = 99, date_reference = DATE_REFERENCE_TESTS)
diag_c <- "diagnostics compl\u00e9mentaires"
# F. et M4 : hors hypotheses de l'annexe XVII, sans le mot "diagnostic"
# (texte fixe par actuary, issue #509).
hors_h <- "hors hypoth\u00e8ses de l'annexe XVII"
ref_attendue <- function(pt) c(
  H1 = paste0("annexe XVII, ", pt, "(i)"),   H2 = paste0("annexe XVII, ", pt, "(ii)"),
  H3 = paste0("annexe XVII, ", pt, "(iii)"), H4 = paste0("annexe XVII, ", pt, "(iv)"),
  STAB = hors_h, ROB = diag_c, LC = diag_c)
# LC : ligne globale de lecture conjointe (#297), groupe place en dernier.
ref_mw <- c(M1 = "annexe XVII, D(2)(h)(iii)", M2 = "annexe XVII, D(2)(h)(iv)",
            M3 = "annexe XVII, D(2)(h)(i) et (ii)", M4 = hors_h,
            M5 = "hors annexe XVII, D(2)(h)", M6 = diag_c, LC = diag_c)
# Reference affichee par groupe, dans l'ordre de cles_groupes() (premiere
# famille du groupe, comme app.R et rapport_html()).
refs_groupes <- function(res) {
  f <- engine_table_tests(res)$famille
  cle <- vapply(f, function(x) groupe_de(x)$cle, character(1))
  k <- intersect(cles_groupes(), cle)
  setNames(vapply(k, function(x) groupe_de(f[match(x, cle)])$ref, character(1)), k)
}
# Citations en italique de la section 5 du rapport fige.
refs_rapport <- function(res) {
  f <- tempfile(fileext = ".html")
  rapport_html(res, NULL, f, interactif = FALSE, identite = idt)
  sec <- entre(lire(f), "<section id='section-tests-retenus'>", "</section>")
  sub("^<div class='gris'><i>(.*)</i></div>$", "\\1",
      regmatches(sec, gregexpr("<div class='gris'><i>.*?</i></div>", sec, perl = TRUE))[[1]])
}
verifier("Citation affichee, premium : B(2)(g)(i) a (iv), une par groupe H1-H4 (issue #92)",
         identical(refs_groupes(res_ln), ref_attendue("B(2)(g)")))
verifier("Citation affichee, reserve1 : C(2)(e)(i) a (iv), une par groupe H1-H4 (issue #92)",
         identical(refs_groupes(res_r1), ref_attendue("C(2)(e)")))
verifier("Citation affichee : repli sur GROUPES$ref pour F. et G. (aucune citation dans la famille)",
         {
           f <- unique(engine_table_tests(res_ln)$famille)
           fg <- f[substr(f, 1, 2) %in% c("F.", "G.")]
           length(fg) == 2L && all(is.na(vapply(fg, citation_de, character(1)))) &&
             identical(unname(vapply(fg, function(x) groupe_de(x)$ref, character(1))),
                       c(GROUPES[["F."]]$ref, GROUPES[["G."]]$ref))
         })
verifier("Citation affichee, Merz-Wuthrich : M1 a M6 inchanges (egaux a GROUPES$ref)",
         identical(refs_groupes(res_mw), ref_mw) &&
           identical(unname(ref_mw), unname(vapply(GROUPES[c(paste0("M", 1:6), "LC")],
                                                   function(g) g$ref, character(1)))))
verifier("GROUPES : ref de F. et de M4 = hors hypotheses de l'annexe XVII, sans le mot diagnostic (#509)",
         identical(GROUPES[["F."]]$ref, hors_h) && identical(GROUPES[["M4"]]$ref, hors_h) &&
           !any(grepl("diagnostic", c(GROUPES[["F."]]$ref, GROUPES[["M4"]]$ref),
                      ignore.case = TRUE)))
verifier("Rapport fige : citations de la methode appliquee seulement (premium B(2)(g), reserve1 C(2)(e))",
         {
           rp <- refs_rapport(res_ln); rr <- refs_rapport(res_r1)
           identical(rp, unname(ref_attendue("B(2)(g)")[names(refs_groupes(res_ln))])) &&
             identical(rr, unname(ref_attendue("C(2)(e)")[names(refs_groupes(res_r1))])) &&
             !any(grepl("C(2)(e)", rp, fixed = TRUE)) && !any(grepl("B(2)(g)", rr, fixed = TRUE)) &&
             !any(grepl(" ; ", c(rp, rr), fixed = TRUE))
         })
verifier("citation_de() : parentheses imbriquees et forme \"et (ii)\" ; NA sans citation",
         identical(citation_de("M3. independance (annexe XVII D(2)(h)(i) et (ii))"),
                   "annexe XVII, D(2)(h)(i) et (ii)") &&
           identical(citation_de("M5. normalite des residus (diagnostic, NON exige par le modele)"),
                     NA_character_) &&
           identical(groupe_de("Z. inconnue")$ref, ""))
rm(res_r1)

## --- Branche interactive (plotly), si le paquet est installe -----------------
if (requireNamespace("plotly", quietly = TRUE) && requireNamespace("htmltools", quietly = TRUE)) {
  f_int <- tempfile(fileext = ".html")
  r_int <- rapport_html(res_ln, s, f_int, interactif = TRUE, identite = idt)
  hi <- lire(f_int)
  # Les bibliotheques integrees sont reperees par leur balise ; le reste du
  # document ne doit contenir aucune URL de ressource.
  # (?s) : le point doit traverser les sauts de ligne des bibliotheques.
  hors_biblio <- gsub("(?s)<script data-dependance=[^>]*>.*?</script>", "", hi, perl = TRUE)
  verifier("Rapport interactif : mode plotly, un widget par graphique",
           r_int$mode == "plotly" && compte(hi, "class=\"plotly html-widget") == n_graphes)
  verifier("Rapport interactif : aucune ressource externe (src=\"http nulle part ; href=\"http hors bibliotheques integrees nul)",
           compte(hi, "src=\"http") == 0 && compte(hors_biblio, "href=\"http") == 0 &&
           compte(hors_biblio, "src=\"http") == 0 && !grepl("<script src=", hi, fixed = TRUE) &&
           !grepl("<link ", hi, fixed = TRUE))
  verifier("Rapport interactif : bibliotheques integrees (htmlwidgets, plotly)",
           grepl("<script data-dependance=\"htmlwidgets ", hi, fixed = TRUE) &&
           grepl("<script data-dependance=\"plotly-main ", hi, fixed = TRUE))
  verifier("Rapport interactif : memes sections et memes exclus qu'en PNG",
           identical(entre(hi, "<section id='section-annexe-exclus'>", "</section>"), annexe))
} else {
  cat("  [saute] plotly absent : branche interactive non exercee.\n")
}

## --- Troncature des annees fournies (issue #104) ------------------------------
# n = 12 annees (4 annees synthetiques, sans source, devant les 8 du jeu
# ci-dessus), T = 8 : la ligne "profondeur" de engine_derogations() est
# reprise dans le rapport fige (en-tete et bandeau de la calibration) ;
# absente quand n = T (res_ln).
res_12 <- run_engine(xt = c(95.10, 97.80, 99.40, 101.05, xt),
                     yt = c(71.30, 64.20, 80.15, 69.90, yt), methode = "premium",
                     segment = 1, B = 99, nature_donnees = "brutes", T = 8,
                     date_reference = DATE_REFERENCE_TESTS)
f_12 <- tempfile(fileext = ".html")
rapport_html(res_12, selection_defaut(engine_table_tests(res_12)), f_12,
             interactif = FALSE, identite = idt)
h12 <- lire(f_12)
lib12 <- .echap_html(engine_derogations(res_12)$libelle)
verifier("Rapport fige, n = 12, T = 8 : libelle \"profondeur\" du moteur repris deux fois (en-tete, bandeau) ; absent pour n = T (#104)",
         length(lib12) == 1L && compte(h12, lib12) == 2L &&
           !grepl("annees fournies", h, fixed = TRUE))
# Repere de profondeur (issue #499), T = 12 sur les memes 12 annees : absent
# du moteur comme du rapport (l'ancien bandeau d'affichage avertissait
# jusqu'a T = 14).
res_12_12 <- run_engine(xt = c(95.10, 97.80, 99.40, 101.05, xt),
                        yt = c(71.30, 64.20, 80.15, 69.90, yt), methode = "premium",
                        segment = 1, B = 99, nature_donnees = "brutes", T = 12,
                        date_reference = DATE_REFERENCE_TESTS)
f_12_12 <- tempfile(fileext = ".html")
rapport_html(res_12_12, NULL, f_12_12, interactif = FALSE, identite = idt)
h12_12 <- lire(f_12_12)
verifier("Rapport, T = 12 : aucun repere de profondeur, ni dans le moteur ni dans le rapport (#499)",
         isTRUE(res_12_12$ok) && identical(as.integer(res_12_12$metadata$T), 12L) &&
           !any(grepl(rep_499, res_12_12$validation$avertissements, fixed = TRUE)) &&
           compte(h12_12, rep_499) == 0L && compte(h12_12, "Profondeur T = 12") == 0L)

## --- Graphiques d'influence a distances de Cook non finies (issue #153) -------
# Residus de y = beta x tous nuls : residu_std et D_t = NaN sur les 8
# annees. Avant #153, plot_influence_levier() et plot_influence_cook()
# levaient en base R l'erreur "need finite 'ylim' values", affichee par
# app.R a la place des graphiques ; ils rendent desormais .vide() avec le
# motif plots_data$influence_motif pose par le moteur. Le cas de l'issue,
# y exactement proportionnel a x (x = 2^(0:7), y = x / 2), n'atteint pas
# la garde sur toute plateforme : selon le BLAS, ses routines et la version
# de R, lm() y rend des residus exactement nuls ou un bruit d'arrondi
# (mesure, R 4.3.3 et OpenBLAS 0.3.20 de la CI : max D_t NaN avec les
# routines Zen, Haswell et le BLAS de reference, 0,0029 avec SkylakeX ;
# voir test_controles_entree_partie_2.R). La garde est donc atteinte a coup sur par
# injection dans l'environnement du moteur : .usp_echelle_exacte() rend
# y = 0 pour les donnees de test (residus exactement nuls sous tout BLAS),
# et engine_plots_data() pose le motif ; le cas de l'issue est garde pour
# l'absence d'erreur R et la coherence de son issue. Branche base R sur un
# peripherique pdf(NULL) ; branche plotly seulement si le paquet est
# installe (la CI l'installe, #391).
echelle_orig153 <- .usp_echelle_exacte
avec_y_nul153 <- function(expr) {
  e <- environment(run_engine)
  assign(".usp_echelle_exacte",
         function(v) if (isTRUE(all.equal(v, yt))) 0 * v else echelle_orig153(v), envir = e)
  on.exit(assign(".usp_echelle_exacte", echelle_orig153, envir = e))
  expr
}
res_g153 <- suppressWarnings(avec_y_nul153(
  run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, B = 99, nature_donnees = "brutes",
             date_reference = DATE_REFERENCE_TESTS)))
pd153 <- res_g153$plots_data
# Decision du mainteneur du 08/10/2026, #188 : run_engine() refuse
# desormais la serie exactement proportionnelle (maximum de vraisemblance
# non atteint, gamma sur la borne basse de BORNES_GAMMA). Les graphiques
# d'influence de ce cas sont construits sans run_engine(), par
# engine_plots_data() sur l'ajustement, le bootstrap, le profil, le
# jackknife et sigma_USP directs, avec les arguments dont depend la table
# d'influence (segment II-1, donnees brutes ; sans lr_delta, sans objet
# pour l'influence) : sans jackknife ni sigma_USP, la table d'influence
# n'a pas ecart_sigma et note_influence() rend NULL. Ce cas n'est plus
# produit par run_engine() : le test garde la robustesse de la fonction
# publique engine_plots_data() et de note_influence() en appel direct, seule
# couverture sans injection de residus exactement nuls (avis d'actuary du
# 08/10/2026).
xp153 <- 2^(0:7)
res_p153 <- suppressWarnings(run_engine(xt = xp153, yt = xp153 / 2, methode = "premium",
                                        segment = 1, B = 99, nature_donnees = "brutes",
                                        date_reference = DATE_REFERENCE_TESTS))
pdp153 <- suppressWarnings(local({
  f <- usp_ajuster(xp153, xp153 / 2)
  b <- usp_bootstrap(f, B = B_MIN_USAGE)
  s0 <- usp_parametre_standard("premium", 1, "II", "brutes",
                               date_reference = DATE_REFERENCE_TESTS)$sigma_standard
  bar <- usp_bareme_segment(1, "II")
  engine_plots_data(f, b, usp_profil(f), usp_jackknife(f, s0, bar),
                    usp_parametre(f, s0, bar)$sigma_usp)
}))
traces153 <- c("plot_influence_levier", "plot_influence_cook", "plot_influence_sigma")
sans_erreur153 <- function(pd) vapply(traces153, function(f)
  !inherits(tryCatch(get(f)(pd), error = function(e) e), "error"), logical(1))
option153 <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
base153 <- sans_erreur153(pd153)
basep153 <- sans_erreur153(pdp153)
pd153_sans_motif <- pd153; pd153_sans_motif$influence_motif <- NULL
temoin153 <- suppressWarnings(sans_erreur153(pd153_sans_motif))
grDevices::dev.off(); options(option153)
# Repere de levier : les leviers ne dependent que de x (inchanges par
# l'injection) ; decompte attendu lu dans plots_data.
lev153 <- sprintf("<b>%d</b> au-del&agrave; du rep&egrave;re de levier", sum(pd153$influence$fort_levier))
verifier("Graphiques d'influence, residus de y = beta x nuls (injection) : motif pose par le moteur (residu_std et cook non finis), absent sur les donnees ordinaires (#153)",
         isTRUE(res_g153$ok) && is.character(pd153$influence_motif) &&
           length(pd153$influence_motif) == 1L &&
           !any(is.finite(pd153$influence$cook)) && !any(is.finite(pd153$influence$residu_std)) &&
           is.null(res_ln$plots_data$influence_motif) &&
           identical(get(".usp_echelle_exacte", envir = environment(run_engine)), echelle_orig153))
verifier("Graphiques d'influence, residus de y = beta x nuls (injection), base R : aucun trace en erreur ; sans le motif, residus vs levier et Cook par annee en erreur (temoin de la garde, #153)",
         all(base153) && identical(unname(temoin153), c(FALSE, FALSE, TRUE)))
verifier("note_influence(), residus de y = beta x nuls (injection) : decompte de Cook remplace (aucun 'NA'), repere de levier conserve (#153)",
         {
           n153 <- note_influence(pd153)
           is.character(n153) && !grepl("NA", n153, fixed = TRUE) &&
             grepl("sans objet", n153, fixed = TRUE) && grepl(lev153, n153, fixed = TRUE)
         })
# Issue #209 : l'affichage lit repere_levier et repere_cook (seuil_levier et
# seuil_cook avant #209) ; .influence_ln() reconnait la table lognormale par
# repere_cook. Valeurs attendues lues dans plots_data.
verifier("note_influence() et .influence_ln() : reperes lus dans repere_cook et repere_levier (4/T et 2k/T imprimes), table lognormale reconnue, table Merz-Wuthrich non (#209)",
         {
           d <- res_ln$plots_data$influence; n209 <- note_influence(res_ln$plots_data)
           .influence_ln(res_ln$plots_data) && !.influence_ln(res_mw$plots_data) &&
             grepl(sprintf("rep&egrave;re de Cook (4/T = %s)", .num_fr(d$repere_cook[1], "%.3f")),
                   n209, fixed = TRUE) &&
             grepl(sprintf("rep&egrave;re de levier (2k/T = %s)", .num_fr(d$repere_levier[1], "%.3f")),
                   n209, fixed = TRUE) && !grepl("NA", n209, fixed = TRUE)
         })
verifier("run_engine, y proportionnel a x (x = 2^(0:7), y = x / 2) : ok = FALSE, refus 'maximum de vraisemblance non atteint', sans plots_data (decision du mainteneur du 08/10/2026, #188)",
         identical(res_p153$ok, FALSE) && identical(names(res_p153), c("ok", "validation", "metadata")) &&
           is.null(res_p153$validation$erreur_r) &&
           any(startsWith(res_p153$validation$erreurs, "Maximum de vraisemblance non atteint")))
# Depuis #224, les huit reajustements du jackknife de ce jeu sont refuses par
# usp_valider_ajustement() et laisses a NA : ecart_sigma est entierement NA.
# Corrige par #328 : plot_influence_sigma() rend .vide() avec un message fixe
# et note_influence() une phrase fixe, sans 'NA' (avant : erreur « need finite
# 'ylim' values » et character(0)).
verifier("Graphiques d'influence, y proportionnel a x (x = 2^(0:7), y = x / 2), ajustement refuse par run_engine() (#188), robustesse de engine_plots_data() / note_influence() en appel direct : motif pose (residu_std et cook non finis) ou absent (tout fini) selon la plateforme ; aucun trace en base R ni note_influence() en erreur, aucun 'NA' dans la note (#153 ; #188 ; #328)",
         {
           inf <- pdp153$influence
           np153 <- tryCatch(note_influence(pdp153), error = function(e) e)
           garde <- !any(is.finite(inf$cook)) && !any(is.finite(inf$residu_std)) &&
             is.character(pdp153$influence_motif) && length(pdp153$influence_motif) == 1L
           calcule <- all(is.finite(inf$cook)) && all(is.finite(inf$residu_std)) &&
             is.null(pdp153$influence_motif)
           (garde || calcule) && all(basep153) &&
             is.character(np153) && length(np153) == 1L && !grepl("NA", np153, fixed = TRUE)
         })

## --- Jackknife non evaluable : graphique et note d'influence (issue #328) -----
# Cas entierement NA : ecart_sigma non fini sur les huit annees (jeu de #188
# ci-dessus). Message fixe du graphique, phrase fixe de la note, en
# coherence avec le detail de la ligne jackknife (#329) ; le rapport fige,
# qui passe par les memes fonctions, est produit sans erreur (resultat ok de
# J1 dont plots_data$influence est injecte a NA, run_engine() n'atteignant
# pas ce cas sur un jeu accepte).
MSG_328 <- "Aucune annee evaluable : influence sur sigma_USP non mesuree"
# .vide() est enveloppe dans l'environnement de plot_influence_sigma() pour
# relever son message (meme procede que releve_vide161, #161).
env328 <- environment(plot_influence_sigma); vide328 <- get(".vide", envir = env328)
vide_328 <- function(pd) {
  msg <- NULL
  assign(".vide", function(message = formals(vide328)$message) { msg <<- message; vide328(message) },
         envir = env328)
  on.exit(assign(".vide", vide328, envir = env328))
  r <- tryCatch({ plot_influence_sigma(pd); TRUE }, error = function(e) FALSE)
  list(ok = r, msg = msg)
}
option328 <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
na328 <- vide_328(pdp153)
nn328 <- tryCatch(note_influence(pdp153), error = function(e) e)
grDevices::dev.off(); options(option328)
verifier("plot_influence_sigma(), jackknife entierement NA (base R) : aucune erreur, graphique vide avec le message fixe (#328)",
         all(is.na(pdp153$influence$ecart_sigma)) && na328$ok && identical(na328$msg, MSG_328))
verifier("note_influence(), jackknife entierement NA : phrase fixe 'Aucune annee evaluable', plus de phrase sur l'annee la plus influente, aucun 'NA', une chaine (#328)",
         is.character(nn328) && length(nn328) == 1L && !grepl("NA", nn328, fixed = TRUE) &&
           grepl("Aucune ann&eacute;e &eacute;valuable", nn328, fixed = TRUE) &&
           !grepl("la plus influente", nn328, fixed = TRUE) &&
           grepl("n'est pas mesur&eacute;e", nn328, fixed = TRUE))
verifier("Rapport fige, jackknife entierement NA (plots_data injecte) : produit sans erreur, note d'influence a phrase fixe (#328)",
         {
           r328 <- res_ln
           r328$plots_data$influence$sigma_usp_sans_t <- rep(NA_real_, length(xt))
           r328$plots_data$influence$ecart_sigma <- rep(NA_real_, length(xt))
           r328$plots_data$influence$fort_ecart_sigma <- rep(NA, length(xt))
           r328$plots_data$influence$non_evaluable <- rep(TRUE, length(xt))
           f328 <- tempfile(fileext = ".html")
           ok328 <- tryCatch({
             rapport_html(r328, NULL, f328, interactif = FALSE, identite = idt); TRUE
           }, error = function(e) FALSE)
           h328 <- if (ok328) lire(f328) else ""; unlink(f328)
           ok328 && grepl("Aucune ann&eacute;e &eacute;valuable", h328, fixed = TRUE) &&
             !grepl("d&eacute;place sigma_USP de", h328, fixed = TRUE) &&
             !grepl("Graphique indisponible", h328, fixed = TRUE)
         })

# Cas partiellement NA : jeu de #224 (x de J1, y = 0,7 x, y_5 = 0,8 x_5), annee
# 5 non evaluable. La barre de l'annee 5 reste absente, sans erreur ; la note
# cite l'annee 5 (ensemble des annees dont ecart_sigma n'est pas fini).
y328 <- 0.7 * xt; y328[5] <- 0.8 * xt[5]
res328 <- tryCatch(run_engine(xt = xt, yt = y328, methode = "premium", segment = 1, B = 99,
                               nature_donnees = "brutes",
                              date_reference = DATE_REFERENCE_TESTS), error = function(e) e)
pd328 <- res328$plots_data
option328 <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
base328 <- !inherits(tryCatch(plot_influence_sigma(pd328), error = function(e) e), "error")
grDevices::dev.off(); options(option328)
nt328 <- tryCatch(note_influence(pd328), error = function(e) e)
verifier("Jeu de #224 (annee 5 non evaluable) : barre de l'annee 5 absente, graphique base R sans erreur ; note qui cite l'annee 5, conserve la phrase de l'annee la plus influente, aucun 'NA' (#328)",
         !inherits(res328, "error") && isTRUE(res328$ok) &&
           identical(which(is.na(pd328$influence$ecart_sigma)), 5L) &&
           identical(which(pd328$influence$non_evaluable), 5L) &&
           base328 && is.character(nt328) && length(nt328) == 1L &&
           grepl("Ann&eacute;e 5 non &eacute;valuable", nt328, fixed = TRUE) &&
           grepl("d&eacute;place sigma_USP de", nt328, fixed = TRUE) &&
           !grepl("NA", nt328, fixed = TRUE))
verifier("note_influence(), annees non evaluables 2 et 5 (injection) : 'Annees 2 et 5 non evaluables' ; jeu sans annee non evaluable : aucune phrase (#328)",
         {
           pd2 <- pd328; pd2$influence$sigma_usp_sans_t[2] <- NA; pd2$influence$ecart_sigma[2] <- NA
           pd2$influence$non_evaluable[2] <- TRUE
           n2 <- note_influence(pd2)
           n0 <- note_influence(res_ln$plots_data)
           grepl("Ann&eacute;es 2 et 5 non &eacute;valuables", n2, fixed = TRUE) &&
             !grepl("valuable", n0, fixed = TRUE) && !grepl("NA", n0, fixed = TRUE)
         })
verifier("note_influence(), annees non evaluables 2, 5 et 7 (injection) : 'Annees 2, 5 et 7 non evaluables' (#328)",
         {
           pd3 <- pd328
           pd3$influence$sigma_usp_sans_t[c(2, 7)] <- NA; pd3$influence$ecart_sigma[c(2, 7)] <- NA
           pd3$influence$non_evaluable[c(2, 7)] <- TRUE
           grepl("Ann&eacute;es 2, 5 et 7 non &eacute;valuables", note_influence(pd3), fixed = TRUE)
         })
# ecart_sigma entierement non fini alors que sigma_usp_sans_t est fini et que
# des annees restent evaluables (sigma_USP nul, par exemple) : le graphique est
# vide (jamais « need finite ylim ») avec le message aligne sur le moteur
# (ecart relatif non fini, #405), et non « Aucune annee evaluable » ; la
# note rend cette phrase, une chaine, suivie de la phrase de l'annee 5 non
# evaluable.
MSG_405 <- "sigma_USP nul, non fini ou trop petit : ecart relatif non fini, influence non mesuree"
verifier("ecart_sigma tout NA avec sigma_usp_sans_t fini, annees evaluables : graphique vide au message de sigma_USP nul, note a phrase alignee sur le moteur en une chaine (#328, #405)",
         {
           pdn <- pd328; pdn$influence$ecart_sigma[] <- NA_real_; pdn$influence$fort_ecart_sigma[] <- NA
           op <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
           vn <- vide_328(pdn); grDevices::dev.off(); options(op)
           nn <- tryCatch(note_influence(pdn), error = function(e) e)
           all(is.finite(pdn$influence$sigma_usp_sans_t[-5])) && vn$ok && identical(vn$msg, MSG_405) &&
             is.character(nn) && length(nn) == 1L && !grepl("NA", nn, fixed = TRUE) &&
             grepl("sigma_USP nul, non fini ou trop petit : &eacute;cart relatif non fini, influence non mesur&eacute;e.",
                   nn, fixed = TRUE) &&
             !grepl("Aucune ann&eacute;e &eacute;valuable", nn, fixed = TRUE) &&
             grepl("Ann&eacute;e 5 non &eacute;valuable", nn, fixed = TRUE)
         })
# Chemin reel de #405 : sigma_USP du calcul complet force a 0 (substitution de
# usp_parametre() dans l'environnement du moteur, restauree en sortie) ; le
# moteur pose ecart_sigma = Inf et non_evaluable FALSE partout. Second cas :
# l'annee 3 est de plus non evaluable (usp_jackknife() substitue).
sigma_nul405 <- function(annee3 = FALSE) {
  e <- environment(run_engine)
  par_o <- get("usp_parametre", envir = e); jk_o <- get("usp_jackknife", envir = e)
  on.exit({ assign("usp_parametre", par_o, envir = e); assign("usp_jackknife", jk_o, envir = e) })
  assign("usp_parametre", function(fit, ...) {
    p <- par_o(fit, ...); if (fit$T == length(xt)) p$sigma_usp <- 0; p
  }, envir = e)
  if (annee3)
    assign("usp_jackknife", function(...) { j <- jk_o(...); j$sigma_usp[3] <- NA; j }, envir = e)
  run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, B = 99, nature_donnees = "brutes",
             date_reference = DATE_REFERENCE_TESTS)
}
verifier("sigma_USP nul (chemin reel) : note et graphique alignes sur la ligne jackknife du moteur, pas de 'Aucune annee evaluable' (#405)",
         {
           r <- sigma_nul405()
           pd <- r$plots_data
           op <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
           v <- vide_328(pd); grDevices::dev.off(); options(op)
           n <- note_influence(pd)
           tb <- engine_table_tests(r)
           isTRUE(r$ok) && !any(pd$influence$non_evaluable) && all(is.infinite(pd$influence$ecart_sigma)) &&
             any(grepl("sigma_USP nul, non fini ou trop petit", tb$commentaire, fixed = TRUE)) &&
             v$ok && identical(v$msg, MSG_405) &&
             grepl("sigma_USP nul, non fini ou trop petit : &eacute;cart relatif non fini, influence non mesur&eacute;e.",
                   n, fixed = TRUE) &&
             !grepl("Aucune ann&eacute;e &eacute;valuable", n, fixed = TRUE) &&
             !grepl("valuable", n, fixed = TRUE)
         })
verifier("sigma_USP nul et annee 3 non evaluable (chemin reel) : la note cite sigma_USP nul puis l'annee 3, le graphique garde le message de sigma_USP nul (#405)",
         {
           r <- sigma_nul405(annee3 = TRUE)
           pd <- r$plots_data
           op <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
           v <- vide_328(pd); grDevices::dev.off(); options(op)
           n <- note_influence(pd)
           isTRUE(r$ok) && identical(which(pd$influence$non_evaluable), 3L) &&
             v$ok && identical(v$msg, MSG_405) &&
             grepl("sigma_USP nul, non fini ou trop petit : &eacute;cart relatif non fini, influence non mesur&eacute;e. Ann&eacute;e 3 non &eacute;valuable",
                   n, fixed = TRUE) &&
             !grepl("Aucune ann&eacute;e &eacute;valuable", n, fixed = TRUE)
         })
# Le maximum ne cite jamais une annee ecartee : meme avec un ecart enorme a
# l'annee non evaluable (injection), la note donne le maximum des autres annees.
verifier("note_influence() : maximum calcule hors des annees non evaluables (ecart injecte a l'annee 5 ignore) (#328)",
         {
           pdm <- pd328; pdm$influence$ecart_sigma[5] <- 9
           grepl("sigma_USP de <b>+2,1 %</b>", note_influence(pdm), fixed = TRUE)
         })
# Reperage par la colonne non_evaluable du moteur (engine_influence(), critere
# de jack_non_evaluables, #224 ; #404), sans test de finitude dans
# l'affichage : annee marquee non evaluable reperee meme si ses ecarts sont
# finis (injection) ; sigma_usp_sans_t non fini sans la marque du moteur : non
# reperee ; colonne absente (resultat anterieur a #404) : aucune annee reperee.
verifier("note_influence(), annees non evaluables lues dans non_evaluable du moteur, sans test de finitude ; colonne absente -> aucune (#328, #404)",
         {
           pdr <- pd328; pdr$influence$non_evaluable[3] <- TRUE
           pds <- pd328; pds$influence$sigma_usp_sans_t[3] <- NA
           pdq <- pd328; pdq$influence$non_evaluable <- NULL
           identical(pd328$influence$non_evaluable, !is.finite(pd328$influence$sigma_usp_sans_t)) &&
             grepl("Ann&eacute;es 3 et 5 non &eacute;valuables", note_influence(pdr), fixed = TRUE) &&
             grepl("Ann&eacute;e 5 non &eacute;valuable", note_influence(pds), fixed = TRUE) &&
             !grepl("non &eacute;valuables", note_influence(pds), fixed = TRUE) &&
             !grepl("valuable", note_influence(pdq), fixed = TRUE)
         })
verifier("R/display_helpers.R, .jack_non_evaluables() : lecture de non_evaluable, aucun is.finite (#404)",
         {
           src <- paste(deparse(.jack_non_evaluables), collapse = "\n")
           grepl("non_evaluable", src, fixed = TRUE) && !grepl("is.finite", src, fixed = TRUE)
         })
## --- Designations lues dans le moteur (issue #396) ----------------------------
# note_influence() et note_influence_mw() lisent la colonne plus_influente
# posee par le moteur, sans calculer de maximum : une designation injectee sur
# une autre annee (ou cellule) que celle du plus grand ecart est citee telle
# quelle. Jeu de #224 : sept annees d'influence egale a la precision numerique
# pres (detail de la ligne jackknife, #327), toutes citees par la note.
PL_396 <- paste("Ann&eacute;es les plus influentes, d'influence &eacute;gale &agrave; la",
                "pr&eacute;cision num&eacute;rique pr&egrave;s : 1, 2, 3, 4, 6, 7 et 8 ; ")
# Une seule amplitude, celle de la premiere annee designee (aucune selection
# de maximum, aucune comparaison des valeurs arrondies) : deux ecarts egaux a
# tau pres de part et d'autre d'une frontiere d'arrondi (0,02149999 et
# 0,02150001) s'affichent de meme ; signes opposes : amplitude commune, signe
# de chaque annee, forme 'respectivement' (retrait de chacune).
verifier("note_influence(), jeu de #224 : les sept annees designees par le moteur citees comme dans le detail jackknife, retrait de chacune, une valeur (#396)",
         {
           n <- note_influence(pd328)
           identical(which(pd328$influence$plus_influente), c(1L, 2L, 3L, 4L, 6L, 7L, 8L)) &&
             grepl(paste0(PL_396, "le retrait de chacune d&eacute;place sigma_USP de <b>+2,1 %</b>. "),
                   n, fixed = TRUE) && compte(n, " %</b>") == 1L &&
             !grepl("l'ann&eacute;e la plus influente", n, fixed = TRUE) && !grepl("NA", n, fixed = TRUE)
         })
verifier("note_influence(), meme signe, ecarts 0,02149999 et 0,02150001 de part et d'autre d'un arrondi (injection) : une seule valeur affichee, celle de la premiere annee designee (#396)",
         {
           pda <- pd328; pda$influence$ecart_sigma[1] <- 0.02149999; pda$influence$ecart_sigma[2] <- 0.02150001
           pdb <- pd328; pdb$influence$ecart_sigma[1] <- 0.02150001; pdb$influence$ecart_sigma[2] <- 0.02149999
           na <- note_influence(pda); nb <- note_influence(pdb)
           grepl(paste0(PL_396, "le retrait de chacune d&eacute;place sigma_USP de <b>+2,1 %</b>. "),
                 na, fixed = TRUE) && compte(na, " %</b>") == 1L &&
             grepl(paste0(PL_396, "le retrait de chacune d&eacute;place sigma_USP de <b>+2,2 %</b>. "),
                   nb, fixed = TRUE) && compte(nb, " %</b>") == 1L
         })
verifier("note_influence(), signes opposes (injection, annee 2 en baisse) : amplitude commune de la premiere annee designee, signe de chaque annee, 'respectivement', jamais 'leur retrait' (#396)",
         {
           pds <- pd328; pds$influence$ecart_sigma[2] <- -0.0315
           ns <- note_influence(pds)
           a <- .num_fr(100 * abs(pd328$influence$ecart_sigma[1]), "%.1f")
           grepl(paste0(PL_396, "le retrait de chacune d&eacute;place sigma_USP de <b>+", a, " %</b>, <b>-", a,
                        " %</b>, <b>+", a, " %</b>, <b>+", a, " %</b>, <b>+", a, " %</b>, <b>+", a,
                        " %</b> et <b>+", a, " %</b> respectivement. "), ns, fixed = TRUE) &&
             !grepl("3,[12] %", ns) && !grepl("leur retrait", ns, fixed = TRUE)
         })
# Amplitude affichee arrondie a 0,0 (avis d'actuary, #396) : aucun signe
# imprime (ni '+0,0' ni '-0,0'), phrase 'moins de 0,05 % en valeur absolue',
# au pluriel (ecarts 0, 3e-6, -2e-6 sur trois annees designees) comme pour
# une seule annee designee.
verifier("note_influence(), amplitude arrondie a 0,0 (injection : ecarts 0, 3e-6, -2e-6 designes ; une seule annee a 1e-6) : 'moins de 0,05 % en valeur absolue', aucun signe sur 0,0 (#396)",
         {
           pdz <- pd328; pdz$influence$ecart_sigma[1:3] <- c(0, 3e-6, -2e-6)
           pdz$influence$plus_influente <- pdz$influence$t %in% 1:3
           pd1 <- pd328; pd1$influence$ecart_sigma[1] <- -1e-6
           pd1$influence$plus_influente <- pd1$influence$t == 1
           nz <- note_influence(pdz); n1 <- note_influence(pd1)
           grepl(paste("Ann&eacute;es les plus influentes, d'influence &eacute;gale &agrave; la",
                       "pr&eacute;cision num&eacute;rique pr&egrave;s : 1, 2 et 3 ; le retrait de chacune",
                       "d&eacute;place sigma_USP de <b>moins de 0,05 %</b> en valeur absolue. "), nz, fixed = TRUE) &&
             grepl(paste("Le retrait de l'ann&eacute;e la plus influente, 1, d&eacute;place sigma_USP de",
                         "<b>moins de 0,05 %</b> en valeur absolue. "), n1, fixed = TRUE) &&
             !any(grepl("[+-]0,0 %", c(nz, n1))) && !grepl("respectivement", nz, fixed = TRUE)
         })
# Cas mixte (audit, M1) : annees designees de part et d'autre de 0,05 % ;
# 'moins de 0,05 %' exige que toutes s'ecrivent 0,0, sinon l'amplitude de la
# premiere annee designee qui ne s'ecrit pas 0,0, sans signe sur 0,0.
verifier("note_influence(), annees designees a 0,0499 % et 0,0502 % (injection) : pas de 'moins de 0,05 %', amplitude 0,1 %, aucun '0,0 %' (#396)",
         {
           pdm <- pd328; pdm$influence$ecart_sigma[1:2] <- c(4.99e-4, 5.02e-4)
           pdm$influence$plus_influente <- pdm$influence$t %in% 1:2
           pdm2 <- pdm; pdm2$influence$ecart_sigma[1:2] <- c(4.99e-4, -5.02e-4)
           nm <- note_influence(pdm); nm2 <- note_influence(pdm2)
           grepl("1 et 2 ; le retrait de chacune d&eacute;place sigma_USP de <b>+0,1 %</b>. ", nm, fixed = TRUE) &&
             grepl("1 et 2 ; le retrait de chacune d&eacute;place sigma_USP de <b>+0,1 %</b> et <b>-0,1 %</b> respectivement. ",
                   nm2, fixed = TRUE) &&
             !any(grepl("0,0 %|moins de 0,05", c(nm, nm2)))
         })
verifier("note_influence(), colonne plus_influente absente, ou toute FALSE avec des ecarts finis (injection) : 'Annee la plus influente non determinee.' (#396)",
         {
           pdn <- pd328; pdn$influence$plus_influente <- NULL
           pdf <- pd328; pdf$influence$plus_influente[] <- FALSE
           all(vapply(list(note_influence(pdn), note_influence(pdf)), function(n)
             grepl("Ann&eacute;e la plus influente non d&eacute;termin&eacute;e. Ann&eacute;e 5 non",
                   n, fixed = TRUE) && !grepl("d&eacute;place sigma_USP", n, fixed = TRUE), logical(1)))
         })
verifier("note_influence() : annee designee lue dans plus_influente, pas recalculee (injection sur une annee qui n'est pas le maximum) ; aucune designee -> 'non determinee' (#396)",
         {
           d <- res_ln$plots_data$influence
           k <- which.min(abs(d$ecart_sigma))
           pdi <- res_ln$plots_data; pdi$influence$plus_influente <- d$t == d$t[k]
           pd0 <- res_ln$plots_data; pd0$influence$plus_influente[] <- FALSE
           n_ref <- note_influence(res_ln$plots_data); n_i <- note_influence(pdi)
           sum(d$plus_influente) == 1L && k != which(d$plus_influente) &&
             grepl(sprintf("sigma_USP de <b>%s %%</b>.", .num_fr(100 * d$ecart_sigma[d$plus_influente], "%+.1f")),
                   n_ref, fixed = TRUE) &&
             grepl(sprintf("sigma_USP de <b>%s %%</b>.", .num_fr(100 * d$ecart_sigma[k], "%+.1f")),
                   n_i, fixed = TRUE) &&
             grepl("Ann&eacute;e la plus influente non d&eacute;termin&eacute;e.", note_influence(pd0), fixed = TRUE)
         })
verifier("note_influence_mw() : cellule lue dans plus_influente (injection sur une autre cellule) ; aucune designee -> phrase de la cellule omise, reste de la note inchange (#396)",
         {
           d <- res_mw$plots_data$influence
           k <- which(is.finite(d$dfbetas) & !d$plus_influente)[1L]
           pdi <- res_mw$plots_data; pdi$influence$plus_influente <- seq_len(nrow(d)) == k
           pd0 <- res_mw$plots_data; pd0$influence$plus_influente[] <- FALSE
           n_ref <- note_influence_mw(res_mw$plots_data); n_i <- note_influence_mw(pdi)
           n0 <- note_influence_mw(pd0)
           grepl("<b>(i = 1, j = 4)</b>", n_ref, fixed = TRUE) &&
             grepl(sprintf("<b>(i = %d, j = %d)</b> (DFBETAS = %s)", d$i[k], d$j[k],
                           .num_fr(d$dfbetas[k], "%+.2f")), n_i, fixed = TRUE) &&
             !grepl("La cellule la plus influente", n0, fixed = TRUE) &&
             identical(n0, sub(" La cellule la plus influente est.*%</b>\\.", "", n_ref))
         })
verifier("note_influence_mw(), colonne plus_influente absente (injection) : phrase de la cellule omise, reste de la note inchange (#396)",
         {
           pdn <- res_mw$plots_data; pdn$influence$plus_influente <- NULL
           pd0 <- res_mw$plots_data; pd0$influence$plus_influente[] <- FALSE
           identical(note_influence_mw(pdn), note_influence_mw(pd0)) &&
             !grepl("la plus influente", note_influence_mw(pdn), fixed = TRUE)
         })
verifier("note_influence_mw(), une cellule non bornee (injection) et la cellule designee (1, 4) : 'Parmi les cellules a DFBETAS borne, la plus influente est' ; sans cellule non bornee, phrase ordinaire (#396)",
         {
           d <- res_mw$plots_data$influence
           k <- which(!d$plus_influente)[1L]
           pdb <- res_mw$plots_data
           pdb$influence$dfbetas_non_borne[k] <- TRUE; pdb$influence$dfbetas[k] <- NA_real_
           nb <- note_influence_mw(pdb); n0 <- note_influence_mw(res_mw$plots_data)
           !any(d$dfbetas_non_borne) &&
             grepl("Parmi les cellules &agrave; DFBETAS born&eacute;, la plus influente est <b>(i = 1, j = 4)</b>",
                   nb, fixed = TRUE) && !grepl("La cellule la plus influente", nb, fixed = TRUE) &&
             grepl("DFBETAS non born&eacute;", nb, fixed = TRUE) &&
             grepl("La cellule la plus influente est <b>(i = 1, j = 4)</b>", n0, fixed = TRUE) &&
             !grepl("born&eacute;, la plus", n0, fixed = TRUE)
         })
verifier("note_influence_mw(), cellule non bornee (injection) : la phrase du DFBETAS non borne precede 'Parmi les cellules a DFBETAS borne' (#404)",
         {
           d <- res_mw$plots_data$influence
           k <- which(!d$plus_influente)[1L]
           pdb <- res_mw$plots_data
           pdb$influence$dfbetas_non_borne[k] <- TRUE; pdb$influence$dfbetas[k] <- NA_real_
           nb <- note_influence_mw(pdb)
           i_nb <- regexpr("DFBETAS non born&eacute; :", nb, fixed = TRUE)
           i_mx <- regexpr("Parmi les cellules &agrave; DFBETAS born&eacute;", nb, fixed = TRUE)
           i_nb > 0 && i_mx > 0 && i_nb < i_mx
         })
verifier("R/display_helpers.R : aucun which.max (maximum de l'influence designe par le moteur, #396)",
         !any(grepl("which.max", readLines(file.path(.racine, "R", "display_helpers.R")), fixed = TRUE)))
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("Graphiques d'influence, residus nuls (injection) et y proportionnel a x, plotly : aucun trace en erreur (#153)",
           all(sans_erreur153(pd153)) && all(sans_erreur153(pdp153)))
  # Jackknife non evaluable (#328), branche plotly : graphique vide (entierement
  # NA) et barre absente (partiellement NA), sans erreur.
  verifier("plot_influence_sigma(), jackknife entierement puis partiellement NA, plotly : aucun trace en erreur (#328)",
           !inherits(tryCatch(plotly::plotly_build(plot_influence_sigma(pdp153)), error = function(e) e), "error") &&
             !inherits(tryCatch(plotly::plotly_build(plot_influence_sigma(pd328)), error = function(e) e), "error"))
} else {
  cat("  [saute] plotly absent : branche plotly des graphiques d'influence non exercee.\n")
}

## --- Rapport de vraisemblance sur delta et profil en echec (issue #161) --------
# Erreur injectee dans l'environnement du moteur : usp_ajuster_contraint() en
# echec sur les donnees observees aux deux bornes (jeu a delta interieur) et
# usp_objectif() en echec sous usp_profil(). Le moteur rend ok = TRUE avec
# plots_data$lr_delta$lr, quantile_bootstrap et les objectifs du profil a NA, de
# meme forme ; l'affichage doit les restituer sans erreur R (trace du profil
# en base R sur pdf(NULL), tableaux de l'onglet Tests, rapport fige).
avec_injection161 <- function(nom, f, expr) {
  e <- environment(run_engine)
  orig <- get(nom, envir = e)
  assign(nom, f, envir = e)
  on.exit(assign(nom, orig, envir = e))
  expr
}
xi161 <- c(50, 80, 120, 200, 300, 150, 90, 60)
yi161 <- c(29.92, 56.9, 101.25, 123.06, 207.23, 105.91, 68.59, 40.05)
contraint161 <- usp_ajuster_contraint; objectif161 <- usp_objectif
res161 <- avec_injection161("usp_ajuster_contraint",
  function(x, y, delta0, gamma_depart) {
    if (identical(y, yi161)) stop("panne simulee")
    contraint161(x, y, delta0, gamma_depart)
  },
  avec_injection161("usp_objectif", function(par, ...) {
    if (any(vapply(sys.calls(), function(cl) identical(cl[[1]], as.name("usp_profil")), logical(1))))
      stop("panne simulee")
    objectif161(par, ...)
  }, run_engine(xt = xi161, yt = yi161, methode = "premium", segment = 1, B = 99,
                nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)))
tb161 <- engine_table_tests(res161)
verifier("LR sur delta et profil en echec : ok = TRUE, lr, quantile_bootstrap et objectifs du profil a NA dans plots_data (#161)",
         isTRUE(res161$ok) && all(is.na(res161$plots_data$lr_delta$lr)) &&
           all(is.na(res161$plots_data$lr_delta$quantile_bootstrap)) &&
           all(is.na(res161$plots_data$profil_delta$objectif)) &&
           sum(tb161$commentaire == MOTIF_LR_DELTA_ECHEC) == 2L)
option161 <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
trace161 <- suppressWarnings(tryCatch({ plot_profil_delta(res161$plots_data); TRUE },
                                      error = function(e) FALSE))
grDevices::dev.off(); options(option161)
verifier("LR sur delta et profil en echec, base R : plot_profil_delta() sans erreur (#161)", trace161)
# Garde d'affichage (app-review, #161) : profil entierement NA -> .vide() avec
# le message renvoyant aux lignes G, avant la bifurcation base R / plotly ;
# profil ordinaire -> aucun appel a .vide(). .vide() est enveloppe dans
# l'environnement de plot_profil_delta() pour relever son message.
env161 <- environment(plot_profil_delta); vide161 <- get(".vide", envir = env161)
msg161 <- new.env()
releve_vide161 <- function(pdx, base = TRUE) {
  msg161$m <- NULL
  assign(".vide", function(message = "Graphique non disponible pour cette methode") {
    msg161$m <- message; vide161(message)
  }, envir = env161)
  on.exit(assign(".vide", vide161, envir = env161))
  option <- options(usp.graphiques_base = base); grDevices::pdf(NULL)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  plot_profil_delta(pdx)
  msg161$m
}
MSG_PROFIL_NA <- "Profil non calculable pour ces donnees (voir le motif des lignes G dans l'onglet Tests)"
res161_ord <- run_engine(xt = xi161, yt = yi161, methode = "premium", segment = 1, B = 99,
                         nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("Profil entierement NA : plot_profil_delta() aiguille vers .vide() avec le message renvoyant aux lignes G ; profil ordinaire trace sans .vide() (#161)",
         identical(releve_vide161(res161$plots_data), MSG_PROFIL_NA) &&
           is.null(releve_vide161(res161_ord$plots_data)))
# #405 : aide du profil en delta (.note_profil_delta()), portee par
# note_surface() dans un champ distinct (aide) et non dans html ; niveau
# porte par le moteur (0,90 : « a 90 % ») ou absent (aucun niveau imprime) ;
# absente quand le profil n'est pas trace (res161, objectif entierement NA :
# meme condition que plot_profil_delta()) ; rapport fige : bloc distinct de
# classe gris (.graphiques_rapport(), champ note$aide).
verifier("#405 : .note_profil_delta() dans note_surface()$aide (avec et sans niveau), hors de html, absente si le profil n'est pas calculable ; aide du rapport fige transmise a part",
         {
           pd <- res161_ord$plots_data
           ns <- note_surface(pd); a <- .note_profil_delta(pd)
           pd_sn <- pd; pd_sn$lr_delta$niveau <- NULL
           a_sn <- note_surface(pd_sn)$aide
           g <- .graphiques_rapport(res161_ord)
           g_surf <- g[[which(vapply(g, function(o) identical(o$titre, "Surface objectif"), NA))]]
           r <- list(
             champ = is.character(a) && identical(ns$aide, a) && !grepl(a, ns$html, fixed = TRUE),
             titre = startsWith(a, "Profil de vraisemblance en delta : "),
             niveau = grepl("de quantile plus &eacute;lev&eacute; au m&ecirc;me niveau", a, fixed = TRUE) &&
               grepl("intervalle de confiance &agrave; 90 % pour delta", a, fixed = TRUE) &&
               grepl("quantiles &agrave; 90 % du rapport", a, fixed = TRUE) &&
               grepl("sous chacune des deux bornes ; elles n'ont pas d'&eacute;quivalent pour delta int&eacute;rieur.",
                     a, fixed = TRUE),
             sans_niveau = is.character(a_sn) &&
               grepl("intervalle de confiance pour delta", a_sn, fixed = TRUE) &&
               grepl("quantiles du rapport", a_sn, fixed = TRUE) && !grepl("%", a_sn, fixed = TRUE),
             non_calculable = all(is.na(res161$plots_data$profil_delta$objectif)) &&
               is.null(.note_profil_delta(res161$plots_data)) &&
               (is.null(res161$plots_data$surface) || is.null(note_surface(res161$plots_data)$aide)),
             sans_reperes = { p0 <- pd; p0$lr_delta <- NULL; is.null(.note_profil_delta(p0)) },
             rapport = identical(g_surf$note$aide, a) && identical(g_surf$note$html, ns$html))
           ok <- vapply(r, isTRUE, NA)
           if (!all(ok)) cat("  controles en echec :", names(r)[!ok], "\n")
           all(ok)
         })
verifier("LR sur delta et profil en echec : tableaux de synthese et de detail sans erreur, lignes LR non applicables avec leur motif (#161)",
         {
           g <- tb161[tb161$commentaire %in% MOTIF_LR_DELTA_ECHEC, ]
           s <- tryCatch(table_synthese_groupe(tb161), error = function(e) NULL)
           d <- tryCatch(table_detail_groupe(g), error = function(e) NULL)
           !is.null(s) && !is.null(d) && nrow(d) == 2L &&
             all(d$Type == "non applicable") &&
             all(grepl("non calculable sur les donnees observees", d$`Motif / commentaire`, fixed = TRUE))
         })
f161 <- tempfile(fileext = ".html")
r161 <- tryCatch(suppressWarnings(rapport_html(res161, selection_defaut(tb161), f161,
                                               interactif = FALSE, identite = idt)),
                 error = function(e) e)
verifier("LR sur delta et profil en echec : rapport fige produit sans erreur, motif restitue (#161)",
         !inherits(r161, "error") && file.exists(f161) &&
           grepl("non calculable sur les donnees observees",
                 paste(readLines(f161, warn = FALSE), collapse = "\n"), fixed = TRUE))
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("LR sur delta et profil en echec, plotly : plot_profil_delta() sans erreur, message du profil non calculable en annotation (#161)",
           {
             p <- tryCatch(plot_profil_delta(res161$plots_data), error = function(e) e)
             !inherits(p, "error") &&
               identical(releve_vide161(res161$plots_data, base = FALSE), MSG_PROFIL_NA)
           })
} else {
  cat("  [saute] plotly absent : branche plotly du profil en echec non exercee.\n")
}

# --- Issue #162 : niveau des bandes du QQ-plot lu dans le moteur ; repere
# asymptotique du profil de delta hors de la legende (base R) et dans le
# cadre (plotly) ---------------------------------------------------------------
pd162 <- res_ln$plots_data
e162 <- pd162$qq_enveloppe
# Au niveau du moteur (0,90), chaines identiques a celles que cite la
# documentation (doc_tests_usp.tex, « enveloppe de simulation 90 % »).
verifier("QQ-plot au niveau du moteur (0,90) : titre, libelles des bandes simultanee et ponctuelle inchanges (#162)",
         identical(e162$niveau_ponctuel, 0.90) && identical(e162$niveau_simultane, 0.90) &&
           identical(.qq_titre(pd162), "QQ-plot normal (H3) — enveloppe de simulation 90 %") &&
           identical(.qq_lib_sim(e162), "bande simultanée 90 % (tous les points à la fois)") &&
           identical(.qq_lib_ponct(e162), "bande ponctuelle 90 % (point par point)"))
# Niveau reecrit dans un qq_enveloppe forge : l'affichage le suit, aucun
# « 90 % » ne subsiste.
forge162 <- function(np, ns) {
  p <- pd162; p$qq_enveloppe$niveau_ponctuel <- np; p$qq_enveloppe$niveau_simultane <- ns; p
}
p80 <- forge162(0.80, 0.80)
verifier("QQ-plot, qq_enveloppe forge a 0,80 : titre et libelles rendent 80 %, aucun 90 % (#162)",
         identical(.qq_titre(p80), "QQ-plot normal (H3) — enveloppe de simulation 80 %") &&
           identical(.qq_lib_sim(p80$qq_enveloppe), "bande simultanée 80 % (tous les points à la fois)") &&
           identical(.qq_lib_ponct(p80$qq_enveloppe), "bande ponctuelle 80 % (point par point)"))
p_mix <- forge162(0.80, 0.95); p_mix$qqnorm$env_sim_bas <- p_mix$qqnorm$env_bas
p_mix$qqnorm$env_sim_haut <- p_mix$qqnorm$env_haut
verifier("QQ-plot, niveaux distincts (0,80 ponctuel, 0,95 simultane) : chaque libelle porte le sien, titre sans niveau ; niveau NA omis (#162)",
         identical(.qq_titre(p_mix), "QQ-plot normal (H3) — enveloppe de simulation") &&
           identical(.qq_lib_sim(p_mix$qq_enveloppe), "bande simultanée 95 % (tous les points à la fois)") &&
           identical(.qq_lib_ponct(p_mix$qq_enveloppe), "bande ponctuelle 80 % (point par point)") &&
           identical(.qq_lib_ponct(list(niveau_ponctuel = NA_real_)), "bande ponctuelle (point par point)") &&
           identical(.qq_lib_sim(list(niveau_simultane = 0.975)),
                     "bande simultanée 97,5 % (tous les points à la fois)"))

# Releve des appels a graphics::legend() et graphics::text() d'un trace base
# R (trace() pose puis retire dans l'environnement de graphics).
releve_base162 <- function(f, largeur = 560 / 72, hauteur = 250 / 72) {
  r <- new.env(); r$leg <- list(); r$txt <- list()
  ns <- asNamespace("graphics")
  suppressMessages({
    # legend(plot = FALSE), appele pour mesurer, n'est pas releve.
    trace("legend", exit = bquote(if (isTRUE(plot)) assign("leg", c(get("leg", envir = .(r)),
            list(list(texte = legend, rect = returnValue()$rect))), envir = .(r))),
          where = ns, print = FALSE)
    # largeur : strwidth() d'un texte sur plusieurs lignes rend celle de la
    # plus longue.
    trace("text.default", exit = bquote(assign("txt", c(get("txt", envir = .(r)),
            list(list(labels = labels, x = if (is.list(x)) x$x else x, col = col,
                      largeur = graphics::strwidth(labels, cex = cex)))), envir = .(r))),
          where = ns, print = FALSE)
  })
  on.exit(suppressMessages({ untrace("legend", where = ns); untrace("text.default", where = ns) }))
  option <- options(usp.graphiques_base = TRUE)
  grDevices::pdf(NULL, width = largeur, height = hauteur)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  # pdf(NULL) convertit mal le tiret cadratin des titres : avertissements
  # sans objet ici.
  suppressWarnings(f())
  r$usr <- graphics::par("usr")
  as.list(r)
}
rb162 <- releve_base162(function() plot_profil_delta(pd162))
seuil162 <- pd162$lr_delta$repere_asymptotique
# Libelles des reperes du profil de delta au niveau porte par le moteur
# (.lr_libelles(), issue #190).
LIB90 <- .lr_libelles(pd162$lr_delta$niveau)
leg162 <- rb162$leg[[length(rb162$leg)]]
# Libelle du repere asymptotique, sur une ou deux lignes.
filtre_lib162 <- function(txt)
  Filter(function(t) identical(gsub("\n", " ", t$labels, fixed = TRUE), LIB90$asympt_court), txt)
lib162 <- filtre_lib162(rb162$txt)
verifier("Profil de delta, base R (560 x 250 px, rapport fige) : repere asymptotique absent de la legende, libelle dans le cadre, ligne hors de la legende (#162)",
         length(rb162$leg) == 1L &&
           !any(grepl("repère asymptotique", unlist(lapply(rb162$leg, `[[`, "texte")), fixed = TRUE)) &&
           length(lib162) == 1L &&
           lib162[[1]]$x - lib162[[1]]$largeur / 2 >= rb162$usr[1] &&
           lib162[[1]]$x + lib162[[1]]$largeur / 2 <= rb162$usr[2] &&
           seuil162 < leg162$rect$top - leg162$rect$h)
# Ligne verticale en delta estime hors de la legende et du libelle du repere
# asymptotique, delta estime a l'interieur de [0 ; 1] : J2 (delta estime
# 0,594) et J3 (0,522), donnees arrondies a 0,01, au format du rapport fige
# (560 x 250 px) et a 550 x 330 et 700 x 450 px (#162).
x_int162 <- c(100, 150, 80, 300, 120, 60, 250, 90)
pd_j2 <- run_engine(xt = x_int162, yt = c(58.82, 90.47, 46.68, 187.03, 72.72, 34.95, 151.85, 55.31),
                    methode = "premium", segment = 1, B = 99, nature_donnees = "brutes",
                    date_reference = DATE_REFERENCE_TESTS)$plots_data
pd_j3 <- run_engine(xt = x_int162, yt = c(58.1, 89.8, 47.63, 176.5, 73.7, 35.79, 153.72, 57.09),
                    methode = "premium", segment = 1, B = 99, nature_donnees = "brutes",
                    date_reference = DATE_REFERENCE_TESTS)$plots_data
delta_hors_cadres162 <- function(pd, l, h) {
  r <- releve_base162(function() plot_profil_delta(pd), l / 72, h / 72)
  leg <- r$leg[[length(r$leg)]]$rect
  lib <- filtre_lib162(r$txt)
  d0 <- pd$delta_estime
  length(r$leg) == 1L && length(lib) == 1L &&
    (d0 < leg$left || d0 > leg$left + leg$w) &&
    (d0 < lib[[1]]$x - lib[[1]]$largeur / 2 || d0 > lib[[1]]$x + lib[[1]]$largeur / 2) &&
    lib[[1]]$x - lib[[1]]$largeur / 2 >= r$usr[1] && lib[[1]]$x + lib[[1]]$largeur / 2 <= r$usr[2]
}
tailles162 <- list(c(560, 250), c(550, 330), c(700, 450))
verifier(sprintf("Profil de delta, base R, delta estime interieur (J2 %s, J3 %s) : ligne en delta estime hors de la legende et du libelle, libelle dans le cadre, a 560 x 250, 550 x 330 et 700 x 450 px (#162)",
                 format(round(pd_j2$delta_estime, 3), decimal.mark = ","),
                 format(round(pd_j3$delta_estime, 3), decimal.mark = ",")),
         pd_j2$delta_estime > 0.5 && pd_j2$delta_estime < 0.65 &&
           pd_j3$delta_estime > 0.45 && pd_j3$delta_estime < 0.55 &&
           all(vapply(tailles162, function(d) delta_hors_cadres162(pd_j2, d[1], d[2]), TRUE)) &&
           all(vapply(tailles162, function(d) delta_hors_cadres162(pd_j3, d[1], d[2]), TRUE)))
# Meme controle de part et d'autre de 0,5 : delta estime force dans
# plots_data (le placement ne lit que delta_estime) ; a 0,45 legende et
# libelle passent a droite.
pd_j3f <- function(d0) { p <- pd_j3; p$delta_estime <- d0; p }
verifier("Profil de delta, base R, delta estime force a 0,45 / 0,50 / 0,55 : ligne hors de la legende et du libelle, aux trois tailles (#162)",
         all(vapply(c(0.45, 0.50, 0.55), function(d0)
           all(vapply(tailles162, function(d) delta_hors_cadres162(pd_j3f(d0), d[1], d[2]), TRUE)), TRUE)))
# C3 : libelle du repere en gris fonce, contraste d'au moins 4,5:1 sur le
# fond (WCAG 2.1, critere 1.4.3) ; la ligne garde le gris de reference.
contraste162 <- function(a, b) {
  lum <- function(h) {
    v <- grDevices::col2rgb(h)[, 1] / 255
    v <- ifelse(v <= 0.03928, v / 12.92, ((v + 0.055) / 1.055)^2.4)
    sum(c(0.2126, 0.7152, 0.0722) * v)
  }
  l <- sort(c(lum(a), lum(b)), decreasing = TRUE)
  (l[1] + 0.05) / (l[2] + 0.05)
}
verifier(sprintf("Libelle du repere asymptotique (base R) en COUL$ref_texte, contraste %s:1 sur le fond >= 4,5:1 (gris de reference %s:1) (#162)",
                 format(round(contraste162(COUL$ref_texte, COUL$fond), 2), decimal.mark = ","),
                 format(round(contraste162(COUL$ref, COUL$fond), 2), decimal.mark = ",")),
         identical(lib162[[1]]$col, COUL$ref_texte) &&
           contraste162(COUL$ref_texte, COUL$fond) >= 4.5)
verifier("Libelle court du repere asymptotique : debut et fin cites par la documentation, libelle long au survol (#162)",
         startsWith(LIB90$asympt_court, "repère asymptotique") &&
           endsWith(LIB90$asympt_court, "aide de lecture") &&
           startsWith(LIB90$asympt, "repère asymptotique") &&
           endsWith(LIB90$asympt, "aide de lecture"))
rq162 <- releve_base162(function() plot_qqnorm(p80), largeur = 1000 / 72, hauteur = 420 / 72)
verifier("QQ-plot base R, qq_enveloppe forge a 0,80 : legende des bandes a 80 % (#162)",
         length(rq162$leg) == 1L &&
           identical(rq162$leg[[1]]$texte, "bande ponctuelle 80 % (point par point)"))
if (requireNamespace("plotly", quietly = TRUE)) {
  # Libelle du repere : cale sur le bord du cote libre, s'etendant vers
  # l'interieur (xanchor du cote du bord), fond opaque, dernier des
  # annotations ; annotation de quantile du meme cote de l'autre cote de la ligne.
  plotly_lib162 <- function(pd) {
    b <- plotly::plotly_build(plot_profil_delta(pd))
    an <- b$x$layout$annotations
    est_lib <- vapply(an, function(a) identical(gsub("<br>", " ", a$text, fixed = TRUE),
                                                LIB90$asympt_court), TRUE)
    survol <- unlist(lapply(b$x$data, function(t) t$text))
    if (sum(est_lib) != 1L || !est_lib[length(an)] || !(LIB90$asympt %in% survol)) return(NA_character_)
    a <- an[[length(an)]]
    cote <- if (identical(a$x, 0) && identical(a$xanchor, "left") && a$xshift > 0) "gauche"
            else if (identical(a$x, 1) && identical(a$xanchor, "right") && a$xshift < 0) "droite"
            else "?"
    # Annotations des quantiles sur deux lignes (<br>, #392) : relues avec une espace.
    q <- Filter(function(x) identical(gsub("<br>", " ", x$text, fixed = TRUE),
                                      LIB90$quantile_court[if (cote == "droite") 2 else 1]), an)
    ok <- identical(a$xref, "x") && identical(a$bgcolor, COUL$fond) &&
      identical(a$font$color, COUL$ref_texte) && length(q) == 1L &&
      !identical(q[[1]]$yanchor, a$yanchor)
    if (ok) cote else NA_character_
  }
  verifier("Profil de delta, plotly : libelle du repere du cote libre (J1 au bord et J2 : gauche ; delta estime 0,45 : droite), fond opaque, annotation de quantile du meme cote de l'autre cote de la ligne, libelle long au survol (#162)",
           identical(plotly_lib162(pd162), "gauche") && identical(plotly_lib162(pd_j2), "gauche") &&
             identical(plotly_lib162(pd_j3f(0.45)), "droite"))
  verifier("QQ-plot plotly, qq_enveloppe forge a 0,80 : annotation et titre a 80 % (#162)",
           {
             b <- plotly::plotly_build(plot_qqnorm(p80))
             txt <- vapply(b$x$layout$annotations, `[[`, "", "text")
             ti <- b$x$layout$title; ti <- if (is.list(ti)) ti$text else ti
             identical(txt, "bande ponctuelle 80 % (point par point)") &&
               startsWith(ti, "QQ-plot normal (H3) — enveloppe de simulation 80 %<br>")
           })
} else {
  cat("  [saute] plotly absent : annotations plotly du profil de delta et du QQ-plot non exercees (#162).\n")
}

## --- Issue #195 : annotation de quantile du bord oppose au cote libre (plotly) -------
# Logique de placement lue sur .lr_annotations_quantile(), qui construit les
# annotations des quantiles sans plotly : elle tourne donc sans plotly. Bord oppose =
# l'autre que .lr_cote_libre(), du cote de delta estime. Pas traversee par le
# repere asymptotique : la bande verticale du texte (yanchor, yshift) est du
# cote de la marque oppose a la ligne. Pas traversee par la ligne en delta
# estime : fond opaque (le texte la masque). Cas de l'issue : J2 (delta estime
# 0,594, annotation de delta = 1) et J3 force a 0,45 (annotation de delta = 0).
ann195 <- function(pd) {
  libre <- if (.lr_cote_libre(pd) == "gauche") 1L else 2L
  list(libre = libre, s = pd$lr_delta$repere_asymptotique, q = unname(pd$lr_delta$quantile_bootstrap),
       ann = .lr_annotations_quantile(unname(pd$lr_delta$quantile_bootstrap), pd$lr_delta$repere_asymptotique, libre,
                                 LIB90$quantile_court))
}
# Annotation de l'indice k (1 : delta = 0, 2 : delta = 1), NULL si absente.
ann_k195 <- function(a, k) {
  r <- Filter(function(x) identical(x$text, LIB90$quantile_court[k]), a$ann)
  if (length(r) == 1L) r[[1]] else NULL
}
# Bande verticale hors du repere : au-dessus (bottom, decalage > 0) si la
# marque est sur la ligne ou au-dessus, au-dessous (top, decalage < 0) sinon.
hors_repere195 <- function(x, q, s)
  if (q >= s) identical(x$yanchor, "bottom") && x$yshift > 0 else identical(x$yanchor, "top") && x$yshift < 0
oppose_ok195 <- function(pd) {
  a <- ann195(pd); k <- 3L - a$libre; x <- ann_k195(a, k)
  !is.null(x) && identical(x$x, c(0, 1)[k]) && identical(x$y, a$q[k]) &&
    identical(x$xanchor, c("left", "right")[k]) && identical(x$bgcolor, COUL$fond) &&
    hors_repere195(x, a$q[k], a$s)
}
a_j2 <- ann195(pd_j2); a_j3 <- ann195(pd_j3f(0.45))
verifier(sprintf("Profil de delta, plotly : annotation de quantile du bord oppose, cas de l'issue (J2 delta estime %s, annotation de delta = 1 au-dessus de sa marque, sur le repere ; J3 force a 0,45, annotation de delta = 0 sous sa marque, sous le repere) : hors du repere asymptotique, fond opaque (#195)",
                 format(round(pd_j2$delta_estime, 3), decimal.mark = ",")),
         a_j2$libre == 1L && a_j2$q[2] >= a_j2$s && oppose_ok195(pd_j2) &&
           identical(ann_k195(a_j2, 2)$yanchor, "bottom") &&
           a_j3$libre == 2L && a_j3$q[1] < a_j3$s && oppose_ok195(pd_j3f(0.45)) &&
           identical(ann_k195(a_j3, 1)$yanchor, "top"))
verifier("Profil de delta, plotly : annotation de quantile du bord oppose hors du repere et a fond opaque, delta estime proche de chaque bord et autour de 0,5 (0 ; 0,02 ; 0,45 ; 0,50 ; 0,55 ; 0,98 ; 1 ; NA) (#195)",
         all(vapply(c(0, 0.02, 0.45, 0.50, 0.55, 0.98, 1, NA), function(d0) oppose_ok195(pd_j3f(d0)), TRUE)))
# Toutes les positions de marque par rapport au repere, de chaque cote libre :
# les deux annotations sont hors du repere ; seule celle du bord oppose a un
# fond (celle du cote libre garde son rendu de #162) ; seuil non fini : les
# deux au-dessus de leur marque, comme avant ; quantile non fini : pas
# d'annotation ; textes inchanges.
verifier("Placement des annotations des quantiles (.lr_annotations_quantile()) : hors du repere asymptotique pour toute position des marques, fond opaque au seul bord oppose, seuil non fini ou quantile NA traites, textes LIB90$quantile_court (niveau 0,90 du moteur) inchanges (#195)",
         all(vapply(list(c(1, 3), c(3, 1), c(1, 1), c(3, 3), c(2, 2)), function(q)
           all(vapply(1:2, function(libre) {
             an <- .lr_annotations_quantile(q, 2, libre, LIB90$quantile_court)
             length(an) == 2L &&
               all(vapply(1:2, function(k) hors_repere195(an[[k]], q[k], 2) &&
                            identical(an[[k]]$text, LIB90$quantile_court[k]) &&
                            identical(an[[k]]$bgcolor, if (k == libre) NULL else COUL$fond), TRUE))
           }, TRUE)), TRUE)) &&
           all(vapply(.lr_annotations_quantile(c(1, 3), NA_real_, 1L, LIB90$quantile_court), function(x) identical(x$yanchor, "bottom"), TRUE)) &&
           length(.lr_annotations_quantile(c(NA, 3), 2, 1L, LIB90$quantile_court)) == 1L &&
           identical(.lr_annotations_quantile(c(NA, 3), 2, 1L, LIB90$quantile_court)[[1]]$text, LIB90$quantile_court[2]) &&
           identical(LIB90$quantile_court, c("q90 % du LR simulé sous δ = 0", "q90 % du LR simulé sous δ = 1")))
if (requireNamespace("plotly", quietly = TRUE)) {
  # Objet plotly_build() : les annotations des quantiles sont celles de
  # .lr_annotations_quantile(), le libelle du repere en dernier.
  verifier("Profil de delta, plotly_build() : annotations des quantiles = .lr_annotations_quantile() (J2, J3 force a 0,45 et 0,98), libelle du repere en dernier (#195)",
           all(vapply(list(pd_j2, pd_j3f(0.45), pd_j3f(0.98)), function(pd) {
             an <- plotly::plotly_build(plot_profil_delta(pd))$x$layout$annotations
             attendu <- ann195(pd)$ann
             n <- length(attendu)
             length(an) == n + 1L &&
               # Textes des quantiles sur deux lignes (<br> a la place de l'espace
               # avant « sous », #392) ; tous les autres champs a l'identique.
               all(vapply(seq_len(n), function(i) all(vapply(names(attendu[[i]]), function(nm)
                 isTRUE(all.equal(an[[i]][[nm]], attendu[[i]][[nm]])) ||
                   (nm == "text" && identical(an[[i]]$text, sub(" sous ", "<br>sous ", attendu[[i]]$text, fixed = TRUE))),
                 TRUE)), TRUE)) &&
               identical(gsub("<br>", " ", an[[n + 1L]]$text, fixed = TRUE), LIB90$asympt_court)
           }, TRUE)))
} else {
  cat("  [saute] plotly absent : annotations des quantiles de l'objet plotly_build() non exercees (#195).\n")
}

## --- Issue #481 : barre d'outils plotly sur les titres, profil de delta etroit ---
# La barre d'outils (2 a 22 px du haut, a droite) recouvrait les titres : titre
# ancre en haut du conteneur et decale par title.pad.t, marge haute augmentee
# d'autant. Annotation de quantile du bord de delta estime : de l'autre cote de
# sa marque quand la courbe du profil s'y trouve et pas de l'autre ; libelle du
# repere sur deux, trois ou quatre lignes selon la place. Les positions
# (aucun chevauchement avec la barre, annotations dans la figure) sont mesurees
# sous Chromium par la session qui a corrige, pas par cette batterie.
verifier(".titre_plotly() / .marge_haute() : titre ancre en haut du conteneur, pad.t = .BARRE_PLOTLY_PX + 3 sur une ligne et + 13 sur plusieurs (mesure sous plotly.js 2.25.2), police et couleur conservees ; marge haute augmentee de .BARRE_PLOTLY_PX - 10 (#481)",
         {
           t1 <- .titre_plotly("Titre"); t2 <- .titre_plotly("Titre<br><sup>sous</sup>", taille = 12, couleur = "#123456")
           identical(t1$yref, "container") && identical(t1$yanchor, "top") && identical(t1$y, 1) &&
             identical(t1$pad$t, .BARRE_PLOTLY_PX + 3) && identical(t2$pad$t, .BARRE_PLOTLY_PX + 13) &&
             identical(t1$font, list(size = 14, color = COUL$pt)) &&
             identical(t2$font, list(size = 12, color = "#123456")) &&
             identical(.marge_haute(45), 45 + .BARRE_PLOTLY_PX - 10)
         })
co481 <- data.frame(delta = c(0, 0.5, 1), objectif = c(-22.5, -22.8, -23.0))
et481 <- c(-23.3, -20.9)
verifier("Annotations des quantiles avec la courbe du profil : delta = 1 (courbe sous la marque) passe au-dessus de sa marque, delta = 0 (courbe des deux cotes) garde son cote ; repere asymptotique dans la bande de l'autre cote : cote d'origine ; sans courbe ni etendue : placement de #162 et #195 inchange (#481)",
         {
           q <- c(-22.6, -22.65)
           sans <- .lr_annotations_quantile(q, -21.4, 1L, LIB90$quantile_court)
           avec <- .lr_annotations_quantile(q, -21.4, 1L, LIB90$quantile_court, courbe = co481, etendue = et481)
           rep_ <- .lr_annotations_quantile(q, -22.0, 1L, LIB90$quantile_court, courbe = co481, etendue = et481)
           identical(vapply(sans, `[[`, "", "yanchor"), c("top", "top")) &&
             identical(vapply(avec, `[[`, "", "yanchor"), c("top", "bottom")) &&
             identical(vapply(avec, `[[`, 0, "yshift"), c(-8, 8)) &&
             identical(vapply(rep_, `[[`, "", "yanchor"), c("top", "top")) &&
             identical(.lr_annotations_quantile(q, -21.4, 1L, LIB90$quantile_court, courbe = co481),
                       sans)
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("Profil de delta, plotly, J1 (delta estime 1) : annotation de delta = 1 au-dessus de sa marque (courbe visible jusqu'au bord), libelle du repere sur deux lignes ; J2 : libelle sur quatre lignes (annotation de delta = 1 a sa hauteur) ; titre sur deux lignes (#481)",
           {
             an1 <- plotly::plotly_build(plot_profil_delta(pd162))$x$layout
             an2 <- plotly::plotly_build(plot_profil_delta(pd_j2))$x$layout
             k2 <- Filter(function(a) identical(gsub("<br>", " ", a$text, fixed = TRUE), LIB90$quantile_court[2]), an1$annotations)
             nbr <- function(l) lengths(regmatches(l$annotations[[length(l$annotations)]]$text,
                                                   gregexpr("<br>", l$annotations[[length(l$annotations)]]$text, fixed = TRUE)))
             length(k2) == 1L && identical(k2[[1]]$yanchor, "bottom") &&
               nbr(an1) == 1L && nbr(an2) == 3L &&
               grepl("^Profil de vraisemblance en delta<br><sup>\\(estime = ", an1$title$text) &&
               identical(an1$margin$t, .marge_haute(60))
           })
  verifier("Figures plotly de l'application : tout titre est ancre en haut du conteneur sous la barre d'outils (title.yref conteneur, pad.t >= .BARRE_PLOTLY_PX), marge haute au moins .marge_haute(45) (#481)",
           {
             fig <- unlist(lapply(.graphiques_rapport(res_ln), function(b) lapply(b$g, function(g) g$f())), recursive = FALSE)
             ok <- vapply(fig, function(p) {
               if (!inherits(p, "htmlwidget")) return(NA)
               l <- plotly::plotly_build(p)$x$layout
               if (is.null(l$title)) return(NA)
               identical(l$title$yref, "container") && identical(l$title$yanchor, "top") &&
                 l$title$pad$t >= .BARRE_PLOTLY_PX && l$margin$t >= .marge_haute(45)
             }, NA)
             length(fig) >= 8L && sum(!is.na(ok)) >= 7L && all(ok[!is.na(ok)])
           })
} else {
  cat("  [saute] plotly absent : titres et annotations plotly de #481 non exerces.\n")
}

## --- Issue #190 : niveau des reperes du profil de delta lu dans le moteur ---
# Le niveau est porte par plots_data$lr_delta$niveau
# (LR_DELTA_NIVEAU_REPERES) ; les cinq libelles (repere asymptotique long et
# court, marques longues et courtes, legende base R) en sont construits par
# .lr_libelles(). Niveau force a 0,95 : 95 % partout, aucun 90 % ; niveau
# absent : libelles sans niveau, reperes traces.
verifier("Profil de delta : niveau des reperes porte par le moteur (LR_DELTA_NIVEAU_REPERES = 0,90), libelles a 0,90 identiques aux textes anterieurs a #190",
         identical(pd162$lr_delta$niveau, LR_DELTA_NIVEAU_REPERES) && LR_DELTA_NIVEAU_REPERES == 0.90 &&
           identical(LIB90, list(
             asympt = "repère asymptotique ½χ²(0) + ½χ²(1) à 90 % (Self & Liang 1987), aide de lecture",
             asympt_court = "repère asymptotique ½χ²(0) + ½χ²(1) à 90 %, aide de lecture",
             quantile = c("quantile 90 % du LR simulé sous δ = 0", "quantile 90 % du LR simulé sous δ = 1"),
             quantile_court = c("q90 % du LR simulé sous δ = 0", "q90 % du LR simulé sous δ = 1"),
             legende = "quantile 90 % du LR simulé sous δ = 0 / δ = 1")))
pd190 <- pd162; pd190$lr_delta$niveau <- 0.95
LIB95 <- .lr_libelles(0.95)
a_90_190 <- function(x) any(grepl("90 %|90%", x))
verifier("Profil de delta, libelles a niveau force 0,95 : les cinq portent 95 %, aucun 90 % (#190)",
         all(vapply(LIB95, function(x) all(grepl("95 %", x, fixed = TRUE)), TRUE)) &&
           !a_90_190(unlist(LIB95)) &&
           identical(LIB95$quantile_court, c("q95 % du LR simulé sous δ = 0", "q95 % du LR simulé sous δ = 1")))
verifier("Profil de delta, niveau absent ou non fini (objet anterieur a #190) : libelles sans niveau, sans 90 % suppose (#190)",
         identical(.lr_libelles(NULL), .lr_libelles(NA_real_)) &&
           !any(grepl("%", unlist(.lr_libelles(NULL)), fixed = TRUE)) &&
           identical(.lr_libelles(NULL)$asympt_court, "repère asymptotique ½χ²(0) + ½χ²(1), aide de lecture"))
rb190 <- releve_base162(function() plot_profil_delta(pd190))
txt_base190 <- c(unlist(lapply(rb190$leg, `[[`, "texte")),
                 gsub("\n", " ", unlist(lapply(rb190$txt, `[[`, "labels")), fixed = TRUE))
verifier("Profil de delta, base R, niveau force a 0,95 : legende et libelle du repere a 95 %, aucun 90 % trace (#190)",
         identical(unlist(lapply(rb190$leg, `[[`, "texte")), LIB95$legende) &&
           LIB95$asympt_court %in% txt_base190 && !a_90_190(txt_base190))
pd190na <- pd162; pd190na$lr_delta$niveau <- NULL
rb190na <- releve_base162(function() plot_profil_delta(pd190na))
verifier("Profil de delta, base R, niveau absent : legende et libelle sans niveau, reperes traces (#190)",
         identical(unlist(lapply(rb190na$leg, `[[`, "texte")), .lr_libelles(NULL)$legende) &&
           .lr_libelles(NULL)$asympt_court %in%
             gsub("\n", " ", unlist(lapply(rb190na$txt, `[[`, "labels")), fixed = TRUE))
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("Profil de delta, plotly, niveau force a 0,95 : survols et annotations a 95 %, aucun 90 % (#190)",
           {
             b <- plotly::plotly_build(plot_profil_delta(pd190))
             an <- vapply(b$x$layout$annotations, function(a) gsub("<br>", " ", a$text, fixed = TRUE), "")
             survol <- unlist(lapply(b$x$data, function(t) t$text))
             all(LIB95$quantile_court %in% an) && LIB95$asympt_court %in% an &&
               LIB95$asympt %in% survol && all(LIB95$quantile %in% survol) &&
               !a_90_190(c(an, survol))
           })
} else {
  cat("  [saute] plotly absent : libelles plotly du profil de delta a 0,95 non exerces (#190).\n")
}
verifier("display_helpers.R : aucun « 90 % » ni « 90% » litteral dans le code des reperes du profil de delta (#190)",
         {
           src <- readLines(file.path(.racine, "R", "display_helpers.R"), encoding = "UTF-8")
           deb <- grep("^\\.lr_libelles <- function", src)
           fin <- grep("^plot_surface_objectif <- function", src)
           code <- sub("#.*$", "", src[deb:(fin - 1L)])
           length(deb) == 1L && length(fin) == 1L && !a_90_190(code)
         })
# Etendue verticale du profil de delta (.lr_hauteurs(), #190) : courbe et
# reperes, marge basse de 15 % et haute de 30 % de leur etendue quand les
# reperes sont presents, etendue de la courbe seule sinon. Marque forcee au
# bas (quantile du LR simule nul, marque a obj_min) : au moins
# 0,15 / 1,45 (10,3 %) de l'etendue sous elle, place de son annotation plotly
# sous la marque. Les deux traces lisent ces bornes : ylim du trace base R
# (par("usr") les contient), ligne en delta estime du trace plotly.
etendue190 <- function(pd) {
  L <- pd$lr_delta
  range(c(pd$profil_delta$objectif, L$repere_asymptotique, L$quantile_bootstrap), na.rm = TRUE)
}
yl190 <- .lr_hauteurs(pd162, pd162$profil_delta$objectif)
r190 <- etendue190(pd162)
pd190bas <- pd162; pd190bas$lr_delta$quantile_bootstrap[["delta1"]] <- pd162$lr_delta$obj_min
yl190bas <- .lr_hauteurs(pd190bas, pd190bas$profil_delta$objectif)
pd190sans <- pd162; pd190sans$lr_delta <- NULL
verifier("Profil de delta, .lr_hauteurs() : marges basse de 15 % et haute de 30 % avec reperes, etendue de la courbe seule sans reperes, marque au bas a au moins 10,3 % du bas du cadre, bornes lues par le trace base R (#190)",
         isTRUE(all.equal(yl190, c(r190[1] - 0.15 * diff(r190), r190[2] + 0.30 * diff(r190)))) &&
           isTRUE(all.equal(.lr_hauteurs(pd190sans, pd162$profil_delta$objectif),
                            range(pd162$profil_delta$objectif, na.rm = TRUE))) &&
           (min(pd190bas$lr_delta$quantile_bootstrap) - yl190bas[1]) / diff(yl190bas) >= 0.15 / 1.45 - 1e-12 &&
           rb162$usr[3] <= yl190[1] && rb162$usr[4] >= yl190[2])
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("Profil de delta, plotly : ligne en delta estime tracee de .lr_hauteurs()[1] a .lr_hauteurs()[2], marge basse comprise (#190)",
           {
             b <- plotly::plotly_build(plot_profil_delta(pd162))
             v <- Filter(function(t) identical(as.numeric(t$x), rep(pd162$delta_estime, 2)), b$x$data)
             length(v) == 1L && isTRUE(all.equal(as.numeric(v[[1]]$y), yl190))
           })
} else {
  cat("  [saute] plotly absent : ligne en delta estime du trace plotly non exercee (#190).\n")
}

## --- Vue Detail et annexe des tests exclus (issue #178) -----------------------
# Inverse de .echap_html() (trois entites), pour relire le texte d'une cellule.
desechap <- function(x) gsub("&amp;", "&", gsub("&gt;", ">", gsub("&lt;", "<", x, fixed = TRUE),
                                                   fixed = TRUE), fixed = TRUE)
# Texte rendu par une cellule de .commentaire_replie() : debut (summary) et
# suite (corps du details), rejoints par l'espace de coupure ; tiret : NA.
# Phrase de #244 sortie du repli (pied) : retiree, puis rejointe au texte
# relu selon la regle de jonction d'add() (" " apres un point final, " ; "
# sinon). Phrase seule dans la cellule : SPAN244 sans <br> (remarque
# d'app-review sur #244).
SPAN244 <- paste0("<span style='color:#B9770E;font-weight:600;font-size:11px'>",
                  .echap_html(PHRASE_VERDICT_SENSIBLE_MC), "</span>")
PIED244 <- paste0("<br>", SPAN244)
# Parametres de la regle de repli, lus dans la signature (aucune borne ecrite
# en dur dans les tests : seuil 400 et suite_min 100 aujourd'hui ; la marge de
# #472 est retiree par #517 : la coupe tombe a une fin de phrase, sans borne
# superieure).
FM_REPLI <- formals(.commentaire_replie)
SEUIL_R <- eval(FM_REPLI$seuil); SUITE_R <- eval(FM_REPLI$suite_min)
# Cellule replie : <details><summary>debut</summary>suite</details><br>derniere.
# Les trois parties sont separees dans le texte d'origine par l'espace qui suit
# chaque fin de phrase, remplace par la frontiere du HTML : texte relu =
# debut + " " + suite + " " + derniere phrase.
RE_REPLI <- "^<details class='com'><summary>(.*)</summary>(.*)</details><br>(.*)$"
# Cellule replie sans derniere phrase reservee (H0 et H1, garder_derniere = FALSE) :
# <details><summary>debut</summary>suite</details>, texte relu = debut + " " + suite.
RE_REPLI_SD <- "^<details class='com'><summary>(.*)</summary>(.*)</details>$"
# Renvoi de #215 : suffixe du moteur sorti du repli, en texte simple echappe,
# sur sa propre ligne (<br> devant lui sauf s'il est seul dans la cellule),
# avant la phrase de #244 ; relu avec la meme jonction que celle du moteur.
RENVOIS_215 <- c(USP_TXT_RENVOI_CST, USP_TXT_RENVOI_SV)
joindre_relu <- function(b, suf) paste0(b, if (grepl("\\.$", b)) " " else " ; ", suf)
relire_com <- function(cel, garder_derniere = TRUE) {
  vapply(seq_along(cel), function(i) {
    x <- cel[i]
    if (identical(x, "\u2013")) return(NA_character_)
    if (identical(x, SPAN244)) return(PHRASE_VERDICT_SENSIBLE_MC)
    if (endsWith(x, PIED244)) {
      b <- relire_com(substr(x, 1L, nchar(x) - nchar(PIED244)), garder_derniere)
      return(joindre_relu(b, PHRASE_VERDICT_SENSIBLE_MC))
    }
    for (rv in RENVOIS_215) {
      if (identical(x, .echap_html(rv))) return(rv)
      pied <- paste0("<br>", .echap_html(rv))
      if (endsWith(x, pied))
        return(joindre_relu(relire_com(substr(x, 1L, nchar(x) - nchar(pied)), garder_derniere), rv))
    }
    if (!nzchar(x)) return("")
    if (!garder_derniere) {
      m <- regmatches(x, regexec(RE_REPLI_SD, x))[[1]]
      if (!length(m)) return(desechap(x))
      return(paste(desechap(m[2]), desechap(m[3])))
    }
    m <- regmatches(x, regexec(RE_REPLI, x))[[1]]
    if (!length(m)) return(desechap(x))
    paste(desechap(m[2]), desechap(m[3]), desechap(m[4]))
  }, character(1))
}

for (cas in list(list(nom = "lognormale", tb = tb), list(nom = "MW", tb = tbm))) {
  t1 <- cas$tb
  com1 <- t1$commentaire; com1[!is.na(com1) & !nzchar(trimws(com1))] <- NA_character_
  dr <- table_detail_groupe(t1, replier = TRUE); dp <- table_detail_groupe(t1)
  cel <- dr[["Motif / commentaire"]]
  # Longueur comptee sans la phrase de #244 ni sa jonction, sortie du repli.
  sans244 <- ifelse(!is.na(com1) & endsWith(com1, PHRASE_VERDICT_SENSIBLE_MC),
                    sub("[ ;]+$", "", substr(com1, 1L, nchar(com1) - nchar(PHRASE_VERDICT_SENSIBLE_MC))),
                    com1)
  long <- !is.na(com1) & nchar(sans244) > SEUIL_R
  # Regle de repli de #517 (seuil et suite_min lus dans la signature de
  # .commentaire_replie()) : un commentaire replie est plus long que le seuil ;
  # son resume (debut du <summary>) fait au moins seuil caracteres et se termine
  # a une fin de phrase (". " + majuscule, "; ") ; sa suite masquee fait au
  # moins suite_min caracteres ; sa derniere phrase suit le </details>.
  repli <- startsWith(cel, "<details class='com'><summary>")
  rep_m <- regmatches(cel[repli], regexec("<summary>(.*?)</summary>(.*?)</details><br>(.*)$", cel[repli], perl = TRUE))
  resume <- vapply(rep_m, function(m) desechap(m[2]), "")
  suite_m <- vapply(rep_m, function(m) nchar(desechap(m[3])), 1L)
  verifier(sprintf("Vue Detail (%s) : commentaire replie (<details>) selon la regle de #517, court en clair, aucun texte retire (#178, #517)", cas$nom),
           # Au seuil de 400 (#514), la plupart des commentaires des references
           # sont sous le seuil ou sans phrase masquable ; aucun repli n'est exige.
           all(long[repli]) &&
           all(suite_m >= SUITE_R) &&
           !any(grepl("<details", cel[!long], fixed = TRUE)) &&
           identical(relire_com(cel), unname(com1)) &&
           all(nchar(resume) >= SEUIL_R) && all(grepl("[.;]$", resume)))
  verifier(sprintf("Vue Detail (%s) : replier = FALSE (rapport fige) rend le texte entier, sans <details> (#178)", cas$nom),
           identical(dp[["Motif / commentaire"]], unname(.txt(com1))) &&
           identical(dp[!names(dp) %in% c("Motif / commentaire", "H0", "H1")],
                     dr[!names(dr) %in% c("Motif / commentaire", "H0", "H1")]) &&
           identical(dp$H0, unname(.txt(t1$H0))) && identical(dp$H1, unname(.txt(t1$H1))))
  verifier(sprintf("Vue Detail (%s) : colonne Fonction = champ fonction de chaque ligne, en <code> (#178, #111)", cas$nom),
           identical(names(dr)[ncol(dr)], "Fonction") && !anyNA(t1$fonction) &&
           identical(dr$Fonction, paste0("<code>", t1$fonction, "</code>")))
}
# Phrases synthetiques de n caracteres, terminees par un point (premiere lettre
# majuscule : la fin de phrase exige ". " + majuscule).
phr <- function(n, deb = "Phrase") paste0(deb, " ", strrep("a", n - nchar(deb) - 2L), ".")
coupe_cel <- function(x) regmatches(x, regexec(RE_REPLI, x))[[1]]
# Regle de repli de #517 : resume = premieres phrases jusqu'a la premiere fin de
# phrase a au moins `seuil` caracteres, suite masquee = phrases jusqu'a l'avant-
# derniere, derniere phrase hors du <details> ; texte entier si cette suite
# n'existe pas ou fait moins de suite_min caracteres.
verifier(".commentaire_replie() : resume jusqu'a la premiere fin de phrase a seuil caracteres ou plus, suite masquee, derniere phrase visible hors du <details>, aucun texte retire (#517)",
         local({
           h <- SEUIL_R %/% 2L
           p1 <- phr(h, "Un"); p2 <- phr(h, "Deux"); p3 <- phr(SUITE_R + 50L, "Trois"); p4 <- phr(SUITE_R, "Quatre")
           x <- paste(p1, p2, p3, p4)
           # Premiere phrase seule au-dela du seuil et de toute fenetre : resume entier, coupe a sa fin.
           q1 <- phr(SEUIL_R + 300L, "Un")
           y <- paste(q1, p3, p4)
           cr <- .commentaire_replie(c(x, y))
           m1 <- coupe_cel(cr[1]); m2 <- coupe_cel(cr[2])
           nchar(p1) + nchar(p2) + 1L >= SEUIL_R && nchar(p1) < SEUIL_R &&
             # x : p1 seule fait moins que le seuil, p1 + p2 le depasse -> resume p1 p2.
             identical(m1[2:4], c(paste(p1, p2), p3, p4)) &&
             # y : resume = la premiere phrase, de plus de seuil + marge de 150 d'avant #517, coupee a sa fin.
             identical(m2[2:4], c(q1, p3, p4)) &&
             identical(relire_com(cr), c(x, y))
         }))
verifier(".commentaire_replie() : texte entier sans suite masquable : moins de trois phrases, resume atteignant la derniere phrase, aucune fin de phrase a seuil caracteres ou plus, aucune fin de phrase (#517)",
         local({
           h <- SEUIL_R %/% 2L
           deux <- paste(phr(SEUIL_R + 100L, "Un"), phr(SEUIL_R + 100L, "Deux"))          # deux phrases
           atteint <- paste(phr(h, "Un"), phr(h, "Deux"), phr(SEUIL_R, "Trois"))            # fin de "Deux" >= seuil = avant-derniere
           courtes <- paste(phr(100L, "Un"), phr(100L, "Deux"), phr(100L, "Trois"), phr(SEUIL_R + 200L, "Quatre"))  # fins avant le seuil
           sans_fin <- strrep("x", SEUIL_R + 300L)
           mots <- paste(rep("mot", SEUIL_R), collapse = " ")
           minus <- paste(c(rep("mot", 40), "fin. suite", rep("mot", 100)), collapse = " ")  # point + minuscule
           x <- c(deux, atteint, courtes, sans_fin, mots, minus)
           all(nchar(x) > SEUIL_R) &&
             identical(.commentaire_replie(x), .echap_html(x))
         }))
verifier(".commentaire_replie() : suite masquee de moins de suite_min caracteres -> texte entier, suite_min -> replie, parametre suite_min (#517)",
         local({
           h <- SEUIL_R %/% 2L
           # Suite masquee = la phrase du milieu, de SUITE_R - 1 puis SUITE_R caracteres.
           x99 <- paste(phr(h, "Un"), phr(h, "Deux"), phr(SUITE_R - 1L, "Trois"), phr(60L, "Quatre"))
           x100 <- paste(phr(h, "Un"), phr(h, "Deux"), phr(SUITE_R, "Trois"), phr(60L, "Quatre"))
           cr <- .commentaire_replie(c(x99, x100))
           m <- coupe_cel(cr[2])
           identical(cr[1], x99) && nchar(m[3]) == SUITE_R &&
             identical(relire_com(cr[2]), x100) &&
             # Parametre : suite_min = 0 restitue le repli, suite_min + 1 l'ecarte.
             startsWith(.commentaire_replie(x99, suite_min = 0L), "<details class='com'>") &&
             identical(.commentaire_replie(x100, suite_min = SUITE_R + 1L), x100)
         }))
verifier(".commentaire_replie() : \";\" suivi d'une espace est une fin de phrase, derniere phrase sans point final visible, signe final isole sans phrase vide, echappement par partie (#517)",
         local({
           h <- SEUIL_R %/% 2L
           pv1 <- paste0("A < b ", strrep("g", SEUIL_R + 10L), " ;")          # resume a "; " : fin de phrase
           x <- paste(pv1, paste0("Suite & ", strrep("h", 3L * SUITE_R), " ;"), "Fin > fin")
           # Texte terminant par un ";" suivi d'un espace : pas de phrase vide apres le dernier signe.
           y <- paste(phr(h, "Un"), phr(h, "Deux"), phr(SUITE_R + 20L, "Trois"), "Fin ; ")
           cr <- .commentaire_replie(c(x, y))
           m <- coupe_cel(cr[1])
           identical(m[2:4], c(.echap_html(pv1), .echap_html(paste0("Suite & ", strrep("h", 3L * SUITE_R), " ;")), "Fin &gt; fin")) &&
             grepl("a &lt; b|A &lt; b", m[2]) &&
             identical(relire_com(cr), c(x, y)) &&
             !endsWith(cr[2], "<br>") && identical(coupe_cel(cr[2])[4], "Fin ; ")
         }))
# Detail Kruskal a un residu par annee (#449, 309 caracteres, texte d'avant
# #514) : sous le seuil de 400 depuis #514 -> affiche entier.
verifier(".commentaire_replie() : detail Kruskal a un residu par annee (309 caracteres) affiche entier (#472, #514)",
         local({
           k <- paste0("loi simulee de dispersion nulle : aucune p-value retenue. ",
                       "Un residu de Mack par annee de survenance : H = N - 1 par construction ",
                       "(groupes de taille 1), quelle que soit la donnee ; ",
                       "H ne mesure rien ici : la ligne ne teste ni l'homogeneite des residus ",
                       "entre annees de survenance, ni l'independance de D(2)(h)(i)")
           nchar(k) == 309L && nchar(k) <= SEUIL_R &&
             identical(.commentaire_replie(k), .echap_html(k))
         }))
# H0 et H1 de la vue Detail (#450) : meme repli, seulement avec replier = TRUE ;
# le rapport fige garde H0 et H1 entiers. H1 de l'adequation de l'exposant de
# variance de M2 : 1 216 caracteres dans reserve2, cinq phrases.
verifier("Vue Detail : H1 (et H0) replies avec replier = TRUE selon la regle de #517 sans derniere phrase reservee (suite masquee jusqu'a la fin du texte), entiers dans le rapport fige (#450, m1)",
         local({
           i <- which.max(nchar(tbm$H1))
           dd_r <- table_detail_groupe(tbm[i, , drop = FALSE], replier = TRUE)
           dd_p <- table_detail_groupe(tbm[i, , drop = FALSE])
           m <- regmatches(dd_r$H1, regexec(RE_REPLI_SD, dd_r$H1))[[1]]
           f <- .fins_de_phrase(tbm$H1[i])
           nchar(tbm$H1[i]) > 2L * SEUIL_R &&
             length(m) == 3L && endsWith(dd_r$H1, "</details>") &&
             # Resume : jusqu'a la premiere fin de phrase a SEUIL_R caracteres ou plus ;
             # suite masquee : tout le reste du texte (derniere phrase comprise).
             identical(desechap(m[2]), substr(tbm$H1[i], 1L, f[f >= SEUIL_R][1L])) &&
             identical(desechap(m[3]), substr(tbm$H1[i], f[f >= SEUIL_R][1L] + 2L, nchar(tbm$H1[i]))) &&
             nchar(desechap(m[2])) < nchar(tbm$H1[i]) / 2 &&
             identical(relire_com(dd_r$H1, garder_derniere = FALSE), unname(tbm$H1[i])) &&
             identical(dd_p$H1, .txt(tbm$H1[i])) && !grepl("<details", dd_p$H1, fixed = TRUE) &&
             identical(table_detail_groupe(tbm, replier = TRUE)$H0, .commentaire_replie(tbm$H0, garder_derniere = FALSE)) &&
             identical(table_detail_groupe(tbm)$H0, .txt(tbm$H0)) &&
             identical(table_detail_groupe(tb, replier = TRUE)$H1, .commentaire_replie(tb$H1, garder_derniere = FALSE))
         }))
# Phrase de #244 (decision du mainteneur : sortie du repli) : cas long, Origine
# de reserve2 (314 caracteres, phrase au-dela du seuil de 200) ; cas court,
# Grubbs de premium_interieur (128 caracteres) ; phrase seule : detail
# synthetique egal a PHRASE_VERDICT_SENSIBLE_MC (depuis #299, homogeneite des
# dispersions de premium, source de ce cas, est un diagnostic par decision
# sans la phrase de #244, et aucune ligne des references n'a plus un detail
# reduit a la seule phrase ; cas d'add() a detail vide, U244-8 de
# test_verdict_sensible_mc.R). Ligne designee par son nom de test (#302 : un
# retrait de lignes decale les indices), une et une seule par reference
# (erreur sinon).
ref244 <- function(cas, nom) {
  l <- Filter(function(l) identical(l$test, nom),
              readRDS(file.path(.racine, "tests", "reference", paste0(cas, ".rds")))$tests)
  if (length(l) != 1L) stop("ref244 : ", length(l), " ligne(s) '", nom, "' dans ", cas)
  l[[1]]$detail
}
verifier(".commentaire_replie() : phrase de #244 hors du <details>, en pied, texte relu entier, derniere phrase du reste visible avant elle (#244, #178, #517)",
         local({
           x_long <- ref244("reserve2", "Nullite de l'ordonnee a l'origine, colonne par colonne")
           x_court <- ref244("premium_interieur", "Valeur aberrante isolee (Grubbs)")
           x_seul <- PHRASE_VERDICT_SENSIBLE_MC
           # Cas replie : quatre phrases synthetiques, la derniere sans point final
           # (jonction " ; " avec la phrase de #244).
           h <- SEUIL_R %/% 2L
           ph <- c(phr(h, "Un"), phr(h, "Deux"), phr(SUITE_R + 50L, "Trois"), "Quatre sans point final")
           x_rep <- paste0(paste(ph, collapse = " "), " ; ", PHRASE_VERDICT_SENSIBLE_MC)
           cr <- .commentaire_replie(c(x_long, x_court, x_seul, x_rep))
           nchar(x_long) > 200L && endsWith(x_long, PHRASE_VERDICT_SENSIBLE_MC) &&
             !grepl("<details", cr[1], fixed = TRUE) &&
             endsWith(cr[1], PIED244) &&
             !grepl("alea de simulation", sub(PIED244, "", cr[1], fixed = TRUE), fixed = TRUE) &&
             # Jonction " " (texte de #514 termine par un point) ou " ; ".
             identical(cr[2], paste0(.echap_html(sub("[ ;]+$", "", substr(x_court, 1L,
                                       nchar(x_court) - nchar(PHRASE_VERDICT_SENSIBLE_MC)))), PIED244)) &&
             !grepl("<details", cr[2], fixed = TRUE) &&
             identical(cr[3], SPAN244) && !grepl("<br>", cr[3], fixed = TRUE) &&
             startsWith(cr[4], "<details class='com'><summary>") &&
             endsWith(cr[4], paste0("</details><br>", ph[4], PIED244)) &&
             !grepl("alea de simulation", sub(PIED244, "", cr[4], fixed = TRUE), fixed = TRUE) &&
             identical(relire_com(c(cr)), c(x_long, x_court, x_seul, x_rep))
         }))
# Renvoi croise de #215 (USP_TXT_RENVOI_CST, USP_TXT_RENVOI_SV du moteur), pose
# par .usp_poser_renvois() apres la mention de la regle R1 (derniere phrase du
# detail) : sorti du repli comme la phrase de #244, affiche apres lui sur sa
# ligne, la mention R1 restant visible (#517, constat de /code-review).
verifier(".commentaire_replie() : renvoi de #215 apres une mention R1 en fin de texte long : mention R1 visible hors du <details>, renvoi visible sur sa ligne, aucun texte perdu (#517, #215)",
         local({
           h <- SEUIL_R %/% 2L
           r1 <- "ECHEC inatteignable : p_min = 0,5 >= alpha."
           r1b <- "ECHEC inatteignable : p_min = 0,5 >= alpha"          # sans point : jonction " ; "
           res <- TRUE
           for (rv in RENVOIS_215) for (fin in c(r1, r1b)) {
             base <- paste(phr(h, "Un"), phr(h, "Deux"), phr(SUITE_R + 50L, "Trois"), if (identical(fin, r1)) fin else paste("Quatre.", fin))
             x <- joindre_relu(base, rv)
             cr <- .commentaire_replie(x)
             pr <- paste0("<br>", .echap_html(rv))
             m <- coupe_cel(substr(cr, 1L, nchar(cr) - nchar(pr)))
             res <- res && startsWith(cr, "<details class='com'><summary>") &&
               endsWith(cr, paste0("</details><br>", .echap_html(fin), "<br>", .echap_html(rv))) &&
               # la mention R1 est hors du <details> ; le renvoi aussi
               !grepl("inatteignable", sub("</details>.*$", "", cr)) &&
               length(m) == 4L && identical(desechap(m[4]), fin) &&
               identical(relire_com(cr), x)
           }
           res
         }))
verifier(".commentaire_replie() : renvoi de #215 suivi de la phrase de #244 : renvoi avant elle, phrase en dernier, texte relu entier ; renvoi seul, renvoi et phrase seuls, renvoi apres un texte court (#517, #215, #244)",
         local({
           h <- SEUIL_R %/% 2L
           res <- TRUE
           for (rv in RENVOIS_215) {
             base <- paste(phr(h, "Un"), phr(h, "Deux"), phr(SUITE_R + 50L, "Trois"), "Quatre sans point final")
             x <- joindre_relu(joindre_relu(base, rv), PHRASE_VERDICT_SENSIBLE_MC)
             cr <- .commentaire_replie(x)
             # Texte court (rest <= seuil) suivi du renvoi : texte entier, renvoi sur sa ligne.
             court <- phr(SEUIL_R - 80L, "Court")
             xc <- joindre_relu(court, rv)
             res <- res && nchar(xc) > SEUIL_R &&
               startsWith(cr, "<details class='com'><summary>") &&
               endsWith(cr, paste0("</details><br>Quatre sans point final<br>", .echap_html(rv), PIED244)) &&
               identical(relire_com(cr), x) &&
               identical(.commentaire_replie(rv), .echap_html(rv)) &&
               identical(.commentaire_replie(joindre_relu(rv, PHRASE_VERDICT_SENSIBLE_MC)),
                         paste0(.echap_html(rv), PIED244)) &&
               identical(.commentaire_replie(xc), paste0(.echap_html(court), "<br>", .echap_html(rv))) &&
               identical(relire_com(.commentaire_replie(xc)), xc)
           }
           res
         }))
verifier(".commentaire_replie(garder_derniere = FALSE) : suite masquee jusqu'a la fin du texte, sans <br> final, meme condition de suite minimale, texte relu entier (H0 et H1, m1 d'app-review)",
         local({
           h <- SEUIL_R %/% 2L
           p1 <- phr(h, "Un"); p2 <- phr(h, "Deux"); p3 <- phr(SUITE_R + 50L, "Trois"); p4 <- phr(SUITE_R, "Quatre")
           x <- paste(p1, p2, p3, p4)
           cr <- .commentaire_replie(x, garder_derniere = FALSE)
           m <- regmatches(cr, regexec(RE_REPLI_SD, cr))[[1]]
           # Deux phrases : la derniere n'est pas reservee, le repli devient possible.
           q1 <- phr(SEUIL_R + 10L, "Un"); q2 <- phr(SUITE_R + 20L, "Deux")
           d2 <- paste(q1, q2)
           # Suite de moins de suite_min caracteres : texte entier ; suite_min exactement : replie.
           c99 <- paste(phr(SEUIL_R + 10L, "Un"), phr(SUITE_R - 1L, "Deux"))
           c100 <- paste(phr(SEUIL_R + 10L, "Un"), phr(SUITE_R, "Deux"))
           # Aucune fin de phrase a seuil caracteres ou plus : texte entier.
           sans <- paste(phr(100L, "Un"), phr(100L, "Deux"), phr(100L, "Trois"), phr(SEUIL_R + 200L, "Quatre"))
           # Suffixes du moteur : sortis du repli comme avec garder_derniere = TRUE.
           xs <- joindre_relu(joindre_relu(x, USP_TXT_RENVOI_CST), PHRASE_VERDICT_SENSIBLE_MC)
           cs <- .commentaire_replie(xs, garder_derniere = FALSE)
           identical(formals(.commentaire_replie)$garder_derniere, TRUE) &&
             identical(.commentaire_replie(x), .commentaire_replie(x, garder_derniere = TRUE)) &&
             length(m) == 3L && !grepl("<br>", cr, fixed = TRUE) && endsWith(cr, "</details>") &&
             identical(m[2:3], c(paste(p1, p2), paste(p3, p4))) &&
             identical(relire_com(cr, garder_derniere = FALSE), x) &&
             identical(.commentaire_replie(d2, garder_derniere = FALSE),
                       paste0("<details class='com'><summary>", q1, "</summary>", q2, "</details>")) &&
             identical(.commentaire_replie(d2), d2) &&
             identical(.commentaire_replie(c99, garder_derniere = FALSE), c99) &&
             startsWith(.commentaire_replie(c100, garder_derniere = FALSE), "<details class='com'>") &&
             identical(relire_com(.commentaire_replie(c100, garder_derniere = FALSE), garder_derniere = FALSE), c100) &&
             identical(.commentaire_replie(sans, garder_derniere = FALSE), sans) &&
             startsWith(cs, "<details class='com'><summary>") &&
             endsWith(cs, paste0("</details><br>", .echap_html(USP_TXT_RENVOI_CST), PIED244)) &&
             identical(relire_com(cs, garder_derniere = FALSE), xs)
         }))
# --- Reprise de R33 (#472, #450) : robustesse, profondeur, initiales ---------
# Resume (texte relu) d'une cellule de .commentaire_replie(), NA si non replie.
resume_de <- function(x) {
  m <- regmatches(x, regexec(RE_REPLI, x, perl = TRUE))[[1]]
  if (length(m)) desechap(m[2]) else NA_character_
}
verifier(".commentaire_replie() : entree non caractere (numerique, facteur, entier) convertie comme .txt(), sans erreur (R33)",
         local({
           ok <- function(expr) tryCatch(expr, error = function(e) FALSE)
           ok(identical(.commentaire_replie(3), "3")) &&
             ok(identical(.commentaire_replie(factor("a")), "a")) &&
             ok(identical(.commentaire_replie(c(1L, NA)), c("1", "–"))) &&
             ok(identical(.commentaire_replie(factor(c("a < b", NA))), c("a &lt; b", "–"))) &&
             ok(identical(.commentaire_replie(character(0)), character(0))) &&
             ok(identical(.commentaire_replie(factor(strrep("x ", 300))), .commentaire_replie(strrep("x ", 300))))
         }))
verifier(".fins_de_phrase() : \" ; \" ou \". \" dans une parenthese ou un crochet n'est pas une fin de phrase (profondeur nulle seulement) (R33, #517)",
         local({
           # Dans [0 ; 1] ou (0 ; 1), a l'interieur d'une parenthese jamais fermee : refuse.
           dans <- vapply(list(c("[", "]"), c("(", ")")), function(ouv)
             length(.fins_de_phrase(paste0("a ", ouv[1], "0 ; 1", ouv[2], " b"))) == 0L, NA)
           # A profondeur nulle (parenthese fermee avant) : fin de phrase, et la position est celle du signe.
           x2 <- "(a ; b) cc ; dd"
           # Parenthese non fermee : aucun signe apres elle n'est une fin de phrase ; un signe avant l'est.
           x3 <- "(ouverte aa ; bb"
           x4 <- "Debut bb. Suite (ouverte cc ; dd"
           # Fermant sans ouvrant : la profondeur ne descend pas sous 0.
           x5 <- "fin 1] aa ; bb"
           all(dans) &&
             identical(.fins_de_phrase(x2), 12L) &&
             length(.fins_de_phrase(x3)) == 0L &&
             identical(.fins_de_phrase(x4), 9L) &&
             identical(.fins_de_phrase(x5), 11L)
         }))
verifier(".commentaire_replie() : un \" ; \" entre crochets ou parentheses n'est pas la coupe du resume (R33, #517)",
         local({
           # Le signe tombe dans le resume au seuil, a l'interieur de [0 ; 1] : la coupe est a la fin de phrase suivante.
           all(vapply(list(c("[", "]"), c("(", ")")), function(ouv) {
             x <- paste(paste0(strrep("a", SEUIL_R - 5L), " ", ouv[1], "0 ; 1", ouv[2], " bb."),
                        phr(SUITE_R + 20L, "Deux"), "Trois.", "Fin.")
             r <- resume_de(.commentaire_replie(x))
             !is.na(r) && !grepl(";$", r) && grepl("\\.$", r)
           }, NA))
         }))
verifier("Cas reels : le \" ; \" de \"approchee ;\" (Nullite de la constante, premium) et celui de \"min(sigma2_(J-2) = ... ;\" (Extrapolation de sigma, reserve2) ne sont pas des fins de phrase (R33)",
         local({
           lignes <- function(cas, nom) Filter(function(l) identical(l$test, nom),
             readRDS(file.path(.racine, "tests", "reference", paste0(cas, ".rds")))$tests)
           cnt <- function(ch, r) lengths(regmatches(r, gregexpr(ch, r, fixed = TRUE)))
           eq <- function(r) cnt("(", r) + cnt("[", r) == cnt(")", r) + cnt("]", r)
           ok <- TRUE; n <- 0L
           for (a in list(list("premium", "Nullite de la constante (proportionnalite stricte)", "approchee ;"),
                          list("reserve2", "Extrapolation de sigma pour la derniere annee de developpement", "0.189674 ;"))) {
             for (l in lignes(a[[1]], a[[2]])) {
               n <- n + 1L
               cel <- .commentaire_replie(l$detail)
               r <- resume_de(cel)
               ok <- ok && identical(relire_com(cel), l$detail) &&
                 (is.na(r) || (!endsWith(r, a[[3]]) && (!grepl("[.;]$", r) || eq(r))))
             }
           }
           n >= 2L && ok
         }))
verifier(".fins_de_phrase() : initiale ou abreviation suivie d'une majuscule n'est pas une fin de phrase, mot de deux lettres ou plus et fin de formule le sont (R33, #517)",
         local({
           pos <- function(motif) .fins_de_phrase(paste0("aaa ", motif, " bbb"))
           # Refus : initiales, abreviations de la liste, y compris en majuscules.
           refus <- c("J. Econometrics", "C. B", "et al. A", "p. E", "pp. E", "vol. A", "no. A", "ed. A", "eds. A",
                      "ch. A", "sect. A", "fig. A", "eq. A", "approx. A", "resp. A", "cf. A", "Al. A", "x J. Econometrics", "p. ex. A")
           # Acceptation : mot de deux lettres ou plus hors liste, fin de parenthese, de formule, de nombre.
           accept <- c("Econometrics. Suite", "en 2008. Suite", "sigma_j. Suite", "(T = 8). Suite", "[0, 1]. Suite",
                       "T = 8. Suite", "ok. Suite", "alpha = 0,05. Suite")
           all(vapply(refus, function(m) length(pos(m)) == 0L, NA)) &&
             all(vapply(accept, function(m) length(pos(m)) == 1L, NA)) &&
             # chiffre apres l'abreviation : deja ecarte (pas une majuscule) ; decimale "0,05." en fin de phrase sans majuscule.
             length(pos("vol. 2")) == 0L && length(.fins_de_phrase("seuil 0,05. au plus Bb")) == 0L
         }))
# Sept references (#517, criteres C1 a C3 de la revue finale de K1) : pour chaque
# detail (colonne commentaire), H0 et H1 de la vue Detail, replies ou non, la
# premiere et la derniere phrase sont visibles hors de la partie masquee, la
# coupe tombe en fin de phrase, le texte complet (visible + masque) est celui du
# moteur. Phrase de #244 : sortie du repli, retiree du texte avant le decoupage.
verifier("Sept references : premiere et derniere phrase de chaque detail replie visibles hors du <details>, coupe en fin de phrase, texte complet identique au moteur (#517, C1 a C3)",
         local({
           n_repli <- 0L; ok <- TRUE; nom_repli <- character(0)
           for (cas in c("premium", "premium_ii6", "premium_interieur", "premium_net", "reserve1", "reserve2",
                         "reserve2_trapeze")) {
             res <- readRDS(file.path(.racine, "tests", "reference", paste0(cas, ".rds")))
             tbr <- engine_table_tests(res)
             # Le commentaire de la table est le detail du moteur.
             ok <- ok && identical(unname(tbr$commentaire), unname(vapply(res$tests, function(l) l$detail, "")))
             dd <- table_detail_groupe(tbr, replier = TRUE)
             for (col in list(c("Motif / commentaire", "commentaire"), c("H0", "H0"), c("H1", "H1"))) {
               brut <- tbr[[col[2]]]; cel <- dd[[col[1]]]
               for (i in which(!is.na(brut) & nzchar(trimws(brut)))) {
                 x <- brut[i]
                 gd <- identical(col[2], "commentaire")   # derniere phrase reservee : detail seul
                 # Texte sans la phrase de #244 ni le renvoi de #215 (affiches en
                 # pied, hors repli), jonctions comprises.
                 x0 <- x; corps <- cel[i]
                 if (endsWith(x0, PHRASE_VERDICT_SENSIBLE_MC)) {
                   x0 <- sub("[ ;]+$", "", substr(x0, 1L, nchar(x0) - nchar(PHRASE_VERDICT_SENSIBLE_MC)))
                   corps <- if (identical(corps, SPAN244)) "" else substr(corps, 1L, nchar(corps) - nchar(PIED244))
                 }
                 for (rv in RENVOIS_215) if (endsWith(x0, rv)) {
                   x0 <- sub("[ ;]+$", "", substr(x0, 1L, nchar(x0) - nchar(rv)))
                   pr <- paste0("<br>", .echap_html(rv))
                   corps <- if (identical(corps, .echap_html(rv))) "" else substr(corps, 1L, nchar(corps) - nchar(pr))
                 }
                 ok <- ok && identical(relire_com(cel[i], garder_derniere = gd), x)  # texte complet
                 if (nchar(x0) <= SEUIL_R) { ok <- ok && !grepl("<details", cel[i], fixed = TRUE); next }
                 f <- .fins_de_phrase(x0)
                 if (!startsWith(corps, "<details class='com'>")) next              # long mais entier : rien de masque
                 n_repli <- n_repli + 1L; nom_repli <- c(nom_repli, paste(cas, col[2], i))
                 premiere <- substr(x0, 1L, f[1])
                 if (gd) {
                   m <- regmatches(corps, regexec(RE_REPLI, corps))[[1]]
                   resume <- desechap(m[2]); suite <- desechap(m[3]); dern <- desechap(m[4])
                   derniere <- substr(x0, max(f) + 2L, nchar(x0))
                   ok <- ok &&
                     identical(dern, derniere) && nzchar(dern) &&                   # derniere phrase hors du <details>
                     !endsWith(suite, derniere) &&
                     identical(paste(resume, suite, dern), x0)
                 } else {
                   m <- regmatches(corps, regexec(RE_REPLI_SD, corps))[[1]]
                   resume <- desechap(m[2]); suite <- desechap(m[3])
                   ok <- ok && identical(paste(resume, suite), x0)                  # suite jusqu'a la fin du texte
                 }
                 ok <- ok &&
                   startsWith(resume, premiere) &&                                  # premiere phrase dans le resume
                   nchar(resume) >= SEUIL_R && (nchar(resume) %in% f) &&            # coupe a une fin de phrase...
                   grepl("[.;]$", resume) &&
                   substr(x0, nchar(resume) + 1L, nchar(resume) + 1L) == " "        # ... suivie d'un espace
               }
             }
           }
           # Non vacuite : la ligne des signes de premium_interieur (C1) et le H1 de M2 (reserve2).
           cat(sprintf("  note : %d cellule(s) repliee(s) sur les sept references : %s\n", n_repli,
                       paste(nom_repli, collapse = ", ")))
           ok && n_repli >= 2L
         }))
# C1 : la ligne des signes de premium_interieur, cas du rapport de revue (637
# caracteres) : resume = les deux premieres propositions de la phrase de tete
# (TEST INOPERANT + regime), derniere phrase (renvoi a la ligne homologue) visible.
# C2 : les lignes "Test des suites" (630 et 649 caracteres) ne sont plus
# repliees : la phrase "ECHEC inatteignable", derniere du detail, n'est jamais
# masquee. C1 : "Autocorrelation d'ordre 1 (Durbin-Watson)" (551 caracteres) n'est
# plus coupee en milieu de phrase.
verifier("premium_interieur : signes replie a une fin de phrase, derniere phrase visible ; Durbin-Watson (551) et suites (630, 649) entiers (#517, C1, C2)",
         local({
           res <- readRDS(file.path(.racine, "tests", "reference", "premium_interieur.rds"))
           tbr <- engine_table_tests(res)
           cel <- function(nom) .commentaire_replie(tbr$commentaire[tbr$test == nom])
           s <- cel("Tendance par signes du ratio S/P")
           m <- coupe_cel(s)
           dw <- cel("Autocorrelation d'ordre 1 (Durbin-Watson)")
           su <- cel("Test des suites (aleatoire des signes)")
           sb <- cel("Test des suites sur ratios bruts")
           length(m) == 4L && grepl("tendance du ratio S/P", m[3], fixed = TRUE) &&
             grepl("^A lire avec ", m[4]) && grepl("\\.$", desechap(m[2])) &&
             !grepl("<details", dw, fixed = TRUE) && !grepl("<details", su, fixed = TRUE) &&
             !grepl("<details", sb, fixed = TRUE) &&
             grepl("ECHEC inatteignable", su, fixed = TRUE) && grepl("ECHEC inatteignable", sb, fixed = TRUE)
         }))
# Largeur minimale de la colonne "Motif / commentaire" de la vue Detail (#517) :
# html_table(largeurs = ) pose un min-width sur l'en-tete nomme seulement ;
# sans largeurs, en-tetes inchanges ; le rapport fige n'en porte pas.
verifier("html_table(largeurs = ) : min-width sur l'en-tete de la colonne nommee seulement, en-tetes inchanges sans largeurs ; LARGEURS_DETAIL nomme la colonne Motif / commentaire (#517)",
         local({
           d <- table_detail_groupe(tb[1:2, , drop = FALSE], replier = TRUE)
           t0 <- html_table(d); t1 <- html_table(d, largeurs = LARGEURS_DETAIL)
           w <- LARGEURS_DETAIL[["Motif / commentaire"]]
           identical(names(LARGEURS_DETAIL), "Motif / commentaire") && is.finite(w) && w >= 300L &&
             identical(t0, html_table(d, largeurs = NULL)) && !grepl("min-width", t0, fixed = TRUE) &&
             grepl(sprintf("<th style='min-width:%dpx'>Motif / commentaire</th>", w), t1, fixed = TRUE) &&
             compte(t1, "min-width") == 1L && grepl("<th>Test</th>", t1, fixed = TRUE) &&
             !grepl("min-width", html_table(table_detail_groupe(tb[1:2, , drop = FALSE])), fixed = TRUE)
         }))
verifier("Garde : table sans colonne fonction -> tiret dans la colonne Fonction (#178)",
         { tbf <- tb; tbf$fonction <- NULL; all(table_detail_groupe(tbf)$Fonction == "–") })
# Colonne "p min MC" de la vue Detail (plancher Monte-Carlo p_min_mc, #125,
# constat C1 d'app-review sur E2b) : sur premium_interieur, la ligne
# "Tendance par signes du ratio S/P" est un test inoperant dont la bascule R1
# lit p_min_mc = 0,149 (test_plancher_mc.R, U125-6), alors que la p minimale
# de la loi discrete vaut 0,125. Meme fonction dans l'application (vue
# Detail, replier = TRUE) et dans le rapport fige (section 5).
res_pi <- readRDS(file.path(.racine, "tests", "reference", "premium_interieur.rds"))
tb_pi <- engine_table_tests(res_pi)
nom_signes <- "Tendance par signes du ratio S/P"
i_signes <- match(nom_signes, tb_pi$test)
verifier("Vue Detail : colonnes \"p min (loi discr\u00e8te)\" puis \"p min MC\", 0,125 et 0,149 sur la ligne inoperante des signes (premium_interieur, #125)",
         {
           dd <- table_detail_groupe(tb_pi, replier = TRUE)
           j <- match("p min (loi discr\u00e8te)", names(dd))
           !is.na(i_signes) && isTRUE(tb_pi$inoperant[i_signes]) && !is.na(j) &&
             identical(names(dd)[j + 1L], "p min MC") &&
             identical(dd[i_signes, j], "0,125") && identical(dd[["p min MC"]][i_signes], "0,149") &&
             identical(dd[["p min MC"]] == "\u2013", !is.finite(tb_pi$p_min_mc)) &&
             identical(dd[names(dd) != "Motif / commentaire"],
                       table_detail_groupe(tb_pi)[names(dd) != "Motif / commentaire"])
         })
verifier("Garde : table sans colonne p_min_mc -> tiret dans la colonne p min MC (#125)",
         { tbf <- tb_pi; tbf$p_min_mc <- NULL; all(table_detail_groupe(tbf)[["p min MC"]] == "\u2013") })
# Le rapport fige est produit sur la reference versionnee, lue sans recalcul :
# les champs de metadata qu'en retire nettoyer() (horodatage, duree, version
# de R) s'affichent en tiret depuis #263.
verifier("Rapport fige (reference premium_interieur) : en-tetes p min et p min MC, 0,125 et 0,149 sur la ligne des signes (#125)",
         {
           f_pi <- tempfile(fileext = ".html")
           rapport_html(res_pi, selection_defaut(tb_pi), f_pi, interactif = FALSE, identite = idt)
           h_pi <- lire(f_pi); unlink(f_pi)
           pr_pi <- entre(h_pi, "<section id='section-tests-retenus'>", "</section>")
           l_pi <- ligne_de(pr_pi, nom_signes)
           grepl("<th>p min (loi discr\u00e8te)</th><th>p min MC</th>", pr_pi, fixed = TRUE) &&
             # Deux lignes portent le test : Synthese puis Detail ; seule la
             # seconde a les colonnes p min.
             length(l_pi) == 2L && grepl("<td>0,125</td><td>0,149</td>", l_pi[2], fixed = TRUE)
         })
verifier("Rapport : colonne Fonction dans le detail des tests retenus, commentaire en entier, aucun <details> (#178)",
         all(vapply(which(retenu), function(k)
           any(grepl(paste0("<td><code>", tb$fonction[k], "</code></td></tr>"),
                     ligne_de(principal, tb$test[k]), fixed = TRUE)), logical(1))) &&
         compte(h, "<details") == 0)
# Annexe des tests exclus : commentaire du moteur, comme dans l'onglet Tests.
com_attendu <- function(t1, k) {
  x <- t1$commentaire[k]; if (is.na(x) || !nzchar(trimws(x))) "–" else .echap_html(x)
}
verifier("Rapport : annexe des tests exclus avec la colonne Commentaire du moteur, texte entier echappe (#178)",
         grepl("<th>Motif</th><th>Commentaire du moteur</th></tr>", annexe, fixed = TRUE) &&
         all(vapply(which(!retenu), function(k)
           endsWith(ligne_de(annexe, tb$test[k]),
                    paste0("<td>", com_attendu(tb, k), "</td></tr>")), logical(1))) &&
         any(nchar(tb$commentaire[!retenu]) > 200L, na.rm = TRUE))
verifier("Rapport MW : annexe des tests exclus avec le commentaire du moteur (#178)",
         {
           ax <- entre(hm, "<section id='section-annexe-exclus'>", "</section>")
           all(vapply(which(!rm), function(k)
             endsWith(ligne_de(ax, tbm$test[k]),
                      paste0("<td>", com_attendu(tbm, k), "</td></tr>")), logical(1)))
         })
verifier("Rapport : encadre de personnalisation annonce le commentaire du moteur en annexe (#178)",
         grepl("verdict, le commentaire du moteur et le motif de leur exclusion", principal, fixed = TRUE))

## --- Objet rbind de l'environnement global (issue #199) ---------------------
# do.call() evalue son premier argument comme une valeur : un objet non
# fonction rbind de l'environnement global (ou display_helpers.R est source)
# masquait base::rbind dans la table des controles de rapport_html(), alors
# qu'un appel rbind(...) ordinaire l'ignore (meme defaut que #179 dans le
# moteur). Mordant : avant le passage en base::rbind, rapport_html() echoue
# ("'what' must be a function or character string"). La section 3 est
# comparee seule, l'horodatage du rapport changeant d'un appel a l'autre.
verifier("Objet non fonction rbind dans l'environnement global : section Controles du rapport identical a celle calculee sans lui (#199)",
         {
           genv <- globalenv()
           stopifnot(!exists("rbind", envir = genv, inherits = FALSE))
           sect <- function(f) entre(lire(f), "<h2 id='controles'>", "</table>")
           f0 <- tempfile(fileext = ".html"); f5 <- tempfile(fileext = ".html")
           rapport_html(res_ln, NULL, f0, interactif = FALSE, identite = idt)
           assign("rbind", 5, envir = genv)
           r5 <- tryCatch(rapport_html(res_ln, NULL, f5, interactif = FALSE, identite = idt),
                          error = function(e) e,
                          finally = rm(list = "rbind", envir = genv))
           !inherits(r5, "error") && grepl("<table", sect(f0), fixed = TRUE) &&
             identical(sect(f5), sect(f0))
         })

## --- Ligne "P-values Monte-Carlo" (issue #240, Q-A4-12 (B)) ------------------
# texte_p_mc_regime() lit res$bootstrap$p_mc_regime sans calcul ; la ligne
# est ecrite dans la section 1 du rapport fige, apres la granularite et avant
# le seuil alpha, et absente pour reserve2 et pour un objet sans p_mc_regime.
# Jeux : res_ln (delta estime au bord 1, V1) ; donnees_ln_interieur.csv (J2,
# interieur, V3b, arret a la cible : 510 tirages, mesure du 11/10/2026) ;
# replication b = 1455 de #229 sur les volumes de donnees_ln.csv (interieur,
# regime interieur rare : arret a B_max = 2500 tirages, 97 retenus) ; volumes
# constants rep(110, 8) (delta estime au bord 0, motif volumes constants
# prioritaire sur le bord, decision du 11/10/2026) ; p_mc_regime au motif
# "volumes constants" pose a la main (delta estime interieur a volumes
# constants non atteint par usp_ajuster(), qui n'y libere jamais delta) ;
# res_mw (reserve2).
.lancer_ln <- function(x, y) run_engine(xt = x, yt = y, methode = "premium", segment = 1,
                                        B = 99, nature_donnees = "brutes",
                                        date_reference = DATE_REFERENCE_TESTS)
.ln_int <- utils::read.csv(file.path(.racine, "tests", "donnees", "donnees_ln_interieur.csv"))
.ln_j1 <- utils::read.csv(file.path(.racine, "tests", "donnees", "donnees_ln.csv"))
res_cible <- .lancer_ln(.ln_int$xt, .ln_int$yt)
res_bmax <- .lancer_ln(.ln_j1$xt, c(80.061271676886193, 62.506419725192131, 75.947508440386684,
  73.078214305038301, 81.70127631154007, 88.287475207907406, 89.71478845147162, 107.19756511252216))
res_vc <- .lancer_ln(rep(110, 8), yt)
res_vc_motif <- res_cible
res_vc_motif$bootstrap$p_mc_regime <- modifyList(res_cible$bootstrap$p_mc_regime, list(
  regime_obs = "interieur", variante = "V1",
  motif_v1 = "volumes constants : regime de delta non identifie",
  B_cible = NA_real_, B_max = NA_real_, tirages = 99, retenus_v1 = NA_real_, retenus = NA_real_,
  rejets_flux = c(reajustement = NA_real_, hors_regime = NA_real_, statistiques = NA_real_),
  arret = NA_character_))
res_sans <- res_cible
res_sans$bootstrap$p_mc_regime <- NULL
TXT_CIBLE <- paste("conditionnelles au r\u00e9gime int\u00e9rieur de delta estim\u00e9 \u2014",
                   "510 tirages, 99 retenus, arr\u00eat \u00e0 la cible (B = 99 retenus)")
TXT_BMAX <- paste("conditionnelles au r\u00e9gime int\u00e9rieur de delta estim\u00e9 \u2014",
                  "2500 tirages, 97 retenus, arr\u00eat \u00e0 B_max (2500 tirages),",
                  "cible B = 99 non atteinte ; granularit\u00e9 effective par statistique :",
                  "colonne \u00ab granularit\u00e9 MC \u00bb du d\u00e9tail des tests,",
                  "plus grossi\u00e8re que la granularit\u00e9 nominale")
# Mention de la granularite effective (#254) : en V3b arrete a B_max seulement.
MENTION_254 <- "granularit\u00e9 effective par statistique"
verifier("p_mc_regime : jeux au contrat attendu (V3b cible, V3b B_max, V1 bord 1, V1 bord 0, reserve2 sans champ)",
         identical(res_cible$bootstrap$p_mc_regime[c("variante", "tirages", "retenus", "arret")],
                   list(variante = "V3b", tirages = 510, retenus = 99, arret = "cible")) &&
           identical(res_bmax$bootstrap$p_mc_regime[c("variante", "tirages", "retenus", "arret")],
                     list(variante = "V3b", tirages = 2500, retenus = 97, arret = "B_max")) &&
           identical(res_ln$bootstrap$p_mc_regime[c("regime_obs", "variante")],
                     list(regime_obs = "bord1", variante = "V1")) &&
           identical(res_vc$bootstrap$p_mc_regime[c("regime_obs", "variante", "motif_v1")],
                     list(regime_obs = "bord0", variante = "V1",
                          motif_v1 = "volumes constants : regime de delta non identifie")) &&
           is.null(res_mw$bootstrap$p_mc_regime))
verifier("texte_p_mc_regime() : V3b, arret a la cible (tirages, retenus, B)",
         identical(texte_p_mc_regime(res_cible), TXT_CIBLE))
verifier("texte_p_mc_regime() : V3b, arret a B_max (tirages, retenus, B_max, cible non atteinte)",
         identical(texte_p_mc_regime(res_bmax), TXT_BMAX))
verifier("texte_p_mc_regime() : V1, delta estime au bord 1",
         identical(texte_p_mc_regime(res_ln),
                   "marginales, sur les 99 tirages (delta estim\u00e9 au bord 1)"))
verifier("texte_p_mc_regime() : V1, volumes constants (delta estime au bord 0, motif volumes constants prioritaire)",
         identical(texte_p_mc_regime(res_vc), paste(
           "marginales, sur les 99 tirages (volumes constants : r\u00e9gime de delta non",
           "identifi\u00e9)")))
verifier("texte_p_mc_regime() : V1, motif volumes constants (p_mc_regime pose a la main)",
         identical(texte_p_mc_regime(res_vc_motif), paste(
           "marginales, sur les 99 tirages (volumes constants : r\u00e9gime de delta non",
           "identifi\u00e9)")))
verifier("texte_p_mc_regime() : objet sans p_mc_regime -> NULL, sans erreur",
         is.null(texte_p_mc_regime(res_sans)))
verifier("texte_p_mc_regime() : reserve2 -> NULL, sans erreur",
         is.null(texte_p_mc_regime(res_mw)))
# #254 : mention de la granularite effective en V3b arrete a B_max seulement.
# Le jeu res_bmax arrete a B_max (97 retenus) a toutes ses granularite_stat
# au-dessus de la granularite nominale 1/(B+1) (contrat de la mention) ; un
# arret "B_max" pose a la main sous V1 (champ arret ignore hors V3b) ne la
# produit pas.
res_v1_bmax <- res_ln
res_v1_bmax$bootstrap$p_mc_regime$arret <- "B_max"
verifier("#254 : granularite_stat > granularite nominale sur le jeu arrete a B_max",
         { g <- res_bmax$bootstrap$granularite_stat
           all(is.finite(g)) && all(g > res_bmax$bootstrap$granularite) })
verifier("#254 : mention de la granularite effective en V3b, arret a B_max",
         compte(texte_p_mc_regime(res_bmax), MENTION_254) == 1L)
verifier("#254 : mention absente en V3b arret a la cible, en V1 (bord 1, volumes constants, arret B_max pose a la main), reserve2 et sans p_mc_regime",
         !grepl(MENTION_254, texte_p_mc_regime(res_cible), fixed = TRUE) &&
           !grepl(MENTION_254, texte_p_mc_regime(res_ln), fixed = TRUE) &&
           !grepl(MENTION_254, texte_p_mc_regime(res_vc), fixed = TRUE) &&
           !grepl(MENTION_254, texte_p_mc_regime(res_vc_motif), fixed = TRUE) &&
           !grepl(MENTION_254, texte_p_mc_regime(res_v1_bmax), fixed = TRUE) &&
           is.null(texte_p_mc_regime(res_mw)) && is.null(texte_p_mc_regime(res_sans)))
# Surface de l'objectif a volumes constants (#715, mineur 3 m-4) : ni titre "au
# bord", ni note "au bord" ou "interieur" ; le champ lu est surface$au_bord (NA,
# pose par le moteur). res_vc : volumes constants ; res_ln : delta estime au
# bord ; res_cible : delta interieur.
.titres_surface <- function(res) {
  pd <- res$plots_data; ns <- asNamespace("graphics"); r <- new.env(); r$main <- character(0)
  suppressMessages(trace("image.default", tracer = bquote(
    assign("main", c(get("main", envir = .(r)), list(...)$main), envir = .(r))), where = ns, print = FALSE))
  option <- options(usp.graphiques_base = TRUE)
  grDevices::pdf(NULL)
  on.exit({ grDevices::dev.off(); options(option); suppressMessages(untrace("image.default", where = ns)) })
  suppressWarnings(plot_surface_objectif(pd))
  options(option)
  c(base = r$main, if (.plotly_dispo())
    c(plotly = plotly::plotly_build(plot_surface_objectif(pd))$x$layout$title$text))
}
verifier("surface de l'objectif : titre sans mention de bord a volumes constants, \"delta est AU BORD\" a delta = 1, aucune mention a delta interieur (#715)",
         {
           t_vc <- .titres_surface(res_vc); t_ln <- .titres_surface(res_ln); t_i <- .titres_surface(res_cible)
           n <- 1L + .plotly_dispo()
           length(t_vc) == n && length(t_ln) == n && length(t_i) == n &&
             all(t_vc == "Fonction objectif -2 log L") && all(t_i == "Fonction objectif -2 log L") &&
             all(grepl("delta est AU BORD", t_ln, fixed = TRUE))
         })
verifier("note_surface() a volumes constants : delta non identifie, ni \"au bord\" ni \"int&eacute;rieur\", alerte et aide conservees ; notes au bord et interieure inchangees (#715)",
         {
           n_vc <- note_surface(res_vc$plots_data)
           grepl("Volumes constants : delta n'est <b>pas identifi&eacute;</b>", n_vc$html, fixed = TRUE) &&
             !grepl("au bord|int&eacute;rieur", n_vc$html) && isTRUE(n_vc$alerte) &&
             identical(n_vc$aide, .note_profil_delta(res_vc$plots_data)) && !is.null(n_vc$aide) &&
             grepl("<b>au bord</b>", note_surface(res_ln$plots_data)$html, fixed = TRUE) &&
             grepl("est int&eacute;rieur au domaine", note_surface(res_cible$plots_data)$html, fixed = TRUE)
         })
# Section 1 du rapport fige (en-tete de gel).
.sect_gel <- function(res) {
  f <- tempfile(fileext = ".html")
  rapport_html(res, NULL, f, interactif = FALSE, identite = idt)
  entre(lire(f), "<h2 id='gel'>", "<h3>Empreintes</h3>")
}
.ligne_mc <- function(sect, texte) {
  i_gran <- regexpr("granularit\u00e9 MC \u00bb du d\u00e9tail des tests)", sect, fixed = TRUE)
  i_mc <- regexpr(paste0("<td>P-values Monte-Carlo</td><td>", .echap_html(texte), "</td>"),
                  sect, fixed = TRUE)
  i_alpha <- regexpr("Seuil alpha des verdicts", sect, fixed = TRUE)
  i_gran > 0 && i_mc > i_gran && i_alpha > i_mc && compte(sect, "P-values Monte-Carlo") == 1L
}
verifier("rapport fige : ligne P-values Monte-Carlo (V3b, cible) entre la granularite et le seuil alpha",
         .ligne_mc(.sect_gel(res_cible), TXT_CIBLE))
verifier("rapport fige : ligne P-values Monte-Carlo (V3b, B_max)",
         .ligne_mc(.sect_gel(res_bmax), TXT_BMAX))
verifier("rapport fige : mention de la granularite effective (#254) en V3b arrete a B_max seulement",
         compte(.sect_gel(res_bmax), MENTION_254) == 1L &&
           all(vapply(list(res_cible, res_ln, res_vc, res_v1_bmax, res_sans, res_mw),
                      function(r) !grepl(MENTION_254, .sect_gel(r), fixed = TRUE), TRUE)))
verifier("rapport fige : ligne P-values Monte-Carlo (V1, bord 1)",
         .ligne_mc(.sect_gel(res_ln), texte_p_mc_regime(res_ln)))
verifier("rapport fige : ligne P-values Monte-Carlo (V1, volumes constants)",
         .ligne_mc(.sect_gel(res_vc), texte_p_mc_regime(res_vc)))
verifier("rapport fige : objet sans p_mc_regime, rapport ecrit sans la ligne",
         { s0 <- .sect_gel(res_sans)
           nzchar(s0) && grepl("Seuil alpha des verdicts", s0, fixed = TRUE) &&
             !grepl("P-values Monte-Carlo", s0, fixed = TRUE) })
verifier("rapport fige : reserve2, rapport ecrit sans la ligne",
         { s0 <- .sect_gel(res_mw)
           nzchar(s0) && grepl("Seuil alpha des verdicts", s0, fixed = TRUE) &&
             !grepl("P-values Monte-Carlo", s0, fixed = TRUE) })
# Graine du flux (metadata$seed_flux_regime, #240) : valeurs_generateur() et
# ligne de l'en-tete, libelle de lib_gen (un libelle manquant s'ecrirait NA).
LIB_FLUX <- paste("Graine du flux compl\u00e9mentaire des p-values Monte-Carlo",
                  "(r\u00e9gime int\u00e9rieur de delta estim\u00e9)")
verifier("valeurs_generateur() : seed_flux_regime = \"20800000\" en primes (V1 et V3b), absent en reserve2",
         identical(valeurs_generateur(res_ln$metadata)[["seed_flux_regime"]], "20800000") &&
           identical(valeurs_generateur(res_cible$metadata)[["seed_flux_regime"]], "20800000") &&
           identical(names(valeurs_generateur(res_ln$metadata)),
                     c("generateur", "seed_flux_regime")) &&
           !("seed_flux_regime" %in% names(valeurs_generateur(res_mw$metadata))))
verifier("valeurs_generateur() : seed_flux_regime ecrit sans notation scientifique (-2146944479)",
         identical(valeurs_generateur(list(seed_flux_regime = -2146944479))[["seed_flux_regime"]],
                   "-2146944479"))
verifier("rapport fige : ligne de la graine du flux (libelle et valeur), aucune cle NA",
         { s0 <- .sect_gel(res_cible)
           grepl(paste0("<td>", .echap_html(LIB_FLUX), "</td><td>20800000</td>"), s0, fixed = TRUE) &&
             !grepl("<td>NA</td>", s0, fixed = TRUE) })
verifier("rapport fige : reserve2, pas de ligne de la graine du flux",
         !grepl("Graine du flux", .sect_gel(res_mw), fixed = TRUE))
# Graine de la loi nulle de Shapiro-Wilk (metadata$seed_loi_nulle_sw) :
# consignee en reserve2 seulement depuis #351 (mw_tests() l'emploie) ;
# valeurs_generateur() et ligne de l'en-tete du rapport fige.
verifier("valeurs_generateur() : seed_loi_nulle_sw = \"20260901\" en reserve2 (#351)",
         identical(names(valeurs_generateur(res_mw$metadata)),
                   c("generateur", "seed_loi_nulle_sw")) &&
           identical(valeurs_generateur(res_mw$metadata)[["seed_loi_nulle_sw"]], "20260901"))
verifier("rapport fige : reserve2, ligne de la graine de la loi nulle de Shapiro-Wilk (libelle et valeur, #351)",
         grepl(paste0("<td>", .echap_html("Graine de la loi nulle de Shapiro-Wilk"),
                      "</td><td>20260901</td>"), .sect_gel(res_mw), fixed = TRUE))

# Objet relu et nettoye (#263) : les sept references de tests/reference/, sans
# horodatage, duree_sec ni version_R dans metadata, donnent un rapport sans
# erreur, avec un tiret dans les lignes de ces champs ; titre sans "NULL".
# Valeur de la ligne `cle` de la table cle-valeur de l'en-tete (motif fixe).
cle_val <- function(s, cle) {
  debut <- paste0("<td>", .echap_html(cle), "</td><td>")
  i <- regexpr(debut, s, fixed = TRUE)
  if (i < 0) return(NA_character_)
  reste <- substr(s, i + nchar(debut), nchar(s))
  substr(reste, 1, regexpr("</td>", reste, fixed = TRUE) - 1L)
}
CLES_263 <- c("Horodatage du calcul (run_engine)", "Dur\u00e9e du calcul", "Version de R")
REFS_263 <- sort(list.files(file.path(.racine, "tests", "reference"), "[.]rds$", full.names = TRUE))
# Autant de references que de cas dans CAS (tests/outils_tests.R) : sept
# depuis l'ajout de reserve2_trapeze (#567, etape 6 de S6, C3).
verifier("Sept references dans tests/reference/ pour le rapport fige (#263, #567)", length(REFS_263) == 7L)
for (f_ref in REFS_263) {
  verifier(sprintf("Rapport fige sur la reference %s : sans erreur, tiret pour horodatage, duree et version de R (#263)",
                   basename(f_ref)),
           {
             r0 <- readRDS(f_ref)
             f0 <- tempfile(fileext = ".html")
             ok0 <- tryCatch({
               rapport_html(r0, NULL, f0, interactif = FALSE, identite = idt); TRUE
             }, error = function(e) FALSE)
             h0 <- if (ok0) lire(f0) else ""; unlink(f0)
             g0 <- entre(h0, "<h2 id='gel'>", "</table>")
             ok0 && all(!c("horodatage", "duree_sec", "version_R") %in% names(r0$metadata)) &&
               identical(unname(vapply(CLES_263, cle_val, "", s = g0)), rep("\u2013", 3L)) &&
               grepl("calcul du \u2013</title>", h0, fixed = TRUE) &&
               !grepl(">NULL<", h0, fixed = TRUE)
           })
}

# Date de reference du calcul et texte applicable (issue #504, ADR 0019,
# point 7 ; docs/exigences.md, paragraphe 5.6) : deux lignes de l'en-tete,
# apres la generation du rapport et avant la methode, lues dans
# res$metadata ; section 4 : lignes de la date, du texte et des deux
# declarations d'engine_parametre_standard(), rendues par
# table_parametre_standard() sans code d'affichage nouveau.
CLE_DATE_504 <- "Date de référence du calcul"
CLE_TEXTE_504 <- "Texte applicable au paramètre standard"
# Valeur attendue (ecart E-1 du controle aval de regulatory, etape 6 de S3) :
# libelle de la ligne "Texte applicable au parametre standard"
# d'engine_parametre_standard(), repris tel quel, suivi du renvoi a la
# section 4 ; le libelle commence par le texte applicable de res$metadata.
val_texte_504 <- function(r) {
  d <- engine_parametre_standard(r)
  l <- d$texte[d$grandeur == "Texte applicable au parametre standard"]
  stopifnot(length(l) == 1L,
            startsWith(l, paste0(r$metadata$texte_applicable,
                                 " : reglement delegue (UE) 2015/35 modifie par le reglement",
                                 " delegue (UE) ", r$metadata$texte_applicable, " (")))
  paste0(.txt(l), " ; d\u00e9tail : section 4")
}
.html504 <- function(res) {
  f <- tempfile(fileext = ".html")
  rapport_html(res, NULL, f, interactif = FALSE, identite = idt)
  h <- lire(f); unlink(f); h
}
res_np504 <- run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, B = 99,
                        nature_donnees = "nettes", date_reference = DATE_REFERENCE_TESTS,
                        reassurance_np = TRUE, cdd_qualifiante = FALSE)
res_cdd504 <- run_engine(methode = "reserve2", triangle = tri, segment = 1, B = 99,
                         date_reference = DATE_REFERENCE_TESTS, cdd_qualifiante = FALSE)
h504 <- lapply(list(ln = res_ln, mw = res_mw, np = res_np504, cdd = res_cdd504), .html504)
verifier("#504 rapport fige : en-tete, date de reference du calcul et texte applicable lus dans res$metadata (primes et reserve2, avec et sans declaration)",
         all(vapply(names(h504), function(k) {
           r <- list(ln = res_ln, mw = res_mw, np = res_np504, cdd = res_cdd504)[[k]]
           g <- entre(h504[[k]], "<h2 id='gel'>", "</table>")
           identical(r$metadata$date_reference, DATE_REFERENCE_TESTS) &&
             identical(cle_val(g, CLE_DATE_504), DATE_REFERENCE_TESTS) &&
             identical(cle_val(g, CLE_TEXTE_504), val_texte_504(r)) &&
             compte(g, CLE_DATE_504) == 1L && compte(g, CLE_TEXTE_504) == 1L
         }, logical(1))) &&
           identical(res_ln$metadata$texte_applicable, "2019/981"))
verifier("#504 rapport fige : en-tete, texte applicable \"2026/269\" (date de reference 2027-01-30) : libelle d'engine_parametre_standard() repris tel quel, distinct de celui de \"2019/981\" (ecart E-1, controle aval de regulatory)",
         {
           r27 <- run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, B = 99,
                             nature_donnees = "brutes", date_reference = "2027-01-30")
           g27 <- entre(.html504(r27), "<h2 id='gel'>", "</table>")
           g_ln <- entre(h504$ln, "<h2 id='gel'>", "</table>")
           identical(r27$metadata$texte_applicable, "2026/269") &&
             identical(cle_val(g27, CLE_TEXTE_504), val_texte_504(r27)) &&
             !identical(cle_val(g27, CLE_TEXTE_504), cle_val(g_ln, CLE_TEXTE_504)) &&
             compte(g27, CLE_TEXTE_504) == 1L
         })
verifier("#504 rapport fige : en-tete, ordre horodatage, generation du rapport, date de reference, texte applicable, methode (docs/exigences.md, paragraphe 5.6)",
         {
           g <- entre(h504$ln, "<h2 id='gel'>", "</table>")
           i <- vapply(c("<td>Horodatage du calcul (run_engine)</td>",
                         "<td>Génération du présent rapport</td>",
                         paste0("<td>", CLE_DATE_504, "</td>"), paste0("<td>", CLE_TEXTE_504, "</td>"),
                         "<td>Méthode</td>"),
                       function(cle) as.numeric(regexpr(cle, g, fixed = TRUE)), numeric(1))
           all(i > 0) && !is.unsorted(i, strictly = TRUE)
         })
verifier("#504 rapport fige : section 4, lignes de la date, du texte applicable et des deux declarations, rendues comme table_parametre_standard() les produit (non declarees, declarees presente et absente)",
         all(vapply(names(h504), function(k) {
           r <- list(ln = res_ln, mw = res_mw, np = res_np504, cdd = res_cdd504)[[k]]
           s4 <- entre(h504[[k]], "<h2 id='parametre'>", "<h3>Chaîne de calibration</h3>")
           tp <- table_parametre_standard(r)
           lignes <- paste0("<tr><td>", .txt(tp$Grandeur), "</td><td>", .txt(tp$Valeur), "</td></tr>")
           decl <- grepl("(declaration)", tp$Grandeur, fixed = TRUE)
           sum(decl) == 2L && "Date de reference du calcul" %in% tp$Grandeur &&
             "Texte applicable au parametre standard" %in% tp$Grandeur &&
             all(vapply(lignes, grepl, NA, x = s4, fixed = TRUE)) &&
             identical(tp$Valeur[tp$Grandeur == "Date de reference du calcul"], DATE_REFERENCE_TESTS)
         }, logical(1))) && {
           # Valeurs declarees restituees (et non "non declaree") : moteur seul
           # source du libelle, compare a celui du calcul sans declaration.
           v <- function(r, g) { tp <- table_parametre_standard(r); tp$Valeur[tp$Grandeur == g] }
           g_np <- "Reassurance non proportionnelle en place (declaration)"
           g_cdd <- "Couverture pour developpements defavorables qualifiante (declaration)"
           !identical(v(res_np504, g_np), v(res_ln, g_np)) &&
             !identical(v(res_np504, g_cdd), v(res_ln, g_cdd)) &&
             !identical(v(res_cdd504, g_cdd), v(res_mw, g_cdd)) &&
             identical(res_np504$metadata$reassurance_np, TRUE) &&
             identical(res_np504$metadata$cdd_qualifiante, FALSE) &&
             identical(res_cdd504$metadata$cdd_qualifiante, FALSE)
         })

# Marges du test d'equivalence de la constante (revue de #263) : un objet
# lognormal sans theta_equiv (ou avec un delta_equiv vide) donne un rapport
# sans erreur et un tiret a la place de la marge, comme les autres champs de
# metadata absents.
CLE_EQUIV <- "Test d'\u00e9quivalence de la constante"
verifier("Rapport fige : marge theta_equiv absente -> tiret, sans erreur (revue de #263)",
         {
           r0 <- readRDS(file.path(.racine, "tests", "reference", "premium.rds"))
           r0$metadata$theta_equiv <- NULL
           f0 <- tempfile(fileext = ".html")
           ok0 <- tryCatch({
             rapport_html(r0, NULL, f0, interactif = FALSE, identite = idt); TRUE
           }, error = function(e) FALSE)
           h0 <- if (ok0) lire(f0) else ""; unlink(f0)
           ok0 && identical(cle_val(entre(h0, "<h2 id='gel'>", "</table>"), CLE_EQUIV),
                            .echap_html("marge = \u2013 de la perte moyenne (theta_equiv)"))
         })
verifier("Rapport fige : marge theta_equiv presente -> valeur inchangee (0,1, virgule decimale #236)",
         {
           f0 <- tempfile(fileext = ".html")
           rapport_html(res_ln, NULL, f0, interactif = FALSE, identite = idt)
           h0 <- lire(f0); unlink(f0)
           identical(cle_val(entre(h0, "<h2 id='gel'>", "</table>"), CLE_EQUIV),
                     "marge = 0,1 de la perte moyenne (theta_equiv)")
         })
verifier("Rapport fige : marge delta_equiv de longueur nulle -> tiret, sans erreur",
         {
           r0 <- readRDS(file.path(.racine, "tests", "reference", "premium.rds"))
           r0$metadata$delta_equiv <- numeric(0)
           f0 <- tempfile(fileext = ".html")
           ok0 <- tryCatch({
             rapport_html(r0, NULL, f0, interactif = FALSE, identite = idt); TRUE
           }, error = function(e) FALSE)
           h0 <- if (ok0) lire(f0) else ""; unlink(f0)
           ok0 && identical(cle_val(entre(h0, "<h2 id='gel'>", "</table>"), CLE_EQUIV),
                            .echap_html("marge Delta fix\u00e9e a priori = \u2013"))
         })

# Champ present mais NA (revue finale de #263) : tiret, et non "NA" ou
# "NA s". Mesure avant correction (14/10/2026) : reference premium avec
# duree_sec, alpha et bootstrap$granularite a NA -> "NA s", "NA", "NA".
CLE_GRAN <- paste("Granularit\u00e9 nominale d'une p-value Monte-Carlo unilat\u00e9rale,",
                  "1/(B+1) sur B nominal (bilat\u00e9rale : 2/(B_eff+1), par statistique,",
                  "colonne \u00ab granularit\u00e9 MC \u00bb du d\u00e9tail des tests)")
verifier("Rapport fige : duree_sec, alpha et granularite a NA -> tiret, ni \"NA\" ni \"NA s\" (revue de #263)",
         {
           r0 <- readRDS(file.path(.racine, "tests", "reference", "premium.rds"))
           r0$metadata$duree_sec <- NA_real_; r0$metadata$alpha <- NA_real_
           r0$bootstrap$granularite <- NA_real_
           f0 <- tempfile(fileext = ".html")
           ok0 <- tryCatch({
             rapport_html(r0, NULL, f0, interactif = FALSE, identite = idt); TRUE
           }, error = function(e) FALSE)
           h0 <- if (ok0) lire(f0) else ""; unlink(f0)
           g0 <- entre(h0, "<h2 id='gel'>", "</table>")
           ok0 && identical(unname(vapply(c("Dur\u00e9e du calcul", "Seuil alpha des verdicts", CLE_GRAN),
                                          cle_val, "", s = g0)), rep("\u2013", 3L))
         })
verifier(".ou_tiret() : NA scalaire -> tiret avant f(), valeur finie -> f(x), vecteur garde la regle de longueur (revue de #263)",
         identical(.ou_tiret(NA_real_, function(x) paste(.num_fr(x, "%.2f"), "s")), "\u2013") &&
           identical(.ou_tiret(NA, function(x) .num_fr(x, digits = 7)), "\u2013") &&
           identical(.ou_tiret(as.POSIXct(NA)), "\u2013") &&
           identical(.ou_tiret(6.137, function(x) paste(.num_fr(x, "%.2f"), "s")), "6,14 s") &&
           identical(.ou_tiret(c(1, NA), function(x) "deux"), "deux") &&
           identical(.ou_tiret(c(1, 2), function(x) c("a", "b")), "\u2013"))

## --- Granularite effective par ligne (#285, option (i)) ----------------------
# La colonne "granularite MC" du detail des tests est lue dans
# bootstrap$granularite_stat par granularite_lignes(), qui lit la statistique
# de la ligne dans la colonne mc_nom d'engine_table_tests() (#330, posee par
# add()). Verite independante : le mc_nom passe a add() pour chaque ligne,
# releve en enveloppant add() le temps d'un calcul (engine_registre_tests()
# de l'environnement global, restauree en sortie) sur le jeu de res_bmax
# (V3b arrete a B_max, granularites 1/98 et 2/98). L'enveloppe a pour
# environnement celui du moteur : add() y verifie son argument fonction
# (exists(..., environment(engine_registre_tests), inherits = FALSE)) ; son
# etat (.etat285) est donc pose dans cet environnement le temps du calcul,
# puis retire avec la restauration (la batterie source chaque fichier dans
# un environnement enfant, invisible depuis celui du moteur).
.mc_nom_lignes <- function(expr) {
  env <- environment(engine_registre_tests)
  etat <- new.env(); etat$orig <- engine_registre_tests; etat$vus <- list()
  enveloppe <- function(...) {
    r <- .etat285$orig(...); a <- r$add; e <- .etat285
    k <- length(e$vus) + 1L; e$vus[[k]] <- character(0)
    r$add <- function(...) {
      m <- list(...)$mc_nom
      e$vus[[k]] <- c(e$vus[[k]], if (is.null(m)) NA_character_ else m)
      a(...)
    }
    r
  }
  environment(enveloppe) <- env
  assign(".etat285", etat, envir = env)
  assign("engine_registre_tests", enveloppe, envir = env)
  on.exit({ assign("engine_registre_tests", etat$orig, envir = env)
            rm(".etat285", envir = env) }, add = TRUE)
  res <- expr
  list(res = res, mc_nom = etat$vus)
}
.erg285 <- engine_registre_tests
.m285 <- .mc_nom_lignes(.lancer_ln(.ln_j1$xt, res_bmax$donnees$yt))
.r285 <- .m285$res; .mc285 <- .m285$mc_nom[[length(.m285$mc_nom)]]
.tb285 <- engine_table_tests(.r285)
.g285 <- granularite_lignes(.tb285, .r285$bootstrap)
.vrai285 <- vapply(.mc285, function(m) if (is.na(m)) NA_real_
                   else unname(.r285$bootstrap$granularite_stat[[m]]), numeric(1), USE.NAMES = FALSE)
verifier("#285 : jeu de res_bmax rejoue a l'identique, un mc_nom releve par ligne",
         identical(.r285$bootstrap$granularite_stat, res_bmax$bootstrap$granularite_stat) &&
           length(.m285$mc_nom) == 1L && length(.mc285) == nrow(.tb285) &&
           identical(get("engine_registre_tests", envir = environment(.erg285)), .erg285) &&
           !exists(".etat285", envir = environment(.erg285), inherits = FALSE))
verifier("#285 : granularite_lignes() = granularite_stat de la statistique de chaque ligne (31 lignes depuis les retraits de LB1r, #303, et de LB1 et BP2, #302 ; 32 depuis l'ajout de la ligne de Bartels, #48), tiret sans statistique du bootstrap (16 depuis le retrait de Shapiro-Wilk a loi nulle simulee, #302 ; 17 depuis l'ajout de la ligne Student, #423 ; hors lignes de lecture conjointe de #297, en tiret)",
         identical(is.finite(.g285), is.finite(.vrai285)) &&
           identical(.g285[is.finite(.g285)], .vrai285[is.finite(.vrai285)]) &&
           sum(is.finite(.g285)) == 32L &&
           sum(!is.finite(.g285) & .tb285$fonction != "engine_p_famille") == 17L &&
           any(.tb285$fonction == "engine_p_famille") &&
           all(!is.finite(.g285[.tb285$fonction == "engine_p_famille"])) &&
           setequal(round(.g285[is.finite(.g285)] * 98), c(1, 2)))
verifier("#330 : colonne mc_nom d'engine_table_tests() = mc_nom passe a add() pour chaque ligne",
         identical(.tb285$mc_nom, unname(.mc285)))
verifier("#285, #330 : lignes a p Monte-Carlo externe (usp_lr_delta) en tiret, mc_nom NA",
         { k <- .tb285$fonction %in% c("usp_lr_delta", "usp_permutation_pente")
           any(k) && any(is.finite(.tb285$p_monte_carlo[k])) && all(is.na(.tb285$mc_nom[k])) &&
             all(is.na(.g285[k])) })
verifier("#285 : colonne granularite MC du detail apres p min MC, valeurs lues en %.3g, tiret sans boot",
         { d <- table_detail_groupe(.tb285, boot = .r285$bootstrap)
           d0 <- table_detail_groupe(.tb285)
           j <- match("p min MC", names(d))
           identical(names(d)[j + 1L], "granularité MC") &&
             identical(d[["granularité MC"]],
                       ifelse(is.finite(.g285), .num_fr(.g285, "%.3g"), "–")) &&
             all(c("0,0102", "0,0204") %in% d[["granularité MC"]]) &&
             all(d0[["granularité MC"]] == "–") &&
             identical(d[names(d) != "granularité MC"], d0[names(d0) != "granularité MC"]) })
# Avant #330, deux statistiques de meme p et de meme erreur Monte-Carlo
# rendaient l'appariement ambigu (tiret) : la lecture par mc_nom n'en depend
# plus ; seule la granularite de la statistique de la ligne compte.
verifier("#330 : granularite lue par mc_nom, independante des autres statistiques de meme p et de meme erreur",
         { b <- .r285$bootstrap; i <- which(is.finite(.g285))[1]; m <- .mc285[i]
           autre <- setdiff(names(b$p_mc), m)[1]
           b$p_mc[[autre]] <- b$p_mc[[m]]; b$err_mc[[autre]] <- b$err_mc[[m]]
           b$granularite_stat[[autre]] <- b$granularite_stat[[m]] + 0.5
           identical(granularite_lignes(.tb285, b)[i], .g285[i]) &&
             { b$granularite_stat[[m]] <- 0.25
               identical(granularite_lignes(.tb285, b)[i], 0.25) } })
verifier("#285, #330 : objet sans granularite_stat ou table sans colonne mc_nom -> tiret partout, sans erreur",
         { b <- .r285$bootstrap; b$granularite_stat <- NULL
           tbf <- .tb285; tbf$mc_nom <- NULL
           all(is.na(granularite_lignes(.tb285, b))) && all(is.na(granularite_lignes(tbf, .r285$bootstrap))) })
verifier("#330 : appariement retire, FONCTIONS_P_MC_EXTERNE absente de R/display_helpers.R ; granularite non finie -> tiret",
         { src <- readLines(file.path(.racine, "R", "display_helpers.R"), encoding = "UTF-8")
           b <- .r285$bootstrap; i <- which(is.finite(.g285))[1]
           b$granularite_stat[[.mc285[i]]] <- NA_real_
           !any(grepl("FONCTIONS_P_MC_EXTERNE", src, fixed = TRUE)) &&
             !exists("FONCTIONS_P_MC_EXTERNE") && is.na(granularite_lignes(.tb285, b)[i]) })
verifier("#330 : ligne a mc_nom renseigne mais p Monte-Carlo non finie -> tiret",
         { i <- which(is.finite(.g285))[1]; tbn <- .tb285; tbn$p_monte_carlo[i] <- NA_real_
           is.na(granularite_lignes(tbn, .r285$bootstrap)[i]) &&
             identical(granularite_lignes(tbn, .r285$bootstrap)[-i], .g285[-i]) })
verifier("#285 : rapport fige, colonne granularite MC dans le detail des tests retenus (section 5)",
         { f <- tempfile(fileext = ".html")
           rapport_html(res_bmax, NULL, f, interactif = FALSE, identite = idt)
           s5 <- entre(lire(f), "<h2 id='tests-retenus'>", "</section>")
           grepl("<th>granularité MC</th>", s5, fixed = TRUE) &&
             grepl("<td>0,0204</td>", s5, fixed = TRUE) })

## --- Tres petites p-values (#323) ----------------------------------------------
# fmt_p() : "%.4f" a partir de 1e-4, "%.3g" en deca ; meme formateur pour
# l'onglet Tests et le rapport fige. Valeurs de l'issue : p exacte de Pitman
# 1/40320 = 2,48e-05 et p asymptotique 2,95e-06 sur premium_interieur.
verifier("#323 : fmt_p(), %.4f a partir de 1e-4, %.3g en deca, tiret pour NA et Inf",
         identical(fmt_p(c(0.5, 1e-4, 9.99e-5, 1 / 40320, 2.95e-6, NA, Inf, 1)),
                   c("0,5000", "0,0001", "9,99e-05", "2,48e-05", "2,95e-06", "–", "–", "1,0000")))
# Revue finale de R16 : frontiere de 1e-4 sans saut (la bande [9,995e-5 ; 1e-4),
# arrondie a 1,00e-4, s'ecrit "0,0001" comme "%.4f" a 1e-4, sur toute
# plateforme : fmt_p() ne laisse pas la bibliotheque C choisir la notation,
# #479) et p = 0 exactement au format de la colonne, "0,0000" (et non "0").
# Les valeurs sous la bande gardent trois chiffres significatifs, zeros finaux
# supprimes ("1e-05", "1,5e-05", comme "%g").
verifier("#323 : fmt_p(), frontiere de 1e-4 sans saut, bande [9,995e-5 ; 1e-4) rendue 0,0001 sur toute plateforme (#479), p = 0 rendu 0,0000 (revue finale de R16)",
         { g <- c(0, 9.9949e-5, 9.9941e-5, 9.995e-5, 9.9951e-5, 9.9995e-5, 9.9999e-5,
                  9.99999e-5, 1e-4, 1.00049e-4, 1e-5, 1.5e-5, 9.9996e-6)
           att <- c("0,0000", "9,99e-05", "9,99e-05", "0,0001", "0,0001", "0,0001", "0,0001",
                    "0,0001", "0,0001", "0,0001", "1e-05", "1,5e-05", "1e-05")
           # Volet emule (#479) : sous Linux (glibc), l'ancien "%.3g" passait
           # aussi. Sous Windows, la notation de "%.3g" est choisie AVANT
           # l'arrondi, d'apres l'exposant de la valeur non arrondie
           # (exposant < -4 : notation e, "1e-04" pour 9,995e-5 ; sinon f) ;
           # les autres formats sont delegues a base::sprintf. fmt_p() est
           # copiee dans un environnement enfant de celui du fichier, ou
           # sprintf() et .num_fr() (qui appelle sprintf()) sont substitues.
           ev <- new.env(parent = environment(fmt_p))
           ev$sprintf <- function(fmt, x) {
             s <- base::sprintf(fmt, x)
             w <- rep_len(fmt, length(x)) == "%.3g" & is.finite(x) & x != 0 &
               floor(log10(abs(x))) < -4
             s[w] <- sub("\\.?0+e", "e", base::sprintf("%.2e", x[w]))
             s }
           ev$.num_fr <- .num_fr
           environment(ev$.num_fr) <- ev
           fmt_p_win <- fmt_p
           environment(fmt_p_win) <- ev
           identical(fmt_p(g), att) && identical(fmt_p_win(g), att) })
# p-value M1 de la note du graphique de l'ordonnee a l'origine (note_m1()) :
# meme formateur que l'onglet Tests (revue finale de R16) ; le survol plotly
# de plot_mw_origine() passe aussi par fmt_p() (non exerce sans plotly).
verifier("#323 : note_m1(), p-value M1 par fmt_p(), sans 0,0000 (revue finale de R16)",
         { nm <- note_m1(list(origine = data.frame(j = 1:3, p = c(0.3, 2.48e-5, 0.02),
                                                   plus_petite_p = c(FALSE, TRUE, FALSE))))
           grepl("<b>j = 2</b> (p = 2,48e-05)", nm, fixed = TRUE) && !grepl("0,0000", nm, fixed = TRUE) })
## --- Calculs retires de l'affichage (issue #404) ------------------------------
# plot_mw_origine(), note_m1() et plot_coupe_delta() lisent les champs poses
# par le moteur (mw_plots_data()$origine : niveau, bas, haut, exclut_zero,
# plus_petite_p ; engine_surface_objectif()$objectif_coupe) : aucun 1.96,
# aucun which.min, aucune comparaison a alpha dans leur source ; plus
# d'argument alpha.
src404 <- function(f) paste(deparse(f), collapse = "\n")
verifier("#404 : plot_mw_origine(), note_m1(), plot_coupe_delta() sans 1.96, which.min ni alpha dans leur source ; un seul argument pd",
         all(vapply(list(plot_mw_origine, note_m1, plot_coupe_delta), function(f) {
           sf <- src404(f)
           identical(names(formals(f)), "pd") && !grepl("1.96", sf, fixed = TRUE) &&
             !grepl("which.min", sf, fixed = TRUE) && !grepl("alpha", sf, fixed = TRUE)
         }, logical(1))))
verifier("#404 : plot_mw_origine() lit bas, haut, exclut_zero et niveau ; plot_coupe_delta() lit objectif_coupe",
         {
           so <- src404(plot_mw_origine); sc <- src404(plot_coupe_delta)
           all(vapply(c("d$bas", "d$haut", "d$exclut_zero", "d$niveau"), grepl, logical(1),
                      x = so, fixed = TRUE)) && grepl("S$objectif_coupe", sc, fixed = TRUE)
         })
verifier("#404, #432 (O2) : note_m1() (reserve2, B = 99) sans 'significative', niveau 90 % lu, parenthese du modele auxiliaire gaussien, plus petite p en j = 1, multiplicite et renvoi a la ligne M1 ; lettre et lecture de l'outil distinguees",
         {
           n <- note_m1(res_mw$plots_data)
           is.character(n) && length(n) == 1L && !grepl("significati", n, fixed = TRUE) &&
             grepl("l'intervalle de Student de a_j, de niveau nominal 90 % (exact sous le seul mod&egrave;le auxiliaire &agrave; erreurs gaussiennes ; couverture non &eacute;tablie &agrave; T = 8 sous le mod&egrave;le r&eacute;glementaire).", n, fixed = TRUE) &&
             grepl("marqu&eacute;es en rouge : simple rep&egrave;re de lecture, par colonne, sans verdict", n, fixed = TRUE) &&
             grepl("peut signaler une composante fixe", n, fixed = TRUE) &&
             grepl("<b>j = 1</b> (p = 0,0300)", n, fixed = TRUE) &&
             grepl("ne sont pas corrig&eacute;es pour la multiplicit&eacute;", n, fixed = TRUE) &&
             grepl("&laquo; Nullite de l'ordonnee a l'origine, colonne par colonne &raquo;", n, fixed = TRUE) &&
             any(vapply(res_mw$tests, function(x) identical(x$test, "Nullite de l'ordonnee a l'origine, colonne par colonne"),
                        logical(1))) &&
             grepl("et non lettre du texte", n, fixed = TRUE) && !grepl("r&egrave;glement impose", n, fixed = TRUE)
         })
verifier("#404 : note_m1(), colonne designee lue dans plus_petite_p (injection sur une colonne qui n'est pas le minimum) ; colonnes absentes -> phrases du niveau et de la plus petite p omises",
         {
           pdi <- res_mw$plots_data; pdi$origine$plus_petite_p <- pdi$origine$j == 3L
           pdo <- res_mw$plots_data; pdo$origine <- pdo$origine[, 1:8]
           ni <- note_m1(pdi); no <- note_m1(pdo)
           grepl(sprintf("<b>j = 3</b> (p = %s)", fmt_p(pdi$origine$p[pdi$origine$j == 3L])), ni, fixed = TRUE) &&
             !grepl("Plus petite p-value", no, fixed = TRUE) && !grepl("intervalle de Student", no, fixed = TRUE) &&
             grepl("multiplicit&eacute;", no, fixed = TRUE)
         })
op404 <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
vide404 <- list(
  orig = tryCatch({ plot_mw_origine(res_mw$plots_data); TRUE }, error = function(e) FALSE),
  coupe = tryCatch({ plot_coupe_delta(res_ln$plots_data); TRUE }, error = function(e) FALSE),
  orig_ancien = { pdo <- res_mw$plots_data; pdo$origine <- pdo$origine[, 1:8]
                  tryCatch({ plot_mw_origine(pdo); TRUE }, error = function(e) FALSE) },
  coupe_ancien = { pdc <- res_ln$plots_data; pdc$surface$objectif_coupe <- NULL
                   tryCatch({ plot_coupe_delta(pdc); TRUE }, error = function(e) FALSE) })
grDevices::dev.off(); options(op404)
verifier("#404 : plot_mw_origine() et plot_coupe_delta() (base R) sans erreur, y compris sur un resultat anterieur a #404 (champs absents)",
         all(unlist(vide404)))
if (requireNamespace("plotly", quietly = TRUE)) {
  # Branche plotly (#404) : titre « intervalle de Student, niveau nominal 90 %
  # (M1) » ; barres de l'intervalle bas -> haut tracees par segments, une
  # trace par couleur, celle de exclut_zero (COUL$trait si l'intervalle exclut
  # 0, COUL$pt sinon), comme les marqueurs.
  verifier("#404 : plot_mw_origine() (plotly) : titre au niveau nominal lu, barres bas/haut colorees selon exclut_zero, sans erreur ; plot_coupe_delta() (plotly) sans erreur",
           {
             d <- res_mw$plots_data$origine
             b <- plotly::plotly_build(plot_mw_origine(res_mw$plots_data))$x
             segs <- Filter(function(tr) identical(tr$mode, "lines") && !identical(tr$line$color, COUL$ref), b$data)
             seg_col <- function(cl) Filter(function(tr) identical(tr$line$color, cl), segs)
             ok_seg <- function(cl, k) {
               s1 <- seg_col(cl)
               if (!any(k)) return(!length(s1))
               y <- as.numeric(s1[[1]]$y)
               length(s1) == 1L && identical(sort(y[!is.na(y)]), sort(c(d$bas[k], d$haut[k])))
             }
             mk <- Filter(function(tr) identical(tr$mode, "markers"), b$data)
             identical(b$layout$title$text, paste0("Ordonnee a l'origine par colonne<br><sup>",
                                                   "intervalle de Student, niveau nominal 90 % (M1)</sup>")) &&
               ok_seg(COUL$trait, d$exclut_zero %in% TRUE) && ok_seg(COUL$pt, !(d$exclut_zero %in% TRUE)) &&
               length(mk) == 1L && identical(as.character(mk[[1]]$marker$color),
                                             ifelse(d$exclut_zero %in% TRUE, COUL$trait, COUL$pt)) &&
               !inherits(tryCatch(plotly::plotly_build(plot_coupe_delta(res_ln$plots_data)), error = function(e) e), "error")
           })
  # Injection (remarque de l'audit de #404) : exclut_zero NA partout (intervalle
  # non evaluable ou degenere), bornes NA sur une colonne, bas = haut = 0 sur
  # une autre. exclut_zero NA ne vaut pas TRUE (%in% TRUE) : toutes les barres
  # et tous les marqueurs prennent COUL$pt, aucune trace COUL$trait, sans erreur.
  verifier("#404 : plot_mw_origine() (plotly), exclut_zero NA, bornes NA sur une colonne et bas = haut = 0 sur une autre : sans erreur, tout en COUL$pt",
           {
             pdi <- res_mw$plots_data
             stopifnot(nrow(pdi$origine) >= 2L)
             pdi$origine$exclut_zero <- NA
             pdi$origine$bas[1L] <- NA_real_; pdi$origine$haut[1L] <- NA_real_
             pdi$origine$bas[2L] <- 0; pdi$origine$haut[2L] <- 0
             b <- tryCatch(plotly::plotly_build(plot_mw_origine(pdi))$x, error = function(e) e)
             if (inherits(b, "error")) return(paste("erreur :", conditionMessage(b)))
             segs <- Filter(function(tr) identical(tr$mode, "lines") && !identical(tr$line$color, COUL$ref), b$data)
             mk <- Filter(function(tr) identical(tr$mode, "markers"), b$data)
             length(segs) == 1L && identical(segs[[1]]$line$color, COUL$pt) &&
               length(mk) == 1L && all(as.character(mk[[1]]$marker$color) == COUL$pt) &&
               length(mk[[1]]$marker$color) == nrow(pdi$origine)
           })
} else cat("  [saute] plotly absent : branche plotly de l'intervalle de Student (#404) non exercee\n")
verifier("#323 : premium_interieur, Pitman et Fisher sans 0,0000 (synthese et detail)",
         { tbp <- engine_table_tests(readRDS(file.path(.racine, "tests", "reference", "premium_interieur.rds")))
           i <- grep("^Test de Pitman sur la pente", tbp$test); j <- grep("^Test de Fisher", tbp$test)
           sy <- table_synthese_groupe(tbp); de <- table_detail_groupe(tbp)
           length(i) == 1L && length(j) == 1L &&
             identical(sy[["p retenue"]][i], "2,48e-05") && identical(de[["p exacte"]][i], "2,48e-05") &&
             identical(de[["p asympt."]][i], "2,95e-06") && identical(de[["p asympt."]][j], "5,91e-06") &&
             !any(c(sy[["p retenue"]], de[["p exacte"]], de[["p asympt."]], de[["p Monte-Carlo"]]) == "0,0000") })

## --- Statistique qui est une probabilite : M = min p_ij (#353, Q-D1-Fm-10) ----
# STAT_NOMS_PROBABILITE (affichage) est confrontee au stat_nom du moteur sur
# reserve2 ; une statistique de la liste s'affiche par fmt_p() (5,2e-9 n'est
# plus "0,0000"), toutes les autres par fmt_nb(). M vaut 0,1033 sur reserve2
# (reference) : l'affichage y est inchange.
tb353 <- engine_table_tests(readRDS(file.path(.racine, "tests", "reference", "reserve2.rds")))
i353 <- which(tb353$test == .MW_LIGNE_CELLULE_ABERRANTE)
verifier("#353 : le nom_statistique de la ligne des cellules aberrantes de reserve2 appartient a STAT_NOMS_PROBABILITE",
         length(i353) == 1L && tb353$nom_statistique[i353] %in% STAT_NOMS_PROBABILITE)
verifier("#353 : reserve2, M = min p_ij s'affiche par fmt_p() en synthese, comme avant (valeur >= 1e-4, 4 decimales)",
         { sy <- table_synthese_groupe(tb353)
           m <- tb353$statistique[i353]
           identical(sy$Statistique[i353],
                     paste0("<code>M = min p_ij</code> = ", fmt_p(m))) &&
             identical(sy$Statistique[i353],
                       paste0("<code>M = min p_ij</code> = ", fmt_nb(m))) })
verifier("#353 : ligne fabriquee a M = 5,2e-9 : \"5,2e-09\" en synthese, jamais \"0,0000\" ; une autre statistique reste en fmt_nb()",
         { tbf <- tb353[c(i353, which(tb353$test != .MW_LIGNE_CELLULE_ABERRANTE & is.finite(tb353$statistique) & !is.na(tb353$nom_statistique))[1L]), ]
           tbf$statistique[1L] <- 5.2e-9; tbf$statistique[2L] <- 5.2e-9
           sy <- table_synthese_groupe(tbf)
           identical(sy$Statistique[1L], "<code>M = min p_ij</code> = 5,2e-09") &&
             identical(sy$Statistique[2L],
                       paste0("<code>", tbf$nom_statistique[2L], "</code> = 0,0000")) })

## --- Lignes de lecture conjointe (#297, annotation du 25/10/2026 de docs/specifications/fk-lecture-conjointe.md, point 7) -------
# STAT_NOMS_PROBABILITE confrontee au stat_nom du moteur (lignes de famille et
# ligne globale, res_ln et res_mw calcules par le moteur courant) ; vue
# Synthese : seconde ligne "p de famille (Monte-Carlo)" (ligne globale :
# "p globale (Monte-Carlo)", constat de la revue app-review) dans la cellule
# Statistique des seules lignes engine_p_famille a p_monte_carlo finie,
# "p retenue" et "Nature" a un tiret ; rien sous T-3b (p non calculee).
tb297 <- rbind(engine_table_tests(res_ln), engine_table_tests(res_mw))
k297 <- which(tb297$fonction == "engine_p_famille")
sous297 <- function(p, quoi) paste0("<br><span style='color:#5D6D7E;font-size:11px'>",
                              quoi, " (Monte-Carlo) = ", fmt_p(p),
                              " \u2014 diagnostic, aucune p retenue</span>")
verifier("#297 : les nom_statistique des lignes de lecture conjointe (famille et batterie) appartiennent a STAT_NOMS_PROBABILITE",
         length(k297) > 0L && all(tb297$nom_statistique[k297] %in% STAT_NOMS_PROBABILITE) &&
           setequal(unique(tb297$nom_statistique[k297]),
                    c("plus petite p Monte-Carlo de la famille", "plus petite p Monte-Carlo de la batterie")))
verifier("#297 : vue Synthese, seconde ligne p de famille (fmt_p) sur les seules lignes engine_p_famille, p retenue et Nature a un tiret",
         { sy <- table_synthese_groupe(tb297)
           autres <- setdiff(seq_len(nrow(tb297)), k297)
           all(is.finite(tb297$p_monte_carlo[k297])) &&
             identical(sy$Statistique[k297],
                       paste0("<code>", tb297$nom_statistique[k297], "</code> = ",
                              fmt_p(tb297$statistique[k297]),
                              sous297(tb297$p_monte_carlo[k297],
                                      ifelse(grepl("^p globale", tb297$test[k297]), "p globale", "p de famille")))) &&
             sum(grepl("p globale (Monte-Carlo)", sy$Statistique[k297], fixed = TRUE)) == 2L &&
             all(sy[["p retenue"]][k297] == "\u2013") && all(sy$Nature[k297] == "\u2013") &&
             !any(grepl("(Monte-Carlo) =", sy$Statistique[autres], fixed = TRUE)) })
verifier("#297 : vue Synthese, ligne de famille sous T-3b (p non calculee) : cellule Statistique a un tiret, sans seconde ligne",
         { tbf <- tb297[k297[1L], ]
           tbf$statistique <- NA_real_; tbf$p_monte_carlo <- NA_real_
           identical(table_synthese_groupe(tbf)$Statistique, "\u2013") })
verifier("#297 : GROUPES$LC, sous-titre (annotation du 25/10/2026 de docs/specifications/fk-lecture-conjointe.md, point 7)",
         identical(GROUPES$LC$sous,
                   paste0("plus petite p Monte-Carlo des tests de toutes les familles, ",
                          "situ\u00e9e dans sa loi sous le mod\u00e8le ajust\u00e9 (diagnostic sans verdict)")))

# Sous-titre du groupe M3 (texte de #441, sans renvoi a une issue) : fige la
# chaine affichee dans l'onglet Tests et le rapport fige (#472).
verifier("GROUPES$M3 : sous-titre fige (interpretation de l'outil pour (ii), Mack 1994) (#472)",
         identical(GROUPES$M3$sous,
                   paste0("ann\u00e9es de survenance ind\u00e9pendantes ; facteurs de ",
                          "d\u00e9veloppement successifs non corr\u00e9l\u00e9s ",
                          "(interpr\u00e9tation de l'outil pour (ii), Mack 1994)")))

# Sous-titres de H1, H2 et H4 (#685, textes d'actuary) : l'enonce est dit
# lecture de l'outil. Chaines figees, puis restituees par groupe_de() (lu par
# l'application) et par la section 5 du rapport fige, primes et reserve no 1.
sous685 <- c(
  "B." = paste0("E[Y_t] = beta \u00b7 x_t, sans constante, beta stable dans le temps ",
                "(lecture de l'outil)"),
  "C." = paste0("Var(Y_t) = sigma\u00b2 [(1-delta) \u00b7 xbar \u00b7 x_t + delta \u00b7 x_t\u00b2] ",
                "(lecture de l'outil)"),
  "E." = paste0("ind\u00e9pendance conditionnelle aux volumes (en section C, ",
                "factorisation s\u00e9quentielle), sans autocorr\u00e9lation ",
                "r\u00e9siduelle (lecture de l'outil, non du texte)"))
res_r1_685 <- run_engine(xt = xt, yt = yt, methode = "reserve1", segment = 1, annexe = "II",
                         B = 99, date_reference = DATE_REFERENCE_TESTS)
verifier("GROUPES : sous-titres de H1, H2 et H4 figes (lecture de l'outil) (#685)",
         all(vapply(names(sous685), function(k) identical(GROUPES[[k]]$sous, sous685[[k]]),
                    logical(1))))
verifier("#685 : groupe_de() des familles de H1, H2 et H4 rend le sous-titre fige, primes et reserve no 1",
         all(vapply(list(res_ln, res_r1_685), function(res) {
           f <- unique(engine_table_tests(res)$famille)
           f <- f[substr(f, 1, 2) %in% names(sous685)]
           setequal(substr(f, 1, 2), names(sous685)) &&
             all(vapply(f, function(x) identical(groupe_de(x)$sous, sous685[[substr(x, 1, 2)]]),
                        logical(1)))
         }, logical(1))))
verifier("#685 : section 5 du rapport fige, sous-titres de H1, H2 et H4 chacun une fois, primes et reserve no 1",
         all(vapply(list(res_ln, res_r1_685), function(res) {
           f <- tempfile(fileext = ".html")
           rapport_html(res, NULL, f, interactif = FALSE, identite = idt)
           sec <- entre(lire(f), "<section id='section-tests-retenus'>", "</section>")
           all(vapply(unname(sous685), function(x)
             compte(sec, paste0(">", .echap_html(x), "</div>")) == 1L, logical(1)))
         }, logical(1))))

## --- Virgule decimale des nombres affiches (issue #236) ------------------------
# .num_fr() ecrit le nombre comme avant (sprintf(fmt, x), ou format(x, digits)
# valeur par valeur) et ne change que le separateur decimal ; aucun espace des
# milliers. Notes, tables et rapport fige l'emploient ; les exports CSV et
# xlsx, hors champ, ne passent pas par display_helpers.R.
verifier(".num_fr() : signe, arrondi et nombre de chiffres du format d'origine, virgule decimale (#236)",
         identical(.num_fr(c(1.5349, -0.0031, 0, 12.25), "%+.2f"), c("+1,53", "-0,00", "+0,00", "+12,25")) &&
           identical(.num_fr(c(0.0300, 0.13289), "%.4f"), c("0,0300", "0,1329")) &&
           identical(.num_fr(-9.4321, "%+.1f"), "-9,4") && identical(.num_fr(0.5, "%.3f"), "0,500"))
verifier(".num_fr() : NA, NaN, Inf et -Inf ecrits comme par sprintf(), sans virgule (#236)",
         identical(.num_fr(c(NA, NaN, Inf, -Inf), "%.4f"), c("NA", "NaN", "Inf", "-Inf")) &&
           identical(.num_fr(c(NA, NaN, Inf, -Inf), "%+.2f"), c("NA", "NaN", "+Inf", "-Inf")) &&
           identical(.num_fr(NA, "%.4f"), "NA") && identical(.num_fr(numeric(0)), character(0)))
verifier(".num_fr() : grands nombres sans espace des milliers, notation scientifique conservee (#236)",
         identical(.num_fr(1234567.891, "%.2f"), "1234567,89") &&
           identical(.num_fr(123456789012, digits = 15), "123456789012") &&
           identical(.num_fr(c(2.5e-5, 1e-20, 4.96e-5), "%.3g"), c("2,5e-05", "1e-20", "4,96e-05")) &&
           identical(.num_fr(c(1e5, 0.1 + 0.2, 2766.61), digits = 15), c("1e+05", "0,3", "2766,61")))
verifier(".num_fr() : digits = 15 reproduit as.character(), digits = 7 reproduit format() valeur par valeur, entier accepte (#236)",
         {
           v <- c(104.2, 68.97, 1 / 3, 2 / 3 * 1e7, 1e-5, 1234567.891, 100000.5, 0.001, 1 / 1001)
           identical(.num_fr(v, digits = 15), sub(".", ",", as.character(v), fixed = TRUE)) &&
             identical(.num_fr(c(0.001, 1 / 1001), digits = 7), c("0,001", "0,000999001")) &&
             identical(.num_fr(2L, "%.4f"), "2,0000")
         })
# formatC(format = "g") complete a gauche une ecriture courte (" 123", " 0.1",
# "   0") ; .num_fr() ne le fait pas (espaces sans effet dans une cellule HTML).
verifier(".num_fr() : identique a formatC(decimal.mark = \",\") pour des nombres finis, format \"f\", et \"g\" aux espaces de tete pres (#236)",
         {
           v <- c(1.5349, -0.0031, 123.456789, 2.5e-5, 0.125, 0.149, 2 / 40320, 1e6 + 0.3)
           identical(.num_fr(v, "%.4f"), formatC(v, format = "f", digits = 4, decimal.mark = ",")) &&
             identical(.num_fr(v, "%+.2f"), formatC(v, format = "f", digits = 2, flag = "+", decimal.mark = ",")) &&
             identical(.num_fr(v, "%.3g"), trimws(formatC(v, format = "g", digits = 3, decimal.mark = ","))) &&
             identical(formatC(c(123, 0.1), format = "g", digits = 3), c(" 123", " 0.1"))
         })
# Formateur par defaut nomme (revue finale de #236) : meme sortie que
# l'ecriture repetee .num_fr(x, digits = getOption("digits")), qu'il remplace.
verifier(".num_fr_defaut() : identique a .num_fr(x, digits = getOption(\"digits\")), y compris sous digits = 4 (#236)",
         {
           v <- c(0.1, 0.001, 1 / 3, 104.2, 131.22, 1e-20, 1e5, NA, NaN, Inf)
           od <- options(digits = 4)
           d4 <- tryCatch(identical(.num_fr_defaut(v), .num_fr(v, digits = 4)) &&
                            identical(.num_fr_defaut(1 / 3), "0,3333"),
                          finally = options(od))
           d4 && identical(getOption("digits"), od$digits) &&
             identical(.num_fr_defaut(v), .num_fr(v, digits = getOption("digits"))) &&
             identical(.num_fr_defaut(1 / 3), "0,3333333") &&
             identical(.num_fr_defaut(integer(0)), character(0))
         })
verifier("Formateur par defaut : aucune ecriture .num_fr(..., digits = getOption(\"digits\")) hors de .num_fr_defaut() dans app.R et display_helpers.R (#236)",
         {
           n <- vapply(file.path(.racine, c("app.R", file.path("R", "display_helpers.R"))), function(f)
             length(grep("digits = getOption(\"digits\")", readLines(f, encoding = "UTF-8", warn = FALSE),
                         fixed = TRUE)), 0L)
           identical(unname(n), c(0L, 1L))
         })
# Espace insecable des milliers (revue finale de #236) : un nombre n'est pas
# coupe en fin de ligne d'une infobulle ou d'une graduation plotly.
verifier(".SEPARATEURS_PLOTLY : virgule decimale puis espace insecable U+00A0 (#236)",
         identical(utf8ToInt(.SEPARATEURS_PLOTLY), c(44L, 160L)))
verifier("fmt_nb(), fmt_p(), fmt_pc() : virgule decimale, tiret pour une valeur non finie (#236)",
         identical(fmt_p(c(0.05, NA, Inf)), c("0,0500", "\u2013", "\u2013")) &&
           identical(fmt_nb(c(-1.23456, 1e3), 2), c("-1,23", "1000,00")) &&
           identical(fmt_nb(1L), "1,0000") && identical(fmt_pc(0.1234), "12,3 %"))
# Note de l'issue : reference reserve2 (CI), cellule la plus influente
# (i = 1, j = 4), DFBETAS +1,53 et deplacement de f_4 de -0,30 %.
res_mw_ref <- readRDS(file.path(.racine, "tests", "reference", "reserve2.rds"))
res_ln_ref <- readRDS(file.path(.racine, "tests", "reference", "premium.rds"))
verifier("note_influence_mw() (reference reserve2) : \"(DFBETAS = +1,53)\" et \"-0,30 %\" de l'issue, aucun point decimal (#236)",
         {
           n <- note_influence_mw(res_mw_ref$plots_data)
           grepl("<b>(i = 1, j = 4)</b> (DFBETAS = +1,53)", n, fixed = TRUE) &&
             grepl("f_4 de <b>-0,30 %</b>", n, fixed = TRUE) && !grepl("[0-9]\\.[0-9]", n)
         })
verifier("note_m1() (res_mw), note_surface(), note_influence() (references) : virgule decimale, aucun point decimal (#236)",
         {
           n1 <- note_m1(res_mw$plots_data)
           ns <- note_surface(res_ln_ref$plots_data)$html
           ni <- note_influence(res_ln_ref$plots_data)
           grepl("de niveau nominal 90 %", n1, fixed = TRUE) && grepl("(p = 0,0300)", n1, fixed = TRUE) &&
             grepl("<b>au bord</b> (1,0000)", ns, fixed = TRUE) && grepl("(4/T = 0,500)", ni, fixed = TRUE) &&
             !any(grepl("[0-9]\\.[0-9]", c(n1, ns, ni)))
         })
# Rapport fige sur la reference premium, duree forgee (champ retire par
# nettoyer()) : echantillon de lignes de l'en-tete, du bloc du parametre (bornes
# d'intervalle separees par " ; ") et des tables ; OutDec restaure.
verifier("Rapport fige (reference premium) : en-tete, parametre, intervalle \"[a ; b]\" et calibration en virgule decimale, OutDec restaure (#236)",
         {
           r0 <- res_ln_ref; r0$metadata$duree_sec <- 6.137
           od <- getOption("OutDec")
           f0 <- tempfile(fileext = ".html")
           rapport_html(r0, NULL, f0, interactif = FALSE, identite = idt)
           h0 <- lire(f0); unlink(f0)
           gel <- entre(h0, "<h2 id='gel'>", "</table>")
           bloc <- entre(h0, "<div class='bloc'>", "<h3>")
           identical(getOption("OutDec"), od) &&
             identical(cle_val(gel, "Dur\u00e9e du calcul"), "6,14 s") &&
             identical(cle_val(gel, "Seuil alpha des verdicts"), "0,1") &&
             identical(cle_val(gel, "sigma standard"), "0,1") &&
             identical(cle_val(gel, CLE_EQUIV), "marge = 0,1 de la perte moyenne (theta_equiv)") &&
             grepl("<td>0,001</td>", gel, fixed = TRUE) &&
             grepl("sigma_USP = 0,1115</span>", bloc, fixed = TRUE) &&
             grepl("soit +11,5 % par rapport au param\u00e8tre standard de 0,1000", bloc, fixed = TRUE) &&
             grepl("90 % : [0,0752 ; 0,1370] &nbsp;|&nbsp; 95 % : [0,0712 ; 0,1416]", bloc, fixed = TRUE) &&
             !grepl("[0-9]\\.[0-9]", gsub("style='[^']*'", "", bloc)) &&
             grepl("<td>delta (parametre de melange)</td><td>1,00000</td>", h0, fixed = TRUE)
         })


## --- Graphique des facteurs Merz-Wuthrich : sigma_j et point J - 1 (#310) ----
# Panneaux f_j / sigma_j (Q-D1-Fm-9, forme retenue par app-review), point
# j = J - 1 designe par plots_data$facteurs$sigma_regle_minimum et legende T-5
# de la specification Fm a la lettre ; objet anterieur a #310 (sans la
# colonne) : serie "sigma_j", aucun point distingue.
spec310 <- readLines(file.path(.racine, "docs", "specifications", "fm-merz-wuthrich-restitution.md"),
                     encoding = "UTF-8")
t5_310 <- spec310[which(startsWith(spec310, "**T-5 (#310"))[1] + 1L]
t5_310 <- sub("^> `(.*)`$", "\\1", t5_310)
verifier("Graphique des facteurs : .LEGENDE_SIGMA_REGLE = texte T-5 de la specification Fm, a la lettre (#310)",
         identical(.LEGENDE_SIGMA_REGLE, t5_310))
pd310 <- res_mw$plots_data
pd310_ancien <- pd310; pd310_ancien$facteurs$sigma_regle_minimum <- NULL
# par() lu avant et apres le trace, sur le peripherique pdf(NULL) du releve.
leg310 <- function(pd, l = 480) {
  e <- new.env()
  r <- releve_base162(function() {
    e$avant <- graphics::par(c("mfrow", "mar", "oma", "xpd"))
    plot_mw_facteurs(pd)
    e$apres <- graphics::par(c("mfrow", "mar", "oma", "xpd"))
  }, largeur = l / 72, hauteur = 330 / 72)
  list(n = length(r$leg), texte = if (length(r$leg)) r$leg[[1]]$texte, rect = if (length(r$leg)) r$leg[[1]]$rect,
       usr = r$usr, par_restaure = identical(e$avant, e$apres))
}
verifier("Graphique des facteurs, base R (400, 480, 560 x 330 px) : legende sigma_j estime + T-5, sous le panneau du bas, par() restaure (#310)",
         all(vapply(c(400, 480, 560), function(l) {
           r <- leg310(pd310, l)
           r$n == 1L && identical(r$texte, c("sigma_j estime", .LEGENDE_SIGMA_REGLE)) &&
             r$rect$top < r$usr[3] && r$par_restaure
         }, TRUE)))
verifier("Graphique des facteurs, base R, objet sans sigma_regle_minimum : rendu sans erreur, serie legendee \"sigma_j\" seule (#310)",
         {
           r <- leg310(pd310_ancien)
           r$n == 1L && identical(r$texte, "sigma_j")
         })
# Reference f = 1 du panneau du haut (reserve d'app-review sur #310, jointe
# a #311) : ylim inclut 1, la droite h = 1 tombe dans la zone de trace meme
# quand tous les f_j sont au-dessus de 1,04. par("usr") releve a l'appel de
# abline(h = 1).
usr_f1 <- function(pd) {
  e <- new.env(); e$usr <- NULL
  ns <- asNamespace("graphics")
  suppressMessages(trace("abline", exit = bquote(if (identical(h, 1))
    assign("usr", graphics::par("usr"), envir = .(e))), where = ns, print = FALSE))
  on.exit(suppressMessages(untrace("abline", where = ns)))
  releve_base162(function() plot_mw_facteurs(pd), largeur = 480 / 72, hauteur = 330 / 72)
  e$usr
}
verifier("Graphique des facteurs, base R : reference f = 1 dans la zone de trace du panneau du haut, y compris quand tous les f_j > 1,04 (#311)",
         {
           pf <- pd310; pf$facteurs$f <- pf$facteurs$f + 0.3
           u0 <- usr_f1(pd310); u1 <- usr_f1(pf)
           min(pf$facteurs$f) > 1.04 && length(u0) == 4L && length(u1) == 4L &&
             u0[3] <= 1 && 1 <= u0[4] && u1[3] <= 1 && 1 <= u1[4]
         })
# Axe j gradue aux seules annees de developpement (constat C3 d'app-review,
# revue finale) : sur un triangle 5 x 5 (J = 4, j = 0..3), R graduait par
# 0,5. Appels de axis() a graduations explicites (at non NULL) releves
# pendant le trace base R : plot.default() appelle aussi axis(1) sans at,
# y compris sous xaxt = "n" (mesure), appels ecartes.
axes_j311 <- function(pd) {
  e <- new.env(); e$ax <- list()
  ns <- asNamespace("graphics")
  suppressMessages(trace("axis", exit = bquote(if (identical(side, 1) && !is.null(at))
    assign("ax", c(get("ax", envir = .(e)), list(list(at = at, labels = labels))), envir = .(e))),
    where = ns, print = FALSE))
  on.exit(suppressMessages(untrace("axis", where = ns)))
  releve_base162(function() plot_mw_facteurs(pd), largeur = 395 / 72, hauteur = 330 / 72)
  e$ax
}
verifier("Graphique des facteurs, base R : axe j gradue en d$j dans les deux panneaux (libelles en bas seulement), y compris J = 4 (#311)",
         all(vapply(list(pd310, local({ p <- pd310; p$facteurs <- p$facteurs[p$facteurs$j <= 3, ]; p })),
                    function(pd) {
           ax <- axes_j311(pd)
           length(ax) == 2L && identical(as.numeric(ax[[1]]$at), as.numeric(pd$facteurs$j)) &&
             identical(ax[[1]]$labels, FALSE) &&
             identical(as.numeric(ax[[2]]$at), as.numeric(pd$facteurs$j)) && isTRUE(ax[[2]]$labels)
         }, TRUE)))
verifier("Graphique des facteurs : losange J - 1 d'une couleur distincte de la reference f = 1 (COUL$regle != COUL$trait) (#310)",
         is.character(COUL$regle) && !identical(COUL$regle, COUL$trait))
if (requireNamespace("plotly", quietly = TRUE)) {
  b310 <- function(pd) suppressWarnings(plotly::plotly_build(plot_mw_facteurs(pd)))$x
  # Nom de trace plotly de T-5 coupe par <br> apres "regle de minimum"
  # (reserve d'app-review sur #310, jointe a #311) : compare a T-5 une fois
  # <br> remplace par une espace.
  verifier("Graphique des facteurs, plotly : deux sous-graphiques a axe j partage, f_j en haut, sigma_j (axe depuis 0) et T-5 en bas, legende verticale sous le trace (#310, #736)",
           {
             b <- b310(pd310); L <- b$layout
             nm <- vapply(b$data, function(t) if (is.null(t$name)) "" else t$name, "")
             nm <- gsub("<br>", " ", nm, fixed = TRUE)
             ya <- vapply(b$data, function(t) t$yaxis, "")
             xa <- vapply(b$data, function(t) t$xaxis, "")
             j1 <- b$data[[which(nm == .LEGENDE_SIGMA_REGLE)]]
             length(b$data) == 4L && all(xa == "x") &&
               identical(ya[nm == "f_j"], "y") && identical(ya[nm == "sigma_j estime"], "y2") &&
               identical(ya[nm == .LEGENDE_SIGMA_REGLE], "y2") &&
               identical(as.numeric(j1$x), as.numeric(pd310$facteurs$j[pd310$facteurs$sigma_regle_minimum])) &&
               identical(j1$marker$color, COUL$regle) &&
               min(unlist(L$yaxis$domain)) > max(unlist(L$yaxis2$domain)) &&
               identical(unlist(L$yaxis2$range)[1], 0) &&
               identical(L$legend$orientation, "v") && identical(L$legend$y, -0.45)
           })
  verifier("Graphique des facteurs, plotly : legende T-5 coupee en deux lignes apres 'regle de minimum' (largeur < 395 px, #311)",
           {
             b <- b310(pd310)
             nm <- vapply(b$data, function(t) if (is.null(t$name)) "" else t$name, "")
             k <- grep("<br>", nm, fixed = TRUE)
             length(k) == 1L && grepl("regle de minimum<br>(annexe", nm[k], fixed = TRUE) &&
               identical(gsub("<br>", " ", nm[k], fixed = TRUE), .LEGENDE_SIGMA_REGLE)
           })
  verifier("Graphique des facteurs, plotly, objet sans sigma_regle_minimum : trois traces, serie \"sigma_j\" sur tous les j (#310)",
           {
             b <- b310(pd310_ancien)
             nm <- vapply(b$data, function(t) if (is.null(t$name)) "" else t$name, "")
             nm <- gsub("<br>", " ", nm, fixed = TRUE)
             length(b$data) == 3L && !(.LEGENDE_SIGMA_REGLE %in% nm) &&
               identical(as.numeric(b$data[[which(nm == "sigma_j")]]$x), as.numeric(pd310$facteurs$j))
           })
} else {
  cat("  [saute] plotly absent : sous-graphiques plotly du graphique des facteurs non exerces (#310).\n")
}

## --- Graphique des facteurs et formule d'un trapeze I > J (#567) -------------
# Etape 6 de S6, C2 (consigne d'architect, par. 1.3, points 5 et 6 ; textes
# (t3) et (t4) de T0). Ecrit quand run_engine() refusait encore un trapeze
# (garde MW-04, levee par C3) : plots_data est construit par les fonctions
# internes du moteur sur le 8 x 6
# tire des colonnes j0 a j5 de triangle_mw.csv. Second point J - 1 (losange
# creux, pch 5) en (J - 1, sigma_residus) ; legendes lues dans
# pd$usage_sigma ; axe des sigma_j etendu au point direct ; colonnes absentes
# ou drapeau FALSE (carre) : rendu de #310 inchange (tests ci-dessus).
pd567 <- local({
  a <- mw_ajuster(tri[, 1:6])
  mw_plots_data(a, mw_residus(a), list(sigma_boot = numeric(0)), mw_msep(a), alpha = 0.10)
})
# Releve base R : legendes et points traces (pch, abscisses, ordonnees),
# bords de la legende en coordonnees du peripherique (ndc) pris a l'appel de
# legend(), avant la restauration de par() par plot_mw_facteurs().
releve567 <- function(pd, l) {
  e <- new.env(); e$pts <- list(); e$leg <- NULL
  ns <- asNamespace("graphics")
  suppressMessages({
    trace("legend", exit = bquote(if (isTRUE(plot)) {
      rr <- returnValue()$rect
      assign("leg", list(texte = legend,
        ndc = c(graphics::grconvertX(c(rr$left, rr$left + rr$w), "user", "ndc"),
                graphics::grconvertY(c(rr$top - rr$h, rr$top), "user", "ndc"))), envir = .(e))
    }), where = ns, print = FALSE)
    trace("points.default", exit = bquote(assign("pts", c(get("pts", envir = .(e)),
      list(list(x = x, y = y, pch = list(...)$pch, usr = graphics::par("usr")))), envir = .(e))),
      where = ns, print = FALSE)
  })
  on.exit(suppressMessages({ untrace("legend", where = ns); untrace("points.default", where = ns) }))
  option <- options(usp.graphiques_base = TRUE)
  grDevices::pdf(NULL, width = l / 72, height = 330 / 72)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  plot_mw_facteurs(pd)
  # Points de la legende (sous le panneau du bas, y < usr[3]) ecartes.
  list(leg = e$leg, pts = Filter(function(p) p$y[1] >= p$usr[3], e$pts))
}
# Legendes du cas "simulation" : colonne J-1 du 8 x 6 non degeneree, simulee
# avec l'estimateur direct depuis la variante V2 de #612.
verifier("Graphique des facteurs, trapeze 8 x 6 : colonnes du moteur presentes, un seul drapeau direct en j = J - 1 = 4, sigma_residus distinct de sigma en ce point, legendes du cas simulation (#567, #612)",
         identical(pd567$facteurs$sigma_residus_direct, c(FALSE, FALSE, FALSE, FALSE, TRUE)) &&
           pd567$facteurs$sigma_residus[5] != pd567$facteurs$sigma[5] &&
           identical(pd567$usage_sigma, MW_USAGE_SIGMA_SIMULATION))
verifier("Graphique des facteurs, base R, trapeze 8 x 6 (395 et 480 x 330 px) : losange plein (sigma) et losange creux (sigma_residus) en j = 4, trois entrees de legende lues dans usage_sigma, legende dans le peripherique (#567)",
         all(vapply(c(395, 480), function(l) {
           r <- releve567(pd567, l); f <- pd567$facteurs
           p23 <- Filter(function(p) identical(p$pch, 23), r$pts)
           p5 <- Filter(function(p) identical(p$pch, 5), r$pts)
           length(p23) == 1L && length(p5) == 1L &&
             identical(as.numeric(p23[[1]]$x), 4) && identical(p23[[1]]$y, f$sigma[5]) &&
             identical(as.numeric(p5[[1]]$x), 4) && identical(p5[[1]]$y, f$sigma_residus[5]) &&
             identical(r$leg$texte, c("sigma_j estime", unname(pd567$usage_sigma[["sigma"]]),
                                      unname(pd567$usage_sigma[["sigma_residus"]]))) &&
             !(.LEGENDE_SIGMA_REGLE %in% r$leg$texte) &&
             all(r$leg$ndc >= 0) && all(r$leg$ndc <= 1)
         }, TRUE)))
verifier("Graphique des facteurs, base R : axe des sigma_j etendu au sigma direct quand il depasse tous les sigma (8 x 6, sigma_residus[J] force a 2) (#567)",
         {
           p <- pd567; p$facteurs$sigma_residus[5] <- 2
           r <- releve567(p, 480)
           p5 <- Filter(function(q) identical(q$pch, 5), r$pts)
           max(p$facteurs$sigma) < 2 && length(p5) == 1L && p5[[1]]$usr[4] >= 2
         })
verifier("Graphique des facteurs, base R : sans sigma_residus_direct, ou sans usage_sigma, aucun second point et legende T-5 (#567)",
         all(vapply(list(local({ p <- pd567; p$facteurs$sigma_residus_direct <- NULL; p }),
                         local({ p <- pd567; p$facteurs$sigma_residus <- NULL
                                 p$facteurs$sigma_residus_direct <- NULL; p }),
                         local({ p <- pd567; p$usage_sigma <- NULL; p })), function(p) {
           r <- releve567(p, 480)
           !any(vapply(r$pts, function(q) identical(q$pch, 5), TRUE)) &&
             identical(r$leg$texte, c("sigma_j estime", .LEGENDE_SIGMA_REGLE))
         }, TRUE)))
verifier("Graphique des facteurs, base R, carre (reference reserve2) : drapeau direct FALSE partout, aucun second point, legende T-5 (#567)",
         {
           r <- releve567(pd310, 395)
           identical(pd310$facteurs$sigma_residus_direct, rep(FALSE, nrow(pd310$facteurs))) &&
             !any(vapply(r$pts, function(q) identical(q$pch, 5), TRUE)) &&
             identical(r$leg$texte, c("sigma_j estime", .LEGENDE_SIGMA_REGLE))
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("Graphique des facteurs, plotly, trapeze 8 x 6 : losange plein et losange creux en j = 4, noms lus dans usage_sigma coupes au premier \" : \", axe des sigma_j etendu (#567)",
           {
             b <- b310(pd567)
             nm <- vapply(b$data, function(t) if (is.null(t$name)) "" else t$name, "")
             u <- pd567$usage_sigma
             k1 <- which(nm == sub(" : ", "<br>", u[["sigma"]], fixed = TRUE))
             k2 <- which(nm == sub(" : ", "<br>", u[["sigma_residus"]], fixed = TRUE))
             p <- pd567; p$facteurs$sigma_residus[5] <- 2
             b2 <- b310(p)
             length(b$data) == 5L && length(k1) == 1L && length(k2) == 1L &&
               identical(as.numeric(b$data[[k1]]$x), 4) &&
               identical(as.numeric(b$data[[k1]]$y), pd567$facteurs$sigma[5]) &&
               identical(b$data[[k1]]$marker$symbol, "diamond") &&
               identical(as.numeric(b$data[[k2]]$x), 4) &&
               identical(as.numeric(b$data[[k2]]$y), pd567$facteurs$sigma_residus[5]) &&
               identical(b$data[[k2]]$marker$symbol, "diamond-open") &&
               identical(b$data[[k2]]$yaxis, "y2") &&
               !any(gsub("<br>", " ", nm, fixed = TRUE) == .LEGENDE_SIGMA_REGLE) &&
               unlist(b2$layout$yaxis2$range)[2] >= 2
           })
  verifier("Graphique des facteurs, plotly, carre (reference reserve2) : quatre traces, aucun losange creux (#567)",
           {
             b <- b310(pd310)
             sy <- vapply(b$data, function(t) if (is.null(t$marker$symbol)) "" else t$marker$symbol, "")
             length(b$data) == 4L && !("diamond-open" %in% sy)
           })
} else {
  cat("  [saute] plotly absent : second point plotly d'un trapeze non exerce (#567).\n")
}
# Formule (texte (t4) de T0, corrige par regulatory) : objet reserve2 dont
# metadata$J est force a 5 (I = 7) ; texte_formule() ne lit que
# res$metadata et res$parametre_final, ce qui suffit a exercer la variante
# du trapeze sans second appel de run_engine() (qui calcule un trapeze
# depuis la levee de MW-04, f9eaff7) ; le carre garde a l'octet le texte
# d'avant #567, recompose ici par l'ancien gabarit.
verifier("texte_formule(), carre reserve2 : texte d'avant #567 a l'octet (#567)",
         identical(texte_formule(res_mw), sprintf(paste(
           "Formule appliquee (annexe XVII, section D, paragraphe 4) :",
           "sigma_USP = c x racine(MSEP) / R + (1-c) x sigma_standard,",
           "où R = somme_i (C^(i,J) - C(i,I-i)) est la reserve chain-ladder totale,",
           "sans correction de taille finie, avec c = %.0f %% (bareme %s, duree %d ans)."),
           100 * res_mw$parametre_final$credibilite, res_mw$metadata$bareme,
           as.integer(res_mw$metadata$T))) &&
           identical(res_mw$metadata$I, res_mw$metadata$J))
verifier("texte_formule(), trapeze I = 7 > J = 5 : texte (t4), C(i,min(I-i,J)), annees i = 0 a 2 sans contribution (#567)",
         {
           r <- res_mw; r$metadata$J <- 5L
           identical(texte_formule(r), paste0(
             "Formule appliquee (annexe XVII, section D, paragraphe 4) : ",
             "sigma_USP = c x racine(MSEP) / R + (1-c) x sigma_standard, ",
             "où R = somme_i (C^(i,J) - C(i,min(I-i,J))) est la reserve chain-ladder totale ",
             "(min(I-i,J) : convention de l'outil pour I > J, le texte ecrivant C(i,I-i)), ",
             "a laquelle les annees d'accident i = 0 a 2, observees jusqu'a J, ne contribuent pas, ",
             "sans correction de taille finie, avec c = 59 % (bareme long, duree 8 ans)."))
         })
verifier("texte_formule(), objet reserve2 sans I ni J : texte du carre (#567)",
         {
           r <- res_mw; r$metadata$I <- NULL; r$metadata$J <- NULL
           identical(texte_formule(r), texte_formule(res_mw))
         })


## --- Nuages de residus Merz-Wuthrich : moyennes par groupe (#312) ------------
# Moyennes et effectifs lus dans plots_data$residus_acc_groupes et
# residus_cal_groupes (Q-D1-Fm-2) ; legendes et infobulles : texte T-2 de la
# specification Fm, a la lettre. Objet anterieur a #312 (tables absentes) :
# nuage seul, sans legende.
i_t2 <- which(startsWith(spec310, "**T-2 (#312"))[1]
t2_leg <- regmatches(spec310[i_t2 + 1L], gregexpr("`[^`]*`", spec310[i_t2 + 1L]))[[1]]
t2_leg <- gsub("`", "", t2_leg, fixed = TRUE)
t2_inf <- regmatches(spec310[i_t2 + 2L], gregexpr("`[^`]*`", spec310[i_t2 + 2L]))[[1]]
t2_inf <- gsub("^`\"?|\"?`$", "", t2_inf)
verifier("Nuages de residus : legendes et infobulles des moyennes = texte T-2 de la specification Fm, a la lettre (#312)",
         length(t2_leg) == 2L && length(t2_inf) == 2L &&
           identical(c(.LEGENDE_MOYENNE_ACC, .LEGENDE_MOYENNE_CAL), t2_leg) &&
           identical(.INFOBULLE_MOYENNE_ACC, t2_inf[1]) &&
           identical(t2_inf[2], "i + j = %{x}") &&
           identical(.INFOBULLE_MOYENNE_CAL, sub("i = %{x}", "i + j = %{x}", t2_inf[1], fixed = TRUE)))
pd312 <- res_mw$plots_data
pd312_ancien <- pd312; pd312_ancien$residus_acc_groupes <- NULL; pd312_ancien$residus_cal_groupes <- NULL
# Releve, dans l'ordre d'appel, des points traces (graphics::points.default :
# pch et cex) et des textes de marge (graphics::mtext), en plus des
# legendes. legend() trace aussi son symbole par points() (pch 23, cex 0,75) :
# les losanges des moyennes sont les appels pch 23, cex 1,5 ; les residus,
# les appels pch 19.
rel312 <- function(f, l = 480) {
  e <- new.env(); e$pts <- list(); e$mt <- list()
  ns <- asNamespace("graphics")
  suppressMessages({
    trace("points.default", exit = bquote(assign("pts", c(get("pts", envir = .(e)),
      list(list(x = x, y = y, pch = list(...)$pch, cex = list(...)$cex))), envir = .(e))),
      where = ns, print = FALSE)
    trace("mtext", exit = bquote(assign("mt", c(get("mt", envir = .(e)),
      list(list(text = text, at = at, side = side, cex = cex))), envir = .(e))), where = ns, print = FALSE)
  })
  on.exit(suppressMessages({ untrace("points.default", where = ns); untrace("mtext", where = ns) }))
  r <- releve_base162(f, largeur = l / 72, hauteur = 330 / 72)
  los <- Filter(function(p) identical(p$pch, 23) && identical(p$cex, 1.5), e$pts)
  k_los <- which(vapply(e$pts, function(p) identical(p$pch, 23) && identical(p$cex, 1.5), TRUE))
  k_res <- which(vapply(e$pts, function(p) identical(p$pch, 19), TRUE))
  c(r, list(pts = los, k_los = k_los, k_res = k_res, mt = e$mt))
}
# Effectifs ecrits seuls en marge haute, a l'abscisse de chaque groupe,
# precedes de l'intitule "n :" (reprise de #312, app-review R2).
marge_n312 <- function(r, g, cle) {
  mt <- Filter(function(m) identical(m$side, 3), r$mt)
  length(mt) == 2L && identical(mt[[1]]$text, as.character(g$n)) &&
    identical(as.numeric(mt[[1]]$at), as.numeric(g[[cle]])) && identical(mt[[2]]$text, "n :")
}
verifier("Nuages de residus, base R (395, 480 et 560 x 330 px) : moyennes par groupe tracees aux valeurs de plots_data, AVANT les residus, effectifs en marge haute, legende T-2 sous le trace (#312)",
         all(vapply(c(395, 480, 560), function(l) {
           ra <- rel312(function() plot_mw_residus_acc(pd312), l)
           rc <- rel312(function() plot_mw_residus_cal(pd312), l)
           g_a <- pd312$residus_acc_groupes; g_c <- pd312$residus_cal_groupes
           length(ra$leg) == 1L && identical(ra$leg[[1]]$texte, .LEGENDE_MOYENNE_ACC) &&
             ra$leg[[1]]$rect$top < ra$usr[3] &&
             length(rc$leg) == 1L && identical(rc$leg[[1]]$texte, .LEGENDE_MOYENNE_CAL) &&
             rc$leg[[1]]$rect$top < rc$usr[3] &&
             length(ra$pts) == 1L && identical(as.numeric(ra$pts[[1]]$x), as.numeric(g_a$i)) &&
             identical(ra$pts[[1]]$y, g_a$moyenne) &&
             length(rc$pts) == 1L && identical(as.numeric(rc$pts[[1]]$x), as.numeric(g_c$calendrier)) &&
             identical(rc$pts[[1]]$y, g_c$moyenne) &&
             length(ra$k_res) == 1L && ra$k_los < ra$k_res &&
             length(rc$k_res) == 1L && rc$k_los < rc$k_res &&
             marge_n312(ra, g_a, "i") && marge_n312(rc, g_c, "calendrier")
         }, TRUE)))
verifier("Nuages de residus, base R, objet sans tables de groupes : nuage seul, ni legende, ni moyenne, ni effectif (#312)",
         {
           ra <- rel312(function() plot_mw_residus_acc(pd312_ancien))
           rc <- rel312(function() plot_mw_residus_cal(pd312_ancien))
           length(ra$leg) == 0L && length(ra$pts) == 0L && length(rc$leg) == 0L && length(rc$pts) == 0L &&
             length(ra$mt) == 0L && length(rc$mt) == 0L
         })
# Police des effectifs reduite au-dela de .NB_GROUPES_EFFECTIF_REDUIT
# groupes (reserve M1 de l'audit de #312) : table residus_acc_groupes
# fictive de 15 lignes (I = 15), contre les 7 groupes de reserve2.
verifier("Nuages de residus, base R : effectifs et 'n :' en cex 0,6 au-dela de .NB_GROUPES_EFFECTIF_REDUIT groupes (15 lignes), 0,7 en deca (reserve2, 7 groupes) (#312)",
         {
           pd15 <- pd312
           pd15$residus_acc <- data.frame(i = 0:14, residu = seq(-1, 1, length.out = 15))
           pd15$residus_acc_groupes <- data.frame(i = 0:14, n = rep(1L, 15), moyenne = pd15$residus_acc$residu)
           cex3 <- function(r) vapply(Filter(function(m) identical(m$side, 3), r$mt), function(m) m$cex, 0)
           c15 <- cex3(rel312(function() plot_mw_residus_acc(pd15)))
           c7 <- cex3(rel312(function() plot_mw_residus_acc(pd312)))
           nrow(pd15$residus_acc_groupes) > .NB_GROUPES_EFFECTIF_REDUIT &&
             nrow(pd312$residus_acc_groupes) <= .NB_GROUPES_EFFECTIF_REDUIT &&
             identical(c15, c(0.6, 0.6)) && identical(c7, c(0.7, 0.7))
         })
verifier("Nuages de residus : affichage sans calcul, moyennes lues dans plots_data (aucun mean(), tapply() ni stats:: dans le code des nuages) (#312)",
         {
           corps <- paste(c(deparse(.nuage_moyennes), deparse(.groupes_nuage),
                            deparse(plot_mw_residus_acc), deparse(plot_mw_residus_cal)), collapse = "\n")
           !grepl("mean\\(|tapply\\(|aggregate\\(|stats::", corps)
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  b312 <- function(p) suppressWarnings(plotly::plotly_build(p))$x
  verifier("Nuages de residus, plotly : trace des moyennes (losange, customdata = n, infobulle T-2) avant les residus, legende horizontale sous le trace (#312)",
           {
             ok1 <- function(b, g, cle, leg, inf) {
               nm <- vapply(b$data, function(t) if (is.null(t$name)) "" else t$name, "")
               k <- which(nm == leg)
               length(k) == 1L && {
                 t <- b$data[[k]]
                 identical(as.numeric(t$x), as.numeric(g[[cle]])) && identical(as.numeric(t$y), g$moyenne) &&
                   identical(as.numeric(t$customdata), as.numeric(g$n)) &&
                   # unique(as.character()) : plotly 4.10.4 renvoie un vecteur repete
                   # (longueur 7) porteur de l'attribut apiSrc (#389).
                   length(t$hovertemplate) %in% c(1L, length(t$x)) &&
                   identical(unique(as.character(t$hovertemplate)), paste0(inf, "<extra></extra>")) &&
                   identical(t$marker$symbol, "diamond")
               } && isTRUE(b$layout$showlegend) && identical(b$layout$legend$orientation, "h") &&
                 b$layout$legend$y < 0 &&
                 # Trace des moyennes avant celle des residus (dernier trace) :
                 # residus dessines au-dessus des losanges.
                 k < length(b$data) && identical(b$data[[length(b$data)]]$showlegend, FALSE)
             }
             ok1(b312(plot_mw_residus_acc(pd312)), pd312$residus_acc_groupes, "i",
                 .LEGENDE_MOYENNE_ACC, .INFOBULLE_MOYENNE_ACC) &&
               ok1(b312(plot_mw_residus_cal(pd312)), pd312$residus_cal_groupes, "calendrier",
                   .LEGENDE_MOYENNE_CAL, .INFOBULLE_MOYENNE_CAL)
           })
} else {
  cat("  [saute] plotly absent : trace plotly des moyennes par groupe non exerce (#312).\n")
}


## --- QQ-plot Merz-Wuthrich des residus redresses (#311) ---------------------
# Option (c) de Q-D1-Fm-4 et Q-D1-Fm-5 : points lus dans plots_data$qqnorm
# (r / sqrt(1 - h)), droite lue dans plots_data$qqline (y = x, posee par le
# moteur) dans les deux rendus ; titre, axes et note : texte T-3 de la
# specification Fm, a la lettre (la note, coupee en lignes a l'affichage, est
# recomposee par une espace ; le titre, coupe en deux lignes avant
# "(M5, diagnostic)", aussi). Droite pleine, epaisseur 2, COUL$trait, comme
# plot_qqnorm(). Objet sans qqline (version anterieure du moteur) : .vide()
# avec un message fixe.
i_t3 <- which(startsWith(spec310, "**T-3 (#311"))[1]
bq311 <- function(l) gsub("`", "", regmatches(l, gregexpr("`[^`]*`", l))[[1]], fixed = TRUE)
t3_titre <- bq311(spec310[i_t3 + 1L]); t3_axes <- bq311(spec310[i_t3 + 2L])
t3_note <- sub("^ *> `(.*)`$", "\\1", spec310[i_t3 + 4L])
verifier("QQ-plot MW : titre, axes et note = texte T-3 de la specification Fm, a la lettre (#311)",
         length(t3_titre) == 1L && length(t3_axes) == 2L &&
           startsWith(t3_note, "droite y = x : variance unitaire") &&
           identical(.TITRE_MW_QQ, t3_titre) && identical(c(.AXE_X_MW_QQ, .AXE_Y_MW_QQ), t3_axes) &&
           identical(.NOTE_MW_QQ, t3_note))
pd311 <- res_mw$plots_data
pd311_ancien <- pd311; pd311_ancien$qqline <- NULL
# Releve du trace base R : points (plot.xy, appele par plot.default() ; un
# trace de plot.default lui-meme ne releve aucun appel quand ce fichier est
# execute en entier, mesure, cause non etablie), droites (abline), titres et
# intitules des axes
# (title, appele aussi par plot.default()) et textes de marge (mtext).
rel311 <- function(pd, l = 560) {
  e <- new.env(); e$pl <- list(); e$ab <- list(); e$ti <- list(); e$mt <- list()
  ns <- asNamespace("graphics")
  suppressMessages({
    trace("plot.xy", tracer = bquote(assign("pl", c(get("pl", envir = .(e)),
      list(list(x = xy$x, y = xy$y))), envir = .(e))), where = ns, print = FALSE)
    trace("abline", exit = bquote(assign("ab", c(get("ab", envir = .(e)),
      list(list(a = a, b = b, lwd = list(...)$lwd, lty = list(...)$lty, col = list(...)$col))),
      envir = .(e))), where = ns, print = FALSE)
    trace("title", exit = bquote(assign("ti", c(get("ti", envir = .(e)),
      list(list(main = main, xlab = xlab, ylab = ylab))), envir = .(e))), where = ns, print = FALSE)
    trace("mtext", exit = bquote(assign("mt", c(get("mt", envir = .(e)),
      list(list(text = text, side = side))), envir = .(e))), where = ns, print = FALSE)
  })
  on.exit(suppressMessages(for (f in c("plot.xy", "abline", "title", "mtext"))
    untrace(f, where = ns)))
  releve_base162(function() plot_mw_qq(pd), largeur = l / 72, hauteur = 330 / 72)
  as.list(e)
}
verifier("QQ-plot MW, base R (560 x 330 px) : points = plots_data$qqnorm, droite abline(qqline) = (0, 1) pleine lwd 2, titre sur deux lignes, axes et note T-3 (#311)",
         {
           r <- rel311(pd311)
           note <- Filter(function(m) identical(m$side, 3), r$mt)
           # plot.default() appelle title(main = "", xlab, ylab), puis
           # plot_mw_qq() title() pour chacune des deux lignes du titre T-3 :
           # titres vides ecartes.
           tit <- unlist(lapply(r$ti, `[[`, "main"))
           length(r$pl) == 1L && identical(as.numeric(r$pl[[1]]$x), pd311$qqnorm$theorique) &&
             identical(as.numeric(r$pl[[1]]$y), pd311$qqnorm$empirique) &&
             length(r$ti) == 3L && identical(r$ti[[1]]$xlab, t3_axes[1]) &&
             identical(r$ti[[1]]$ylab, t3_axes[2]) &&
             length(r$ab) == 1L && identical(r$ab[[1]]$a, pd311$qqline[["ordonnee"]]) &&
             identical(r$ab[[1]]$b, pd311$qqline[["pente"]]) &&
             identical(pd311$qqline, c(ordonnee = 0, pente = 1)) &&
             identical(r$ab[[1]]$lwd, 2) && is.null(r$ab[[1]]$lty) && identical(r$ab[[1]]$col, COUL$trait) &&
             identical(Filter(nzchar, tit), c("QQ-plot des residus de Mack redresses par le levier",
                                              "(M5, diagnostic)")) &&
             identical(paste(Filter(nzchar, tit), collapse = " "), t3_titre) &&
             length(note) >= 2L &&
             identical(paste(vapply(note, function(m) m$text, ""), collapse = " "), t3_note)
         })
env311 <- environment(plot_mw_qq); vide311 <- get(".vide", envir = env311)
vide_311 <- function(pd) {
  msg <- NULL
  assign(".vide", function(message = formals(vide311)$message) { msg <<- message; vide311(message) },
         envir = env311)
  on.exit(assign(".vide", vide311, envir = env311))
  option <- options(usp.graphiques_base = TRUE); grDevices::pdf(NULL)
  on.exit({ grDevices::dev.off(); options(option) }, add = TRUE)
  r <- tryCatch({ plot_mw_qq(pd); TRUE }, error = function(e) FALSE)
  list(ok = r, msg = msg)
}
verifier("QQ-plot MW, objet sans qqline (version anterieure du moteur) : aucune erreur, .vide() avec le message fixe, sans numero d'issue ; objet courant : aucun appel a .vide() (#311)",
         {
           v0 <- vide_311(pd311_ancien); v1 <- vide_311(pd311)
           # Base R : message sur trois lignes, coupe apres "disponible :" et
           # avant "(relancer" (constat C1 d'app-review, revue finale : deux
           # lignes debordaient encore d'un PNG de 395 px).
           v0$ok && identical(gsub("\n", " ", v0$msg, fixed = TRUE), .VIDE_MW_QQ) &&
             grepl("disponible :\nresultat", v0$msg, fixed = TRUE) &&
             grepl("moteur\n(relancer", v0$msg, fixed = TRUE) &&
             lengths(regmatches(v0$msg, gregexpr("\n", v0$msg, fixed = TRUE))) == 2L &&
             v1$ok && is.null(v1$msg) &&
             identical(.VIDE_MW_QQ, paste("QQ-plot non disponible : resultat produit par une version",
                                          "anterieure du moteur (relancer les calculs)")) &&
             !grepl("#", .VIDE_MW_QQ, fixed = TRUE)
         })
# Message de .vide() mis a la ligne (R33, constat C1 d'app-review) : les textes
# de #460 (113 et 130 caracteres) debordaient (601 et 661 px en plotly a 12 px,
# PNG de 560 px en base R). .vide_message() : lignes de 48 caracteres au plus,
# "<br>" pour plotly et "\n" pour la base R, texte inchange, aux sauts pres ;
# message court ou deja coupe par l'appelant : rendu tel quel.
verifier(".vide() : message long mis a la ligne (strwrap, 48 car., <br> plotly, \\n base R), message court ou deja coupe inchange (R33, C1)",
         {
           m460 <- c("Coupe a gamma optimal indisponible : resultat produit par une version anterieure du moteur (relancer les calculs)",
                     "Intervalles de l'ordonnee a l'origine indisponibles : resultat produit par une version anterieure du moteur (relancer les calculs)")
           court <- "Graphique non disponible pour cette methode"
           coupe <- "QQ-plot non disponible :\nresultat produit par une version anterieure du moteur\n(relancer les calculs)"
           ok <- TRUE
           for (m in m460) {
             b <- .vide_message(m); p <- .vide_message(m, saut = "<br>")
             ok <- ok && nchar(m) > 100L && !grepl("<br>", b, fixed = TRUE) &&
               length(strsplit(b, "\n", fixed = TRUE)[[1]]) >= 3L &&
               all(nchar(strsplit(b, "\n", fixed = TRUE)[[1]]) <= 48L) &&
               identical(gsub("\n", " ", b, fixed = TRUE), m) &&
               !grepl("\n", p, fixed = TRUE) &&
               identical(gsub("<br>", " ", p, fixed = TRUE), m) && endsWith(p, "calculs)")
           }
           ok && identical(.vide_message(court), court) &&
             identical(.vide_message(coupe), coupe) && identical(.vide_message(coupe, saut = "<br>"), coupe) &&
             identical(.vide_message("a<br>b", saut = "<br>"), "a<br>b")
         })
# .vide_message() sur une entree non scalaire (reprise de R33) : longueur > 1
# jointe par une espace avant le retour a la ligne, NA elementaires ecartes ;
# vide (character(0), NULL), NA seul ou chaine vide : message par defaut de
# .vide() (formals(.vide)$message). Aucune erreur dans aucun cas.
verifier(".vide_message() : character(0), NULL, NA, \"\", vecteur de longueur > 1 sans erreur (defaut de .vide() ou chaines jointes par une espace) (R33)",
         {
           ok <- function(expr) tryCatch(expr, error = function(e) NULL)
           dfl <- formals(.vide)$message
           dfl <- if (is.character(dfl)) dfl else eval(dfl)
           identical(ok(.vide_message(character(0))), .vide_message(dfl)) &&
             identical(ok(.vide_message(NULL)), .vide_message(dfl)) &&
             identical(ok(.vide_message(NA_character_)), .vide_message(dfl)) &&
             identical(ok(.vide_message(NA)), .vide_message(dfl)) &&
             identical(ok(.vide_message("")), .vide_message(dfl)) &&
             identical(ok(.vide_message(c("a", "b"))), "a b") &&
             identical(ok(.vide_message(c("a", NA, "b"), saut = "<br>")), "a b") &&
             identical(ok(.vide_message(c("a", "b\nc"))), "a b\nc") &&
             length(ok(.vide_message(c(strrep("mot ", 30), strrep("mot ", 30))))) == 1L &&
             identical(ok(.vide_message(c(strrep("mot ", 20), strrep("mot ", 20)), saut = "<br>")),
                       .vide_message(paste(strrep("mot ", 20), strrep("mot ", 20)), saut = "<br>")) &&
             identical(ok(.vide_message(12)), "12")
         })
verifier("QQ-plot MW : affichage sans calcul (aucun stats::, qqnorm(), qqline() ni quantile() dans plot_mw_qq()) (#311)",
         {
           corps <- paste(deparse(plot_mw_qq), collapse = "\n")
           !grepl("stats::", corps, fixed = TRUE) && !grepl("qqnorm\\(|qqline\\(|quantile\\(", corps)
         })
if (requireNamespace("plotly", quietly = TRUE)) {
  verifier("QQ-plot MW, plotly : droite (0, 1) lue dans qqline, pleine, epaisseur 2, points = qqnorm, titre (deux lignes) et note T-3, axes T-3 (#311)",
           {
             b <- suppressWarnings(plotly::plotly_build(plot_mw_qq(pd311)))$x
             L <- b$layout; x <- range(pd311$qqnorm$theorique)
             tx <- function(t) if (is.list(t)) t$text else t
             ttl <- gsub("<br>", " ", gsub("</?sup>", "", tx(L$title)), fixed = TRUE)
             length(b$data) == 2L &&
               identical(as.numeric(b$data[[1]]$x), x) && identical(as.numeric(b$data[[1]]$y), 0 + 1 * x) &&
               identical(b$data[[1]]$line$width, 2) && is.null(b$data[[1]]$line$dash) &&
               startsWith(tx(L$title), "QQ-plot des residus de Mack redresses par le levier<br>(M5, diagnostic)<br>") &&
               identical(as.numeric(b$data[[2]]$x), pd311$qqnorm$theorique) &&
               identical(as.numeric(b$data[[2]]$y), pd311$qqnorm$empirique) &&
               identical(ttl, paste(t3_titre, t3_note)) &&
               identical(tx(L$xaxis$title), t3_axes[1]) && identical(tx(L$yaxis$title), t3_axes[2])
           })
} else {
  cat("  [saute] plotly absent : rendu plotly du QQ-plot Merz-Wuthrich non exerce (#311).\n")
}

## --- Regle des verdicts et colonne Sens (issue #498) --------------------------
# html_regle_verdicts() met en forme les quatre phrases d'engine_regle_verdicts()
# au alpha du RESULTAT (res$metadata$alpha) ; le rapport fige les place en tete
# de la section des tests, jamais dans la section 3 (controles) ; la colonne
# Sens (champ sens_du_test) figure en Synthese comme en Detail. Aucune regle
# n'est ecrite ici : les phrases sont relues dans le moteur.
ph498 <- engine_regle_verdicts(res_ln$metadata$alpha)
rg498 <- html_regle_verdicts(res_ln)
verifier("html_regle_verdicts() : les quatre phrases d'engine_regle_verdicts(alpha du resultat), echappees, dans l'ordre",
         is.character(rg498) && length(rg498) == 1L && identical(res_ln$metadata$alpha, 0.1) &&
         all(vapply(ph498, function(x) grepl(.echap_html(x), rg498, fixed = TRUE), logical(1))) &&
         all(diff(vapply(ph498, function(x) regexpr(.echap_html(x), rg498, fixed = TRUE)[1], numeric(1))) > 0) &&
         grepl("p &lt; 0,1 ;", rg498, fixed = TRUE) && !grepl("p < 0,1", rg498, fixed = TRUE))
res_a05 <- run_engine(xt = xt, yt = yt, methode = "premium", segment = 1, B = 99, alpha = 0.05,
                      nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("html_regle_verdicts() : alpha lu dans le resultat (0,05), non dans la valeur par defaut",
         identical(res_a05$metadata$alpha, 0.05) &&
         grepl(.echap_html(engine_regle_verdicts(0.05)[1]), html_regle_verdicts(res_a05), fixed = TRUE) &&
         grepl("α = 0,05", html_regle_verdicts(res_a05), fixed = TRUE) &&
         !grepl("α = 0,1,", html_regle_verdicts(res_a05), fixed = TRUE))
res_sans_alpha <- res_ln; res_sans_alpha$metadata$alpha <- NULL
verifier("html_regle_verdicts() : NULL, sans erreur, pour NULL, un resultat refuse (ok = FALSE) et un alpha absent",
         is.null(tryCatch(html_regle_verdicts(NULL), error = function(e) "erreur")) &&
         is.null(tryCatch(html_regle_verdicts(res_refus), error = function(e) "erreur")) &&
         is.null(tryCatch(html_regle_verdicts(res_sans_alpha), error = function(e) "erreur")))
sec3_498 <- entre(h, "id='controles'", "id='parametre'")
sec5_498 <- entre(h, "id='tests-retenus'", "id='annexe-exclus'")
verifier("Rapport : la regle (quatre phrases) ouvre la section 5, avant la note de personnalisation et le premier groupe de tests",
         nzchar(sec5_498) && compte(h, .echap_html(ph498[1])) == 1L &&
         all(vapply(ph498, function(x) grepl(.echap_html(x), sec5_498, fixed = TRUE), logical(1))) &&
         regexpr("regle-verdicts", sec5_498, fixed = TRUE) > 0 &&
         regexpr("regle-verdicts", sec5_498, fixed = TRUE) < regexpr("class='gel'", sec5_498, fixed = TRUE) &&
         regexpr("regle-verdicts", sec5_498, fixed = TRUE) < regexpr("class='entete-groupe'", sec5_498, fixed = TRUE))
verifier("Rapport : aucune phrase de la regle dans la section 3 (controles et validation)",
         nzchar(sec3_498) && !grepl("regle-verdicts", sec3_498, fixed = TRUE) &&
         !any(vapply(ph498, function(x) grepl(.echap_html(x), sec3_498, fixed = TRUE), logical(1))))
verifier("Rapport MW : la regle, au alpha du resultat, ouvre la section 5, absente de la section 3",
         { s5 <- entre(hm, "id='tests-retenus'", "id='annexe-exclus'")
           s3 <- entre(hm, "id='controles'", "id='parametre'")
           ph <- engine_regle_verdicts(res_mw$metadata$alpha)
           nzchar(s5) && nzchar(s3) &&
             all(vapply(ph, function(x) grepl(.echap_html(x), s5, fixed = TRUE), logical(1))) &&
             !any(vapply(ph, function(x) grepl(.echap_html(x), s3, fixed = TRUE), logical(1))) })
sy498 <- table_synthese_groupe(tb); de498 <- table_detail_groupe(tb)
i_pit <- grep("^Test de Pitman", tb$test)[1]
# Colonne Sens de la Synthese sans coupure de ligne (#500) : le texte est celui
# de la vue Detail, dans la meme balise white-space:nowrap (Synthese et Detail).
sans_balise <- function(x) gsub("<[^>]*>", "", x)
verifier("table_synthese_groupe() et table_detail_groupe() : colonne Sens lue dans sens_du_test (echappee, tiret pour une ligne INFO), identique dans les deux vues, sans coupure de ligne (#500)",
         "Sens" %in% names(sy498) && identical(sy498$Sens, .sans_coupure(.txt(tb$sens_du_test))) &&
         identical(de498$Sens, .sans_coupure(.txt(tb$sens_du_test))) &&
         identical(sy498$Sens, de498$Sens) &&
         all(sans_balise(sy498$Sens)[tb$verdict == "INFO"] == "–") &&
         all(sans_balise(sy498$Sens)[tb$verdict != "INFO"] %in% c("rejeter", "ne pas rejeter")) &&
         grepl("<th>Sens</th>", html_table(sy498), fixed = TRUE))
verifier("Jeu par defaut : ligne Pitman en ALERTE, p retenue 0,1107 > alpha 0,1, sens rejeter affiche en Synthese et en Detail, zone ALERTE de la regle [0,1 ; 0,3[",
         !is.na(i_pit) && identical(tb$verdict[i_pit], "ALERTE") && identical(fmt_p(tb$p_retenue[i_pit]), "0,1107") &&
         identical(sans_balise(sy498$Sens[i_pit]), "rejeter") && identical(sans_balise(de498$Sens[i_pit]), "rejeter") &&
         grepl("ALERTE si 0,1 \u2264 p < 0,3", ph498[2], fixed = TRUE))
verifier("Rapport : la colonne Sens figure dans chaque tableau de synthese et de detail de la section 5 (deux fois par groupe ; l'annexe 6 a la sienne, #498 m3)",
         compte(sec5_498, "<th>Sens</th>") == 2L * compte(sec5_498, "class='entete-groupe'") &&
         compte(sec5_498, "class='entete-groupe'") > 0)
# Annexe 6 (tests exclus) : colonne Sens, apres Nature comme en section 5 (#498, m3).
verifier("Rapport : annexe des tests exclus avec la colonne Sens (apres Nature, avant Motif), texte du champ sens_du_test sans coupure de ligne, pour la lognormale et Merz-Wuthrich (#498)",
         local({
           ax <- entre(hm, "<section id='section-annexe-exclus'>", "</section>")
           ligne_ok <- function(a, t1, k)
             grepl(paste0("<td>", .sans_coupure(.txt(t1$sens_du_test[k])), "</td>"),
                   ligne_de(a, t1$test[k]), fixed = TRUE)
           nzchar(ax) && any(!retenu) && any(!rm) &&
             grepl("<th>Nature</th><th>Sens</th><th>Motif</th><th>Commentaire du moteur</th></tr>", annexe, fixed = TRUE) &&
             grepl("<th>Nature</th><th>Sens</th><th>Motif</th><th>Commentaire du moteur</th></tr>", ax, fixed = TRUE) &&
             all(vapply(which(!retenu), function(k) ligne_ok(annexe, tb, k), NA)) &&
             all(vapply(which(!rm), function(k) ligne_ok(ax, tbm, k), NA))
         }))
# html_regle_verdicts() : un alpha present hors du domaine du moteur ne leve plus
# l'erreur d'engine_regle_verdicts() (renderUI, rapport_html()) : NULL, message au journal (#498, m4).
verifier("html_regle_verdicts() : alpha present hors du domaine du moteur (0,3 ; alpha nomme ; alpha vecteur ; alpha nul) -> NULL sans erreur, avec un message au journal ; alpha valide inchange",
         local({
           avec_alpha <- function(a) { r <- res_ln; r$metadata$alpha <- a; r }
           essai <- function(a) {
             msg <- character(0)
             v <- tryCatch(withCallingHandlers(html_regle_verdicts(avec_alpha(a)),
                    message = function(m) { msg <<- c(msg, conditionMessage(m)); invokeRestart("muffleMessage") }),
                  error = function(e) "erreur")
             list(v = v, msg = msg)
           }
           cas <- list(0.3, c(alpha = 0.05), 0, 0.5, c(0.05, 0.1))
           r <- lapply(cas, essai)
           # alpha = 0.3 : domaine du moteur (alpha < SEUIL_ECHEC_SENS_REJETER) ; le message cite l'erreur du moteur.
           all(vapply(r, function(z) is.null(z$v), NA)) &&
             all(vapply(r[1:4], function(z) length(z$msg) == 1L && grepl("html_regle_verdicts", z$msg), NA)) &&
             grepl("alpha", r[[1]]$msg, fixed = TRUE) &&
             identical(essai(0.05)$msg, character(0)) && is.character(essai(0.05)$v)
         }))
## --- Issue #725 : resultat perime et noms des exports ---------------------------
# Fonctions pures de display_helpers.R ; les scenarios de l'application sont
# dans test_application_partie_2.R.
.e725 <- list(methode = "premium", annexe = "II", segment = 1L, xt = c(1, 2), yt = c(3, NA),
              date_reference = "2025-12-31", reassurance_np = NULL, cdd_qualifiante = NULL,
              activite_perequation = NULL, sigma_standard = NULL, B = 99, alpha = 0.10,
              seed = 1, T = 8, nature_donnees = "brutes", theta_equiv = 0.10,
              delta_equiv = NULL)
.avec725 <- function(n, v) { l <- .e725; l[n] <- list(v); l }
verifier("entrees_differentes() : listes egales (NULL compris, entier et double confondus) -> aucune difference, aucun texte (#725)",
         identical(entrees_differentes(.e725, .e725), character(0)) &&
           identical(entrees_differentes(.e725, .avec725("B", 99L)), character(0)) &&
           identical(entrees_differentes(.e725, .avec725("segment", 1)), character(0)) &&
           identical(entrees_differentes(.e725, rev(.e725)), character(0)) &&
           is.null(texte_resultat_perime(character(0))))
verifier("entrees_differentes() : chaque entree differente, prise une a une, est nommee par son libelle ; aucune tolerance (#725)",
         all(vapply(setdiff(names(.e725), "methode"), function(n)
           identical(entrees_differentes(.e725, .avec725(n, if (is.character(.e725[[n]])) "autre" else
                                                            if (is.null(.e725[[n]])) 0.5 else .e725[[n]] + 1)),
                     unname(LIBELLES_ENTREES[n])), logical(1))) &&
           identical(entrees_differentes(.e725, .avec725("alpha", 0.10 + 1e-15)), "\u03b1") &&
           identical(entrees_differentes(.e725, .avec725("alpha", NA_real_)), "\u03b1") &&
           identical(entrees_differentes(.e725, .avec725("alpha", "0.1")), "\u03b1") &&
           identical(entrees_differentes(.e725, .avec725("yt", c(3, 4))), "y_t") &&
           identical(entrees_differentes(.e725, .avec725("sigma_standard", 0.1)), "sigma standard manuel") &&
           identical(entrees_differentes(.avec725("sigma_standard", 0.1), .e725), "sigma standard manuel"))
verifier("entrees_differentes() : methode differente -> \"methode\" seule ; plusieurs entrees -> libelles dans l'ordre du calcul (#725)",
         identical(entrees_differentes(.e725, list(methode = "reserve2", triangle = matrix(1), B = 7)),
                   "methode") &&
           identical(entrees_differentes(.e725, modifyList(.e725, list(B = 7, segment = 2L))),
                     c("segment", "B")))
verifier("entrees_differentes() : jamais de succes par comparaison vide (liste absente, vide, non nommee, noms repetes) (#725)",
         all(vapply(list(list(NULL, .e725), list(.e725, NULL), list(NULL, NULL), list(list(), list()),
                         list(.e725, list()), list(unname(.e725), unname(.e725)),
                         list(list(1, B = 2), list(1, B = 2)), list(list(B = 1, B = 1), list(B = 1, B = 1)),
                         list(c(B = 99), c(B = 99))),
                    function(z) identical(entrees_differentes(z[[1]], z[[2]]), ENTREES_NON_COMPARABLES),
                    logical(1))))
verifier("entrees_differentes() : nom absent d'un cote ou valeur de longueur nulle -> signale ; nom sans libelle signale sous son nom (#725)",
         identical(entrees_differentes(.e725, .e725[names(.e725) != "seed"]), "graine") &&
           identical(entrees_differentes(.e725[names(.e725) != "delta_equiv"], .e725), "marge Delta") &&
           identical(entrees_differentes(.avec725("xt", numeric(0)), .avec725("xt", numeric(0))), "x_t") &&
           identical(entrees_differentes(.avec725("date_reference", character(0)),
                                         .avec725("date_reference", character(0))), "date de reference") &&
           identical(entrees_differentes(c(.e725, list(nouveau = 1)), c(.e725, list(nouveau = 2))), "nouveau"))
verifier("texte_resultat_perime() : texte unique, entrees nommees (#725)",
         identical(texte_resultat_perime(c("B", "segment")),
                   paste("Resultat perime : calcule avec d'autres entrees que celles actuellement",
                         "saisies (B, segment). Relancer les calculs.")))
local({
  r <- list(metadata = list(methode = "premium", annexe = "XIV", segment = 3L,
                            horodatage = as.POSIXct("2026-12-30 14:05:09")))
  sans <- r; sans$metadata$segment <- NULL
  na <- r; na$metadata$annexe <- NA_character_
  sale <- r; sale$metadata[c("methode", "segment")] <- list("a/b c", "3\\x:")
  verifier("nom_fichier_export() : objet, methode, annexe-segment et horodatage du resultat ; rapport fige au nom inchange ; segment ou annexe absents non mentionnes ; caracteres surs (#725)",
           identical(nom_fichier_export(r, "tests", "csv"), "usp_tests_premium_XIV-3_20261230_140509.csv") &&
             identical(nom_fichier_export(r, "calibration", "csv"), "usp_calibration_premium_XIV-3_20261230_140509.csv") &&
             identical(nom_fichier_export(r, "rapport", "html", avec_segment = FALSE),
                       sprintf("usp_rapport_%s_%s.html", r$metadata$methode,
                               format(r$metadata$horodatage, "%Y%m%d_%H%M%S"))) &&
             identical(nom_fichier_export(sans, "tests", "csv"), "usp_tests_premium_20261230_140509.csv") &&
             identical(nom_fichier_export(na, "tests", "csv"), "usp_tests_premium_20261230_140509.csv") &&
             identical(nom_fichier_export(sale, "tests", "csv"), "usp_tests_a-b-c_XIV-3-x-_20261230_140509.csv"))
})

## --- Issue #500 : lisibilite des graphiques et des tableaux ---------------------
# Entiers sans decimales en Synthese (NOMS_ENTIERS, fmt_grandeur()) ; barres de
# plot_calibration() libellees par cand$variante, dans l'ordre de cand, testees
# sur une permutation ; legende de la ligne de plot_ratio() ; huit titres longs
# replies a 330 px de large (.coupe_mots(), .titre_sup()). Largeurs de titres
# mesurees sous Chromium par la session qui a corrige (plotly R 4.12.1, plotly.js
# 2.25.2, figure de 330 px), pas par cette batterie : elle verifie la structure
# (nombre de caracteres par ligne, borne estimee en pixels), jamais un rendu.
verifier("fmt_grandeur() : un nom de NOMS_ENTIERS a valeur entiere s'ecrit sans decimale, toute autre grandeur a quatre decimales (delta = 1 au bord, LR(1) = 0 compris) ; valeur non entiere, NA et infini inchangees",
         identical(fmt_grandeur(90, "S"), "90") && identical(fmt_grandeur(4, "nombre de tests de la famille"), "4") &&
         identical(fmt_grandeur(2, "K"), "2") && identical(fmt_grandeur(0, "nb de valeurs aberrantes"), "0") &&
         identical(fmt_grandeur(69.999999999999986, "S"), "70") &&
         identical(fmt_grandeur(1, "delta"), "1,0000") && identical(fmt_grandeur(0, "LR(1)"), "0,0000") &&
         identical(fmt_grandeur(2.5, "S"), "2,5000") && identical(fmt_grandeur(NA_real_, "S"), "\u2013") &&
         identical(fmt_grandeur(Inf, "S"), "\u2013") &&
         identical(fmt_grandeur(c(4, 2.5, 1), c("K", "K", "delta")), c("4", "2,5000", "1,0000")) &&
         identical(fmt_grandeur(c(4, 2), "S"), c("4", "2")) &&
         identical(fmt_stat(90, "S"), "90") && identical(fmt_stat(0.5, "M = min p_ij"), fmt_p(0.5)))
tb500 <- c(list(engine_table_tests(res_ln), engine_table_tests(res_mw)),
           lapply(c("premium", "premium_ii6", "premium_interieur", "premium_net", "reserve1", "reserve2",
                    "reserve2_trapeze"),
                  function(k) engine_table_tests(readRDS(file.path(.racine, "tests", "reference", paste0(k, ".rds"))))))
noms_val <- function(tb) rbind(
  data.frame(nom = tb$nom_statistique, v = tb$statistique, stringsAsFactors = FALSE),
  data.frame(nom = tb$nom_estimation, v = tb$estimation, stringsAsFactors = FALSE))
nv500 <- do.call(rbind, lapply(tb500, noms_val)); nv500 <- nv500[is.finite(nv500$v), ]
ent500 <- abs(nv500$v - round(nv500$v)) <= 1e-9 * pmax(1, abs(nv500$v))
verifier("NOMS_ENTIERS confrontee au moteur (premium, reserve2, sept references) : chaque nom de la liste vaut un entier sur toutes ses lignes finies et figure dans au moins une ; seules grandeurs a valeur entiere hors liste : delta et LR(1) (continues, au bord), Z (nulle sur certaines donnees), moyenne(z) (bruit de 1e-16)",
         all(ent500[nv500$nom %in% NOMS_ENTIERS]) && all(NOMS_ENTIERS %in% nv500$nom) &&
         all(unique(nv500$nom[ent500 & !(nv500$nom %in% NOMS_ENTIERS)]) %in% c("delta", "LR(1)", "Z", "moyenne(z)")))
sy500 <- table_synthese_groupe(tb500[[1]]); tbp500 <- tb500[[1]]
i_s <- which(tbp500$nom_statistique %in% "S" & is.finite(tbp500$statistique))
i_k <- which(tbp500$nom_statistique %in% "K" & is.finite(tbp500$statistique))
sy_mw500 <- table_synthese_groupe(tb500[[2]]); tbm500 <- tb500[[2]]
i_nf <- which(tbm500$nom_estimation %in% "nombre de tests de la famille" & is.finite(tbm500$estimation))
verifier("Synthese : S, K et le nombre de tests de la famille sans decimales (\"S = 90\", \"K = 2\", \"nombre de tests de la famille = 4\"), delta a quatre decimales",
         length(i_s) >= 1L && length(i_k) == 1L && length(i_nf) >= 1L &&
         all(grepl("<code>S</code> = [0-9]+$", sy500$Statistique[i_s])) &&
         grepl("<code>K</code> = 2$", sy500$Statistique[i_k]) &&
         all(grepl(" = [0-9]+$", sy_mw500$Estimation[i_nf])) &&
         !any(grepl("[0-9],0000$", sy_mw500$Estimation[i_nf])) &&
         any(grepl("^delta = [0-9],[0-9]{4}$", sy500$Estimation)))

# Barres de plot_calibration() : le libelle suit la variante, pas la position.
if (requireNamespace("plotly", quietly = TRUE)) {
  cand500 <- res_ln$candidats
  perm500 <- cand500[c(3L, 1L, 2L), ]
  barres500 <- function(cd) {
    op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
    b <- plotly::plotly_build(plot_calibration(cd))$x
    list(x = as.character(b$data[[1]]$x), y = as.numeric(b$data[[1]]$y), text = as.character(b$data[[1]]$text),
         col = as.character(b$data[[1]]$marker$color), xaxis = b$layout$xaxis)
  }
  verifier("plot_calibration() : barres libellees par cand$variante, valeur, texte et couleur de la barre lus sur la meme ligne ; ordre de l'axe = ordre de cand (sans tri alphabetique)",
           {
             b <- barres500(cand500)
             j <- match(b$x, cand500$variante)
             identical(b$x, cand500$variante) && !anyNA(j) && isTRUE(all.equal(b$y, cand500$valeur[j])) &&
               identical(b$text, .num_fr(cand500$valeur[j], "%.4f")) &&
               identical(b$col, ifelse(cand500$retenu[j], COUL$trait, COUL$env)) &&
               identical(as.character(b$xaxis$categoryorder), "array") &&
               identical(as.character(unlist(b$xaxis$categoryarray)), cand500$variante) &&
               !identical(cand500$variante, sort(cand500$variante))
           })
  verifier("plot_calibration() sur une PERMUTATION de res$candidats : le libelle suit la variante (la barre \"USP retenu\" garde la couleur et la valeur du sigma_USP), l'ordre de l'axe suit la permutation",
           {
             b <- barres500(perm500)
             j <- match(b$x, cand500$variante)
             k_ret <- which(cand500$retenu)
             identical(b$x, perm500$variante) && identical(b$x, cand500$variante[c(3L, 1L, 2L)]) &&
               isTRUE(all.equal(b$y, cand500$valeur[j])) && isTRUE(all.equal(b$y, perm500$valeur)) &&
               identical(b$text, .num_fr(cand500$valeur[j], "%.4f")) &&
               identical(b$col, ifelse(cand500$retenu[j], COUL$trait, COUL$env)) &&
               identical(b$col[b$x == cand500$variante[k_ret]], COUL$trait) &&
               isTRUE(all.equal(b$y[b$x == cand500$variante[k_ret]], res_ln$parametre_final$sigma_usp)) &&
               identical(as.character(unlist(b$xaxis$categoryarray)), perm500$variante) &&
               identical(as.character(unlist(b$xaxis$tickvals)), perm500$variante) &&
               identical(gsub("<br>", " ", as.character(unlist(b$xaxis$ticktext))), perm500$variante)
           })
  verifier("plot_calibration() : etiquettes d'axe repliees en deux lignes au plus de 18 caracteres (330 px), libelle complet a l'infobulle",
           {
             tt <- as.character(unlist(barres500(cand500)$xaxis$ticktext))
             all(vapply(strsplit(tt, "<br>", fixed = TRUE), function(l) all(nchar(l) <= 18L) && length(l) <= 2L, NA))
           })
  # Legende de la ligne pointillee de plot_ratio() (niveau = beta estime).
  verifier("plot_ratio() plotly : la ligne pointillee porte une legende (beta estime lu dans plots_data$ratio$niveau), la courbe observee aucune ; legende au-dessus de la zone de trace (#582)",
           {
             op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
             b <- plotly::plotly_build(plot_ratio(res_ln$plots_data))$x
             lib <- sprintf("beta estime = %s (ratio attendu)", .num_fr(res_ln$plots_data$ratio$niveau[1], "%.4f"))
             tr <- b$data
             ligne <- Filter(function(d) identical(d$line$dash, "dash"), tr)
             courbe <- Filter(function(d) identical(d$mode, "lines+markers"), tr)
             length(ligne) == 1L && length(courbe) == 1L &&
               identical(ligne[[1]]$name, lib) && !identical(ligne[[1]]$showlegend, FALSE) &&
               identical(courbe[[1]]$showlegend, FALSE) &&
               isTRUE(b$layout$showlegend) &&
               # Legende au-dessus de la zone de trace (y >= 1 au papier), marge haute
               # couvrant le titre et la legende (#582).
               identical(b$layout$legend$yref, "paper") && b$layout$legend$y >= 1 &&
               identical(b$layout$legend$yanchor, "bottom") &&
               b$layout$margin$t >= .marge_haute(45) + .LEGENDE_HAUTE_PX &&
               grepl("^beta estime = [0-9]+,[0-9]{4} \\(ratio attendu\\)$", lib)
           })
  # Huit titres longs : aucune ligne de titre ne depasse la figure de 330 px.
  # Borne estimee en pixels (0,48 em par caractere de titre : 336 px pour les 50
  # caracteres de "QQ-plot normal (H3) \u2014 enveloppe de simulation 90 %" a 14 px ;
  # <sup> a 70 % de la taille du titre, 0,45 em par caractere : 388 px pour 88
  # caracteres), au plus 300 px par ligne.
  titre500 <- function(p) {
    op <- options(usp.graphiques_base = FALSE); on.exit(options(op))
    ti <- plotly::plotly_build(p)$x$layout$title
    list(texte = ti$text, taille = if (is.null(ti$font$size)) 14 else ti$font$size, marge = plotly::plotly_build(p)$x$layout$margin$t)
  }
  px500 <- function(texte, taille) {
    l <- strsplit(texte, "<br>", fixed = TRUE)[[1L]]
    sup <- grepl("^<sup>", l)
    nchar(gsub("<[^>]*>", "", l)) * taille * ifelse(sup, 0.7 * 0.45, 0.48)
  }
  pd_ln <- res_ln$plots_data; pd_mw <- res_mw$plots_data
  huit <- list(
    mw_dfbeta = plot_mw_dfbeta(pd_mw), mw_facteurs = plot_mw_facteurs(pd_mw),
    mw_origine = plot_mw_origine(pd_mw), mw_regressions = plot_mw_regressions(pd_mw),
    influence_levier = plot_influence_levier(pd_ln), influence_sigma = plot_influence_sigma(pd_ln),
    qqnorm = plot_qqnorm(pd_ln), spread = plot_spread(pd_ln))
  verifier("Huit titres longs (#500) : chaque ligne de titre et de <sup> tient dans 300 px a 330 px de large (borne estimee), le titre suit sa marge haute (deux lignes : au moins .marge_haute(60))",
           {
             t <- lapply(huit, titre500)
             all(vapply(t, function(x) all(px500(x$texte, x$taille) <= 300), NA)) &&
               all(vapply(t, function(x) grepl("<br>", x$texte, fixed = TRUE), NA)) &&
               all(vapply(t, function(x) x$marge >= .marge_haute(60), NA))
           })
  verifier("Huit titres longs (#500) : rien n'est retire du texte (titre et complement relus sans <br> ni balise, avant : meme mots)",
           {
             t <- lapply(huit, function(p) gsub("<[^>]*>", " ", titre500(p)$texte))
             mots <- function(x) strsplit(trimws(gsub("[[:space:]]+", " ", x)), " ", fixed = TRUE)[[1L]]
             all(grepl("DFBETAS", t$mw_dfbeta)) && all(grepl("f_j", t$mw_dfbeta)) &&
               grepl("Facteurs chain-ladder f_j et ecarts-types sigma_j \\(M6\\)", paste(mots(t$mw_facteurs), collapse = " ")) &&
               grepl("Ordonnee a l'origine par colonne intervalle de Student, niveau nominal 90 % \\(M1\\)",
                     paste(mots(t$mw_origine), collapse = " ")) &&
               grepl("Regressions par annee de developpement trait plein = f_j \\(sans constante\\), pointille = avec constante",
                     paste(mots(t$mw_regressions), collapse = " ")) &&
               grepl("Residus standardises vs levier \\(iso-distances de Cook\\)", paste(mots(t$influence_levier), collapse = " ")) &&
               grepl("Influence du retrait d'une annee sur sigma_USP \\(jackknife\\)", paste(mots(t$influence_sigma), collapse = " ")) &&
               grepl("^QQ-plot normal \\(H3\\) \u2014 enveloppe de simulation", t$qqnorm) &&
               grepl("^Dispersion-niveau \\(H2\\) \u2014 lissage local", t$spread)
           })
  # Titre de la coupe a gamma optimal (#526) : tronque dans une fenetre de 960 px
  # sur une ligne ; deux lignes (titre, <sup> pour l'amplitude lue dans la
  # surface), meme borne estimee et meme marge que les huit titres de #500.
  verifier("plot_coupe_delta() plotly (#526) : titre sur deux lignes (\"Coupe a gamma optimal\", amplitude en <sup>, valeur lue dans plots_data$surface$amplitude_delta), chaque ligne dans 300 px (borne estimee de #500), marge haute .marge_sous_titre(1), mots inchanges",
           {
             tc <- titre500(plot_coupe_delta(pd_ln))
             amp <- .num_fr(pd_ln$surface$amplitude_delta, "%.4f")
             identical(tc$texte, paste0("Coupe a gamma optimal<br><sup>amplitude = ", amp, "</sup>")) &&
               all(px500(tc$texte, tc$taille) <= 300) && tc$marge >= .marge_sous_titre(1L) &&
               identical(gsub("<[^>]*>", " ", tc$texte), paste0("Coupe a gamma optimal  amplitude = ", amp, " "))
           })
} else cat("  [saute] plotly absent : barres de plot_calibration() (#500), legende de plot_ratio() (#582), huit titres longs (#500) et titre de plot_coupe_delta() (#526) non exerces en plotly\n")
verifier(".coupe_mots() : replie aux espaces en lignes d'au plus max_car caracteres, aucun mot retire ni change, lignes reparties (pas de mot isole a la fin), \":\" isole garde la ligne du mot precedent, texte court ou NA inchange",
         {
           long1 <- "bootstrap param\u00e9trique sous le mod\u00e8le ajust\u00e9, bande ponctuelle et bande simultan\u00e9e (rang k = 7 sur 999 r\u00e9plications)"
           long2 <- "aucun rang k admissible : taux de sortie (4.17) superieur a 0.10 au rang k = 1 ; bande simultanee non disponible"
           cp <- function(x, m = 66L) strsplit(.coupe_mots(x, m), "<br>", fixed = TRUE)[[1L]]
           identical(.coupe_mots("court"), "court") && identical(.coupe_mots(NA_character_), NA_character_) &&
             identical(.coupe_mots(c("a b", "x"), 1L), c("a<br>b", "x")) &&
             identical(.coupe_mots("a b", 1L, "\n"), "a\nb") &&
             all(vapply(c(long1, long2), function(x) identical(paste(cp(x), collapse = " "), x) &&
                          all(nchar(cp(x)) <= 66L) && length(cp(x)) == 2L && min(nchar(cp(x))) >= 30L, NA)) &&
             !any(startsWith(cp(long2), ":")) &&
             identical(.coupe_mots("moins de 500 replications retenues : bande simultanee non calculee"),
                       "moins de 500 replications retenues : bande simultanee non calculee") &&
             identical(strsplit(.coupe_mots("un deux trois : quatre cinq", 12L), "<br>", fixed = TRUE)[[1L]],
                       c("un deux", "trois :", "quatre cinq"))
         })
verifier("Colonne Sens des tableaux de synthese et de detail (application et rapport) : valeur dans une balise white-space:nowrap, jamais coupee sur deux lignes (#500)",
         {
           sy <- table_synthese_groupe(tb500[[1]]); de <- table_detail_groupe(tb500[[1]])
           all(grepl("^<span style='white-space:nowrap'>.*</span>$", c(sy$Sens, de$Sens))) &&
             all(vapply(list(sy, de), function(x)
               any(grepl("<td><span style='white-space:nowrap'>ne pas rejeter</span></td>",
                         html_table(x), fixed = TRUE)), NA))
         })
# Tableau de robustesse (#500) : les grandeurs entieres de NOMS_ENTIERS sans
# decimales, les autres a six decimales (convention du tableau). Aucune ligne
# des groupes ROB / M6 des references n'en porte aujourd'hui : table fabriquee.
tr500 <- tb500[[3]][vapply(tb500[[3]]$famille, function(f) groupe_de(f)$cle, "") == "ROB", ][1:3, ]
tr500$nom_estimation <- c("nb de valeurs aberrantes", "nb de valeurs aberrantes", "part")
tr500$estimation <- c(0, 2.5, 0.360380123)
verifier("table_robustesse() : estimation entiere d'un nom de NOMS_ENTIERS sans decimale (\"nb de valeurs aberrantes = 0\"), non entiere ou hors liste a six decimales ; tableau des references inchange (six decimales)",
         identical(table_robustesse(tr500)$Estimation,
                   c("nb de valeurs aberrantes = 0", "nb de valeurs aberrantes = 2,500000", "part = 0,360380")) &&
         all(vapply(tb500[-1:-2], function(t) {
           r <- t[vapply(t$famille, function(f) groupe_de(f)$cle, "") %in% c("ROB", "M6"), ]
           identical(table_robustesse(t)$Estimation,
                     paste0(r$nom_estimation, " = ", fmt_nb(r$estimation, 6)))
         }, NA)))

# Pied de page du rapport fige : une seule occurrence, intact ("le <date> par
# <code>rapport_html()</code>"), en lognormale et en Merz-Wuthrich (revue legere
# de 946d69d : une insertion parasite dans le paste() du pied de page le
# repetait une fois par test exclu, ou le supprimait sans test exclu).
verifier("Rapport : pied de page unique et intact (lognormale et Merz-Wuthrich)",
         all(vapply(list(h, hm), function(x)
           compte(x, "Rapport g\u00e9n\u00e9r\u00e9 le") == 1L &&
             grepl("par <code>rapport_html()</code> (R/display_helpers.R) ; graphiques :", x, fixed = TRUE),
           NA)))

## --- Repere de profondeur de l'onglet Tests (issue #499) ---------------------
# html_repere_profondeur() restitue le champ res$validation$repere_profondeur
# du moteur, tel quel et echappe, en bandeau d'avertissement non replie, en
# tete de l'onglet Tests (app.R) et de la section 5 du rapport fige, sous la
# regle des verdicts. La section 3 du rapport restitue aussi le repere, en
# clair, dans sa liste : le texte figure deux fois (assertions #499 plus haut).
# Aucun texte ni seuil ici : le texte est relu dans l'objet.
rp499 <- res_ln$validation$repere_profondeur; rpm499 <- res_mw$validation$repere_profondeur
verifier("html_repere_profondeur() : bandeau avert du champ du moteur, texte echappe, lognormale (T = 8) et Merz-Wuthrich (I + 1 = 8) (#499)",
         length(rp499) == 1L && length(rpm499) == 1L &&
         identical(rp499, grep("lois asymptotiques", res_ln$validation$avertissements, fixed = TRUE, value = TRUE)) &&
         identical(html_repere_profondeur(res_ln),
                   paste0("<div class='avert repere-profondeur'>", .echap_html(rp499), "</div>")) &&
         identical(html_repere_profondeur(res_mw),
                   paste0("<div class='avert repere-profondeur'>", .echap_html(rpm499), "</div>")))
res_rp_vide <- res_ln; res_rp_vide$validation$repere_profondeur <- character(0)
res_rp_absent <- res_ln; res_rp_absent$validation$repere_profondeur <- NULL
verifier("html_repere_profondeur() : NULL, sans erreur, pour NULL, un refus, un champ vide (T >= 10) et un champ absent (objet anterieur) (#499)",
         all(vapply(list(NULL, res_refus, res_rp_vide, res_rp_absent), function(r)
           is.null(tryCatch(html_repere_profondeur(r), error = function(e) "erreur")), NA)))
# Position du bandeau dans la section 5 : sous la regle des verdicts, avant le
# premier tableau ; un seul bandeau par rapport. T = 12 (h12_12) : aucun.
pos_bandeau <- function(x) {
  sec <- entre(x, "<h2 id='tests-retenus'>", "</section>")
  c(regle = regexpr("regle-verdicts", sec, fixed = TRUE)[[1]],
    bandeau = regexpr("repere-profondeur", sec, fixed = TRUE)[[1]],
    table = regexpr("<table", sec, fixed = TRUE)[[1]])
}
verifier("Rapport : un bandeau repere-profondeur en section 5, sous la regle des verdicts et avant le premier tableau, lognormale (T = 8) et Merz-Wuthrich (I + 1 = 8) (#499)",
         all(vapply(list(h, hm), function(x) {
           p <- pos_bandeau(x)
           compte(x, "repere-profondeur") == 1L && all(p > 0) &&
             p[["regle"]] < p[["bandeau"]] && p[["bandeau"]] < p[["table"]] &&
             grepl(html_repere_profondeur(if (identical(x, h)) res_ln else res_mw), x, fixed = TRUE)
         }, NA)))
verifier("Rapport, T = 12 : aucun bandeau repere-profondeur, la regle des verdicts reste en section 5 (#499)",
         compte(h12_12, "repere-profondeur") == 0L &&
           pos_bandeau(h12_12)[["regle"]] > 0)

## --- Vue Detail : Verdict, Statistique, p retenue, Nature (#584, exigences 5.3) ---
# La vue Detail imprimee seule doit permettre de conclure par test : ses quatre
# colonnes sont lues dans les champs de engine_table_tests() (verdict,
# statistique et nom_statistique, p_retenue, nature_p), jamais dans le texte du
# commentaire (detail), et sont les memes cellules que la vue Synthese. Meme
# fonction pour l'onglet Tests et le rapport fige.
COL_584 <- c("Test", "Verdict", "Type", "Statistique", "p retenue", "Nature")
# Objets recalcules ici (tb, tbm, s, h sont reaffectes plus haut dans le fichier).
tb_584 <- engine_table_tests(res_ln); tbm_584 <- engine_table_tests(res_mw)
for (cas in list(list(nom = "lognormale", tb = tb_584, res = res_ln), list(nom = "MW", tb = tbm_584, res = res_mw))) {
  t584 <- cas$tb
  d584 <- table_detail_groupe(t584, replier = TRUE); p584 <- table_detail_groupe(t584, boot = cas$res$bootstrap)
  sy584 <- table_synthese_groupe(t584)
  verifier(sprintf("Vue Detail (%s) : colonnes Test, Verdict, Type, Statistique, p retenue, Nature en tete, la derniere colonne restant Fonction (#584)", cas$nom),
           identical(names(d584)[seq_along(COL_584)], COL_584) && identical(names(p584), names(d584)) &&
             identical(names(d584)[ncol(d584)], "Fonction") && identical(anyDuplicated(names(d584)), 0L))
  verifier(sprintf("Vue Detail (%s) : Verdict, p retenue et Nature identiques a ceux de la vue Synthese, Statistique egale a la sienne hors sous-ligne de p de famille (#584)", cas$nom),
           identical(d584$Verdict, unname(vapply(t584$verdict, badge_verdict, character(1)))) &&
             identical(d584[["p retenue"]], sy584[["p retenue"]]) && identical(d584[["p retenue"]], fmt_p(t584$p_retenue)) &&
             identical(d584$Nature, sy584$Nature) &&
             identical(paste0(d584$Statistique, .sous_stat_famille(t584)), sy584$Statistique) &&
             identical(p584[c("Verdict", "Statistique", "p retenue", "Nature")],
                       d584[c("Verdict", "Statistique", "p retenue", "Nature")]))
  # Lecture des champs : le commentaire (detail) et les autres colonnes de
  # texte du moteur sont alteres, les quatre colonnes ne bougent pas ; un champ
  # altere (verdict, p_retenue, nature_p, statistique) les fait bouger.
  alt <- t584
  alt$commentaire <- paste("ECHEC OK ALERTE p = 0,0001 exacte TEST INOPERANT", seq_len(nrow(alt)))
  alt$H0 <- "H0 altere"; alt$H1 <- "H1 altere"
  d_alt <- table_detail_groupe(alt)
  verifier(sprintf("Vue Detail (%s) : les quatre colonnes ne lisent pas le texte du commentaire, de H0 ni de H1 (#584, #129)", cas$nom),
           identical(d_alt[c("Verdict", "Statistique", "p retenue", "Nature")],
                     p584[c("Verdict", "Statistique", "p retenue", "Nature")]) &&
             !identical(d_alt[["Motif / commentaire"]], p584[["Motif / commentaire"]]))
  i_p <- which(is.finite(t584$p_retenue))[1]; i_s <- which(is.finite(t584$statistique))[1]
  chg <- function(champ, val) { a <- t584; a[[champ]][i_p] <- val; table_detail_groupe(a) }
  alt_s <- t584; alt_s$statistique[i_s] <- 123.456; d_s <- table_detail_groupe(alt_s)
  verifier(sprintf("Vue Detail (%s) : verdict, p_retenue, nature_p et statistique du moteur gouvernent chacun sa colonne (#584)", cas$nom),
           !identical(chg("verdict", "ECHEC")$Verdict[i_p], p584$Verdict[i_p]) &&
             identical(chg("verdict", "ECHEC")$Verdict[i_p], badge_verdict("ECHEC")) &&
             identical(chg("p_retenue", 0.1234)[["p retenue"]][i_p], "0,1234") &&
             identical(chg("nature_p", "exacte")$Nature[i_p], badge_nature("exacte")) &&
             grepl("123,456", d_s$Statistique[i_s], fixed = TRUE) && !grepl("123,456", p584$Statistique[i_s], fixed = TRUE))
  verifier(sprintf("Vue Detail (%s) : ligne sans p retenue ou sans statistique -> tiret, jamais la p non simulee en repli (#584, ADR 0001)", cas$nom),
           all(p584[["p retenue"]][!is.finite(t584$p_retenue)] == "–") &&
             all(p584$Nature[is.na(t584$nature_p)] == "–") &&
             all(p584$Statistique[!is.finite(t584$statistique)] == "–") &&
             !any(is.finite(t584$p_retenue) & p584[["p retenue"]] == "–"))
}
# Rapport fige : la section Detail de chaque groupe porte les mots Verdict,
# Statistique, p retenue, Nature dans son en-tete, et, sur la ligne de chaque
# test retenu, le badge du verdict et la p retenue ; chaque tableau de Detail est
# dans un cadre defil-detail (regles d'impression partagees, #584).
s_584 <- selection_defaut(tb_584)
f_584 <- tempfile(fileext = ".html")
rapport_html(res_ln, s_584, f_584, interactif = FALSE, identite = idt)
h_584 <- lire(f_584)
sec_584 <- entre(h_584, "<h2 id='tests-retenus'>", "</section>")
det_584 <- regmatches(sec_584, gregexpr("(?s)<div class='defil-detail'>\\s*<table.*?</table>\\s*</div>", sec_584, perl = TRUE))[[1]]
ret_584 <- tb_584[filtrer_selection(tb_584, s_584), , drop = FALSE]
ret_584$cle <- vapply(ret_584$famille, function(f) groupe_de(f)$cle, character(1))
n_gr_584 <- length(unique(ret_584$cle))
verifier("Rapport : une table Detail par groupe, dans un cadre defil-detail, dont l'en-tete commence par Test, Verdict, Type, Statistique, p retenue, Nature (#584)",
         length(det_584) == n_gr_584 && n_gr_584 >= 2L &&
           all(startsWith(sub("^(?s)<div class='defil-detail'>\\s*<table[^>]*><thead><tr>", "", det_584, perl = TRUE),
                          paste0("<th>", COL_584, "</th>", collapse = ""))) &&
           compte(sec_584, "<div class='gris'>Détail</div>") == n_gr_584)
verifier("Rapport : sur la ligne Detail de chaque test retenu, le badge du verdict et la p retenue du moteur (la vue Detail imprimee seule permet de conclure, #584)",
         {
           ok <- vapply(seq_len(nrow(ret_584)), function(i) {
             g <- det_584[grepl(.echap_html(ret_584$test[i]), det_584, fixed = TRUE)]
             l <- unlist(lapply(g, function(x) regmatches(x, gregexpr("<tr>.*?</tr>", x, perl = TRUE))[[1]]))
             l <- l[grepl(paste0(">", .echap_html(ret_584$test[i]), "</span>"), l, fixed = TRUE)]
             length(l) >= 1L && grepl(badge_verdict(ret_584$verdict[i]), l[1], fixed = TRUE) &&
               grepl(paste0("<td>", fmt_p(ret_584$p_retenue[i]), "</td>"), l[1], fixed = TRUE)
           }, NA)
           length(ok) > 0L && all(ok)
         })
# Regles d'impression : largeurs POSITIONNELLES (nth-child) de la vue Detail,
# une par colonne de table_detail_groupe() et une somme de 100 %, en portrait et
# en paysage ; les memes regles dans l'application (app.R) et dans le rapport
# fige (CSS_RAPPORT).
largeurs_css <- function(css) {
  m <- regmatches(css, gregexpr("th:nth-child\\((\\d+)\\) \\{ width:([0-9.]+)%; \\}", css))[[1]]
  data.frame(i = as.integer(sub("th:nth-child\\((\\d+)\\).*", "\\1", m)),
             w = as.numeric(sub(".*width:([0-9.]+)%.*", "\\1", m)))
}
css_land <- entre(CSS_IMPRESSION_DETAIL, "@media (orientation:landscape) {", "      }\n")
css_port <- sub(css_land, "", CSS_IMPRESSION_DETAIL, fixed = TRUE)
w_port <- largeurs_css(css_port); w_land <- largeurs_css(css_land)
verifier("CSS_IMPRESSION_DETAIL : une largeur par colonne de la vue Detail, somme 100 %, en portrait et en paysage (#584, #560)",
         nzchar(css_land) && nrow(w_port) == ncol(table_detail_groupe(tb_584)) && nrow(w_land) == nrow(w_port) &&
           identical(w_port$i, seq_len(nrow(w_port))) && identical(w_land$i, w_port$i) &&
           isTRUE(all.equal(sum(w_port$w), 100)) && isTRUE(all.equal(sum(w_land$w), 100)) &&
           all(w_port$w >= 3.5) && all(w_land$w >= 3.5))
verifier("CSS_IMPRESSION_DETAIL : cadre deplie, en-tete non colle, table a colonnes fixes, badge et code a la police de la cellule (#560, #584)",
         grepl(".defil-detail { overflow:visible; max-height:none; }", CSS_IMPRESSION_DETAIL, fixed = TRUE) &&
           grepl("table-layout:fixed", CSS_IMPRESSION_DETAIL, fixed = TRUE) &&
           grepl("td > span[style*='border-radius']", CSS_IMPRESSION_DETAIL, fixed = TRUE) &&
           grepl("td code { font-size:inherit !important; }", CSS_IMPRESSION_DETAIL, fixed = TRUE) &&
           grepl(".defil-detail table.data tr { break-inside:avoid; }", CSS_IMPRESSION_DETAIL, fixed = TRUE))
verifier("Rapport : les regles d'impression de la vue Detail (CSS_IMPRESSION_DETAIL) sont dans la feuille du rapport, une seule fois (#584)",
         compte(h_584, CSS_IMPRESSION_DETAIL) == 1L && compte(CSS_RAPPORT, CSS_IMPRESSION_DETAIL) == 1L)

## --- Journal d'execution : identite du code (#584, ADR 0009 point 4) ---------
# texte_identite_code() ne fait que restituer les champs de identite_code() ;
# aucun md5 n'est recalcule ni aucun fichier relu.
lig_584 <- texte_identite_code(idt)
verifier("texte_identite_code() : version, md5 de R/engine.R, md5 du chargeur et releve, lus dans identite_code() (#584)",
         length(lig_584) == 4L &&
           identical(lig_584[1], paste("Version de l'outil   :", idt$version, "(DESCRIPTION)")) &&
           identical(lig_584[2], paste("md5 R/engine.R       :", idt$md5_engine)) &&
           identical(lig_584[3], paste("md5 charger_moteur.R :", idt$md5_chargeur)) &&
           identical(lig_584[4], paste("Releve du code       :", idt$releve)) &&
           identical(idt$md5_engine, unname(as.character(tools::md5sum(file.path(.racine, "R", "engine.R"))))) &&
           identical(idt$md5_chargeur, unname(as.character(tools::md5sum(file.path(.racine, "R", "charger_moteur.R"))))) &&
           all(nchar(c(idt$md5_engine, idt$md5_chargeur)) == 32L))
verifier("texte_identite_code() : valeurs fournies restituees telles quelles, sans lecture de fichier (identite fictive)",
         { id <- list(version = "9.9.9", md5_engine = strrep("a", 32), md5_chargeur = strrep("b", 32), releve = "2026-01-01 00:00:00 UTC")
           l <- texte_identite_code(id)
           grepl("9.9.9", l[1], fixed = TRUE) && grepl(strrep("a", 32), l[2], fixed = TRUE) &&
             grepl(strrep("b", 32), l[3], fixed = TRUE) && grepl("2026-01-01 00:00:00 UTC", l[4], fixed = TRUE) })
verifier("texte_identite_code() : champ absent, NULL ou NA -> tiret, identite NULL -> quatre tirets, sans erreur ; libelles alignes sur 21 colonnes (#584)",
         { l0 <- texte_identite_code(NULL); l1 <- texte_identite_code(list(version = "2.0.0", md5_engine = NA_character_))
           all(endsWith(l0[2:4], "–")) && grepl("– (DESCRIPTION)", l0[1], fixed = TRUE) &&
             identical(l1[2], "md5 R/engine.R       : –") && identical(l1[3], "md5 charger_moteur.R : –") &&
             grepl("2.0.0", l1[1], fixed = TRUE) &&
             all(regexpr(":", c(lig_584, l0, l1), fixed = TRUE) == 22L) })


## --- Legende du graphique des facteurs apres agrandissement (C2-5, I m-3) ---
# La verification au navigateur (recouvrement nul aux largeurs mesurees) ne
# se rejoue pas ici : on fige l'orientation et le decalage qui l'assurent.
verifier("Legende du graphique des facteurs, plotly : verticale pour le trapeze (y = -0,55) et pour le carre (y = -0,45), hauteur independante de la largeur, sans recouvrement du titre d'axe (C2-5, I m-3, #736)",
         !requireNamespace("plotly", quietly = TRUE) || {
           lg <- function(pd) suppressWarnings(plotly::plotly_build(plot_mw_facteurs(pd)))$x$layout$legend
           identical(lg(pd567)$orientation, "v") && identical(lg(pd567)$y, -0.55) &&
             identical(lg(pd310)$orientation, "v") && identical(lg(pd310)$y, -0.45)
         })

## --- Lignes de repere des graphiques d'influence (C2-5, 6 m-1) ---------------
# Sans inherit = FALSE, la ligne de repere heritait des marqueurs des barres :
# mode "lines+markers", un rond a chaque extremite, comme deux observations.
verifier("Influence, plotly : lignes de repere de Cook (4/T) et de l'axe zero (jackknife) sans marqueur (C2-5, 6 m-1)",
         !requireNamespace("plotly", quietly = TRUE) ||
           all(vapply(list(plot_influence_cook, plot_influence_sigma), function(f) {
             b <- suppressWarnings(plotly::plotly_build(f(res_ln$plots_data)))$x
             length(b$data) == 2L && identical(b$data[[2]]$mode, "lines")
           }, NA)))

## --- Regressions par colonne : colonnes non tracees (issue #729) -------------
# Triangle 15 x 15 construit sans tirage : treize colonnes a au moins deux
# facteurs (j = 0 a 12), neuf panneaux traces ; l'ordonnee a l'origine est
# testee jusqu'a j = 11 (trois facteurs au moins).
tri729 <- local({
  n <- 15L; m <- matrix(NA_real_, n, n); m[, 1] <- 1000 + 40 * seq_len(n)
  for (j in seq_len(n - 1L)) {
    i <- seq_len(n - j)
    m[i, j + 1L] <- round(m[i, j] * (1 + 2 * exp(-0.5 * j)) * (1 + 0.02 * sin(7 * i + 3 * j)), 2)
  }
  m
})
res729 <- run_engine(methode = "reserve2", triangle = tri729, segment = 1, B = 99,
                     date_reference = DATE_REFERENCE_TESTS)
pd729 <- res729$plots_data
phrase729 <- paste0("Graphique des r&eacute;gressions limit&eacute; &agrave; 9 panneaux : les colonnes de ",
                    "d&eacute;veloppement j = 9, 10, 11, 12 ne sont pas trac&eacute;es ; parmi elles, ",
                    "l'ordonn&eacute;e &agrave; l'origine est test&eacute;e en j = 9, 10, 11.")
verifier("Regressions, triangle 15 x 15 : colonnes non tracees nommees, derniere ligne de note_m1() (#729)",
         identical(vapply(pd729$regressions, function(e) as.numeric(e$j), 0), as.numeric(0:12)) &&
           identical(as.numeric(pd729$origine$j), as.numeric(0:11)) &&
           identical(.note_colonnes_non_tracees(pd729), phrase729) &&
           endsWith(note_m1(pd729), paste0("<br><b>", phrase729, "</b>")))
verifier("Regressions, T = 8 (six colonnes) : aucune mention de colonne non tracee (#729)",
         length(res_mw$plots_data$regressions) == 6L &&
           is.null(.note_colonnes_non_tracees(res_mw$plots_data)) &&
           !grepl("trac&eacute;e", note_m1(res_mw$plots_data), fixed = TRUE))
# Colonne non tracee a deux facteurs (cas T = 12) : nommee, sans rien dire
# d'un test ; table d'origine vide : la phrase est rendue seule.
verifier("Regressions : colonne non tracee sans test de l'ordonnee a l'origine, nommee sans le dire testee ; note reduite a la phrase si aucune colonne n'est testee (#729)",
         identical(.note_colonnes_non_tracees(list(regressions = pd729$regressions[1:10],
                                                   origine = pd729$origine[pd729$origine$j <= 8, ])),
                   "Graphique des r&eacute;gressions limit&eacute; &agrave; 9 panneaux : la colonne de d&eacute;veloppement j = 9 n'est pas trac&eacute;e.") &&
           identical(note_m1(list(regressions = pd729$regressions, origine = NULL)),
                     .note_colonnes_non_tracees(list(regressions = pd729$regressions))))
verifier("Regressions : limite d'affichage ecrite une seule fois, defaut de plot_mw_regressions() et de la phrase (#729)",
         identical(MAX_PANNEAUX_REGRESSIONS, 9L) &&
           identical(formals(plot_mw_regressions)$max_panneaux, quote(MAX_PANNEAUX_REGRESSIONS)) &&
           identical(formals(.note_colonnes_non_tracees)$max_panneaux, quote(MAX_PANNEAUX_REGRESSIONS)))
rapport729 <- function(interactif) {
  f <- tempfile(fileext = ".html"); on.exit(unlink(f))
  rapport_html(res729, NULL, f, interactif = interactif, identite = idt); lire(f)
}
verifier("Rapport fige, triangle 15 x 15 (graphiques figes) : la phrase des colonnes non tracees une fois (#729)",
         compte(rapport729(FALSE), phrase729) == 1L)
if (requireNamespace("plotly", quietly = TRUE) && requireNamespace("htmltools", quietly = TRUE)) {
  verifier("Rapport fige, triangle 15 x 15 (graphiques interactifs) : la phrase des colonnes non tracees une fois (#729)",
           compte(rapport729(TRUE), phrase729) == 1L)
  # Titres d'axes : C(i,j+1) sur les trois panneaux de gauche, C(i,j) sous les
  # trois du bas ; etiquettes "j = k" ancrees a gauche et en haut de chacun.
  verifier("Regressions, plotly : titres d'axes C(i,j) (trois panneaux du bas) et C(i,j+1) (trois de gauche), etiquettes ancrees dans leur panneau (#729)",
           {
             L <- suppressWarnings(plotly::plotly_build(plot_mw_regressions(pd729)))$x$layout
             titres <- function(lettre) {
               a <- sort(grep(paste0("^", lettre, "axis[0-9]*$"), names(L), value = TRUE))
               a <- a[order(as.integer(paste0("0", sub("^.axis", "", a))))]
               unname(vapply(a, function(k) {
                 t <- L[[k]]$title; if (is.list(t)) t <- t$text; if (is.null(t)) "" else t }, ""))
             }
             identical(titres("x"), c(rep("", 6), rep("C(i,j)", 3))) &&
               identical(titres("y"), rep(c("C(i,j+1)", "", ""), 3)) &&
               length(L$annotations) == 9L &&
               all(vapply(L$annotations, function(a) identical(a$xanchor, "left") &&
                            identical(a$yanchor, "top"), NA))
           })
  # De un a neuf panneaux (quatre : 2 x 2 ; 5, 7 et 8 : derniere rangee
  # incomplete) : la place de chaque panneau est lue dans les domaines de ses
  # axes, sans supposer le nombre de colonnes ni la numerotation des axes.
  titres_en_place <- function(n) {
    b <- suppressWarnings(plotly::plotly_build(plot_mw_regressions(pd729, max_panneaux = n)))$x
    P <- do.call(rbind, lapply(Filter(function(t) identical(t$mode, "markers"), b$data), function(t) {
      ax <- b$layout[[sub("^x", "xaxis", t$xaxis)]]; ay <- b$layout[[sub("^y", "yaxis", t$yaxis)]]
      titre <- function(a) paste0("", if (is.list(a$title)) a$title$text else a$title)
      data.frame(gauche = ax$domain[1], bas = ay$domain[1], tx = titre(ax), ty = titre(ay))
    }))
    bas_colonne <- stats::ave(P$bas, round(P$gauche, 6), FUN = min)
    nrow(P) == n &&
      identical(P$ty, ifelse(P$gauche < min(P$gauche) + 1e-6, "C(i,j+1)", "")) &&
      identical(P$tx, ifelse(P$bas < bas_colonne + 1e-6, "C(i,j)", ""))
  }
  verifier("Regressions, plotly, 1 a 9 panneaux : C(i,j+1) sur chaque panneau de la colonne de gauche, C(i,j) sous le dernier panneau de chaque colonne, par leur position (#729, #736)",
           identical(Filter(function(n) !titres_en_place(n), 1:9), integer(0)))
}

## --- Lecture des bandes a 90 % (issue #730) ---------------------------------
# Les huit textes sont recopies ici de l'avis d'actuary (partie B), avec leurs
# accents, et compares au texte rendu apres lecture des entites HTML. res_cible
# (V3b, B = 99) et res_ln (V1 au bord, B = 99) portent les rangs 2 et 4 ; les
# rangs 1 et 3 sont obtenus en posant les bornes simultanees ; volumes
# constants a B = 599 pour que la bande simultanee du QQ-plot existe.
.lettres730 <- c(eacute = "\u00e9", egrave = "\u00e8", ecirc = "\u00ea", agrave = "\u00e0")
txt730 <- function(x) {
  if (is.null(x)) return(NULL)
  for (e in names(.lettres730)) x <- gsub(paste0("&", e, ";"), .lettres730[[e]], x, fixed = TRUE)
  x
}
DN <- "Dispersion-niveau : delta estim\u00e9 est int\u00e9rieur, "
QN <- "QQ-plot : delta estim\u00e9 est int\u00e9rieur, "
MC <- ", qui a la m\u00eame loi de r\u00e9f\u00e9rence que les p-values Monte-Carlo. "
SIM <- "que des donn\u00e9es simul\u00e9es sous le mod\u00e8le ajust\u00e9, \u00e0 delta int\u00e9rieur, produisent aussi dans environ un cas sur dix ; "
AUTRES <- "cela ne prouve pas l'ad\u00e9quation. Les autres bandes (aplats et pointill\u00e9s) ne se lisent pas seules."
NC <- " n'a pas pu \u00eatre calcul\u00e9e (motif sous le titre du graphique) : aucune sortie ne se lit sur ce graphique, et "
T730 <- list(
  spread = c(
    paste0(DN, "la bande \u00e0 lire est la bande simultan\u00e9e en tirets", MC,
           "Seule la courbe liss\u00e9e s'y compare, non les points. Si elle en sort, c'est un \u00e9cart, ",
           "que la bande est construite pour limiter \u00e0 un cas sur dix au plus sur des donn\u00e9es ",
           "simul\u00e9es sous le mod\u00e8le ajust\u00e9, \u00e0 delta int\u00e9rieur ; si elle y reste, ", AUTRES),
    paste0(DN, "mais la bande simultan\u00e9e en tirets", NC, "les bandes en aplat ne la remplacent pas."),
    paste0("Dispersion-niveau : la bande \u00e0 lire est la bande simultan\u00e9e (aplat le plus clair). ",
           "Seule la courbe liss\u00e9e s'y compare, non les points. Une courbe qui y reste ne prouve pas ",
           "l'ad\u00e9quation ; une sortie de la seule bande ponctuelle n'est pas un signal."),
    paste0("Dispersion-niveau : la bande simultan\u00e9e", NC, "la bande ponctuelle ne la remplace pas.")),
  qq = c(
    paste0(QN, "la bande \u00e0 lire est la bande simultan\u00e9e en tirets", MC,
           "Seuls les points s'y comparent, non la droite. Si au moins un point en sort, c'est un \u00e9cart, ",
           SIM, "si tous y restent, ", AUTRES),
    paste0(QN, "mais la bande simultan\u00e9e en tirets", NC, "les bandes en aplat ne la remplacent pas."),
    paste0("QQ-plot : la bande \u00e0 lire est la bande simultan\u00e9e (aplat le plus clair). ",
           "Seuls les points s'y comparent, non la droite. Des points qui y restent tous ne prouvent pas ",
           "l'ad\u00e9quation ; une sortie de la seule bande ponctuelle n'est pas un signal."),
    paste0("QQ-plot : la bande simultan\u00e9e", NC, "la bande ponctuelle ne la remplace pas.")))
pd_v3b <- res_cible$plots_data
pd_v1 <- res_ln$plots_data
pd_sim3b <- local({
  p <- pd_v3b
  for (q in c("spread", "qq"))
    p$enveloppes_regime[[q]]$bandes[c("sim_bas", "sim_haut")] <- p$enveloppes_regime[[q]]$bandes[c("bas", "haut")]
  p
})
pd_sim1 <- local({
  p <- pd_v1
  p$spread_enveloppe$bandes[c("sim_bas", "sim_haut")] <- p$spread_enveloppe$bandes[c("bas", "haut")]
  p$qqnorm$env_sim_bas <- p$qqnorm$env_bas; p$qqnorm$env_sim_haut <- p$qqnorm$env_haut
  p
})
verifier("note_bandes() : jeux au contrat attendu (V3b sans bande simultanee, V1 ponctuelle seule) (#730)",
         identical(pd_v3b$enveloppes_regime$variante, "V3b") &&
           identical(pd_v1$enveloppes_regime$variante, "V1") &&
           identical(.cond_bandes(.cond_env(pd_v3b, "spread")), c(sim = FALSE, ponct = TRUE)) &&
           identical(.cond_bandes(.cond_env(pd_v3b, "qq")), c(sim = FALSE, ponct = TRUE)) &&
           identical(.spread_bandes(pd_v1), c(sim = FALSE, ponct = TRUE)) &&
           identical(.qq_bandes(pd_v1), c(sim = FALSE, ponct = TRUE)))
for (q in c("spread", "qq"))
  verifier(sprintf("note_bandes(\"%s\") : les quatre textes d'actuary, mot pour mot, selon la variante et la bande simultanee (#730)", q),
           identical(txt730(note_bandes(pd_sim3b, q)), T730[[q]][1]) &&
             identical(txt730(note_bandes(pd_v3b, q)), T730[[q]][2]) &&
             identical(txt730(note_bandes(pd_sim1, q)), T730[[q]][3]) &&
             identical(txt730(note_bandes(pd_v1, q)), T730[[q]][4]))
res_vc730 <- run_engine(xt = rep(110, 8), yt = yt, methode = "premium", segment = 1, B = 599,
                        nature_donnees = "brutes", date_reference = DATE_REFERENCE_TESTS)
verifier("note_bandes(), volumes constants : texte 3 sous le QQ-plot, aucun sous la dispersion-niveau (aucune bande) (#730)",
         identical(res_vc730$plots_data$enveloppes_regime$variante, "V1") &&
           identical(txt730(note_bandes(res_vc730$plots_data, "qq")), T730$qq[3]) &&
           !any(.spread_bandes(res_vc730$plots_data)) &&
           is.null(note_bandes(res_vc730$plots_data, "spread")))
verifier("note_bandes() : aucun texte sans variante (objet ancien ou NA), sans bande tracee, graphique vide ou methode reserve2 (#730)",
         all(vapply(c("spread", "qq"), function(q) {
           ancien <- pd_v3b; ancien$enveloppes_regime <- NULL
           na <- pd_v1; na$enveloppes_regime$variante <- NA_character_
           nu <- pd_v1; nu$spread_enveloppe <- NULL; nu$qq_enveloppe <- NULL
           nu3 <- pd_v3b; nu3$spread_enveloppe <- NULL; nu3$qq_enveloppe <- NULL
           nu3$enveloppes_regime$qq <- NULL; nu3$enveloppes_regime$spread <- NULL
           vide <- pd_v1; vide[[switch(q, spread = "spread", qq = "qqline")]] <- NULL
           all(vapply(list(ancien, na, nu, nu3, vide, res_mw$plots_data),
                      function(p) is.null(note_bandes(p, q)), NA))
         }, NA)))
notes730 <- function(res) lapply(.graphiques_rapport(res)[2:3], function(o) o$note)
verifier("Rapport fige : les notes H2 et H3 sont celles de note_bandes() (#730)",
         identical(notes730(res_cible),
                   list(note_bandes(res_cible$plots_data, "spread"), note_bandes(res_cible$plots_data, "qq"))) &&
           identical(txt730(notes730(res_ln)[[2]]), T730$qq[4]))
rapport730 <- function(res, interactif) {
  f <- tempfile(fileext = ".html"); on.exit(unlink(f))
  rapport_html(res, NULL, f, interactif = interactif, identite = idt); lire(f)
}
present730 <- function(h) {
  n <- c(note_bandes(res_cible$plots_data, "spread"), note_bandes(res_cible$plots_data, "qq"))
  length(n) == 2L && all(vapply(n, function(x) compte(h, sprintf("<div class='gris'>%s</div>", x)) == 1L, NA))
}
verifier("Rapport fige (graphiques figes) : les deux textes, une fois chacun (#730)",
         present730(rapport730(res_cible, FALSE)))
if (requireNamespace("plotly", quietly = TRUE) && requireNamespace("htmltools", quietly = TRUE))
  verifier("Rapport fige (graphiques interactifs) : les deux textes, une fois chacun (#730)",
           present730(rapport730(res_cible, TRUE)))

## --- Impression des graphiques du rapport interactif (issue #727) ------------
if (requireNamespace("plotly", quietly = TRUE) && requireNamespace("htmltools", quietly = TRUE)) {
  h727 <- rapport730(res_cible, TRUE)
  verifier("Rapport interactif : regles d'impression des graphiques et script de l'application dans l'en-tete, une fois chacun (#727)",
           { tete <- substr(h727, 1L, regexpr("<body>", h727, fixed = TRUE))
             compte(tete, paste0("<style>", CSS_IMPRESSION_GRAPHES, "</style>")) == 1L &&
               compte(tete, paste0("<script>", JS_IMPRESSION_GRAPHES, "</script>")) == 1L &&
               compte(h727, JS_IMPRESSION_GRAPHES) == 1L })
}
h727p <- rapport730(res_cible, FALSE)
verifier("Rapport fige (graphiques figes) : ni regle d'impression des graphiques plotly ni script (#727)",
         exists("JS_IMPRESSION_GRAPHES") && !grepl("<script", h727p, fixed = TRUE) &&
           !grepl("js-plotly-plot", h727p, fixed = TRUE) && !grepl("impr-gl", h727p, fixed = TRUE))

## --- Impression des badges de verdict (issue #769) ---------------------------
# Sans print-color-adjust, le navigateur n'imprime pas le fond du badge : le
# texte blanc sort gris pale, sans distinction entre OK, ALERTE et ECHEC. La
# mesure sur un PDF (Chromium) n'est pas rejouee ici : le test tient le style.
.style769 <- function(v) sub("^<span style='([^']*)'>.*$", "\\1", badge_verdict(v))
.decl769 <- function(v) strsplit(.style769(v), ";", fixed = TRUE)[[1]]
verifier("badge_verdict() : fond, texte blanc, print-color-adjust:exact et -webkit-print-color-adjust:exact dans le style du badge, pour OK, ALERTE, ECHEC et INFO (#769)",
         all(vapply(c("OK", "ALERTE", "ECHEC", "INFO"), function(v) {
           d <- .decl769(v)
           all(c("color:#fff", "print-color-adjust:exact", "-webkit-print-color-adjust:exact") %in% d) &&
             sum(startsWith(d, "background:#")) == 1L && endsWith(badge_verdict(v), paste0(">", v, "</span>"))
         }, logical(1))))
verifier("Rapport fige (graphiques figes) : chaque badge de verdict a fond colore porte print-color-adjust:exact (#769)",
         { s <- regmatches(h727p, gregexpr("<span style='background:[^']*'>(OK|ALERTE|ECHEC|INFO)</span>", h727p))[[1]]
           length(s) > 0L && all(grepl(";-webkit-print-color-adjust:exact;print-color-adjust:exact'>", s, fixed = TRUE)) &&
             compte(h727p, "border-radius:10px") == length(s) })

fin_fichier()

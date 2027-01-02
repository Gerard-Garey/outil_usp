###############################################################################
#  tests/unitaires/test_application_partie_2.R  --  APPLICATION SHINY,
#  seconde partie (processus Shiny)
#
#  Seconde moitie de la partie Shiny de test_application.R (voir son en-tete
#  pour les proprietes verifiees), coupee en deux fichiers (issue #561, etape 4
#  de S8) pour raccourcir le chemin critique d'un lot de la CI : ce fichier
#  lance un second processus R, qui rejoue seize des vingt-deux blocs
#  testServer (#155, #212, #199, #240, #498, #236, #412, #483, #499, #497,
#  #518, #556, #569, #567, #636, #637, #722 et #723), puis les blocs de #634, de
#  #725, de #726 et de #773 ; les six autres (#212 garde, #236 base,
#  #226, #380, #488, #504)
#  et les assertions hors processus sont dans test_application.R. Chaque bloc
#  garde son texte et son ordre relatif ; les aides communes de la grille
#  (fichier, grille, apercu, garde, base) et l'en-tete du processus sont
#  recopiees de test_application.R, a tenir identiques. Les definitions de
#  l'issue #155 (grille_html, a_id, a_val, fichier_tri, tri10, meme_tri), de
#  #199 (saisie199), de #483 (depot, xlsx_dispo) et de #497 (tri_champs) ne
#  servent qu'aux blocs de ce fichier : elles y restent ensemble. Sans shiny, le
#  fichier n'exerce rien (note en fin de fichier).
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_application_partie_2.R")

.racine <- if (exists("RACINE", inherits = TRUE)) RACINE else
           if (file.exists("R/engine.R")) "." else if (file.exists("../R/engine.R")) ".." else "../.."

## --- Grille des series et journal (issues #134, #136) -------------------------
if (requireNamespace("shiny", quietly = TRUE)) {
  # Scenarios de l'issue #155 (dimension du triangle, reinitialisation),
  # ajoutes au script du processus fils ; chaine brute, sans echappement.
  .bloc_155 <- r"---(
## Dimension du triangle et reinitialisation (issue #155, Q-R7-2 (A))
grille_html <- function(output) as.character(output$grille_donnees$html)
a_id <- function(h, id) grepl(sprintf('id="%s"', id), h, fixed = TRUE)
a_val <- function(h, id, v) grepl(sprintf('id="%s" type="number" class="shiny-input-number form-control" value="%s"',
                                         id, v), h, fixed = TRUE)
# Fichier de triangle n x n au format de l'import (colonnes i, j0, j1...).
fichier_tri <- function(tri) {
  f <- tempfile(fileext = ".csv"); n <- nrow(tri)
  utils::write.csv(data.frame(i = seq_len(n) - 1L,
                              setNames(as.data.frame(tri), paste0("j", seq_len(n) - 1L))),
                   f, row.names = FALSE, na = "")
  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f,
             stringsAsFactors = FALSE)
}
tri10 <- round(ea$triangle_defaut(10) * 1.1, 2)
meme_tri <- function(x, y) identical(dim(x), dim(y)) && isTRUE(all.equal(x, y, tolerance = 0))
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  g1 <- grille_html(output)
  session$setInputs(x_1 = 999)
  session$setInputs(reinit = 2)
  g2 <- grille_html(output)
  a("series deja par defaut, seconde reinitialisation : grille redessinee, valeur par defaut (#155 c)",
    identical(donnees(), ea$DONNEES_DEFAUT) && identical(version_grille(), 2L) &&
      !identical(g1, g2) && grepl('data-version="2"', g2, fixed = TRUE) && a_val(g2, "x_1", "104.2"))
  t0 <- triangle()
  session$setInputs(fichier_import = fichier(6)); session$setInputs(profondeur = 6)
  a("import d'une serie de 6 annees, puis T = 6 : triangle 8 x 8 garde (#155 a)",
    nrow(donnees()) == 6L && nrow(t0) == 8L && identical(triangle(), t0))
  g3 <- grille_html(output)
  session$setInputs(fichier_import = fichier(6))
  a("second import du meme fichier de series : grille redessinee (#155 c)",
    !identical(g3, grille_html(output)))
  session$setInputs(methode = "reserve2")
  a("passage en reserve no 2 apres l'import : triangle 8 x 8 garde (#155 a)",
    identical(triangle(), t0) && a_id(grille_html(output), "c_7_0") &&
      !a_id(grille_html(output), "c_8_0"))
  session$setInputs(profondeur = 5)
  a("reserve no 2, T = 5 : triangle 8 x 8 inchange, aucune troncature (#155 b)",
    identical(triangle(), t0))
  session$setInputs(profondeur = 12)
  a("reserve no 2, T = 12 : triangle 8 x 8 inchange, aucun prolongement (#155 b)",
    identical(triangle(), t0))
  session$setInputs(reinit = 3)
  a("Reinitialiser avec T = 12 : triangle par defaut 12 x 12, seul changement de dimension (#155)",
    identical(triangle(), ea$triangle_defaut(12)) && a_id(grille_html(output), "c_11_0"))
  g4 <- grille_html(output)
  session$setInputs(c_0_0 = 1)
  session$setInputs(reinit = 4)
  a("triangle deja par defaut, seconde reinitialisation : grille redessinee, valeur par defaut (#155 c)",
    identical(triangle(), ea$triangle_defaut(12)) && !identical(g4, grille_html(output)) &&
      a_val(grille_html(output), "c_0_0", "300"))
  session$setInputs(fichier_import = fichier_tri(tri10))
  a("import d'un triangle 10 x 10 avec T = 12 : dimension 10 gardee (#155)",
    meme_tri(triangle(), tri10) && a_id(grille_html(output), "c_9_0") &&
      !a_id(grille_html(output), "c_10_0"))
  session$setInputs(profondeur = 8)
  a("triangle importe 10 x 10, puis T = 8 : dimension gardee (#155 b)", meme_tri(triangle(), tri10))
})
# Demarrage sur un fichier de triangle 10 x 10, sans fichier de series
# (T_INIT = 8, jeu par defaut) : app.R est relu dans un dossier temporaire
# qui porte usp_donnees_MW.csv ; le depot n'est pas touche.
tmp <- tempfile("app155_"); dir.create(file.path(tmp, "R"), recursive = TRUE)
invisible(file.copy(c("app.R", "DESCRIPTION"), tmp))
invisible(file.copy(file.path("R", c("engine.R", "charger_moteur.R", "display_helpers.R")), file.path(tmp, "R")))
invisible(file.copy(fichier_tri(tri10)$datapath, file.path(tmp, "usp_donnees_MW.csv")))
ici <- setwd(tmp); eb <- new.env(); app_b <- source("app.R", local = eb)$value; setwd(ici)
testServer(app_b, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", profondeur = eb$T_INIT)))
  a("demarrage : triangle 10 x 10 lu, T = 8 (series par defaut) : dimension gardee (#155 a)",
    identical(eb$T_INIT, 8L) && isTRUE(eb$CHARGE_MW$statut$ok) && meme_tri(triangle(), tri10) &&
      a_id(grille_html(output), "c_9_0"))
})
)---"
  # Portee de PROFONDEUR_MAX (issue #212, regle "T = donnees chargees" du
  # mainteneur du 14/10/2026). updateNumericInput() et showNotification()
  # sont remplaces, dans l'environnement d'app.R, par un releve : la session
  # simulee de shiny ne renvoie pas au serveur la valeur poussee dans le
  # champ T. Mesure avant correction (14/10/2026, testServer) : triangle
  # 41 x 41 importe en 1,65 s, 100 x 100 en 12,0 s (rendu de la grille,
  # HTML de 1,86 Mo) ; series reinitialisees avec T saisi = 12 ou 40 : champ
  # T inchange, avec T = 200 : champ T a 40, pour 8 annees chargees.
  .bloc_212 <- r"---(
## Portee de PROFONDEUR_MAX : regle "T = donnees chargees" (issue #212)
maj212 <- list(); notifs212 <- character(0)
assign("updateNumericInput", function(session, inputId, value = NULL, ...) {
  maj212[[length(maj212) + 1L]] <<- list(id = inputId, value = value); invisible(NULL)
}, envir = ea)
assign("showNotification", function(ui, ...) {
  notifs212 <<- c(notifs212, paste(as.character(ui), collapse = "")); invisible("id")
}, envir = ea)
champ_T <- function() vapply(Filter(function(m) identical(m$id, "profondeur"), maj212),
                             function(m) as.numeric(m$value), numeric(1))
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  t0 <- triangle(); v0 <- version_grille()
  f41 <- fichier_tri(ea$triangle_defaut(41))
  maj212 <<- list(); notifs212 <<- character(0)
  duree <- system.time(session$setInputs(fichier_import = f41))[["elapsed"]]
  a("import d'un triangle 41 x 41 : refuse, triangle courant 8 x 8 et grille gardes (#212)",
    identical(triangle(), t0) && identical(version_grille(), v0) &&
      a_id(grille_html(output), "c_7_0") && !a_id(grille_html(output), "c_8_0"))
  a("import d'un triangle 41 x 41 : statut d'import au texte unique (fichier, donnees courantes conservees, motif), notification unique, champ T non touche (#212, #556)",
    identical(statut_import()$ok, FALSE) &&
      identical(statut_import()$msg,
                sprintf("Import du fichier %s (CSV) refuse ; donnees courantes conservees. Motif : %s",
                        f41$name, ea$refus_dimension_triangle(41L))) &&
      identical(notifs212, "Import refuse ; donnees courantes conservees : voir le statut d'import.") &&
      !length(champ_T()))
  a("import d'un triangle 41 x 41 : refus en moins de 1 s (1,65 s avant #212)", duree < 1)
  session$setInputs(fichier_import = fichier_tri(ea$triangle_defaut(40)))
  a("import d'un triangle 40 x 40 : accepte, dimension gardee (#212)",
    identical(dim(triangle()), c(40L, 40L)) &&
      isTRUE(all.equal(triangle(), ea$triangle_defaut(40))) && isTRUE(statut_import()$ok) &&
      a_id(grille_html(output), "c_39_0"))
  maj212 <<- list(); notifs212 <<- character(0)
  session$setInputs(profondeur = 200, reinit = 2)
  a("saisie T = 200, reserve no 2 : triangle par defaut 40 x 40, champ T a 40, message de plafonnement (#194)",
    identical(triangle(), ea$triangle_defaut(40)) && identical(champ_T(), 40) &&
      identical(notifs212, c("Profondeur T = 200 au-dela du maximum de 40 : T = 40 retenu.",
                             "Donnees reinitialisees : triangle par defaut 40 x 40.")))
})
for (T212 in c(12, 200)) testServer(app, {
  do.call(session$setInputs, modifyList(base, list(profondeur = T212)))
  maj212 <<- list(); notifs212 <<- character(0)
  session$setInputs(reinit = 1)
  a(sprintf("series, T saisi = %d : reinitialisation, 8 annees chargees, champ T ramene a 8 (#212)", T212),
    identical(donnees(), ea$DONNEES_DEFAUT) && identical(champ_T(), 8) &&
      identical(notifs212, "Donnees reinitialisees : series par defaut de 8 annees, T = 8."))
})
testServer(app, {
  do.call(session$setInputs, base)
  maj212 <<- list(); notifs212 <<- character(0)
  session$setInputs(reinit = 1)
  a("series, T saisi = 8 : reinitialisation sans mise a jour du champ T (#212)",
    identical(donnees(), ea$DONNEES_DEFAUT) && !length(champ_T()) &&
      identical(notifs212, "Donnees reinitialisees : series par defaut de 8 annees, T = 8."))
})
# Series de plus de 40 annees (issue #286, option (a)) : meme refus motive que
# le triangle. Mesure avant correction (issue #286, testServer) : 60 annees
# importees, champ T pousse a 60 au-dela de sa borne PROFONDEUR_MAX.
testServer(app, {
  do.call(session$setInputs, base)
  d0 <- donnees(); v0 <- version_grille()
  maj212 <<- list(); notifs212 <<- character(0)
  f60 <- fichier(60)
  session$setInputs(fichier_import = f60)
  a("import de series de 60 annees : refuse, series courantes et grille gardees, champ T non touche (#286)",
    identical(donnees(), d0) && identical(version_grille(), v0) &&
      identical(statut_import()$ok, FALSE) &&
      identical(statut_import()$msg,
                sprintf("Import du fichier %s (CSV) refuse ; donnees courantes conservees. Motif : %s",
                        f60$name, ea$refus_dimension_series(60L))) &&
      identical(notifs212, "Import refuse ; donnees courantes conservees : voir le statut d'import.") &&
      !length(champ_T()))
  maj212 <<- list()
  session$setInputs(fichier_import = fichier(40))
  a("import de series de 40 annees : accepte, champ T pousse a 40 (#286)",
    nrow(donnees()) == 40L && identical(champ_T(), 40))
  # Refus motive du lecteur xlsx (#522) : classeur dont la ligne 1 est vide
  # (lignes descendues d'une ligne dans le XML ; paquet zip ou commande zip
  # requis). Sans l'un ni l'autre : assertion sautee, signalee dans le
  # libelle (meme nombre d'assertions, comme le bloc de #488).
  nom522 <- "import d'un classeur a ligne 1 vide : statut \"Import du fichier ligne1.xlsx (XLSX) refuse ; donnees courantes conservees. Motif : <texte du moteur>\", notification unique, series gardees (#522, #556)"
  zip522 <- requireNamespace("zip", quietly = TRUE)
  if (zip522 || nzchar(Sys.which("zip"))) {
    f522 <- tempfile(fileext = ".xlsx")
    get("engine_ecrire_xlsx", envir = ea)(data.frame(xt = 100:107, yt = 60:67), f522)
    x522 <- tempfile("x522_"); utils::unzip(f522, exdir = x522)
    fs <- file.path(x522, "xl", "worksheets", "sheet1.xml")
    s <- paste(readLines(fs, warn = FALSE), collapse = "")
    m <- gregexpr('<(row|c) r="[A-Z]*[0-9]+"', s)
    regmatches(s, m) <- lapply(regmatches(s, m), function(tk) vapply(tk, function(t)
      sub('[0-9]+"$', paste0(as.integer(sub('.*[^0-9]([0-9]+)"$', "\\1", t)) + 1L, '"'), t), "", USE.NAMES = FALSE))
    writeLines(s, fs, useBytes = TRUE)
    unlink(f522); od <- setwd(x522)
    if (zip522) zip::zipr(f522, list.files(".", all.files = TRUE, no.. = TRUE), include_directories = FALSE)
    else utils::zip(f522, list.files(".", all.files = TRUE, no.. = TRUE), flags = "-r9Xq")
    setwd(od)
    d40 <- donnees(); notifs212 <<- character(0)
    suppressMessages(session$setInputs(fichier_import = list(name = "ligne1.xlsx", datapath = f522)))
    a(nom522,
      identical(statut_import()$ok, FALSE) && identical(donnees(), d40) &&
        identical(statut_import()$msg, paste("Import du fichier ligne1.xlsx (XLSX) refuse ; donnees courantes conservees. Motif :",
          "Ligne 1 du fichier sans aucune valeur : l'en-tete du tableau doit etre en ligne 1, sans ligne au-dessus ; supprimer la ou les lignes vides au-dessus de l'en-tete.")) &&
        identical(notifs212, "Import refuse ; donnees courantes conservees : voir le statut d'import."))
    unlink(c(f522, x522), recursive = TRUE)
  } else a(paste0(nom522, " ; saute (ni paquet ni commande zip)"), TRUE)
})
rm("updateNumericInput", "showNotification", envir = ea)
)---"
  # Objet rbind non fonction de l'environnement global (issue #199) : la
  # table des controles (output$tab_controles) est rendue dans deux sessions,
  # sans puis avec rbind <- 5 pose avant le calcul, sur la grille du jeu par
  # defaut renseignee (sans elle, R() reste vide et la table n'est pas rendue).
  # Mordant : avec do.call(rbind, ...), la seconde session leve "'what' must
  # be a function or character string" (mesure du 06/10/2026, shiny 1.8.0).
  .bloc_199 <- r"---(
## Objet rbind de l'environnement global (issue #199)
r199 <- new.env()
d199 <- ea$DONNEES_DEFAUT
saisie199 <- c(setNames(as.list(d199$xt), paste0("x_", seq_len(nrow(d199)))),
               setNames(as.list(d199$yt), paste0("y_", seq_len(nrow(d199)))))
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  session$setInputs(go = 1)
  r199$sans <- tryCatch(output$tab_controles, error = function(e) e)
})
assign("rbind", 5, envir = globalenv())
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  session$setInputs(go = 1)
  r199$avec <- tryCatch(output$tab_controles, error = function(e) e)
})
rm(list = "rbind", envir = globalenv())
a("objet non fonction rbind global : table des controles identical a celle rendue sans lui (#199)",
  is.character(r199$sans) && grepl("<table", r199$sans, fixed = TRUE) &&
    identical(r199$avec, r199$sans))
)---"
  # Ligne "P-values Monte-Carlo" du bloc Etat et du journal, graine du flux
  # dans le journal (issue #240, Q-A4-12 (B)) : textes de texte_p_mc_regime()
  # et de valeurs_generateur(), lus dans le resultat, presents en primes (jeu
  # par defaut) et absents en reserve no 2 (triangle par defaut) ; graine de
  # la loi nulle SW : l'inverse (reserve no 2 seulement, #351).
  .bloc_240 <- r"---(
## Ligne "P-values Monte-Carlo" du bloc Etat (issue #240)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  session$setInputs(go = 1)
  et <- as.character(output$etat$html)
  lig <- texte_p_mc_regime(resultat())
  a("bloc Etat (primes) : ligne P-values Monte-Carlo, texte de texte_p_mc_regime() (#240)",
    is.character(lig) && grepl("<b>P-values Monte-Carlo</b>", et, fixed = TRUE) &&
      grepl(htmltools::htmlEscape(lig), et, fixed = TRUE))
  jo <- output$tab_meta
  a("journal (primes) : ligne P-values Monte-Carlo entre la granularite et alpha, graine du flux 20800000 (#240)",
    grepl(paste0("P-values Monte-Carlo : ", lig, " \n"), jo, fixed = TRUE) &&
      regexpr("Granularite p_mc", jo, fixed = TRUE) < regexpr("P-values Monte-Carlo", jo, fixed = TRUE) &&
      regexpr("P-values Monte-Carlo", jo, fixed = TRUE) < regexpr("Seuil alpha", jo, fixed = TRUE) &&
      grepl("Graine flux regime   : 20800000 ", jo, fixed = TRUE))
  a("journal (primes) : pas de ligne 'Graine loi nulle SW' (consignee en reserve no 2 seulement, #351)",
    !grepl("Graine loi nulle SW", jo, fixed = TRUE) &&
      is.null(resultat()$metadata$seed_loi_nulle_sw))
  session$setInputs(methode = "reserve2", reinit = 2)
  # Le navigateur rend la grille du triangle : ses cellules observees c_i_j
  # sont relues, sans quoi le moteur refuse un triangle vide.
  tr <- triangle(); k <- which(!is.na(tr), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  session$setInputs(go = 2)
  et <- as.character(output$etat$html)
  a("bloc Etat (reserve no 2) : aucune ligne P-values Monte-Carlo (#240)",
    isTRUE(resultat()$ok) && identical(resultat()$metadata$methode, "reserve2") &&
      grepl("sigma_USP", et, fixed = TRUE) && !grepl("P-values Monte-Carlo", et, fixed = TRUE))
  jo <- output$tab_meta
  a("journal (reserve no 2) : ni ligne P-values Monte-Carlo ni graine du flux (#240)",
    grepl("Seuil alpha", jo, fixed = TRUE) && !grepl("P-values Monte-Carlo", jo, fixed = TRUE) &&
      !grepl("Graine flux regime", jo, fixed = TRUE))
  a("journal (reserve no 2) : ligne 'Graine loi nulle SW' presente, graine du moteur (#351)",
    grepl(paste0("Graine loi nulle SW  : ",
                 format(resultat()$metadata$seed_loi_nulle_sw, scientific = FALSE), " "),
          jo, fixed = TRUE) && identical(resultat()$metadata$seed_loi_nulle_sw, 20260901))
})
)---"
  # Regle des verdicts, alpha du resultat et du panneau (issue #498) : la regle
  # (quatre phrases d'engine_regle_verdicts(), alpha du RESULTAT) ouvre le
  # tableau des tests, jamais celui des controles ; la colonne Sens figure en
  # Synthese et en Detail ; le bloc Etat donne l'alpha du resultat et signale,
  # sans recalcul, un alpha du panneau different (texte_resultat_perime(), #725).
  .bloc_498 <- r"---(
## Regle des verdicts, alpha du resultat et du panneau (issue #498)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  avant <- tryCatch(as.character(output$tests_par_hypothese$html), error = function(e) e)
  a("avant tout calcul : onglet Tests sans regle, ni erreur autre que l'annulation du rendu (#498)",
    inherits(avant, "shiny.silent.error"))
  session$setInputs(go = 1)
  ph <- engine_regle_verdicts(resultat()$metadata$alpha)
  h <- as.character(output$tests_par_hypothese$html)
  et <- as.character(output$etat$html)
  a("calcul abouti au jeu par defaut, alpha 0,1 du resultat (#498)",
    isTRUE(resultat()$ok) && identical(resultat()$metadata$alpha, 0.1))
  pos <- vapply(ph, function(x) regexpr(.echap_html(x), h, fixed = TRUE)[1], numeric(1))
  a("onglet Tests : les quatre phrases d'engine_regle_verdicts(alpha du resultat), dans l'ordre, avant le premier groupe (#498)",
    all(pos > 0) && all(diff(pos) > 0) && pos[1] < regexpr("<h4", h, fixed = TRUE)[1])
  a("onglet Tests : la regle ouvre le tableau, aucun autre element avant elle (#498)",
    startsWith(h, "<div class='bloc regle-verdicts'>"))
  # Repere de profondeur (#499) : champ du moteur, non replie, sous la regle.
  rp499 <- resultat()$validation$repere_profondeur
  bloc499 <- paste0("<div class='avert repere-profondeur'>", .echap_html(rp499), "</div>")
  a("onglet Tests : repere de profondeur du moteur (T = 8) non replie, juste sous la regle, avant le premier groupe (#499)",
    length(rp499) == 1L && startsWith(rp499, "T = 8 :") &&
      lengths(regmatches(h, gregexpr(bloc499, h, fixed = TRUE))) == 1L &&
      regexpr(paste0("</ul></div>\n", bloc499), h, fixed = TRUE)[1] == regexpr("</ul></div>", h, fixed = TRUE)[1] &&
      regexpr(bloc499, h, fixed = TRUE)[1] < regexpr("<h4", h, fixed = TRUE)[1])
  ctr <- as.character(output$tab_controles)
  a("tableau des controles : aucune phrase de la regle (#498)",
    is.character(ctr) && grepl("<table", ctr, fixed = TRUE) && !grepl("regle-verdicts", ctr, fixed = TRUE) &&
      !any(vapply(ph, function(x) grepl(.echap_html(x), ctr, fixed = TRUE), logical(1))))
  lig_pit <- grep("Test de Pitman", regmatches(h, gregexpr("<tr>.*?</tr>", h, perl = TRUE))[[1]],
                  fixed = TRUE, value = TRUE)
  a("vue Synthese : colonne Sens, ligne Pitman en ALERTE (p = 0,1107) avec le sens rejeter (#498)",
    grepl("<th>Sens</th>", h, fixed = TRUE) && length(lig_pit) == 1L &&
      grepl("ALERTE", lig_pit, fixed = TRUE) && grepl("<td>0,1107</td>", lig_pit, fixed = TRUE) &&
      endsWith(lig_pit, "<td><span style='white-space:nowrap'>rejeter</span></td></tr>"))
  session$setInputs(vue_tests = "detail")
  hd <- as.character(output$tests_par_hypothese$html)
  a("vue Detail : la regle en tete et la colonne Sens (#498)",
    startsWith(hd, "<div class='bloc regle-verdicts'>") && grepl("<th>Sens</th>", hd, fixed = TRUE) &&
      all(vapply(ph, function(x) grepl(.echap_html(x), hd, fixed = TRUE), logical(1))))
  # Sous-titres de H1, H2 et H4 (#685) : memes chaines que le rapport fige
  # (test_rapport_html.R), une fois chacune dans l'onglet, les deux vues.
  sous685 <- c(
    paste0("E[Y_t] = beta \u00b7 x_t, sans constante, beta stable dans le temps ",
           "(lecture de l'outil)"),
    paste0("Var(Y_t) = sigma\u00b2 [(1-delta) \u00b7 xbar \u00b7 x_t + delta \u00b7 x_t\u00b2] ",
           "(lecture de l'outil)"),
    paste0("ind\u00e9pendance conditionnelle aux volumes (en section C, factorisation ",
           "s\u00e9quentielle), sans autocorr\u00e9lation r\u00e9siduelle (lecture de ",
           "l'outil, non du texte)"))
  a("onglet Tests : sous-titres de H1, H2 et H4 une fois chacun, vues Synthese et Detail (#685)",
    all(vapply(list(h, hd), function(v) all(vapply(sous685, function(x)
      lengths(regmatches(v, gregexpr(paste0(">", x, "</div>"), v, fixed = TRUE))) == 1L,
      logical(1))), logical(1))))
  perime498 <- paste("Resultat perime : calcule avec d'autres entrees que celles actuellement",
                     "saisies (\u03b1). Relancer les calculs.")
  lire498 <- function(x) gsub("&#39;", "'", x, fixed = TRUE)
  a("bloc Etat : alpha du resultat (0,1), aucun signal tant que le panneau est a 0,1 (#498)",
    grepl("<b>&alpha;</b> = 0,1</div>", et, fixed = TRUE) && !grepl("Resultat perime", et, fixed = TRUE))
  session$setInputs(alpha = 0.2)
  et2 <- as.character(output$etat$html)
  h2 <- as.character(output$tests_par_hypothese$html)
  a("alpha du panneau a 0,2 : signal dans l'Etat, alpha du resultat toujours 0,1, aucun recalcul (#498)",
    grepl(perime498, lire498(et2), fixed = TRUE) &&
      grepl("<b>&alpha;</b> = 0,1</div>", et2, fixed = TRUE) && !grepl("<b>&alpha;</b> = 0,2", et2, fixed = TRUE) &&
      identical(resultat()$metadata$alpha, 0.1))
  a("alpha du panneau a 0,2 : la regle de l'onglet Tests reste celle du resultat (alpha 0,1), inchangee (#498)",
    identical(h2, hd) && grepl(.echap_html(ph[1]), h2, fixed = TRUE) && !grepl("α = 0,2", h2, fixed = TRUE))
  session$setInputs(alpha = NA_real_)
  et3 <- as.character(output$etat$html)
  a("champ alpha vide (NA) : entree differente de celle du calcul, signalee sans erreur, alpha du resultat affiche (#498, #725)",
    grepl("<b>&alpha;</b> = 0,1</div>", et3, fixed = TRUE) && grepl(perime498, lire498(et3), fixed = TRUE))
  session$setInputs(alpha = 0.10)
  a("alpha du panneau revenu a 0,1 : le signal disparait (#498)",
    !grepl("Resultat perime", as.character(output$etat$html), fixed = TRUE))
})
)---"
  # Virgule decimale des nombres affiches (issue #236) : bloc Etat, bloc du
  # parametre retenu (intervalle bootstrap "[a ; b]"), journal, table de
  # calibration, note d'influence et notification du retrait d'une ligne
  # (valeurs separees par " ; "), sur le jeu par defaut (B = 99, alpha = 0,10).
  .bloc_236 <- r"---(
## Virgule decimale des nombres affiches (issue #236)
notifs236 <- character(0)
assign("showNotification", function(ui, ...) {
  notifs236 <<- c(notifs236, paste(as.character(ui), collapse = "")); invisible("id")
}, envir = ea)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  session$setInputs(go = 1)
  r <- resultat(); p <- r$parametre_final; ic <- r$ic_bootstrap
  sig <- sub(".", ",", sprintf("%.4f", p$sigma_usp), fixed = TRUE)
  et <- as.character(output$etat$html)
  a("bloc Etat : sigma_USP en virgule decimale, 4 decimales (#236)",
    isTRUE(r$ok) && grepl("^0,[0-9]{4}$", sig) &&
      grepl(paste0("font-size:18px'>", sig, "</span>"), et, fixed = TRUE))
  # Point decimal recherche hors des attributs style (font-size:12.5px).
  bf <- as.character(output$bloc_final$html)
  a("bloc du parametre : sigma_USP, variation et intervalle bootstrap \"[a ; b]\" en virgule decimale, aucun point decimal hors style (#236)",
    grepl(paste0("sigma_USP = ", sig, "</span>"), bf, fixed = TRUE) &&
      grepl("par rapport au parametre standard de 0,1000", bf, fixed = TRUE) &&
      grepl("90 % : \\[[0-9]+,[0-9]{4} ; [0-9]+,[0-9]{4}\\]", bf) &&
      grepl(gsub("(\\d)\\.(\\d)", "\\1,\\2", sprintf("95 %% : [%.4f ; %.4f]", ic[1], ic[5])), bf, fixed = TRUE) &&
      !grepl("[0-9]\\.[0-9]", gsub("style=\"[^\"]*\"", "", bf)))
  # Libelles des intervalles bootstrap (issue #305, Q-D2-Fn-3 (A)) : ligne
  # de percentile "niveau nominal", ligne "basic" sur l'echelle
  # logarithmique dessous, note grise ; ancien libelle absent.
  i_pc <- regexpr("Intervalle bootstrap de percentile, niveau nominal 90 % : [", bf, fixed = TRUE)
  i_bl <- regexpr("Intervalle bootstrap « basic » sur l'échelle logarithmique, niveau nominal 90 % : [",
                  bf, fixed = TRUE)
  a("bloc du parametre : intervalle de percentile 'niveau nominal', intervalle basic sur l'echelle logarithmique dessous, note grise des niveaux nominaux (#305)",
    i_pc > 0 && i_bl > i_pc && grepl("Niveaux nominaux. À T = 8, sous les modèles", bf, fixed = TRUE) &&
      !grepl("Intervalle bootstrap 90 %", bf, fixed = TRUE))
  jo <- output$tab_meta
  a("journal : sigma standard, granularite et alpha en virgule decimale (#236)",
    grepl("sigma standard       : 0,1 ", jo, fixed = TRUE) &&
      grepl("Granularite p_mc     : 0,01 ", jo, fixed = TRUE) &&
      grepl("Seuil alpha          : 0,1 \n", jo, fixed = TRUE))
  tc <- output$tab_calibration
  a("table de calibration : valeurs a 5 decimales en virgule decimale (#236)",
    grepl("<td> [0-9]+,[0-9]{5} </td>", tc) && !grepl("[0-9]\\.[0-9]", tc))
  ni <- as.character(output$note_influence$html)
  a("note d'influence (application) : reperes et ecart en virgule decimale, aucun point decimal (#236)",
    grepl("(4/T = 0,500)", ni, fixed = TRUE) && grepl("<b>[+-][0-9]+,[0-9] %</b>", ni) &&
      !grepl("[0-9]\\.[0-9]", ni))
  notifs236 <<- character(0)
  session$setInputs(retirer_annee = 1)
  a("retrait d'une ligne renseignee : valeurs en virgule decimale, separees par \" ; \" (#236)",
    identical(notifs236, "Ligne t = 8 retiree (x_t = 131,22 ; y_t = 117,37)."))
})
rm("showNotification", envir = ea)
)---"
  # Bandeau des avertissements de validation d'apres calcul, entierement replie
  # (issue #412, decision Q-46-4 (a) ; test reporte de R30, Q-45-4) : triangle
  # tri_deg (test_merz_wuthrich.R) importe puis cellules c_i_j relues, comme le
  # navigateur ; reserve no 2, segment II-1, B = 99. Un cas a un seul
  # avertissement (primes, 12 annees, segment II-1, mesure du 03/11/2026) pour
  # le singulier du resume.
  .bloc_412 <- r"---(
## Bandeau d'apres calcul replie (issue #412)
tri_deg <- matrix(NA_real_, 6, 6)
tri_deg[1, ] <- c(1000, 1600, 1800, 1800, 1830, 1835)
tri_deg[2, 1:5] <- c(1100, 1815, 2000, 2000, 2050)
tri_deg[3, 1:4] <- c(900, 1395, 1580, 1580)
tri_deg[4, 1:3] <- c(1200, 1980, 2210)
tri_deg[5, 1:2] <- c(1050, 1638)
tri_deg[6, 1]   <- 980
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(methode = "reserve2", reinit = 2)
  a("bandeau d'avertissements : vide avant tout calcul (#412)",
    is.null(output$bandeau_avertissements))
  session$setInputs(fichier_import = fichier_tri(tri_deg))
  tr <- triangle(); k <- which(!is.na(tr), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  session$setInputs(go = 1)
  av <- resultat()$validation$avertissements
  h <- as.character(output$bandeau_avertissements$html)
  balises <- regmatches(h, gregexpr("<details[^>]*>", h))[[1]]
  a("tri_deg : calcul abouti, quatre avertissements du moteur (#412)",
    isTRUE(resultat()$ok) && length(av) == 4L)
  a("tri_deg : bandeau replie, une seule balise <details> sans attribut open, classe com (#412)",
    length(balises) == 1L && !grepl("open", balises, fixed = TRUE) &&
      identical(balises, "<details class=\"com\">") && grepl("<summary>", h, fixed = TRUE))
  a("tri_deg : resume '4 avertissements de validation du calcul' (#412)",
    grepl("<summary>4 avertissements de validation du calcul</summary>", h, fixed = TRUE))
  a("tri_deg : les quatre textes du moteur, tels quels et dans l'ordre, dans le corps replie (#412)",
    all(vapply(av, function(x) grepl(paste0("<li>", htmltools::htmlEscape(x), "</li>"), h, fixed = TRUE),
               logical(1))) &&
      all(diff(vapply(av, function(x) regexpr(htmltools::htmlEscape(x), h, fixed = TRUE)[1], numeric(1))) > 0) &&
      regexpr("</summary>", h, fixed = TRUE) < regexpr(htmltools::htmlEscape(av[1]), h, fixed = TRUE))
})
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(fichier_import = fichier(12)); grille(session, 12)
  session$setInputs(profondeur = 12, go = 1)
  av <- resultat()$validation$avertissements
  h <- as.character(output$bandeau_avertissements$html)
  a("primes, 12 annees : un seul avertissement, resume au singulier, replie (#412)",
    isTRUE(resultat()$ok) && length(av) == 1L &&
      grepl("<summary>1 avertissement de validation du calcul</summary>", h, fixed = TRUE) &&
      !grepl("avertissements de validation", h, fixed = TRUE) &&
      !grepl("<details[^>]* open", h) &&
      grepl(paste0("<li>", htmltools::htmlEscape(av), "</li>"), h, fixed = TRUE))
})
# Rendu tagList de output$note_surface (#405) : la note de la surface puis, dans
# un bloc distinct de style neutre, l'aide du profil en delta (champ aide de
# note_surface()) quand le profil est trace ; texte lu dans note_surface()
# (R/display_helpers.R), aucune regle ici.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(fichier_import = fichier(12)); grille(session, 12)
  session$setInputs(profondeur = 12, go = 1)
  pd <- resultat()$plots_data
  ns <- note_surface(pd)
  h <- as.character(output$note_surface$html)
  a("note_surface : profil trace, champ aide non vide (#405)",
    isTRUE(resultat()$ok) && !is.null(pd$profil_delta) && !all(is.na(pd$profil_delta$objectif)) &&
      !is.null(ns$aide) && nzchar(ns$aide))
  a("output$note_surface : contient la note de la surface puis l'aide du profil en delta, bloc neutre (#405)",
    grepl(ns$html, h, fixed = TRUE) && grepl(ns$aide, h, fixed = TRUE) &&
      grepl("Profil de vraisemblance en delta : la ligne pointill[^ ]* horizontale \\(rep", h) &&
      grepl("<div style=\"margin-top:6px;color:#7F8C8D;font-size:12.5px\">", h, fixed = TRUE) &&
      regexpr(ns$html, h, fixed = TRUE) < regexpr(ns$aide, h, fixed = TRUE))
  # Lecture des bandes a 90 % sous les onglets H2 et H3 (issue #730) : texte de
  # note_bandes(), dans un bloc ; textes et choix verifies par
  # test_rapport_html.R.
  nb <- list(spread = note_bandes(pd, "spread"), qq = note_bandes(pd, "qq"))
  hb <- list(spread = as.character(output$note_bandes_spread$html),
             qq = as.character(output$note_bandes_qq$html))
  a("output$note_bandes_spread et note_bandes_qq : le texte de note_bandes() dans un bloc (#730)",
    all(vapply(names(nb), function(q) !is.null(nb[[q]]) && grepl(nb[[q]], hb[[q]], fixed = TRUE) &&
                 grepl('class="bloc"', hb[[q]], fixed = TRUE), NA)))
  # Onglets H2 et H3 : la sortie du texte precede les graphiques.
  og <- paste(as.character(output$onglets_graphiques$html), collapse = "")
  a("onglets H2 et H3 : note_bandes_spread avant g_qq2, note_bandes_qq avant g_qq (#730)",
    all(vapply(list(c("note_bandes_spread", "g_qq2"), c("note_bandes_qq", "g_qq")), function(p) {
      i <- regexpr(sprintf('id="%s"', p[1]), og, fixed = TRUE); j <- regexpr(sprintf('id="%s"', p[2]), og, fixed = TRUE)
      i > 0 && j > 0 && i < j }, NA)))
})
)---"
  # Import d'un CSV lu en texte (issue #483, #490) : meme motif dans
  # l'application pour le CSV et le xlsx ; donnees courantes gardees.
  .bloc_483 <- r"---(
## Import CSV lu en texte, interpretation par le moteur (issue #483, #490)
depot <- function(lignes = NULL, d = NULL) {
  f <- tempfile(fileext = if (is.null(d)) ".csv" else ".xlsx")
  if (is.null(d)) writeLines(lignes, f) else engine_ecrire_xlsx(d, f)
  data.frame(name = basename(f), size = file.size(f), type = "", datapath = f,
             stringsAsFactors = FALSE)
}
xlsx_dispo <- requireNamespace("zip", quietly = TRUE) || nzchar(Sys.which("zip"))
ser_vide <- c("xt,yt", paste(100:102, 60:62, sep = ","), "", paste(103:107, 63:67, sep = ","))
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  d0 <- donnees()
  session$setInputs(fichier_import = depot(ser_vide))
  m_csv <- statut_import()
  a("import CSV de series a ligne vide intercalee : refuse, motif du moteur, series courantes gardees (#483)",
    identical(m_csv$ok, FALSE) && identical(donnees(), d0) &&
      grepl("Ligne(s) vide(s) intercalee(s) (ligne(s) de donnees 4)", m_csv$msg, fixed = TRUE))
  if (xlsx_dispo) {
    session$setInputs(fichier_import = depot(d = data.frame(xt = c(100:102, NA, 103:107),
                                                            yt = c(60:62, NA, 63:67))))
    # Le statut porte le nom du fichier (#556) : meme motif, nom et extension propres.
    motif483 <- function(st) sub("^.* Motif : ", "", st$msg)
    a("import xlsx du meme tableau : meme motif que le CSV (#483, #556)",
      identical(statut_import()$ok, m_csv$ok) && nzchar(motif483(m_csv)) &&
        identical(motif483(statut_import()), motif483(m_csv)) && identical(donnees(), d0))
  } else a("import xlsx du meme tableau : saute (aucun ecrivain xlsx)", TRUE)
  session$setInputs(fichier_import = depot(c("xt,yt", "100,60", "0x10,61", paste(102:104, 62:64, sep = ","))))
  a("import CSV avec \"0x10\" : refuse comme valeur non numerique (xt : ligne de donnees 2), series courantes gardees (#490)",
    identical(statut_import()$ok, FALSE) && identical(donnees(), d0) &&
      grepl("Certaines valeurs des colonnes xt ou yt ne sont pas numeriques (colonne xt : ligne(s) de donnees 2).", statut_import()$msg,
            fixed = TRUE))
  session$setInputs(fichier_import = depot(c("t,xt,yt,", paste0(1:6, ",", 100:105, ",", 60:65, ","))))
  a("import CSV de series valide (colonne de fin sans en-tete) : 6 annees importees, valeurs lues par le moteur (#483)",
    isTRUE(statut_import()$ok) && identical(donnees(), data.frame(t = 1:6, xt = as.numeric(100:105),
                                                                  yt = as.numeric(60:65))))
  # Feuille lue nommee des que le classeur en a plusieurs, feuille masquee
  # refusee (#720). Seconde feuille ajoutee par sa balise et sa relation seules :
  # elle n'est pas lue. masque (#749) : c(texte, remplacement) dans la feuille.
  if (xlsx_dispo) {
    classeur720 <- function(d, feuille, etat = NULL, masque = NULL) {
      f <- tempfile(fileext = ".xlsx"); engine_ecrire_xlsx(d, f, feuille)
      if (is.null(etat) && is.null(masque)) return(data.frame(name = basename(f), datapath = f))
      x <- tempfile("x720_"); on.exit(unlink(x, recursive = TRUE)); utils::unzip(f, exdir = x)
      changer <- function(p, de, vers) { p <- file.path(x, p); s <- paste(readLines(p, warn = FALSE), collapse = "\n")
        if (!grepl(de, s, fixed = TRUE)) stop("changement non pose"); writeLines(sub(de, vers, s, fixed = TRUE), p, useBytes = TRUE) }
      if (!is.null(masque)) changer("xl/worksheets/sheet1.xml", masque[1L], masque[2L])
      if (!is.null(etat)) {
        changer("xl/workbook.xml", "<sheet ", sprintf('<sheet state="%s" ', etat))
        changer("xl/workbook.xml", "</sheets>", '<sheet name="Autre" sheetId="2" state="hidden" r:id="rId72"/></sheets>')
        changer("xl/_rels/workbook.xml.rels", "</Relationships>", '<Relationship Id="rId72" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/></Relationships>')
      }
      unlink(f); od <- setwd(x); on.exit(setwd(od), add = TRUE, after = FALSE); n <- list.files(".", all.files = TRUE, no.. = TRUE)
      if (requireNamespace("zip", quietly = TRUE)) zip::zipr(f, n, include_directories = FALSE) else utils::zip(f, n, flags = "-r9Xq")
      data.frame(name = basename(f), datapath = f)
    }
    s720 <- data.frame(t = 1:6, xt = 100:105, yt = 60:65)
    statut720 <- function(d) { suppressMessages(session$setInputs(fichier_import = d)); statut_import() }
    d <- classeur720(s720, "A<b>&B", "visible"); st <- statut720(d); h <- as.character(output$import_statut$html)
    a("import d'un classeur de deux feuilles : feuille lue nommee dans le statut, nom echappe en HTML (#720)",
      isTRUE(st$ok) && identical(st$msg, sprintf('6 annees importees depuis %s, feuille "A<b>&B" (XLSX).', d$name)) &&
        grepl('feuille "A&lt;b&gt;&amp;B" (XLSX).', h, fixed = TRUE) && !grepl("<b>", h, fixed = TRUE))
    d <- classeur720(s720, "Seule")
    a("import d'un classeur d'une feuille : statut inchange, sans nom de feuille (#720)",
      identical(statut720(d)$msg, sprintf("6 annees importees depuis %s (XLSX).", d$name)))
    d <- classeur720(transform(s720, yt = c(-1, 61:65)), "Pertes", "visible"); st <- statut720(d)
    a("import de donnees non valides d'un classeur de deux feuilles : feuille lue nommee, statut de lecture sans verdict (#720, #726)",
      identical(st$ok, TRUE) && identical(donnees()$yt[1], -1) &&
        identical(st$msg, sprintf('6 annees importees depuis %s, feuille "Pertes" (XLSX).', d$name)))
    d0 <- donnees(); d <- classeur720(data.frame(note = "x"), "Notes", "visible"); st <- statut720(d)
    a("import refuse, premiere feuille sans les colonnes : feuille lue nommee, series courantes gardees (#720)",
      identical(st$ok, FALSE) && startsWith(st$msg, sprintf('Import du fichier %s, feuille "Notes" (XLSX) refuse ;', d$name)) && identical(donnees(), d0))
    d <- classeur720(s720, "Ancien", "hidden"); st <- statut720(d)
    a("import d'un classeur a premiere feuille masquee : refus, motif du moteur tel quel, series courantes gardees (#720)",
      identical(st$ok, FALSE) && identical(donnees(), d0) &&
        identical(st$msg, paste0(sprintf("Import du fichier %s (XLSX) refuse ; donnees courantes conservees. Motif : ", d$name),
                                 sprintf(TEXTE_REFUS_FEUILLE_MASQUEE, '"Ancien"', "hidden"))))
    # Ligne, puis colonne lue, masquee (#749) : la premiere refusee a la lecture,
    # la seconde a l'interpretation ; une colonne masquee non lue est sans effet.
    refus749 <- function(d, motif) { st <- statut720(d)
      identical(st$ok, FALSE) && identical(donnees(), d0) &&
        identical(st$msg, paste0(sprintf("Import du fichier %s (XLSX) refuse ; donnees courantes conservees. Motif : ", d$name), motif)) }
    s749 <- cbind(s720, note = 7); colonne749 <- function(k) c("<sheetData>", sprintf('<cols><col min="%d" max="%d" hidden="1"/></cols><sheetData>', k, k))
    a("import d'un classeur a ligne masquee : refus, motif du moteur tel quel, series courantes gardees (#749)",
      refus749(classeur720(s749, "D", masque = c('<row r="2"', '<row hidden="1" r="2"')), sprintf(TEXTE_REFUS_LIGNES_MASQUEES, "2")))
    a("import d'un classeur a colonne yt masquee : refus, motif du moteur tel quel, series courantes gardees (#749)",
      refus749(classeur720(s749, "D", masque = colonne749(3L)), sprintf(MOTIF_COLONNES_MASQUEES, "C")))
    a("import d'un classeur a colonne de notes masquee : importe, sans avertissement (#749)", {
      d <- classeur720(s749, "D", masque = colonne749(4L)); st <- statut720(d)
      identical(st$msg, sprintf("6 annees importees depuis %s (XLSX).", d$name)) && !length(st$avertissements) &&
        identical(donnees()$yt, as.numeric(60:65)) })
    session$setInputs(methode = "reserve2")
    tri720 <- setNames(as.data.frame(ea$triangle_defaut(6)), paste0("j", 0:5))
    d <- classeur720(tri720, "Triangle", "visible")
    a("import d'un triangle d'un classeur de deux feuilles : feuille lue nommee (#720)",
      identical(statut720(d)$msg, sprintf('Triangle 6 x 6 importe depuis %s, feuille "Triangle" (XLSX).', d$name)))
  } else for (k in 1:9) a(sprintf("feuille lue nommee, feuille, ligne ou colonne masquee refusee (#720, #749), %d : saute (aucun ecrivain xlsx)", k), TRUE)
})
)---"
  # Avertissements de lecture du moteur restitues a l'import d'un triangle
  # (issue #518, R1 d'app-review) : cellules renseignees sous la diagonale
  # (#491), que la grille (i + j <= I) ne montre pas ; CSV dont une ligne
  # compte plus de champs que l'en-tete refuse (C4).
  .bloc_518 <- r"---(
## Avertissements de lecture restitues a l'import, lecture sans nom de ligne (issue #518)
notifs518 <- list()
assign("showNotification", function(ui, ..., type = "default") {
  notifs518[[length(notifs518) + 1L]] <<- list(texte = paste(as.character(ui), collapse = ""), type = type)
  invisible("id")
}, envir = ea)
types518 <- function() vapply(notifs518, `[[`, "", "type")
tri_sous <- ea$triangle_defaut(8); tri_sous[row(tri_sous) + col(tri_sous) - 2L > 7L] <- 1000
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(methode = "reserve2", reinit = 2)
  notifs518 <<- list()
  session$setInputs(fichier_import = fichier_tri(tri_sous))
  lu <- engine_lire_triangle(tri_sous)
  h <- as.character(output$import_statut$html)
  a("import d'un triangle 8 x 8 a cellules sous la diagonale : importe, statut au seul avertissement de #491 (avertissements_lecture du moteur), tel quel (#518)",
    isTRUE(statut_import()$ok) && length(statut_import()$avertissements) == 1L &&
      identical(statut_import()$avertissements, lu$avertissements_lecture) &&
      grepl("sous la diagonale", statut_import()$avertissements, fixed = TRUE) &&
      length(lu$avertissements) > 1L && identical(dim(triangle()), c(8L, 8L)))
  a("import du triangle sous la diagonale : avertissement visible a l'ecran sous le titre Avertissements, sans le vert du succes, sans credibilite ni pourcentage ; notification warning unique (#518)",
    grepl("Avertissements :", h, fixed = TRUE) &&
      grepl(paste0("<li>", htmltools::htmlEscape(lu$avertissements_lecture), "</li>"), h, fixed = TRUE) &&
      !grepl("1E8449", h, fixed = TRUE) && !grepl("%|credibilite|bruites", h) &&
      identical(types518(), "warning") &&
      identical(notifs518[[1]]$texte, "Triangle importe, avec des avertissements : voir le statut d'import."))
  notifs518 <<- list()
  session$setInputs(fichier_import = fichier_tri(ea$triangle_defaut(8)))
  h2 <- as.character(output$import_statut$html)
  a("import d'un triangle 8 x 8 sans cellule sous la diagonale : statut sans avertissement, en vert, sans pourcentage de credibilite, aucune notification warning (N2) (#518)",
    isTRUE(statut_import()$ok) && identical(statut_import()$avertissements, character(0)) &&
      length(engine_lire_triangle(ea$triangle_defaut(8))$avertissements) == 2L &&
      !grepl("Avertissements", h2, fixed = TRUE) && grepl("1E8449", h2, fixed = TRUE) &&
      !grepl("%|credibilite", h2) && !("warning" %in% types518()))
  a("statut_ui() : succes sans avertissement en vert, sans titre Avertissements ; avec avertissement, titre et liste, sans vert (#518)",
    {
      v0 <- as.character(ea$statut_ui(list(ok = TRUE, msg = "ok")))
      v1 <- as.character(ea$statut_ui(list(ok = TRUE, msg = "ok", avertissements = "a < b")))
      grepl("1E8449", v0, fixed = TRUE) && !grepl("Avertissements", v0, fixed = TRUE) &&
        !grepl("1E8449", v1, fixed = TRUE) && grepl("<li>a &lt; b</li>", v1, fixed = TRUE)
    })
  t1 <- triangle()
  session$setInputs(fichier_import = depot(c("j0,j1,j2", "1,300,960,1560", "1,310,980,", "1,320,,")))
  a("import d'un triangle dont les lignes ont plus de champs que l'en-tete : refuse au motif du moteur (plus de 'duplicate row.names'), triangle courant garde (#518)",
    identical(statut_import()$ok, FALSE) && identical(triangle(), t1) &&
      grepl("Motif : Fichier CSV illisible : la ligne 1 du fichier compte 3 valeur(s)", statut_import()$msg, fixed = TRUE) &&
      !grepl("duplicate", statut_import()$msg, fixed = TRUE))
  tra718 <- readLines(file.path("tests", "donnees", "triangle_mw_trapeze.csv"))
  session$setInputs(fichier_import = depot(sub("^[^,]*,", "", tra718[-1L])))
  a("import d'un triangle I > J sans ligne d'en-tete : refuse au motif des en-tetes du moteur, triangle courant garde (#718)",
    identical(statut_import()$ok, FALSE) && identical(triangle(), t1) &&
      grepl("Motif : En-tetes des annees de developpement (300, 962.71, ", statut_import()$msg, fixed = TRUE))
  session$setInputs(fichier_import = depot(c("i,2017,2018,2019,2020,2021,2022", tra718[-1L])))
  a("import d'un triangle titre par des millesimes : importe, avertissement de lecture du moteur au statut ; aide : un triangle carre transpose n'est pas detecte (#718)",
    isTRUE(statut_import()$ok) && identical(dim(triangle()), c(8L, 6L)) &&
      identical(statut_import()$avertissements, "Colonnes titrees par des millesimes : elles sont lues comme annees de developpement ; verifier que le triangle n'est pas transpose.") &&
      grepl("Fichier importe : une ligne par annee d'accident, une colonne par annee de developpement. Un triangle carre transpose n'est pas detecte : il serait calcule, avec un resultat faux.",
            gsub("[[:space:]]+", " ", as.character(output$aide_donnees$html)), fixed = TRUE))
  # Virgule tapee dans un navigateur en anglais (#772), aide des deux grilles.
  virgule772 <- "Dans un champ de nombre, un navigateur en anglais ne lit pas la virgule decimale (&laquo; 110,5 &raquo; devient 1105) : taper un point."
  # Texte relu (actuary, regulatory) : D(2)(f) et (g) pour le triangle.
  h755 <- gsub("[[:space:]]+", " ", as.character(output$aide_donnees$html))
  a("aide de saisie de la reserve no 2 : C(i,j) nets de reassurance et de titrisation, depenses de gestion comprises ; phrase de la reserve no 1 absente (#755)",
    grepl(paste("les cellules restantes sont laiss&eacute;es vides.",
                "Les montants C(i,j) sont nets des montants recouvrables de la reassurance et des vehicules de titrisation, conformement aux contrats en place pour les douze mois a venir, et comprennent les depenses de gestion des engagements (annexe XVII, D(2)(f) et (g)) ; l'outil ne le verifie pas.",
                "Un triangle a plus d'annees"), h755, fixed = TRUE) &&
      grepl(virgule772, h755, fixed = TRUE) &&
      !grepl("Pour le risque de reserve 1", h755, fixed = TRUE) && !grepl("C(2)(c)", h755, fixed = TRUE) &&
      !grepl("B(2)(e)", h755, fixed = TRUE))
})
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  d0 <- donnees()
  # Texte valide mot pour mot (actuary, regulatory) : les restrictions de
  # B(1)(a) (prime) et de C(1)(a) (reserve no 1) sur y_t. Depenses de gestion
  # de y_t en prime, B(2)(f) (#755, texte de regulatory).
  # Phrase de la reserve no 1 (#755) : paragraphe commun aux deux methodes, d'ou
  # sa mention de la methode ; C(2)(c) et (d).
  nets755 <- "Pour le risque de reserve 1, x_t et y_t sont nets des montants recouvrables de la reassurance et des vehicules de titrisation, conformement aux contrats en place pour les douze mois a venir, et comprennent les depenses de gestion des engagements (annexe XVII, C(2)(c) et (d)) ; l'outil ne le verifie pas."
  # Rappel de B(2)(e) (#772).
  cat772 <- "Pour le risque de prime, les pertes agregees sont ajustees pour tenir compte des sinistres catastrophiques dans la mesure ou le risque de ces sinistres est pris en consideration dans les sous-modules &laquo; risque de catastrophe en non-vie &raquo; ou &laquo; risque de catastrophe en sante &raquo; (annexe XVII, B(2)(e)) ; l'outil ne le verifie pas."
  a("aide de saisie des methodes lognormales : y_t restreint aux sinistres survenus dans l'annee (prime) et aux sinistres a payer en debut d'exercice (reserve no 1) (#686) ; depenses de gestion comprises dans y_t en prime, B(2)(f) (#755)",
    grepl(paste("Methode risque de prime : x_t = primes acquises de l'annee d'accident t ; y_t = pertes agregees : pour les seuls sinistres survenus dans cette annee, paiements de l'annee + meilleure estimation de la provision a la fin de cette meme annee, non reestimee depuis (annexe XVII, B(1)(a), lecture retenue par l'outil) ; y_t comprend les depenses de gestion des engagements (B(2)(f)).",
                cat772,
                "Methode risque de reserve 1 : x_t = meilleure estimation, au debut de l'exercice t, de la provision pour sinistres a payer ; y_t = pour ces memes sinistres seulement (aucun sinistre survenu pendant l'exercice), paiements de l'exercice + meilleure estimation de la provision a la fin de l'exercice (annexe XVII, C(1)(a)).",
                nets755, "Le fichier d'echange est"),
          gsub("[[:space:]]+", " ", as.character(output$aide_donnees$html)), fixed = TRUE))
  session$setInputs(methode = "reserve1")
  h755 <- gsub("[[:space:]]+", " ", as.character(output$aide_donnees$html))
  virgule772 <- "Dans un champ de nombre, un navigateur en anglais ne lit pas la virgule decimale (&laquo; 110,5 &raquo; devient 1105) : taper un point."
  a("aide de saisie de la reserve no 1 : x_t et y_t nets de reassurance et de titrisation, depenses de gestion comprises ; phrase du triangle absente (#755)",
    grepl(paste("(annexe XVII, C(1)(a)).", nets755, "Le fichier d'echange est"), h755, fixed = TRUE) &&
      grepl(virgule772, h755, fixed = TRUE) &&
      !grepl("C(i,j)", h755, fixed = TRUE) && !grepl("D(2)(f)", h755, fixed = TRUE))
  session$setInputs(methode = "premium")
  session$setInputs(fichier_import = depot(c("xt,yt", paste(2015:2022, 100:107, 60:67, sep = ","))))
  a("import de series 'xt,yt' dont les lignes portent une colonne d'annees de plus : refuse au motif du moteur, series courantes gardees, aucune colonne ignoree en silence (#518)",
    identical(statut_import()$ok, FALSE) && identical(donnees(), d0) &&
      grepl("Motif : Fichier CSV illisible : la ligne 1 du fichier compte 2 valeur(s)", statut_import()$msg, fixed = TRUE))
  session$setInputs(fichier_import = depot(c("xt,yt,annee", paste(100:107, 60:67, 2015:2022, sep = ","))))
  a("import de series avec une colonne en surnombre NOMMEE : importee, colonne ignoree par nom (convention du moteur), 8 annees (#518)",
    isTRUE(statut_import()$ok) && identical(donnees(), data.frame(t = 1:8, xt = as.numeric(100:107),
                                                                  yt = as.numeric(60:67))))
  a("import de series sans colonne t, colonne 'annee' non lue : information du moteur sous le statut d'import, telle quelle (#770)",
    length(statut_import()$avertissements) == 1L &&
      grepl("Colonne(s) non lue(s) : 3 (annee).", statut_import()$avertissements, fixed = TRUE) &&
      grepl(paste0("<li>", htmltools::htmlEscape(statut_import()$avertissements), "</li>"), as.character(output$import_statut$html), fixed = TRUE))
})
rm("showNotification", envir = ea)
)---"
  # Information de lecture des series restituee a l'import (issue #569,
  # decision Q-66-6 (a)) : engine_lire_donnees_csv()$avertissements_lecture
  # sous le statut d'import, tel quel, en CSV comme en classeur, que les
  # donnees chargees passent ou non les controles de validite ; aucun pour
  # un fichier range ni pour un refus. depot() : bloc de #483.
  .bloc_569 <- r"---(
## Information de lecture des series restituee a l'import (issue #569)
x569 <- round(100 * 1.03^(1:8), 2); y569 <- round(70 * 1.03^(1:8) + 5 * (-1)^(1:8), 2)
lig569 <- function(p, x = x569, y = y569) c("t,xt,yt", paste(p, x[p], y[p], sep = ","))
lu569 <- function(dp) engine_lire_donnees_csv(ea$lire_tableau(dp$datapath, grepl("xlsx$", dp$datapath))$df)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  dp <- depot(lig569(c(2, 1, 3:8))); session$setInputs(fichier_import = dp)
  lu <- lu569(dp); h <- as.character(output$import_statut$html)
  a("import CSV de series aux lignes 1 et 2 permutees : importe, rangees par t, statut au seul motif d'avertissements_lecture du moteur, tel quel (#569)",
    isTRUE(statut_import()$ok) && length(statut_import()$avertissements) == 1L &&
      identical(statut_import()$avertissements, lu$avertissements_lecture) &&
      grepl("(ligne(s) de donnees 1, 2 deplacee(s))", statut_import()$avertissements, fixed = TRUE) &&
      identical(donnees(), data.frame(t = 1:8, xt = lu$xt, yt = lu$yt)) && identical(lu$xt, x569))
  a("import CSV permute : motif visible a l'ecran sous le titre Avertissements, sans le vert du succes (#569)",
    grepl("Avertissements :", h, fixed = TRUE) &&
      grepl(paste0("<li>", htmltools::htmlEscape(lu$avertissements_lecture), "</li>"), h, fixed = TRUE) &&
      !grepl("1E8449", h, fixed = TRUE))
  session$setInputs(fichier_import = depot(lig569(1:8)))
  h0 <- as.character(output$import_statut$html)
  a("import CSV de series deja rangees : statut sans avertissement (character(0)), en vert (#569)",
    isTRUE(statut_import()$ok) && identical(statut_import()$avertissements, character(0)) &&
      !grepl("Avertissements", h0, fixed = TRUE) && grepl("1E8449", h0, fixed = TRUE))
  if (xlsx_dispo) {
    dx <- depot(d = data.frame(t = c(2, 1, 3:8), xt = x569[c(2, 1, 3:8)], yt = y569[c(2, 1, 3:8)]))
    session$setInputs(fichier_import = dx)
    a("import xlsx de series aux lignes 1 et 2 permutees : meme motif qu'en CSV, tel quel, series rangees (#569)",
      isTRUE(statut_import()$ok) && identical(statut_import()$avertissements, lu$avertissements_lecture) &&
        identical(statut_import()$avertissements, lu569(dx)$avertissements_lecture) &&
        identical(donnees(), data.frame(t = 1:8, xt = lu$xt, yt = lu$yt)))
  } else a("import xlsx de series permutees : saute (aucun ecrivain xlsx)", TRUE)
  yneg <- y569; yneg[3] <- -5
  dn <- depot(lig569(c(2, 1, 3:8), y = yneg)); session$setInputs(fichier_import = dn)
  a("import CSV permute hors des controles de validite (yt negatif) : charge, statut de lecture sans verdict, motif de lecture du moteur, tel quel (#569, #726)",
    identical(statut_import()$ok, TRUE) && identical(donnees()$yt[3], -5) &&
      identical(statut_import()$msg, sprintf("8 annees importees depuis %s (CSV).", dn$name)) &&
      length(statut_import()$avertissements) == 1L &&
      identical(statut_import()$avertissements, lu569(dn)$avertissements_lecture))
  session$setInputs(fichier_import = depot(lig569(1:8))); d0 <- donnees()
  l <- lig569(c(2, 1, 3:8)); l[4] <- sub("^([^,]*),[^,]*", "\\1,abc", l[4])
  session$setInputs(fichier_import = depot(l))
  a("import CSV permute refuse (xt non numerique) : statut de refus sans avertissement, series courantes gardees (#569)",
    identical(statut_import()$ok, FALSE) && !length(statut_import()$avertissements) &&
      grepl("ne sont pas numeriques", statut_import()$msg, fixed = TRUE) && identical(donnees(), d0))
})
)---"
  # Restitution unique des refus d'import et echec d'export (issue #556) :
  # showNotification() est remplace, dans l'environnement d'app.R, par un
  # releve (texte, type, duree) ; engine_ecrire_xlsx() et engine_ecrire_csv()
  # sont remplaces par une erreur, retiree en sortie. Refus de dimension et du
  # lecteur : voir les blocs de #212 et #522.
  .bloc_556 <- r"---(
## Restitution unique des refus d'import ; echec d'un export (issue #556)
notifs556 <- list()
assign("showNotification", function(ui, ..., type = "default", duration = 5) {
  notifs556[[length(notifs556) + 1L]] <<- list(texte = paste(as.character(ui), collapse = ""),
                                               type = type, duration = duration)
  invisible("id")
}, envir = ea)
dep556 <- function(lignes, ext = ".csv") {
  f <- tempfile(fileext = ext); writeLines(lignes, f)
  data.frame(name = basename(f), size = file.size(f), type = "", datapath = f, stringsAsFactors = FALSE)
}
NOTIF556 <- "Import refuse ; donnees courantes conservees : voir le statut d'import."
ent556 <- function(d, ext) sprintf("Import du fichier %s (%s) refuse ; donnees courantes conservees. Motif : ", d$name, ext)
une_notif556 <- function() length(notifs556) == 1L && identical(notifs556[[1]]$texte, NOTIF556) &&
  identical(notifs556[[1]]$type, "error") && identical(notifs556[[1]]$duration, 8)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  d0 <- donnees(); t0 <- triangle()
  notifs556 <<- list()
  dr <- dep556(character(0))
  suppressMessages(session$setInputs(fichier_import = dr))
  a("import illisible (CSV vide) : statut \"Import du fichier ... refuse ; donnees courantes conservees. Motif : <MESSAGE_ILLISIBLE>\", notification unique error de 8 s, series gardees (#556)",
    identical(statut_import()$ok, FALSE) &&
      identical(statut_import()$msg, paste0(ent556(dr, "CSV"), ea$MESSAGE_ILLISIBLE[["csv"]])) &&
      une_notif556() && identical(donnees(), d0) && identical(triangle(), t0))
  notifs556 <<- list()
  dg <- dep556(c("t,xt,yt,note", paste(1:8, 100:107, 60:67, c(rep("a", 4L), "5\" tuyau", "a", "a", "a"), sep = ",")))
  suppressMessages(session$setInputs(fichier_import = dg))
  a("import d'un CSV a guillemet isole en ligne 6 : meme forme, motif d'engine_lire_csv() tel quel, notification unique, series gardees (#717)",
    identical(statut_import()$msg, paste0(ent556(dg, "CSV"), tryCatch(engine_lire_csv(dg$datapath), usp_refus_lecture = conditionMessage))) &&
      grepl("nombre impair de guillemets doubles (ligne(s) 6 du fichier)", statut_import()$msg, fixed = TRUE) &&
      une_notif556() && identical(donnees(), d0) && identical(triangle(), t0))
  notifs556 <<- list()
  dx <- dep556("pas un classeur", ".xlsx")
  suppressMessages(session$setInputs(fichier_import = dx))
  a("import illisible (xlsx faux) : meme forme, motif MESSAGE_ILLISIBLE$xlsx, notification unique, series gardees (#556)",
    identical(statut_import()$msg, paste0(ent556(dx, "XLSX"), ea$MESSAGE_ILLISIBLE[["xlsx"]])) &&
      une_notif556() && identical(donnees(), d0) && identical(triangle(), t0))
  notifs556 <<- list()
  dv <- dep556(c("xt,zz", "100,60"))
  session$setInputs(fichier_import = dv)
  a("import refuse par la recevabilite du moteur (colonne yt manquante) : nom du fichier, donnees conservees, motif du moteur apres \"Motif : \", notification unique, series gardees (#556)",
    identical(statut_import()$msg, paste0(ent556(dv, "CSV"), engine_lire_donnees_csv(
      data.frame(xt = "100", zz = "60"))$erreurs)) &&
      grepl("Motif : Colonne(s) manquante(s) : yt.", statut_import()$msg, fixed = TRUE) &&
      une_notif556() && identical(donnees(), d0) && identical(triangle(), t0))
  notifs556 <<- list()
  session$setInputs(methode = "reserve2", reinit = 2)
  t0 <- triangle(); notifs556 <<- list()
  dt <- dep556(c("i,j0,j1,j2", "0,1,2,3", "1,4,5,", "2,6,,", "3,7,,"))
  session$setInputs(fichier_import = dt)
  lu556 <- engine_lire_triangle(utils::read.csv(dt$datapath, colClasses = "character", check.names = FALSE,
                                                na.strings = character(0), row.names = NULL))
  a("import de triangle refuse par la recevabilite du moteur (triangle 4 x 3 : D(2)(b) et D(2)(c) ; aussi MW-04 avant #567) : meme forme, notification unique, triangle gardee (#556)",
    !lu556$ok && identical(statut_import()$msg, paste0(ent556(dt, "CSV"), paste(lu556$erreurs, collapse = " "))) &&
      une_notif556() && identical(triangle(), t0) && identical(donnees(), d0))
})
# Echec d'un export : journal, notification (texte, type, duree), erreur relevee.
journal556 <- character(0)
tente556 <- function(expr) withCallingHandlers(tryCatch(expr, error = function(e) e),
  message = function(m) { journal556 <<- c(journal556, conditionMessage(m)); invokeRestart("muffleMessage") })
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  notifs556 <<- list(); journal556 <<- character(0)
  assign("engine_ecrire_xlsx", function(...) stop(structure(class = c("usp_refus_ecriture", "error", "condition"),
    list(message = "Ecriture du fichier .xlsx impossible : cause de test.", call = NULL))), envir = ea)
  e <- tente556(output$dl_donnees_xlsx)
  rm("engine_ecrire_xlsx", envir = ea)
  a("export xlsx en echec par usp_refus_ecriture : notification error de 10 s \"Export impossible : <texte du moteur>\", cause au journal, erreur relevee au texte utilisateur (#556)",
    length(notifs556) == 1L &&
      identical(notifs556[[1]]$texte, "Export impossible : Ecriture du fichier .xlsx impossible : cause de test.") &&
      identical(notifs556[[1]]$type, "error") && identical(notifs556[[1]]$duration, 10) &&
      any(grepl("cause de test", journal556, fixed = TRUE)) &&
      inherits(e, "error") && identical(conditionMessage(e), notifs556[[1]]$texte))
  notifs556 <<- list(); journal556 <<- character(0)
  assign("engine_ecrire_csv", function(...) stop("impossible d'ouvrir le fichier 'cause R brute' : Permission denied"), envir = ea)
  e <- tente556(output$dl_donnees)
  rm("engine_ecrire_csv", envir = ea)
  a("export CSV en echec par une erreur R ordinaire : texte fixe sans la cause R, cause au journal, erreur relevee (#556)",
    length(notifs556) == 1L &&
      identical(notifs556[[1]]$texte, "Export impossible : erreur lors de l'ecriture du fichier (detail consigne au journal de l'application).") &&
      identical(notifs556[[1]]$type, "error") && identical(notifs556[[1]]$duration, 10) &&
      !grepl("cause R brute", notifs556[[1]]$texte, fixed = TRUE) &&
      any(grepl("cause R brute", journal556, fixed = TRUE)) &&
      inherits(e, "error"))
  a("export CSV en echec : message de l'erreur relevee = texte destine a l'utilisateur, sans la cause R brute ni le chemin (corps de la page d'erreur HTTP 500 de shiny) (#556)",
    identical(conditionMessage(e), "Export impossible : erreur lors de l'ecriture du fichier (detail consigne au journal de l'application).") &&
      !grepl("cause R brute|Permission", conditionMessage(e)))
  notifs556 <<- list(); journal556 <<- character(0)
  f <- tente556(output$dl_donnees)
  a("export CSV reussi : fichier ecrit, aucune notification, aucune ligne de journal (#556)",
    is.character(f) && file.exists(f) && !length(notifs556) && !length(journal556))
  # Export sans resultat (req(resultat()) : erreur silencieuse de shiny) : pas
  # un echec d'ecriture, aucune notification ; l'erreur reste relevee.
  e <- tente556(output$dl_tests)
  a("export des tests sans resultat : erreur silencieuse de shiny relevee, ni notification ni journal (#556)",
    inherits(e, "shiny.silent.error") && !length(notifs556) && !length(journal556))
})
rm("showNotification", envir = ea)
)---"
  # Repere de profondeur (issue #499) : texte et seuil poses par le moteur
  # seul (T < 10, I + 1 < 10), restitues apres calcul une fois dans la liste
  # repliee de bandeau_avertissements et une fois, non replie, en tete de
  # l'onglet Tests (champ validation$repere_profondeur, decision du
  # mainteneur du 10/11/2026) ; l'ancien bandeau_T (seuil T >= 15 propre a
  # l'affichage, phrase "Profondeur suffisante...") est retire.
  .bloc_499 <- r"---(
## Repere de profondeur du moteur : bandeau replie et onglet Tests (issue #499)
non_rejet <- "Une p-value elevee ne demontre pas la validite de l'hypothese : elle ne permet pas de la rejeter."
repere <- function(av) av[grepl("lois asymptotiques peu fiables|estimateurs de variance tres bruites", av)]
sans_bandeau_T <- function(output) inherits(tryCatch(output$bandeau_T, error = function(e) e), "error")
verif_499 <- function(lib, attendu, output, r) {
  av <- r$validation$avertissements; rp <- repere(av)
  h <- if (length(av)) as.character(output$bandeau_avertissements$html) else ""
  occ <- lengths(regmatches(h, gregexpr("lois asymptotiques peu fiables|estimateurs de variance tres bruites", h)))
  a(sprintf("%s : repere du moteur %s, une seule fois au plus dans le bandeau replie, texte du moteur tel quel, sans bandeau_T (#499)",
            lib, if (attendu) "present (phrase de non-rejet)" else "absent"),
    isTRUE(r$ok) && length(rp) == as.integer(attendu) && occ == as.integer(attendu) &&
      (!attendu || (endsWith(rp, non_rejet) &&
                      grepl(paste0("<li>", htmltools::htmlEscape(rp), "</li>"), h, fixed = TRUE))) &&
      sans_bandeau_T(output) && !grepl("Profondeur suffisante", h, fixed = TRUE))
  # Onglet Tests : le champ du moteur, egal au repere des avertissements,
  # une fois et non replie (aucun <details>), ou rien s'il est vide.
  ht <- as.character(output$tests_par_hypothese$html)
  occ_t <- lengths(regmatches(ht, gregexpr("repere-profondeur", ht, fixed = TRUE)))
  a(sprintf("%s : onglet Tests, champ repere_profondeur %s (#499)",
            lib, if (attendu) "affiche une fois, non replie, egal au repere des avertissements" else "vide, aucun bandeau"),
    identical(r$validation$repere_profondeur, rp) && occ_t == as.integer(attendu) &&
      (!attendu || grepl(paste0("<div class='avert repere-profondeur'>", htmltools::htmlEscape(rp), "</div>"),
                         ht, fixed = TRUE)) &&
      !grepl("<details[^>]*>[^<]*<summary[^>]*>[^<]*</summary>[^<]*<div class='avert repere-profondeur'>", ht))
}
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  for (n in c(8L, 12L, 15L)) {
    session$setInputs(fichier_import = fichier(n)); grille(session, n)
    session$setInputs(profondeur = n, go = n)
    verif_499(sprintf("primes, T = %d", n), n < 10L, output, resultat())
  }
})
tri6 <- matrix(NA_real_, 6, 6)
tri6[1, ] <- c(1000, 1600, 1800, 1800, 1830, 1835)
tri6[2, 1:5] <- c(1100, 1815, 2000, 2000, 2050)
tri6[3, 1:4] <- c(900, 1395, 1580, 1580)
tri6[4, 1:3] <- c(1200, 1980, 2210)
tri6[5, 1:2] <- c(1050, 1638)
tri6[6, 1]   <- 980
for (cas in list(list(tri = tri6, attendu = TRUE), list(tri = tri10, attendu = FALSE))) {
  testServer(app, {
    do.call(session$setInputs, c(base, list(reinit = 1)))
    session$setInputs(methode = "reserve2", reinit = 2)
    session$setInputs(fichier_import = fichier_tri(cas$tri))
    tr <- triangle(); k <- which(!is.na(tr), arr.ind = TRUE)
    do.call(session$setInputs, setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
    session$setInputs(go = 1)
    verif_499(sprintf("reserve no 2, I + 1 = %d", nrow(cas$tri)), cas$attendu, output, resultat())
  })
}
)---"
  # Conservation de la saisie de la grille au changement de methode (issue
  # #497). Mesure avant correction (testServer, 10/11/2026) : x_1 = 999 puis
  # "reserve2" puis "premium" : x_1 = 104,2 ; c_0_0 = 12345 puis "reserve1"
  # puis "reserve2" : c_0_0 = 300. Le navigateur rend la grille apres un
  # import ou une reinitialisation et renvoie ses champs : grille() et
  # tri_champs() le reproduisent.
  .bloc_497 <- r"---(
## Saisie de la grille conservee au changement de methode (issue #497)
d497 <- ea$DONNEES_DEFAUT; t497 <- ea$triangle_defaut(8)
tri_champs <- function(tr) { k <- which(!is.na(tr), arr.ind = TRUE)
  setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)) }
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(x_1 = 999, y_2 = 555)
  session$setInputs(methode = "reserve2")
  session$setInputs(methode = "premium")
  a("series : x_1 = 999 et y_2 = 555 conserves apres premium, reserve2, premium (#497)",
    identical(donnees()$xt[1], 999) && identical(donnees()$yt[2], 555) &&
      identical(donnees()$xt[-1], d497$xt[-1]) && identical(donnees()$yt[-2], d497$yt[-2]) &&
      a_val(grille_html(output), "x_1", "999") && a_val(grille_html(output), "y_2", "555"))
  session$setInputs(methode = "reserve1")
  a("series : x_1 = 999 conserve de premium a reserve1, sans changement de famille (#497)",
    identical(donnees()$xt[1], 999) && a_val(grille_html(output), "x_1", "999"))
})
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(methode = "reserve2", reinit = 2)
  do.call(session$setInputs, tri_champs(t497))
  session$setInputs(c_0_0 = 12345)
  session$setInputs(methode = "reserve1")
  session$setInputs(methode = "reserve2")
  tr <- triangle(); att <- t497; att[1, 1] <- 12345
  a("triangle : c_0_0 = 12345 conserve apres reserve2, reserve1, reserve2, autres cellules intactes (#497)",
    identical(tr, att) && a_val(grille_html(output), "c_0_0", "12345"))
})
# Champ non rendu (entree absente) : le triangle, jamais affiche dans cette
# session, n'est pas vide au retour des series.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  t0 <- triangle()
  session$setInputs(methode = "reserve2")
  session$setInputs(methode = "premium")
  a("triangle sans champ rendu : valeurs stockees gardees au retour aux series (#497)",
    identical(triangle(), t0) && identical(donnees(), d497))
})
# Import et reinitialisation remplacent toujours la saisie : la recopie ne
# s'execute qu'au changement de methode et relit les champs rendus apres eux.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(x_1 = 999)
  session$setInputs(fichier_import = fichier(6)); grille(session, 6)
  imp <- read.csv(fichier(6)$datapath)
  session$setInputs(methode = "reserve2")
  session$setInputs(methode = "premium")
  a("series : import apres la saisie, la serie importee remplace x_1 = 999 et survit a l'aller-retour (#497)",
    nrow(donnees()) == 6L && identical(donnees()$xt, imp$xt) && identical(donnees()$yt, imp$yt) &&
      !a_val(grille_html(output), "x_1", "999"))
  session$setInputs(x_1 = 888)
  session$setInputs(reinit = 2)
  do.call(session$setInputs, c(setNames(as.list(d497$xt), paste0("x_", 1:8)),
                               setNames(as.list(d497$yt), paste0("y_", 1:8))))
  session$setInputs(methode = "reserve1")
  session$setInputs(methode = "premium")
  a("series : Reinitialiser apres la saisie, le jeu par defaut remplace x_1 = 888 et survit a l'aller-retour (#497)",
    identical(donnees(), d497) && a_val(grille_html(output), "x_1", "104.2"))
})
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(methode = "reserve2", reinit = 2)
  do.call(session$setInputs, tri_champs(t497))
  session$setInputs(c_0_0 = 12345)
  session$setInputs(fichier_import = fichier_tri(tri10))
  do.call(session$setInputs, tri_champs(tri10))
  session$setInputs(methode = "premium")
  session$setInputs(methode = "reserve2")
  a("triangle : import apres la saisie, le triangle importe remplace c_0_0 = 12345 et survit a l'aller-retour (#497)",
    meme_tri(triangle(), tri10) && !a_val(grille_html(output), "c_0_0", "12345"))
  session$setInputs(c_0_0 = 777)
  session$setInputs(reinit = 3)   # T saisi = 8 : triangle par defaut 8 x 8
  do.call(session$setInputs, tri_champs(t497))
  session$setInputs(methode = "premium")
  session$setInputs(methode = "reserve2")
  a("triangle : Reinitialiser apres la saisie, le triangle par defaut remplace c_0_0 = 777 et survit a l'aller-retour (#497)",
    meme_tri(triangle(), t497) && a_val(grille_html(output), "c_0_0", "300"))
})
)---"
  # Trapeze I > J dans l'application (issue #567, etape 6 de S6, C4 ;
  # consigne d'architect, par. 1.5) : import du 8 x 6 du cas reserve2_trapeze
  # (tests/donnees/triangle_mw_trapeze.csv) ; grille aux seules cellules
  # observees ; lecture et recopie au changement de methode a la dimension
  # 8 x 6 ; calcul au clic ; refus de dimension d'un 41 x 8 ; place de
  # l'apercu et legende du graphique des facteurs (constats d'app-review sur
  # rendu reel). Le navigateur
  # renvoie les champs de la grille rendue : tri_champs() (bloc de #497) le
  # reproduit. showNotification() est remplace, dans l'environnement d'app.R,
  # par un releve, retire en sortie.
  .bloc_567 <- r"---(
## Trapeze I > J : import, grille, lecture, recopie, calcul, refus 41 x 8 (issue #567)
notifs567 <- character(0)
assign("showNotification", function(ui, ...) {
  notifs567 <<- c(notifs567, paste(as.character(ui), collapse = "")); invisible("id")
}, envir = ea)
depot567 <- function(f, nom = basename(f))
  data.frame(name = nom, size = file.size(f), type = "text/csv", datapath = f, stringsAsFactors = FALSE)
f567 <- local({
  f <- tempfile(fileext = ".csv")
  invisible(file.copy(file.path("tests", "donnees", "triangle_mw_trapeze.csv"), f))
  depot567(f, "triangle_mw_trapeze.csv")
})
# Trapeze 41 x 8 : colonnes 0 a 7 du triangle par defaut 41 x 41 (partie
# observee i + j <= 40), recevable par le moteur, au-dela de la limite de
# 40 annees de l'application.
f41_567 <- local({
  f <- tempfile(fileext = ".csv")
  d <- data.frame(i = 0:40, ea$triangle_defaut(41)[, 1:8]); names(d) <- c("i", paste0("j", 0:7))
  utils::write.csv(d, f, row.names = FALSE, na = "")
  depot567(f)
})
T1_567 <- "Triangle a 8 annees d'accident et 6 annees de developpement : "
# Apercu des controles au-dessus de la grille (#567, constat d'app-review
# sur rendu reel : sous la grille, l'avertissement (t1) etait hors de vue
# apres l'import, en 1280 x 900 comme en 1366 x 768) : ordre des sorties dans
# l'interface, une seule sortie validation_live, hors du bloc "Controles de
# validite" (titre et table des controles apres la grille).
ui567 <- paste(as.character(ea$ui), collapse = "")
pos567 <- function(motif) gregexpr(motif, ui567, fixed = TRUE)[[1]]
a("interface : apercu validation_live unique, sous les statuts de demarrage et d'import et au-dessus de la grille ; titre \"Controles de validite\" et table des controles apres la grille (#567)",
  length(pos567('id="validation_live"')) == 1L &&
    all(vapply(c('id="statut_demarrage"', 'id="import_statut"', 'id="validation_live"',
                 'id="grille_donnees"', "<h4>Controles de validite</h4>", 'id="tab_controles"'),
               function(m) length(pos567(m)) == 1L && pos567(m) > 0L, NA)) &&
    !is.unsorted(vapply(c('id="statut_demarrage"', 'id="import_statut"', 'id="validation_live"',
                          'id="grille_donnees"', "<h4>Controles de validite</h4>",
                          'id="tab_controles"'), pos567, 0L), strictly = TRUE))
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2")))
  imp <- engine_lire_triangle(utils::read.csv(f567$datapath, colClasses = "character", check.names = FALSE,
                                              na.strings = character(0), row.names = NULL))$triangle
  notifs567 <<- character(0)
  session$setInputs(fichier_import = f567)
  a("trapeze 8 x 6 importe : triangle() 8 x 6 identical() a la lecture du moteur, statut \"Triangle 8 x 6 importe\" sans avertissement de lecture ((t1) hors avertissements_lecture), notification d'import ordinaire (#567)",
    identical(dim(imp), c(8L, 6L)) && identical(triangle(), imp) && isTRUE(statut_import()$ok) &&
      identical(statut_import()$msg, "Triangle 8 x 6 importe depuis triangle_mw_trapeze.csv (CSV).") &&
      !length(statut_import()$avertissements) && identical(notifs567, "Donnees importees."))
  h <- grille_html(output)
  obs <- outer(0:7, 0:5, "+") <= 7L
  pres <- outer(0:7, 0:5, Vectorize(function(i, j) a_id(h, sprintf("c_%d_%d", i, j))))
  a("trapeze 8 x 6 : identifiants c_i_j de la grille pour les seules cellules observees (i + j <= 7, j <= 5 : 33 champs), ni colonne j = 6 ni ligne i = 8 (#567)",
    identical(pres, obs) && sum(pres) == 33L && identical(pres, unname(mw_cellules_observees(imp))) &&
      !a_id(h, "c_0_6") && !a_id(h, "c_8_0"))
  do.call(session$setInputs, tri_champs(imp))
  a("trapeze 8 x 6 : lire_triangle() identical() au triangle importe (#567)",
    identical(lire_triangle(), imp))
  ap <- apercu(output)
  a("trapeze 8 x 6 : apercu de validation sans refus, avertissement de geometrie (t1) une fois (#567)",
    is.character(ap) && !grepl("class=\"err\"", ap, fixed = TRUE) &&
      lengths(regmatches(ap, gregexpr(T1_567, ap, fixed = TRUE))) == 1L)
  session$setInputs(c_0_0 = 12345, c_2_5 = 54321)
  session$setInputs(methode = "reserve1")
  session$setInputs(methode = "reserve2")
  att <- imp; att[1, 1] <- 12345; att[3, 6] <- 54321
  h <- grille_html(output)
  a("trapeze 8 x 6 : c_0_0 et c_2_5 (colonne J) recopies au changement de methode reserve2 -> reserve1 -> reserve2, triangle 8 x 6 a jour, grille redessinee a la meme dimension (#567, #497)",
    identical(triangle(), att) && a_val(h, "c_0_0", "12345") && a_val(h, "c_2_5", "54321") &&
      a_id(h, "c_7_0") && !a_id(h, "c_7_1") && !a_id(h, "c_0_6"))
  session$setInputs(c_0_0 = imp[1, 1], c_2_5 = imp[3, 6])
  session$setInputs(go = 1)
  r <- resultat()
  a("trapeze 8 x 6 : clic, calcul abouti sur le triangle importe (T = I + 1 = 8, I = 7, J = 5 ; sigma_USP du cas reserve2_trapeze a 1e-12 ; (t1) une fois ; bloc Etat rendu) (#567)",
    isTRUE(r$ok) && identical(r$triangle, imp) && identical(r$metadata$T, 8L) &&
      identical(r$metadata$I, 7L) && identical(r$metadata$J, 5L) &&
      abs(r$parametre_final$sigma_usp / 0.0475797067089398 - 1) < 1e-12 &&
      sum(startsWith(r$validation$avertissements, T1_567)) == 1L &&
      grepl("sigma_USP", as.character(output$etat$html), fixed = TRUE))
  # Legende plotly du graphique des facteurs (#567, constat d'app-review sur
  # rendu reel : a y = -0,30, la premiere des trois entrees du trapeze
  # recouvrait le titre de l'axe j a 395 px) : y = -0,55 a trois entrees
  # (trapeze calcule ci-dessus), y = -0,45 a deux entrees (carre par defaut
  # 8 x 8, plots_data construit par les fonctions du moteur ; #736).
  if (requireNamespace("plotly", quietly = TRUE)) {
    leg567 <- function(pd) {
      b <- suppressWarnings(plotly::plotly_build(plot_mw_facteurs(pd)))$x
      list(y = b$layout$legend$y, o = b$layout$legend$orientation,
           n = sum(vapply(b$data, function(t) !identical(t$showlegend, FALSE), NA)))
    }
    pd_carre567 <- local({
      aj <- mw_ajuster(ea$triangle_defaut(8))
      mw_plots_data(aj, mw_residus(aj), list(sigma_boot = numeric(0)), mw_msep(aj), alpha = 0.10)
    })
    lt <- leg567(r$plots_data); lc <- leg567(pd_carre567)
    a("graphique des facteurs, plotly : legende verticale, y = -0,55 pour les trois entrees du trapeze calcule, y = -0,45 pour les deux entrees du carre 8 x 8 (#567, #736)",
      identical(lt$n, 3L) && identical(lt$y, -0.55) && identical(lc$n, 2L) && identical(lc$y, -0.45) &&
        identical(lt$o, "v") && identical(lc$o, "v"))
  } else a("graphique des facteurs, plotly : legende du trapeze et du carre : saute (plotly absent)", TRUE)
  t_av <- triangle()
  notifs567 <<- character(0)
  session$setInputs(fichier_import = f41_567)
  h <- grille_html(output)
  a("trapeze 41 x 8 importe : refuse par refus_dimension_triangle() (motif \"Triangle 41 x 8\"), statut au texte unique, notification unique, triangle 8 x 6 et grille gardes (#567, #212, #556)",
    identical(statut_import()$ok, FALSE) &&
      identical(statut_import()$msg,
                sprintf("Import du fichier %s (CSV) refuse ; donnees courantes conservees. Motif : %s",
                        f41_567$name, ea$refus_dimension_triangle(41L, 8L))) &&
      startsWith(ea$refus_dimension_triangle(41L, 8L), "Triangle 41 x 8 : ") &&
      identical(notifs567, "Import refuse ; donnees courantes conservees : voir le statut d'import.") &&
      identical(triangle(), t_av) && a_id(h, "c_7_0") && !a_id(h, "c_8_0") && !a_id(h, "c_0_6"))
})
rm("showNotification", envir = ea)
)---"
  # Lecture du triangle et rendu permanent de la grille (issue #636).
  # Mesure avant correction (navigateur, Edge headless, 29/11/2026) :
  # "reserve2" choisie depuis l'onglet Calibration, sans avoir affiche
  # l'onglet Donnees : aucun champ c_i_j dans le DOM, clic refuse avec 36
  # motifs "Cellule observee manquante" ; un import termine onglet masque
  # laissait les champs de l'ancienne grille, relus au clic a la place du
  # triangle courant (T = 10 importe sur une grille 8 x 8 : 19 refus avec la
  # lecture d'origine, calcul sur un triangle mele avec une lecture a la valeur
  # stockee ; a dimension egale, sigma_USP de l'ancienne grille). Correction :
  # outputOptions(output, "grille_donnees", suspendWhenHidden = FALSE), la
  # lecture d'un champ absent restant NA (refus visible). testServer ne rend
  # pas l'interface et n'enregistre pas les options de sortie (son
  # outputOptions() rend NULL) : l'option est controlee sur l'arbre syntaxique
  # d'app.R (appel present, puis deux variantes alteree et supprimee refusees) ;
  # la lecture est controlee par testServer, un champ absent y simulant une
  # grille non rendue ou non liee.
  .bloc_636 <- r"---(
## Rendu permanent de la grille et lecture d'un champ absent (issue #636)
t636 <- ea$triangle_defaut(8); t636_10 <- ea$triangle_defaut(10)
motifs636 <- function(m) sum(grepl("^Cellule observee manquante", m))
option636 <- function(e) {
  if (!is.call(e)) return(FALSE)
  if (identical(e[[1L]], as.name("outputOptions")) && length(e) >= 4L &&
      identical(e[[2L]], as.name("output")) && identical(e[[3L]], "grille_donnees") &&
      identical(e[["suspendWhenHidden"]], FALSE)) return(TRUE)
  any(vapply(seq_along(e), function(k) tryCatch(option636(e[[k]]), error = function(err) FALSE), NA))
}
src636 <- readLines("app.R", encoding = "UTF-8")
option636_src <- function(txt) any(vapply(parse(text = txt, keep.source = FALSE), option636, NA))
a("app.R : outputOptions(output, \"grille_donnees\", suspendWhenHidden = FALSE) present, la grille est rendue meme onglet Donnees masque (#636)",
  length(src636) > 1000L && option636_src(src636))
a("app.R, cas negatifs : suspendWhenHidden = TRUE ou appel supprime, l'option n'est plus reconnue (#636)",
  !option636_src(sub("suspendWhenHidden = FALSE", "suspendWhenHidden = TRUE", src636, fixed = TRUE)) &&
    !option636_src(src636[!grepl("outputOptions(output, \"grille_donnees\"", src636, fixed = TRUE)]))
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  tri <- triangle(); obs <- mw_cellules_observees(tri)
  lu <- lire_triangle()
  a("reserve no 2, grille non liee (aucun champ c_i_j) : 36 cellules observees lues NA, aucune valeur stockee substituee (garde : 36 observees) (#636)",
    sum(obs) == 36L && identical(tri, t636) && sum(is.na(lu) & obs) == 36L && !any(!is.na(lu)))
  session$setInputs(go = 1)
  a("reserve no 2, grille non liee : clic refuse, 36 motifs \"Cellule observee manquante\", aucun resultat (#636)",
    is.null(resultat()) && motifs636(dernier_refus()$motifs) == 36L)
  # Grille liee : les 36 champs c_i_j sont lus tels quels, calcul accepte.
  k <- which(obs, arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tri[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  a("reserve no 2, 36 champs lus : lecture identique au triangle (#636)", identical(lire_triangle(), tri))
  session$setInputs(go = 2)
  a("reserve no 2, 36 champs lus : clic, calcul accepte, aucun refus (#636)",
    isTRUE(resultat()$ok) && is.null(dernier_refus()))
})
# Triangle plus grand que la grille liee (import termine onglet masque, la
# grille n'a pas encore ete rendue par le navigateur) : les cellules sans
# champ sont lues NA, le clic est refuse (19 motifs : 55 - 36 cellules), il
# n'est jamais calcule sur un triangle mele de champs perimes et de valeurs
# stockees.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  obs8 <- mw_cellules_observees(triangle()); k <- which(obs8, arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(triangle()[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  triangle(t636_10)
  obs10 <- mw_cellules_observees(triangle()); lu <- lire_triangle()
  sans_champ <- obs10 & !(row(obs10) <= 8L & col(obs10) <= 8L & row(obs10) + col(obs10) - 2L <= 7L)
  a("reserve no 2, triangle 10 x 10 sur une grille liee 8 x 8 : 19 cellules sans champ lues NA, non remplacees par la valeur stockee (garde : 55 observees) (#636)",
    sum(obs10) == 55L && sum(sans_champ) == 19L && all(is.na(lu[sans_champ])) && sum(is.na(lu) & obs10) == 19L)
  session$setInputs(go = 1)
  a("reserve no 2, triangle 10 x 10 sur une grille liee 8 x 8 : clic refuse avec 19 motifs, aucun resultat calcule (#636)",
    is.null(resultat()) && motifs636(dernier_refus()$motifs) == 19L)
})
# Cas negatif d'origine : cellule observee videe dans la grille (entree NA, non
# NULL) = un seul refus, comme avant.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  tri <- triangle(); k <- which(mw_cellules_observees(tri), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tri[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  session$setInputs(c_0_0 = NA_real_)
  lu <- lire_triangle()
  a("reserve no 2, c_0_0 rendu puis vide (NA) : une seule cellule lue NA, les 35 autres a leur valeur (#636)",
    is.na(lu[1, 1]) && sum(is.na(lu) & mw_cellules_observees(lu)) == 1L && identical(lu[-1], tri[-1]))
  session$setInputs(go = 1)
  m <- dernier_refus()$motifs
  a("reserve no 2, c_0_0 videe : clic refuse, un seul motif (i = 0, j = 0), aucun resultat (#636)",
    is.null(resultat()) && length(m) == 1L && grepl("i = 0, annee de developpement j = 0", m, fixed = TRUE))
})
)---"
  # Declaration d'activite soumise a un systeme de perequation (issues #634 et
  # #670, ADR 0022, point 6, et 0024, point 9) : trois choix sans
  # preselection, jamais TRUE transmis, textes de fond lus dans le moteur,
  # dans un panneau conditionnel lu sur output$perequation_requise, lui-meme
  # lu au moteur (engine_valider_declarations()$perequation_requise) ; masque :
  # NULL transmis, meme si un choix y est reste ; refus et avertissement du
  # moteur relayes ; restitution par engine_parametre_standard() (onglet
  # Calibration, rapport fige), sans code propre.
  .bloc_634 <- r"---(
## Declaration de perequation (issues #634 et #670, ADR 0022 et 0024)
ui634 <- paste(as.character(ea$ui), collapse = "")
radios634 <- regmatches(ui634, gregexpr('<input type="radio" name="activite_perequation"[^>]*>',
                                        ui634))[[1]]
valeurs634 <- sub('.*value="([^"]*)".*', "\\1", radios634)
a("panneau : declaration activite_perequation, trois choix (entierement, en_partie, non), sans preselection, dans un panneau conditionnel lu sur output.perequation_requise (#634, #670)",
  identical(valeurs634, c("entierement", "en_partie", "non")) &&
    !any(grepl("checked", radios634, fixed = TRUE)) &&
    grepl('data-display-if="output.perequation_requise"', ui634, fixed = TRUE))
# Le panneau, du depart du conditionalPanel a la question suivante.
panneau634 <- sub('id="nature_donnees".*', "",
                  sub('.*data-display-if="output.perequation_requise"', "", ui634))
a("panneau : intitules des trois choix, objet declare, definition des trois etats et exigences de donnees, constantes du moteur affichees telles quelles (#670)",
  nchar(panneau634) > 500L && nchar(panneau634) < nchar(ui634) &&
    all(vapply(c("Entierement soumise", "Soumise en partie seulement", "Non soumise",
                 substring(LIBELLE_ACTIVITE_PEREQUATION, 2L), DEFINITIONS_ETATS_PEREQUATION,
                 EXIGENCES_DONNEES_PEREQUATION),
               function(t) nzchar(t) && grepl(htmltools::htmlEscape(t), panneau634, fixed = TRUE),
               logical(1))))
# Paragraphes separes : objet, definitions (une par ligne, ordre des choix),
# exigences ; et l'aide de la nature des donnees dit ce qui remplace le sigma
# brut de l'annexe.
blocs634 <- regmatches(panneau634, gregexpr('(?s)<span class="help-block">.*?</span>', panneau634, perl = TRUE))[[1]]
texte634 <- function(h) trimws(gsub("[[:space:]]+", " ", gsub("<[^>]+>", " ", h)))
lignes634 <- texte634(strsplit(blocs634[2], "<br/>", fixed = TRUE)[[1]])
a("panneau : aide en trois paragraphes (objet, definitions une par ligne, exigences) ; aide de la nature des donnees completee (#670)",
  length(blocs634) == 3L && grepl("Zorgverzekeringswet", blocs634[1], fixed = TRUE) &&
    identical(lignes634, htmltools::htmlEscape(sprintf("%s : %s.",
      c("Entierement soumise", "Soumise en partie seulement", "Non soumise"),
      DEFINITIONS_ETATS_PEREQUATION[c("entierement", "en_partie", "non_soumise")]))) &&
    grepl(EXIGENCES_DONNEES_PEREQUATION, blocs634[3], fixed = TRUE) &&
    grepl("B(2)(d)). Activite declaree entierement soumise a un systeme de perequation : l'ecart type de l'acte d'execution remplace le sigma brut de l'annexe.",
          texte634(ui634), fixed = TRUE))
# Le texte vient du moteur : aucune des constantes n'est recopiee dans app.R.
code634 <- gsub("\"[[:space:],]*\"", " ",
                paste(readLines("app.R", warn = FALSE), collapse = " "))
a("app.R nomme les trois constantes du moteur et ne recopie ni exigences ni definitions (#670)",
  all(vapply(c("LIBELLE_ACTIVITE_PEREQUATION", "DEFINITIONS_ETATS_PEREQUATION",
               "EXIGENCES_DONNEES_PEREQUATION"), grepl, logical(1), x = code634, fixed = TRUE)) &&
    !grepl("effets du systeme de perequation", code634, fixed = TRUE) &&
    !grepl("engagements y sont soumis", code634, fixed = TRUE))
# Aide de la marge du test d'equivalence : loi approchee dans les deux cas,
# comme le champ loi du moteur ; l'aide d'avant annoncait un test exact.
a("aide de la marge du test d'equivalence : loi approchee dans les deux cas, aucun test exact annonce (#716)",
  grepl("Loi de Student approchee dans les deux cas (poids estimes), y compris pour une marge fixee a priori. Une marge en fraction de la perte moyenne depend en outre des donnees.",
        texte634(ui634), fixed = TRUE) &&
    !grepl("test exact", texte634(ui634), fixed = TRUE))
lib634 <- "Activite soumise a un systeme de perequation (art. 149)"
txt634 <- function(r) { d <- engine_parametre_standard(r); d$texte[d$grandeur == lib634] }
saisie634 <- c(setNames(as.list(ea$DONNEES_DEFAUT$xt), paste0("x_", 1:8)),
               setNames(as.list(ea$DONNEES_DEFAUT$yt), paste0("y_", 1:8)))
rapport634 <- function(r) {
  f <- tempfile(fileext = ".html")
  rapport_html(r, NULL, f, interactif = FALSE)
  paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
}
debut_avert634 <- "Activite declaree entierement soumise a un systeme de perequation"
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie634)
  # II-1, un choix reste dans le panneau masque : non transmis.
  session$setInputs(activite_perequation = "entierement")
  a("II-1 : question masquee (output$perequation_requise FALSE, comme le moteur), choix reste non transmis (NULL), aucun motif d'avant clic (#634)",
    identical(output$perequation_requise, FALSE) &&
      identical(perequation_requise(),
                engine_valider_declarations("premium", 1L, "II")$perequation_requise) &&
      is.null(declaration_saisie("activite_perequation")) &&
      identical(motifs_declarations(), character(0)))
  session$setInputs(go = 1)
  a("II-1, clic : calcul abouti, declaration non transmise (metadata NA), ligne de restitution \"sans effet hors du segment 1 de l'annexe XIV\" (#634)",
    isTRUE(resultat()$ok) && identical(resultat()$metadata$activite_perequation, NA) &&
      identical(txt634(resultat()), "non declaree ; sans effet hors du segment 1 de l'annexe XIV"))
})
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie634)
  session$setInputs(annexe = "XIV", segment = "XIV-1")
  dv <- engine_valider_declarations("premium", 1L, "XIV", "brutes", DATE_REFERENCE_TESTS)$erreurs
  ap <- apercu(output)
  a("XIV-1 : question montree (output$perequation_requise TRUE, lu au moteur), aucun choix : non declaree (NULL) ; motif d'absence du moteur avant le clic, dans l'apercu (#634)",
    identical(output$perequation_requise, TRUE) && is.null(declaration_saisie("activite_perequation")) &&
      length(dv) == 1L && grepl("(activite_perequation absente)", dv, fixed = TRUE) &&
      identical(motifs_declarations(), dv) && is.character(ap) &&
      grepl(as.character(tags$li(dv)), ap, fixed = TRUE))
  session$setInputs(go = 1)
  ref <- dernier_refus()
  a("XIV-1, aucun choix, clic : refus du moteur relaye (titre des refus, motif d'absence en tete), aucun resultat, sans erreur R (#634)",
    is.null(resultat()) && identical(ref$titre, ea$TITRE_REFUSE) &&
      grepl("(activite_perequation absente)", ref$motifs[1], fixed = TRUE))
  transmis <- lapply(valeurs634, function(v) {
    session$setInputs(activite_perequation = v); declaration_saisie("activite_perequation")
  })
  a("XIV-1 : valeurs transmises pour les trois choix de l'interface : \"entierement\", \"en_partie\", FALSE ; jamais TRUE (#670)",
    identical(transmis, list("entierement", "en_partie", FALSE)))
  session$setInputs(activite_perequation = "en_partie", go = 2)
  ref <- dernier_refus()
  a("XIV-1, \"Soumise en partie seulement\" : refus du moteur relaye (moyenne ponderee, art. 149, choix de perimetre), aucun resultat (#670)",
    is.null(resultat()) && identical(ref$titre, ea$TITRE_REFUSE) &&
      identical(ref$motifs, engine_valider_declarations("premium", 1L, "XIV", "brutes",
                                                        DATE_REFERENCE_TESTS,
                                                        activite_perequation = "en_partie")$erreurs) &&
      grepl("choix de perimetre de l'outil", ref$motifs[1], fixed = TRUE))
  session$setInputs(activite_perequation = "entierement", go = 3)
  r <- resultat()
  h <- rapport634(r)
  av <- as.character(output$bandeau_avertissements$html)
  k <- startsWith(r$validation$avertissements, debut_avert634)
  a("XIV-1, \"Entierement soumise\" : calcul abouti, sigma standard de l'acte (0,027), ligne et effet restitues dans l'onglet Calibration et le rapport fige (#670)",
    isTRUE(r$ok) && identical(r$metadata$activite_perequation, "entierement") &&
      identical(r$parametre_final$sigma_standard, 0.027) &&
      identical(txt634(r), "declaree entierement soumise ; exigee pour ce segment : ecart type de l'acte d'execution (lecture retenue par l'outil)") &&
      all(vapply(list(as.character(output$tab_param_std), h), function(x)
        grepl(htmltools::htmlEscape(txt634(r)), x, fixed = TRUE) | grepl(txt634(r), x, fixed = TRUE),
        logical(1))) &&
      grepl("Effet de la declaration sur sigma_USP", as.character(output$tab_param_std), fixed = TRUE) &&
      grepl("Effet de la declaration sur sigma_USP", h, fixed = TRUE) &&
      grepl("-0,0044", as.character(output$tab_param_std), fixed = TRUE))
  a("XIV-1, \"Entierement soumise\" : avertissement du moteur present, une fois, au bandeau (replie) et dans le rapport fige (#670)",
    sum(k) == 1L && lengths(regmatches(av, gregexpr(debut_avert634, av, fixed = TRUE))) == 1L &&
      grepl("<details", av, fixed = TRUE) &&
      lengths(regmatches(h, gregexpr(debut_avert634, h, fixed = TRUE))) == 1L)
  # Resume du bandeau replie (S-6 de l'ADR 0024, decision du 25/12/2026).
  resume670 <- function() sub(".*<summary>(.*?)</summary>.*", "\\1",
                              gsub("\n", " ", as.character(output$bandeau_avertissements$html)), perl = TRUE)
  suite670 <- "la d\u00e9claration de p\u00e9r\u00e9quation"
  n670 <- length(r$validation$avertissements)
  a("XIV-1, \"Entierement soumise\" : resume du bandeau replie, \"n avertissements de validation du calcul, dont la declaration de perequation\" (#670)",
    n670 > 1L && identical(resume670(), paste0(
      n670, " avertissements de validation du calcul, dont ", suite670)))
  # Objets poses dans resultat() : l'interface ne transmet pas la declaration
  # hors de XIV-1, et un avertissement seul ne vient pas des jeux de test.
  simple670 <- function(v) sprintf("%d %s de validation du calcul", length(v),
                                   if (length(v) == 1L) "avertissement" else "avertissements")
  poser670 <- function(o) { resultat(o); session$flushReact(); resume670() }
  hors <- run_engine(xt = ea$DONNEES_DEFAUT$xt, yt = ea$DONNEES_DEFAUT$yt, methode = "premium",
                     segment = 2, annexe = "XIV", nature_donnees = "brutes", B = 99,
                     date_reference = DATE_REFERENCE_TESTS, activite_perequation = "entierement")
  seul <- r; seul$validation$avertissements <- r$validation$avertissements[k]
  retire <- r; retire$validation$avertissements <- r$validation$avertissements[!k]
  faux <- r; faux$metadata$activite_perequation <- FALSE
  a("resume du bandeau : \"entierement\" en XIV-2 (sans effet), avertissement absent de la liste, declaration non soumise -> resume sans mention ; avertissement seul -> singulier, \" : la declaration de perequation\" (#670)",
    isTRUE(hors$ok) && identical(hors$metadata$activite_perequation, "entierement") &&
      length(hors$validation$avertissements) >= 1L && length(retire$validation$avertissements) >= 1L &&
      identical(poser670(hors), simple670(hors$validation$avertissements)) &&
      identical(poser670(retire), simple670(retire$validation$avertissements)) &&
      identical(poser670(faux), simple670(faux$validation$avertissements)) &&
      identical(poser670(seul), paste0("1 avertissement de validation du calcul : ", suite670)))
  # Bandeau du sigma saisi : la phrase ne nomme pas l'annexe, le parametre
  # reglementaire etant ici celui de l'acte ; meme phrase dans le rapport fige.
  session$setInputs(sigma_manuel = TRUE, sigma_std = 0.027, go = 4)
  r <- resultat()
  h <- gsub("[[:space:]]+", " ", rapport634(r))
  bd <- gsub("[[:space:]]+", " ", as.character(output$derogations$html))
  a("XIV-1, \"Entierement soumise\", sigma saisi a 0,027 : bandeau de l'onglet Calibration et du rapport fige, \"non le parametre reglementaire (meme s'il en egale la valeur)\", sans \"de l'annexe\" (#670)",
    isTRUE(r$ok) && isTRUE(r$metadata$sigma_standard_saisi) &&
      grepl("et non le parametre reglementaire (meme s'il en egale la valeur)",
            gsub("&#39;", "'", bd, fixed = TRUE), fixed = TRUE) &&
      grepl("et non le param\u00e8tre r\u00e9glementaire (m\u00eame s'il en \u00e9gale la valeur)", h, fixed = TRUE) &&
      !grepl("reglementaire de l'annexe", bd, fixed = TRUE) &&
      !grepl("r\u00e9glementaire de l'annexe", h, fixed = TRUE))
  session$setInputs(sigma_manuel = FALSE, activite_perequation = "non", go = 5)
  r <- resultat()
  h <- rapport634(r)
  a("XIV-1, \"Non soumise\" : transmis FALSE, calcul abouti, sigma standard de l'annexe XIV ; ligne restituee dans l'onglet Calibration et le rapport fige ; aucun avertissement de declaration (#634, #670)",
    isTRUE(r$ok) && identical(r$metadata$activite_perequation, FALSE) &&
      identical(r$parametre_final$sigma_standard, ANNEXE_XIV$sigma_prime_brut[1]) &&
      identical(txt634(r), "declaree non soumise ; exigee pour ce segment : sigma de l'annexe XIV") &&
      grepl(txt634(r), as.character(output$tab_param_std), fixed = TRUE) &&
      grepl(txt634(r), h, fixed = TRUE) && !grepl(debut_avert634, h, fixed = TRUE) &&
      identical(resume670(), simple670(r$validation$avertissements)))
  session$setInputs(segment = "XIV-2")
  a("XIV-2, \"Non soumise\" reste dans le panneau masque : question masquee, non transmise (NULL), aucun motif (#634)",
    identical(output$perequation_requise, FALSE) && is.null(declaration_saisie("activite_perequation")) &&
      identical(motifs_declarations(), character(0)))
  # Reserve no 2 (premier appel de run_engine()), XIV-1.
  session$setInputs(segment = "XIV-1", methode = "reserve2", reinit = 2)
  tri <- ea$triangle_defaut(8); k <- which(mw_cellules_observees(tri), arr.ind = TRUE)
  do.call(session$setInputs, setNames(as.list(tri[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)))
  session$setInputs(activite_perequation = "en_partie", go = 6)
  ref <- dernier_refus()
  a("reserve no 2, XIV-1, \"Soumise en partie seulement\" : question montree, refus du moteur relaye par le premier appel de run_engine() (#634, #670)",
    identical(output$perequation_requise, TRUE) && is.null(resultat()) &&
      identical(ref$titre, ea$TITRE_REFUSE) &&
      grepl("(activite_perequation = \"en_partie\")", ref$motifs[1], fixed = TRUE))
  session$setInputs(activite_perequation = "entierement", go = 7)
  a("reserve no 2, XIV-1, \"Entierement soumise\" : calcul abouti, declaration transmise telle quelle, ecart type de l'acte (0,05), avertissement (#670)",
    isTRUE(resultat()$ok) && identical(resultat()$metadata$activite_perequation, "entierement") &&
      identical(resultat()$parametre_final$sigma_standard, 0.05) &&
      sum(startsWith(resultat()$validation$avertissements, debut_avert634)) == 1L)
  session$setInputs(activite_perequation = "non", go = 8)
  a("reserve no 2, XIV-1, \"Non soumise\" : calcul abouti, declaration transmise FALSE, sigma(res,s) de l'annexe XIV (#634)",
    isTRUE(resultat()$ok) && identical(resultat()$metadata$activite_perequation, FALSE) &&
      identical(resultat()$parametre_final$sigma_standard, ANNEXE_XIV$sigma_reserve[1]))
})
)---"
  # Champ cache de version de la grille (issue #637). Mesure avant correction
  # (testServer, app.R de main 46d4972, 29/11/2026), reserve no 2, grille
  # 8 x 8 liee, import d'un triangle dont les colonnes j >= 1 sont
  # multipliees par 1,3, la nouvelle grille n'etant pas encore liee : clic,
  # un appel de run_engine(), sigma_USP = 0,04977646 calcule sur l'ancien
  # triangle (triangle importe : 0,0496542 par run_engine() direct) ;
  # changement de methode, recopie : triangle() remis a l'ancien triangle,
  # import perdu sans message (variante H1). Correction : grille_a_jour(),
  # consultee par le clic, la recopie, l'apercu, les boutons de lignes et
  # l'export. Appels de run_engine() comptes par une substitution de
  # .engine_point_decimal(), sa premiere instruction, posee dans
  # environment(run_engine) (ADR 0016) puis restauree ; seuls les appels dont
  # l'appelant est run_engine sont comptes.
  .bloc_637 <- r"---(
## Champ cache de version de la grille (issue #637)
liaison_auto <- FALSE
champ637 <- ea$CHAMP_VERSION_GRILLE
lier637 <- function(session, v) do.call(session$setInputs, setNames(list(v), champ637))
n_run637 <- 0L; env637 <- environment(run_engine)
orig637 <- get(".engine_point_decimal", envir = env637)
assign(".engine_point_decimal", function(envir = parent.frame()) {
  if (identical(sys.call(-1)[[1]], quote(run_engine))) n_run637 <<- n_run637 + 1L
  orig637(envir)
}, envir = env637)
notifs637 <- character(0)
assign("showNotification", function(ui, ...) {
  notifs637 <<- c(notifs637, paste(as.character(ui), collapse = "")); invisible("id")
}, envir = ea)
t637 <- ea$triangle_defaut(8); t637_imp <- t637; t637_imp[, -1] <- round(t637_imp[, -1] * 1.3, 2)
champs637 <- function(tr) { k <- which(mw_cellules_observees(tr), arr.ind = TRUE)
  setNames(as.list(tr[k]), sprintf("c_%d_%d", k[, 1] - 1L, k[, 2] - 1L)) }
perime637 <- function(r) identical(r$titre, ea$TITRE_GRILLE_PERIMEE) && identical(r$motifs, ea$MOTIF_GRILLE_PERIMEE)
a_version637 <- function(h, v) grepl(sprintf('id="%s" type="number" class="shiny-input-number form-control" value="%s"',
                                             champ637, v), h, fixed = TRUE)
# Controle d'integrite (Q-79-5) : champ absent, de longueur 0 ou 2, NA, non
# numerique ou different : grille non a jour ; seul le champ egal a
# version_grille() la dit a jour.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  v <- version_grille()
  absent <- !grille_a_jour()
  do.call(session$setInputs, champs637(triangle()))
  n0 <- n_run637; notifs637 <<- character(0); journal637 <- character(0)
  withCallingHandlers(session$setInputs(go = 1), message = function(m) {
    journal637 <<- c(journal637, conditionMessage(m)); invokeRestart("muffleMessage") })
  a("version de grille : champ absent, clic refuse (titre et motif de grille perimee), aucun appel de run_engine(), notification au texte fixe (#637, Q-79-5)",
    absent && is.null(resultat()) && perime637(dernier_refus()) && n_run637 == n0 &&
      identical(notifs637, "Calcul non lance : grille en cours de mise a jour, relancer les calculs."))
  bd <- as.character(output$bandeau_refus$html)
  a("grille perimee, bandeau : motif sans terme technique (\"La grille de saisie est en cours de mise a jour ; relancer les calculs.\"), explication du retrait sans la consigne de correction des donnees ; precision technique au journal (#637, revue d'app-review, mineur 2)",
    identical(ea$MOTIF_GRILLE_PERIMEE, "La grille de saisie est en cours de mise a jour ; relancer les calculs.") &&
      !grepl("champ|version", ea$MOTIF_GRILLE_PERIMEE) &&
      grepl(htmltools::htmlEscape(ea$MOTIF_GRILLE_PERIMEE), bd, fixed = TRUE) &&
      grepl(htmltools::htmlEscape(ea$EXPLICATION_RETRAIT), bd, fixed = TRUE) &&
      !grepl("Corrigez les donnees ou les parametres", bd, fixed = TRUE) &&
      identical(dernier_refus()$explication, ea$EXPLICATION_RETRAIT) &&
      length(journal637) == 1L && grepl(ea$JOURNAL_GRILLE_PERIMEE, journal637, fixed = TRUE) &&
      grepl(sprintf("champ %s recu : absent ; version courante : %d", champ637, v), journal637, fixed = TRUE))
  essais <- list(numeric(0), NA_real_, c(v, v), as.character(v), v - 1L)
  refus <- vapply(essais, function(x) { lier637(session, x); !grille_a_jour() }, NA)
  lier637(session, v)
  a("version de grille : longueur 0, NA, longueur 2, chaine ou version precedente refusees ; version egale acceptee ; version_grille() entier unique non NULL (#637, Q-79-5)",
    all(refus) && length(refus) == 5L && grille_a_jour() && is.integer(v) && length(v) == 1L)
  session$setInputs(go = 2)
  a("version de grille a jour : clic, un appel de run_engine(), calcul sur le triangle affiche (#637)",
    isTRUE(resultat()$ok) && is.null(dernier_refus()) && n_run637 == n0 + 1L &&
      isTRUE(all.equal(resultat()$triangle, t637, check.attributes = FALSE)))
  # Refus du moteur (date de reference videe) : l'explication complete, avec
  # la consigne de correction, reste celle des autres refus.
  session$setInputs(date_reference = "", go = 3)
  bd <- as.character(output$bandeau_refus$html)
  a("refus du moteur apres une grille a jour : bandeau avec EXPLICATION_REFUS complete, consigne de correction comprise (#637, mineur 2)",
    is.null(resultat()) && identical(dernier_refus()$titre, ea$TITRE_REFUSE) &&
      identical(dernier_refus()$explication, ea$EXPLICATION_REFUS) &&
      grepl(htmltools::htmlEscape(ea$EXPLICATION_REFUS), bd, fixed = TRUE) &&
      grepl("Corrigez les donnees ou les parametres", bd, fixed = TRUE))
  session$setInputs(date_reference = DATE_REFERENCE_TESTS)
  h <- grille_html(output)
  a("grille du triangle : champ cache de version rendu avec la valeur de version_grille() (#637)",
    a_version637(h, v) && grepl("display:none", h, fixed = TRUE))
})
# Clic pendant la fenetre de l'import : refus, aucun appel ; grille liee : calcul
# sur le triangle importe.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  do.call(session$setInputs, champs637(triangle())); lier637(session, version_grille())
  av <- apercu(output)
  session$setInputs(fichier_import = fichier_tri(t637_imp))
  ap <- apercu(output)
  import_pris <- isTRUE(all.equal(triangle(), t637_imp, check.attributes = FALSE))
  n0 <- n_run637
  session$setInputs(go = 1)
  a("reserve no 2, clic apres import, grille non liee : refus motive, aucun appel de run_engine(), aucun resultat (#637)",
    import_pris && is.null(resultat()) && perime637(dernier_refus()) && n_run637 == n0)
  # Assertion discriminante : l'ancien triangle et le triangle importe donnent
  # le meme apercu, de sorte qu'un rendu identique au precedent (garde()) ne
  # prouve pas la garde ; seule l'annulation du rendu (req(grille_a_jour(),
  # cancelOutput = TRUE), condition de classe shiny.output.cancel) la prouve.
  a("reserve no 2, apercu apres import, grille non liee : rendu annule (shiny.output.cancel), champs perimes non evalues (#637)",
    is.character(av) && inherits(ap, "shiny.output.cancel"))
  do.call(session$setInputs, champs637(t637_imp)); lier637(session, version_grille())
  session$setInputs(go = 2)
  a("reserve no 2, grille importee liee : clic, un appel de run_engine(), calcul sur le triangle importe (#637)",
    isTRUE(resultat()$ok) && n_run637 == n0 + 1L &&
      isTRUE(all.equal(resultat()$triangle, t637_imp, check.attributes = FALSE)))
})
# Variante H1 : changement de methode pendant la fenetre de l'import, la
# recopie ne remet pas l'ancien triangle ; retour a la reserve no 2, grille
# liee : calcul sur le triangle importe.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  do.call(session$setInputs, champs637(triangle())); lier637(session, version_grille())
  session$setInputs(fichier_import = fichier_tri(t637_imp))
  session$setInputs(methode = "premium")
  a("recopie au changement de methode, grille non liee apres import : import conserve, ancien triangle non recopie (#637, H1)",
    isTRUE(all.equal(triangle(), t637_imp, check.attributes = FALSE)) &&
      !isTRUE(all.equal(triangle(), t637, check.attributes = FALSE)))
  session$setInputs(methode = "reserve2")
  do.call(session$setInputs, champs637(t637_imp)); lier637(session, version_grille())
  n0 <- n_run637
  session$setInputs(go = 1)
  a("retour a la reserve no 2, grille liee : clic, calcul sur le triangle importe (#637, H1)",
    isTRUE(resultat()$ok) && n_run637 == n0 + 1L &&
      isTRUE(all.equal(resultat()$triangle, t637_imp, check.attributes = FALSE)))
})
# Reinitialisation, boutons de lignes et export pendant la fenetre (series).
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(reinit = 1)))
  d0 <- donnees()
  do.call(session$setInputs, c(setNames(as.list(rep(999, 8)), paste0("x_", 1:8)),
                               setNames(as.list(d0$yt), paste0("y_", 1:8))))
  lier637(session, version_grille())
  session$setInputs(reinit = 2)
  n0 <- n_run637
  session$setInputs(go = 1)
  a("series, clic apres reinitialisation, grille non liee : refus motive, aucun appel de run_engine(), jeu par defaut garde (#637)",
    is.null(resultat()) && perime637(dernier_refus()) && n_run637 == n0 &&
      identical(donnees(), ea$DONNEES_DEFAUT))
  notifs637 <<- character(0)
  session$setInputs(ajouter_annee = 1)
  session$setInputs(retirer_annee = 1)
  a("series, \"Ajouter une annee\" et \"Retirer la derniere ligne\", grille non liee : refuses avec notification, champs perimes non recopies (#637)",
    identical(donnees(), ea$DONNEES_DEFAUT) && identical(notifs637, rep(ea$NOTIFICATION_GRILLE_PERIMEE, 2L)))
  notifs637 <<- character(0)
  e <- suppressMessages(tryCatch(output$dl_donnees, error = function(e) e))
  a("series, export des donnees, grille non liee : refuse, aucun fichier, notification \"Export impossible : grille de saisie en cours de mise a jour...\" (#637)",
    inherits(e, "error") && length(notifs637) == 1L &&
      startsWith(notifs637, "Export impossible : grille de saisie en cours de mise a jour"))
  h <- grille_html(output)
  a("grille des series : champ cache de version rendu avec la valeur de version_grille() (#637)",
    a_version637(h, version_grille()))
  do.call(session$setInputs, c(setNames(as.list(d0$xt), paste0("x_", 1:8)),
                               setNames(as.list(d0$yt), paste0("y_", 1:8))))
  lier637(session, version_grille())
  session$setInputs(go = 2)
  a("series, grille reinitialisee liee : clic, un appel de run_engine(), calcul sur le jeu par defaut (#637)",
    isTRUE(resultat()$ok) && n_run637 == n0 + 1L && identical(resultat()$donnees$xt, d0$xt))
})
# Ajout et retrait de ligne (issue #722) : Shiny garde x_8 et y_8 apres le
# retrait ; la ligne ajoutee ensuite les relisait avant la liaison de sa grille.
saisie722 <- function(d) { i <- seq_len(nrow(d))
  c(setNames(as.list(d$xt), paste0("x_", i)), setNames(as.list(d$yt), paste0("y_", i))) }
# Retrait lie, ajout, puis (non lie) apercu, clic, changement de methode, export.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(reinit = 1)))
  d0 <- donnees(); v0 <- version_grille()
  do.call(session$setInputs, saisie722(d0)); lier637(session, v0)
  session$setInputs(retirer_annee = 1)
  a("retrait d'une ligne : version_grille() incrementee, grille non a jour, rendue avec la nouvelle version (#722)",
    nrow(donnees()) == 7L && identical(version_grille(), v0 + 1L) && !grille_a_jour() &&
      a_version637(grille_html(output), v0 + 1L))
  lier637(session, version_grille())
  session$setInputs(ajouter_annee = 1)
  a("ajout d'une ligne : version_grille() incrementee, ligne 8 vide, valeur retiree encore recue par le serveur (#722)",
    nrow(donnees()) == 8L && identical(version_grille(), v0 + 2L) && !grille_a_jour() &&
      is.na(donnees()$xt[8]) && is.na(donnees()$yt[8]) &&
      identical(input$x_8, d0$xt[8]) && identical(input$y_8, d0$yt[8]))
  n0 <- n_run637
  session$setInputs(go = 1)
  a("retrait, ajout, clic sans liaison : refus motive, aucun appel de run_engine(), aucun resultat (#722)",
    is.null(resultat()) && perime637(dernier_refus()) && n_run637 == n0)
  a("retrait, ajout, apercu sans liaison : rendu annule (shiny.output.cancel) (#722)",
    inherits(apercu(output), "shiny.output.cancel"))
  notifs637 <<- character(0)
  e <- suppressMessages(tryCatch(output$dl_donnees, error = function(e) e))
  a("retrait, ajout, export sans liaison : refuse avec notification (#722)",
    inherits(e, "error") && length(notifs637) == 1L && startsWith(notifs637, "Export impossible"))
  session$setInputs(methode = "reserve1")
  a("retrait, ajout, changement de methode sans liaison : valeur retiree non recopiee, sept annees gardees (#722)",
    nrow(donnees()) == 8L && identical(donnees()$xt, c(d0$xt[1:7], NA)) &&
      identical(donnees()$yt, c(d0$yt[1:7], NA)))
  # Grille liee : le navigateur renvoie la ligne 8 vide, puis saisie.
  session$setInputs(methode = "premium", x_8 = NA_real_, y_8 = NA_real_)
  lier637(session, version_grille())
  session$setInputs(go = 2)
  a("retrait, ajout, grille liee, ligne vide : refus \"non lance\" du moteur, aucun appel de run_engine() (#722)",
    is.null(resultat()) && identical(dernier_refus()$titre, ea$TITRE_NON_LANCE) && n_run637 == n0)
  session$setInputs(x_8 = 125, y_8 = 90, go = 3)
  a("retrait, ajout, grille liee, ligne saisie : un appel de run_engine(), calcul sur la nouvelle valeur (#722)",
    isTRUE(resultat()$ok) && n_run637 == n0 + 1L && identical(resultat()$donnees$xt, c(d0$xt[1:7], 125)))
})
# Double ajout sans liaison ; retraits : valeurs exactes, retour sur une ligne.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(reinit = 1)))
  d0 <- donnees(); x8 <- 1234567.89; y8 <- 0.1 + 0.2
  do.call(session$setInputs, saisie722(transform(d0, xt = c(xt[1:7], x8), yt = c(yt[1:7], y8))))
  lier637(session, version_grille())
  notifs637 <<- character(0)
  session$setInputs(retirer_annee = 1)
  n1 <- notifs637
  lus <- if (length(n1) == 1L) as.double(sub(",", ".", fixed = TRUE,
    regmatches(n1, gregexpr("[0-9]+,[0-9]+", n1))[[1]])) else numeric(0)
  a("retrait : valeurs retirees annoncees sans perte, relues a l'identique, virgule decimale (#722)",
    identical(n1, "Ligne t = 8 retiree (x_t = 1234567,89 ; y_t = 0,30000000000000004).") &&
      identical(lus, c(x8, y8)))
  lier637(session, version_grille())
  notifs637 <<- character(0); v <- version_grille()
  session$setInputs(ajouter_annee = 1)
  premier <- notifs637
  session$setInputs(ajouter_annee = 2)
  a("double ajout sans liaison : une seule ligne ajoutee, vide, second clic refuse avec notification (#722)",
    nrow(donnees()) == 8L && is.na(donnees()$xt[8]) && is.na(donnees()$yt[8]) &&
      identical(donnees()$xt[1:7], d0$xt[1:7]) && length(premier) == 0L &&
      identical(notifs637, ea$NOTIFICATION_GRILLE_PERIMEE) && identical(version_grille(), v + 1L))
  session$setInputs(x_8 = NA_real_, y_8 = NA_real_); lier637(session, version_grille())
  notifs637 <<- character(0)
  for (k in 2:8) { session$setInputs(retirer_annee = k); lier637(session, version_grille()) }
  v <- version_grille(); une <- nrow(donnees())
  session$setInputs(retirer_annee = 9)
  a("retrait sur la derniere ligne restante : sans effet, version_grille() inchangee, grille a jour (#722)",
    une == 1L && nrow(donnees()) == 1L && identical(version_grille(), v) && grille_a_jour() &&
      length(notifs637) == 6L)
})
# Changement de methode, grille non liee (issue #722) : la grille du triangle,
# liee entre-temps, ne valide pas les champs perimes des series.
aller_retour722 <- function(session, triangle, version) {
  session$setInputs(methode = "reserve2")
  do.call(session$setInputs, champs637(triangle())); lier637(session, version())
  session$setInputs(methode = "premium")
}
testServer(app, {
  v00 <- version_grille()
  do.call(session$setInputs, base)
  premier <- identical(version_grille(), v00)
  session$setInputs(reinit = 1)
  d0 <- donnees()
  do.call(session$setInputs, saisie722(d0)); lier637(session, version_grille())
  session$setInputs(retirer_annee = 1); lier637(session, version_grille())
  session$setInputs(ajouter_annee = 1)
  n0 <- n_run637
  aller_retour722(session, triangle, version_grille)
  a("retrait lie, ajout non lie, aller-retour par la reserve no 2 liee, clic sans liaison : refus motive, run_engine() non appele, ligne 8 vide (#722)",
    { session$setInputs(go = 1)
      identical(input$x_8, d0$xt[8]) && is.null(resultat()) && perime637(dernier_refus()) &&
        n_run637 == n0 && identical(donnees()$xt, c(d0$xt[1:7], NA)) })
  # Reinitialisation non liee, champs perimes a 999, meme suite.
  session$setInputs(reinit = 2)
  do.call(session$setInputs, saisie722(transform(d0, xt = 999))); lier637(session, version_grille())
  session$setInputs(reinit = 3)
  aller_retour722(session, triangle, version_grille)
  session$setInputs(go = 2)
  a("reinitialisation non liee, meme aller-retour, clic sans liaison : refus motive, run_engine() non appele, jeu par defaut garde (#722)",
    identical(input$x_1, 999) && is.null(resultat()) && perime637(dernier_refus()) &&
      n_run637 == n0 && identical(donnees(), ea$DONNEES_DEFAUT))
  # Aller-retour ordinaire, grille liee a chaque etape : saisie gardee (#497).
  do.call(session$setInputs, saisie722(d0)); lier637(session, version_grille())
  session$setInputs(x_1 = 110, y_2 = 80); v <- version_grille()
  t2 <- triangle(); t2[1, 1] <- 12345
  session$setInputs(methode = "reserve2")
  do.call(session$setInputs, champs637(triangle())); lier637(session, version_grille())
  session$setInputs(c_0_0 = 12345)
  session$setInputs(methode = "premium")
  h <- grille_html(output)
  a("aller-retour, grille liee a chaque etape : version_grille() incrementee a chaque changement, non au premier passage ; series et triangle saisis gardes (#722, #497)",
    premier && identical(version_grille(), v + 2L) && a_version637(h, v + 2L) &&
      identical(donnees()$xt, c(110, d0$xt[-1])) && identical(donnees()$yt, replace(d0$yt, 2L, 80)) &&
      a_val(h, "x_1", "110") && identical(triangle(), t2))
  lier637(session, version_grille()); session$setInputs(go = 3)
  a("aller-retour ordinaire, grille reliee, clic : un appel de run_engine(), calcul sur la saisie (#722)",
    isTRUE(resultat()$ok) && n_run637 == n0 + 1L && identical(resultat()$donnees$xt, c(110, d0$xt[-1])))
})
# Cle annexe-segment controlee au clic, bloc Etat (issue #723). Arguments
# recus par run_engine() : lus dans son cadre a son premier appel.
args723 <- list()
assign(".engine_point_decimal", function(envir = parent.frame()) {
  if (identical(sys.call(-1)[[1]], quote(run_engine))) {
    n_run637 <<- n_run637 + 1L
    f <- parent.frame()
    args723 <<- list(segment = get("segment", envir = f), annexe = get("annexe", envir = f))
  }
  orig637(envir)
}, envir = env637)
etat723 <- function(output) as.character(output$etat$html)
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(segment = "II-3", reinit = 1)))
  do.call(session$setInputs, saisie722(donnees())); lier637(session, version_grille())
  a("bloc Etat, rien lance : \"Aucun calcul lance.\" (#723)",
    grepl("Aucun calcul lance.", etat723(output), fixed = TRUE))
  li <- as.character(output$choix_segment$html)
  s2 <- SEGMENTS[SEGMENTS$annexe == "II", ]
  a("liste des segments : cle du catalogue en valeur, numero et libelle entiers (#723)",
    nrow(s2) == 12L && all(vapply(seq_len(12L), function(i) grepl(
      sprintf('<option value="II-%d"%s>%d - %s</option>', i, if (i == 1L) " selected" else "", i,
              htmltools::htmlEscape(s2$libelle[i])), li, fixed = TRUE), NA)))
  session$setInputs(go = 1)
  et <- etat723(output); res723 <- resultat()
  a("II-3, clic : run_engine() appele avec 3L et \"II\" ; bloc Etat : methode, annexe, segment et libelle du resultat (#723)",
    isTRUE(resultat()$ok) && identical(args723, list(segment = 3L, annexe = "II")) &&
      grepl("<b>Methode</b> = Risque de prime (section B)<", et, fixed = TRUE) &&
      grepl("<b>Annexe</b> = II<", et, fixed = TRUE) &&
      grepl(paste0("<b>Segment</b> = 3 - ", s2$libelle[3], "<"), et, fixed = TRUE))
  n0 <- n_run637; notifs637 <<- character(0); journal723 <- character(0)
  session$setInputs(annexe = "XIV")
  a("II-3 puis annexe XIV, nouvelle liste non liee : apercu et declaration de perequation sans segment, bloc Etat inchange (lu dans le resultat) (#723)",
    is.null(segment_apercu()) && identical(annexe_apercu(), "II") &&
      identical(output$perequation_requise, FALSE) && is.character(apercu(output)) &&
      identical(etat723(output), et))
  withCallingHandlers(session$setInputs(go = 2), message = function(m) {
    journal723 <<- c(journal723, conditionMessage(m)); invokeRestart("muffleMessage") })
  perime723 <- function(r) identical(r$titre, ea$TITRE_SEGMENT_PERIME) &&
    identical(r$motifs, ea$MOTIF_SEGMENT_PERIME) && identical(r$explication, ea$EXPLICATION_RETRAIT)
  a("II-3 puis annexe XIV, clic sans liaison : refus motive, notification, journal (cle et annexe recues), run_engine() non appele (#723)",
    is.null(resultat()) && perime723(dernier_refus()) && n_run637 == n0 &&
      identical(notifs637, "Calcul non lance : liste des segments en cours de mise a jour, relancer les calculs.") &&
      length(journal723) == 1L && grepl(ea$JOURNAL_SEGMENT_PERIME, journal723, fixed = TRUE) &&
      grepl('segment recu : "II-3" ; annexe du panneau : "XIV"', journal723, fixed = TRUE))
  a("bloc Etat apres refus : \"Calcul refuse\", non \"Aucun calcul lance.\" (#723)",
    grepl("Calcul refuse : aucun resultat n'est produit (voir le bandeau).",
          gsub("&#39;", "'", etat723(output), fixed = TRUE), fixed = TRUE) &&
      !grepl("Aucun calcul lance", etat723(output), fixed = TRUE))
  # Cles irrecevables, methodes lognormale puis Merz-Wuthrich, annexe XIV.
  cles <- list("", "3", "XIV", "XIV-", "XIV-03", "XIV-12", "II-3", NA_character_, NULL, c("XIV-1", "XIV-2"))
  k <- 10
  refusees <- function() vapply(seq_along(cles), function(i) {
    session$setInputs(segment = "XIV-3"); do.call(session$setInputs, list(segment = cles[[i]]))
    dernier_refus(NULL); resultat(res723); k <<- k + 1
    suppressMessages(session$setInputs(go = k))
    is.null(resultat()) && perime723(dernier_refus()) }, NA)
  ln <- refusees()
  a("cle vide, sans annexe, mal formee, hors catalogue, d'une autre annexe, NA, absente ou double : refus, run_engine() non appele, series (#723)",
    length(ln) == 10L && all(ln) && n_run637 == n0)
  session$setInputs(segment = "XIV-3", go = 30)
  et <- etat723(output)
  a("XIV-3, clic : run_engine() appele une fois avec 3L et \"XIV\", bloc Etat du segment 3 de l'annexe XIV (#723)",
    isTRUE(resultat()$ok) && n_run637 == n0 + 1L && identical(args723, list(segment = 3L, annexe = "XIV")) &&
      grepl("<b>Annexe</b> = XIV<", et, fixed = TRUE) &&
      grepl("<b>Segment</b> = 3 - Indemnisation des travailleurs et reass. proportionnelle<", et, fixed = TRUE))
  sans <- resultat(); sans$metadata[c("methode", "annexe", "segment", "libelle_segment")] <- NULL
  resultat(sans); session$flushReact()
  et <- etat723(output)
  a("bloc Etat, champs absents de metadata : tirets (#723)",
    all(vapply(c("Methode", "Annexe", "Segment"), function(x)
      grepl(sprintf("<b>%s</b> = \u2013<", x), et, fixed = TRUE), NA)))
  session$setInputs(methode = "reserve2", reinit = 2)
  do.call(session$setInputs, champs637(triangle())); lier637(session, version_grille())
  n1 <- n_run637; mw <- refusees()
  session$setInputs(segment = "XIV-3", go = 40)
  a("reserve no 2 : memes cles refusees, run_engine() non appele ; XIV-3 : un appel avec 3L et \"XIV\", methode au bloc Etat (#723)",
    length(mw) == 10L && all(mw) && isTRUE(resultat()$ok) && n_run637 == n1 + 1L &&
      identical(args723, list(segment = 3L, annexe = "XIV")) &&
      grepl("<b>Methode</b> = Risque de reserve 2 - Merz-Wuthrich (section D)<", etat723(output), fixed = TRUE))
  # Defaut de calcul intercepte : issue de run_engine() passee a conserver().
  suppressMessages(conserver(list(ok = FALSE, validation = list(erreurs = "motif", erreur_r = list(
    message = "m", appel = "a", origine = "o", pile = "p")))))
  session$flushReact()
  a("bloc Etat apres un defaut de calcul : \"Defaut de calcul\", ni refus ni \"Aucun calcul lance.\" (#723)",
    is.null(resultat()) && identical(dernier_refus()$titre, ea$TITRE_DEFAUT) &&
      grepl("Defaut de calcul : aucun resultat", etat723(output), fixed = TRUE) &&
      !grepl("Calcul refuse|Aucun calcul lance", etat723(output)))
})
assign(".engine_point_decimal", orig637, envir = env637)
rm("showNotification", envir = ea)
liaison_auto <- TRUE
)---"
  # Resultat perime et noms des CSV (issue #725) : toute entree differente de
  # celle du calcul affiche est signalee, en tete des onglets et au bloc Etat,
  # et le signal tombe quand elle revient a sa valeur ; les entrees comparees
  # sont celles que run_engine() recoit (relevees dans son appel). Les lectures
  # sont protegees : sur une application sans signal, chaque assertion rend
  # FALSE sans interrompre le processus.
  .bloc_725 <- r"---(
## Resultat perime et noms des exports (issue #725)
n_sig725 <- function(x) trimws(gsub("<[^>]*>", "", gsub("&#39;", "'", paste(x, collapse = ""), fixed = TRUE)))
html725 <- function(o) tryCatch(n_sig725(as.character(o$html)), error = function(e) "ERREUR")
onglets725 <- function(output) tryCatch(n_sig725(as.character(output$bandeau_perime$html)),
                                        error = function(e) "ERREUR")
etat725 <- function(output) html725(output$etat)
txt725 <- function(lib) paste0("Resultat perime : calcule avec d'autres entrees que celles ",
                               "actuellement saisies (", lib, "). Relancer les calculs.")
# Signal attendu aux deux endroits, ou absent des deux (lib = NULL).
voit725 <- function(output, lib = NULL) {
  o <- onglets725(output); et <- etat725(output)
  if (is.null(lib)) identical(o, "") && grepl("sigma_USP", et, fixed = TRUE) &&
    !grepl("Resultat perime", et, fixed = TRUE)
  else identical(o, txt725(lib)) && grepl(txt725(lib), et, fixed = TRUE)
}
env725 <- environment(run_engine); orig725 <- get(".engine_point_decimal", envir = env725)
appels725 <- list()
assign(".engine_point_decimal", function(envir = parent.frame()) {
  if (identical(sys.call(-1)[[1]], quote(run_engine)))
    appels725[[length(appels725) + 1L]] <<- as.list(sys.call(-1))[-1L]
  orig725(envir)
}, envir = env725)
entrees725 <- function(session) tryCatch(session$env$entrees_calcul(), error = function(e) "ERREUR")
recues725 <- function(session) length(appels725) > 0L &&
  identical(appels725[[length(appels725)]], entrees725(session))
# Perturbations : une par entree, puis retour. Les noms couvrent les arguments
# de run_engine() transmis par l'application.
essai725 <- function(session, output, lib, change, retour) {
  do.call(session$setInputs, change); vu <- voit725(output, lib)
  do.call(session$setInputs, retour); vu && voit725(output)
}
couvertes725 <- character(0); transmises725 <- character(0)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  a("avant tout calcul : ni signal en tete des onglets ni au bloc Etat (#725)",
    identical(onglets725(output), "") && !grepl("Resultat perime", etat725(output), fixed = TRUE))
  session$setInputs(go = 1)
  a("primes : aucun signal juste apres le calcul (#725)", isTRUE(resultat()$ok) && voit725(output))
  a("primes : les entrees gardees avec le resultat sont, nom pour nom et valeur pour valeur, les arguments recus par run_engine() (#725)",
    recues725(session) && !("entrees_calcul" %in% names(resultat())))
  transmises725 <<- union(transmises725, names(entrees725(session)))
  res725 <- resultat()
  x1 <- saisie199$x_1; y2 <- saisie199$y_2
  cas <- list(
    xt = list("x_t", list(x_1 = 999), list(x_1 = x1)),
    yt = list("y_t", list(y_2 = 999), list(y_2 = y2)),
    segment = list("segment", list(segment = "II-4"), list(segment = "II-1")),
    date_reference = list("date de reference", list(date_reference = "2025-06-30"),
                          list(date_reference = DATE_REFERENCE_TESTS)),
    reassurance_np = list("reassurance non proportionnelle", list(reassurance_np = "oui"),
                          list(reassurance_np = NULL)),
    nature_donnees = list("nature des donnees", list(nature_donnees = "nettes"),
                          list(nature_donnees = "brutes")),
    sigma_standard = list("sigma standard manuel", list(sigma_manuel = TRUE, sigma_std = 0.10),
                          list(sigma_manuel = FALSE)),
    T = list("profondeur T", list(profondeur = 7), list(profondeur = 8)),
    B = list("B", list(B = 199), list(B = 99)),
    alpha = list("\u03b1", list(alpha = 0.2), list(alpha = 0.10)),
    seed = list("graine", list(seed = 1), list(seed = 20260831)),
    theta_equiv = list("marge theta", list(theta_equiv = 0.2), list(theta_equiv = 0.10)),
    delta_equiv = list("marge Delta", list(delta_apriori = TRUE, delta_equiv = 8),
                       list(delta_apriori = FALSE)))
  for (n in names(cas)) {
    a(sprintf("primes, entree %s modifiee : signal \"%s\" en tete des onglets et au bloc Etat, leve au retour (#725)",
              n, cas[[n]][[1]]),
      essai725(session, output, cas[[n]][[1]], cas[[n]][[2]], cas[[n]][[3]]))
    couvertes725 <<- union(couvertes725, n)
  }
  session$setInputs(B = 99L)
  a("primes, B recu en entier (99L) : aucun signal (#725)", voit725(output))
  session$setInputs(B = 199, profondeur = 7)
  a("primes, deux entrees modifiees : les deux nommees, resultat garde au bit (#725)",
    voit725(output, "B, profondeur T") && identical(resultat(), res725))
  session$setInputs(B = 99, profondeur = 8)
  # Liste des segments en transition : le signal precedent est garde.
  session$setInputs(B = 199)
  session$setInputs(annexe = "XIV")
  a("annexe XIV, liste des segments non encore reliee : signal precedent garde, sans faux signal de segment (#725)",
    voit725(output, "B"))
  session$setInputs(segment = "XIV-2")
  a("annexe et segment relies : signal \"annexe, segment, B\" (#725)", voit725(output, "annexe, segment, B"))
  couvertes725 <<- union(couvertes725, "annexe")
  session$setInputs(annexe = "II"); session$setInputs(segment = "II-1", B = 99)
  a("retour a l'annexe II et au segment du calcul : signal leve (#725)", voit725(output))
  # Changement de methode : la grille redessinee n'est pas liee.
  liaison_auto <<- FALSE
  session$setInputs(methode = "reserve1")
  a("methode changee, grille non liee : signal precedent garde (#725)", voit725(output))
  lier637(session, version_grille())
  a("methode changee, grille liee : signal \"methode\" seul (#725)", voit725(output, "methode"))
  session$setInputs(methode = "premium"); lier637(session, version_grille())
  a("retour a la methode du calcul : signal leve (#725)", voit725(output))
  couvertes725 <<- union(couvertes725, "methode")
  liaison_auto <<- TRUE
  # Exports : noms lus dans le resultat, contenu inchange, meme signal affiche.
  session$setInputs(segment = "II-4", B = 199)
  h <- format(resultat()$metadata$horodatage, "%Y%m%d_%H%M%S")
  ft <- tryCatch(output$dl_tests, error = function(e) "ERREUR")
  fc <- tryCatch(output$dl_calib, error = function(e) "ERREUR")
  a("CSV des tests et de calibration : methode, segment et horodatage du resultat affiche, non ceux du panneau (#725)",
    identical(basename(ft), sprintf("usp_tests_premium_II-1_%s.csv", h)) &&
      identical(basename(fc), sprintf("usp_calibration_premium_II-1_%s.csv", h)))
  ecrit <- function(d) { f <- tempfile(); utils::write.csv(d, f, row.names = FALSE, fileEncoding = "UTF-8")
                         readBin(f, "raw", file.size(f)) }
  a("CSV des tests et de calibration : contenu inchange, a l'octet (#725)",
    file.exists(ft) && file.exists(fc) &&
      identical(readBin(ft, "raw", file.size(ft)), ecrit(TB())) &&
      identical(readBin(fc, "raw", file.size(fc)), ecrit(resultat()$calibration)))
  fr <- tryCatch(output$dl_rapport, error = function(e) "ERREUR")
  a("rapport fige : nom inchange (methode et horodatage, sans segment) (#725)",
    identical(basename(fr), sprintf("usp_rapport_premium_%s.html", h)))
  session$setInputs(segment = "II-1", B = 99)
  # Refus : resultat retire, entrees oubliees, aucun signal.
  session$setInputs(B = 199, date_reference = "")
  session$setInputs(go = 2)
  a("calcul refuse : aucun resultat, aucun signal, entrees oubliees (#725)",
    is.null(resultat()) && identical(onglets725(output), "") &&
      !grepl("Resultat perime", etat725(output), fixed = TRUE) && is.null(entrees725(session)))
  session$setInputs(date_reference = DATE_REFERENCE_TESTS, go = 3)
  a("calcul suivant abouti : aucun signal (#725)", isTRUE(resultat()$ok) && voit725(output))
})
# Import de series : ni signal d'un instant avant la liaison de la grille ni
# avant l'alignement du champ T ; signal ensuite, leve au retour aux memes
# donnees.
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  session$setInputs(go = 1)
  d <- donnees()
  liaison_auto <<- FALSE
  session$setInputs(fichier_import = fichier(10))
  a("import de 10 annees, grille non liee : signal precedent (aucun) garde (#725)", voit725(output))
  grille(session, 10); lier637(session, version_grille())
  a("import de 10 annees, grille liee, champ T non encore aligne : signal precedent garde (#725)",
    identical(profondeur_import(), 10L) && voit725(output))
  session$setInputs(profondeur = 10)
  a("import de 10 annees, champ T aligne : signal \"x_t, y_t, profondeur T\" (#725)",
    voit725(output, "x_t, y_t, profondeur T"))
  f <- tempfile(fileext = ".csv")
  engine_ecrire_csv(data.frame(t = d$t, xt = d$xt, yt = d$yt), f)
  session$setInputs(fichier_import = data.frame(name = basename(f), size = file.size(f),
                                                type = "text/csv", datapath = f,
                                                stringsAsFactors = FALSE))
  do.call(session$setInputs, saisie199); lier637(session, version_grille())
  session$setInputs(profondeur = 8)
  a("reimport des donnees du calcul : signal leve (#725)", voit725(output))
  liaison_auto <<- TRUE
})
# Reserve no 1 (couverture qualifiante) et segment XIV-1 (perequation).
testServer(app, {
  do.call(session$setInputs, c(modifyList(base, list(methode = "reserve1")), list(reinit = 1)))
  do.call(session$setInputs, saisie199)
  session$setInputs(go = 1)
  a("reserve no 1 : aucun signal juste apres le calcul, arguments de run_engine() gardes (#725)",
    isTRUE(resultat()$ok) && voit725(output) && recues725(session))
  transmises725 <<- union(transmises725, names(entrees725(session)))
  a("reserve no 1, entree cdd_qualifiante : signal \"couverture qualifiante\", leve au retour (#725)",
    essai725(session, output, "couverture qualifiante", list(cdd_qualifiante = "non"),
             list(cdd_qualifiante = NULL)))
  couvertes725 <<- union(couvertes725, "cdd_qualifiante")
  session$setInputs(annexe = "XIV")
  session$setInputs(segment = "XIV-1", activite_perequation = "non", go = 2)
  a("XIV-1 : calcul abouti, aucun signal (#725)", isTRUE(resultat()$ok) && voit725(output))
  a("XIV-1, entree activite_perequation : signal \"perequation\", leve au retour (#725)",
    essai725(session, output, "perequation", list(activite_perequation = "entierement"),
             list(activite_perequation = "non")))
  couvertes725 <<- union(couvertes725, "activite_perequation")
})
# Reserve no 2 : le triangle ; T n'est pas une entree de la methode.
testServer(app, {
  do.call(session$setInputs, modifyList(base, list(methode = "reserve2", reinit = 1)))
  do.call(session$setInputs, champs637(triangle()))
  session$setInputs(go = 1)
  a("reserve no 2 : aucun signal juste apres le calcul, arguments de run_engine() gardes (#725)",
    isTRUE(resultat()$ok) && voit725(output) && recues725(session))
  a("reserve no 2 : ni series, ni T, ni nature, ni marges parmi les entrees (#725)",
    !any(c("xt", "yt", "T", "nature_donnees", "theta_equiv", "delta_equiv") %in% names(entrees725(session))))
  transmises725 <<- union(transmises725, names(entrees725(session)))
  c00 <- triangle()[1, 1]
  a("reserve no 2, une cellule du triangle modifiee : signal \"triangle\", leve au retour (#725)",
    essai725(session, output, "triangle", list(c_0_0 = c00 + 1), list(c_0_0 = c00)))
  couvertes725 <<- union(couvertes725, "triangle")
  session$setInputs(profondeur = 5)
  a("reserve no 2, T modifie : aucun signal (T n'entre pas dans ce calcul) (#725)", voit725(output))
  a("reserve no 2, B modifie : signal \"B\", leve au retour (#725)",
    essai725(session, output, "B", list(B = 199), list(B = 99)))
  h <- format(resultat()$metadata$horodatage, "%Y%m%d_%H%M%S")
  a("reserve no 2 : CSV des tests et de calibration nommes par la methode, le segment et l'horodatage (#725)",
    identical(basename(tryCatch(output$dl_tests, error = function(e) "ERREUR")),
              sprintf("usp_tests_reserve2_II-1_%s.csv", h)) &&
      identical(basename(tryCatch(output$dl_calib, error = function(e) "ERREUR")),
                sprintf("usp_calibration_reserve2_II-1_%s.csv", h)))
})
a("couverture : chaque argument transmis a run_engine() a sa perturbation signalee, et reciproquement ; chacun a un libelle (#725)",
  length(transmises725) > 0L && setequal(transmises725, couvertes725) &&
    isTRUE(tryCatch(all(transmises725 %in% names(LIBELLES_ENTREES)), error = function(e) FALSE)))
assign(".engine_point_decimal", orig725, envir = env725)
)---"
  # Statut d'import et de demarrage (issue #726) : la seule lecture du fichier,
  # sans verdict de validite (les motifs sont ceux de l'apercu), attache a la
  # famille de donnees (series : "premium" et "reserve1" ; triangle :
  # "reserve2"). showNotification() est releve dans l'environnement d'app.R.
  .bloc_726 <- r"---(
## Statut d'import : lecture seule, par famille de donnees (issue #726)
notifs726 <- list()
assign("showNotification", function(ui, ..., type = "default") {
  notifs726[[length(notifs726) + 1L]] <<- list(texte = paste(as.character(ui), collapse = ""), type = type)
  invisible("id")
}, envir = ea)
h726 <- function(o) paste(as.character(o$html), collapse = "")
rouge726 <- function(h) grepl('class="err"', h, fixed = TRUE)
statut726 <- function(output) h726(output$import_statut)
champs726 <- function(session, d) do.call(session$setInputs,
  c(setNames(as.list(d$xt), paste0("x_", seq_len(nrow(d)))),
    setNames(as.list(d$yt), paste0("y_", seq_len(nrow(d))))))
# Aucun bandeau rouge : ni statuts, ni apercu, ni bandeau de refus.
sans_rouge726 <- function(output) {
  ap <- h726(output$validation_live)
  !rouge726(statut726(output)) && !rouge726(h726(output$statut_demarrage)) && nzchar(ap) &&
    !rouge726(ap) && !nzchar(h726(output$bandeau_refus))
}
msg726 <- function(f) sprintf("8 annees importees depuis %s (CSV).", f$name)
testServer(app, {
  do.call(session$setInputs, c(modifyList(base, list(nature_donnees = NULL)), list(reinit = 1)))
  champs726(session, donnees())
  notifs726 <<- list()
  f <- fichier(8); session$setInputs(fichier_import = f); grille(session, 8)
  h <- statut726(output)
  a("import avant la declaration de la nature : statut de lecture seul, en succes, sans verdict (#726)",
    identical(statut_import()$ok, TRUE) && identical(statut_import()$msg, msg726(f)) &&
      grepl(msg726(f), h, fixed = TRUE) && !rouge726(h) && !grepl("controles de validite", h, fixed = TRUE))
  a("import avant la declaration de la nature : notification de renvoi aux controles, sans dire les donnees non valides ; motif dans l'apercu (#726)",
    length(notifs726) == 1L && identical(notifs726[[1]]$type, "warning") &&
      identical(notifs726[[1]]$texte, "Donnees importees : voir les controles de validite au-dessus de la grille.") &&
      rouge726(h726(output$validation_live)))
  session$setInputs(nature_donnees = "brutes")
  a("nature declaree apres l'import : aucun bandeau rouge avant le clic (#726)", sans_rouge726(output))
  session$setInputs(go = 1)
  a("import, declaration puis calcul abouti : aucun bandeau rouge, statut garde (#726)",
    isTRUE(resultat()$ok) && sans_rouge726(output) && identical(statut_import()$msg, msg726(f)))
  session$setInputs(methode = "reserve1")
  a("meme import sous la reserve no 1 (memes series a l'ecran) : statut garde, aucun bandeau rouge (#726)",
    identical(statut_import()$msg, msg726(f)) && grepl(msg726(f), statut726(output), fixed = TRUE) &&
      sans_rouge726(output))
  session$setInputs(go = 2)
  a("reserve no 1, calcul abouti : aucun bandeau rouge (#726)", isTRUE(resultat()$ok) && sans_rouge726(output))
  session$setInputs(methode = "reserve2")
  a("import de series puis reserve no 2 : statut absent (#726)",
    is.null(statut_import()) && !nzchar(statut726(output)))
  session$setInputs(methode = "premium")
  a("retour aux primes : statut des series a nouveau affiche (#726)",
    identical(statut_import()$msg, msg726(f)) && grepl(msg726(f), statut726(output), fixed = TRUE))
})
# Triangle, puis retour aux primes ; refus de lecture sous chaque famille ;
# reinitialisation d'une seule famille.
testServer(app, {
  do.call(session$setInputs, c(modifyList(base, list(methode = "reserve2")), list(reinit = 1)))
  session$setInputs(fichier_import = fichier_tri(tri10))
  m <- statut_import()$msg
  session$setInputs(methode = "premium")
  a("import d'un triangle puis retour aux primes : statut absent (#726)",
    startsWith(m, "Triangle 10 x 10 importe depuis ") && is.null(statut_import()) && !nzchar(statut726(output)))
  session$setInputs(methode = "reserve1")
  a("import d'un triangle, reserve no 1 : statut absent (#726)", !nzchar(statut726(output)))
  vide <- tempfile(fileext = ".csv"); file.create(vide)
  bad <- data.frame(name = "vide.csv", size = 0, type = "text/csv", datapath = vide, stringsAsFactors = FALSE)
  session$setInputs(fichier_import = bad)
  r <- statut_import()
  a("refus de lecture sous la reserve no 1 : statut rouge (#726)",
    identical(r$ok, FALSE) && startsWith(r$msg, "Import du fichier vide.csv (CSV) refuse ;") &&
      rouge726(statut726(output)))
  session$setInputs(methode = "premium")
  a("refus sous la reserve no 1 : affiche aussi sous les primes (memes series) (#726)",
    identical(statut_import(), r) && rouge726(statut726(output)))
  session$setInputs(methode = "reserve2")
  a("refus d'un fichier de series : absent sous la reserve no 2, statut du triangle garde (#726)",
    identical(statut_import()$msg, m) && !rouge726(statut726(output)))
  session$setInputs(fichier_import = bad)
  rt <- statut_import()
  a("refus de lecture sous la reserve no 2 : statut rouge (#726)",
    identical(rt$ok, FALSE) && rouge726(statut726(output)))
  session$setInputs(methode = "premium")
  a("refus sous la reserve no 2 : le statut des primes reste celui des series (#726)",
    identical(statut_import(), r))
  session$setInputs(methode = "reserve2")
  a("retour a la reserve no 2 : refus du triangle conserve (#726)",
    identical(statut_import(), rt) && rouge726(statut726(output)))
  session$setInputs(methode = "premium"); session$setInputs(reinit = 2)
  a("reinitialisation des series : statut des series efface (#726)", is.null(statut_import()))
  session$setInputs(methode = "reserve2")
  a("reinitialisation des series : statut du triangle non efface (#726)", identical(statut_import(), rt))
})
# L'apercu porte les motifs que l'ancien statut recopiait
# (engine_valider_donnees() sur les series importees).
ecrit726 <- function(d) { f <- tempfile(fileext = ".csv"); engine_ecrire_csv(d, f)
  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f,
             stringsAsFactors = FALSE) }
d726 <- data.frame(t = 1:8, xt = 100 + 1:8, yt = 60 + (1:8) %% 3)
cas726 <- list(yneg = transform(d726, yt = replace(yt, 3, -5)),
               xnul = transform(d726, xt = replace(xt, 2, 0)),
               deux = transform(d726, xt = replace(xt, 2, -1), yt = replace(yt, 7, 0)),
               court = d726[1:4, ], nature = d726)
for (nom in names(cas726)) testServer(app, {
  d <- cas726[[nom]]; nature <- if (identical(nom, "nature")) NULL else "brutes"
  do.call(session$setInputs, c(modifyList(base, list(nature_donnees = nature)), list(reinit = 1)))
  session$setInputs(fichier_import = ecrit726(d)); champs726(session, d)
  # Champ T : le navigateur recoit la valeur n.
  session$setInputs(profondeur = nrow(d))
  motifs <- engine_valider_donnees(d$xt, d$yt, theta_equiv = 0.10, methode = "premium",
                                   nature_donnees = nature)$erreurs
  ap <- h726(output$validation_live)
  a(sprintf("apercu apres import (%s) : chaque motif d'engine_valider_donnees() sur les series importees y figure (#726)", nom),
    length(motifs) >= 1L && all(vapply(motifs, function(x)
      grepl(as.character(tags$li(x)), ap, fixed = TRUE), logical(1))) && !rouge726(statut726(output)))
})
# Demarrage sur un fichier de series hors des controles de validite : statut de
# lecture ; apres correction et calcul, aucun bandeau rouge.
tmp <- tempfile("app726_"); dir.create(file.path(tmp, "R"), recursive = TRUE)
invisible(file.copy(c("app.R", "DESCRIPTION"), tmp))
invisible(file.copy(file.path("R", c("engine.R", "charger_moteur.R", "display_helpers.R")), file.path(tmp, "R")))
engine_ecrire_csv(cas726$yneg, file.path(tmp, "usp_donnees_LN.csv"))
ici <- setwd(tmp); ec <- new.env(); app_c <- source("app.R", local = ec)$value; setwd(ici)
ea726 <- ea; ea <- ec
testServer(app_c, {
  do.call(session$setInputs, base)
  champs726(session, donnees())
  a("demarrage, series hors des controles : statut de lecture seul, en succes ; motif dans l'apercu (#726)",
    identical(statut_demarrage()$LN$ok, TRUE) &&
      identical(statut_demarrage()$LN$msg, "Fichier usp_donnees_LN.csv charge au demarrage (8 annees).") &&
      !rouge726(h726(output$statut_demarrage)) && rouge726(h726(output$validation_live)))
  session$setInputs(y_3 = 63)
  session$setInputs(go = 1)
  a("demarrage, donnees corrigees dans la grille puis calcul abouti : aucun bandeau rouge (#726)",
    isTRUE(resultat()$ok) && sans_rouge726(output))
})
ea <- ea726
rm("showNotification", envir = ea)
)---"
  # Refus d'import apres un import accepte (issue #773) : les avertissements de
  # lecture des donnees conservees restent sous le motif ; aide sur la virgule
  # sous le champ sigma standard. depot() : bloc de #483 ; fichier_tri() :
  # bloc de #155.
  .bloc_773 <- r"---(
## Refus d'import : avertissements des donnees conservees ; virgule sous sigma standard (issue #773)
TITRE773 <- "Avertissements sur les donnees conservees :"
html773 <- function(output) as.character(output$import_statut$html)
li773 <- function(x) paste0("<li>", htmltools::htmlEscape(x), "</li>")
# Nombre de motifs de refus a l'ecran.
n773 <- function(h) lengths(regmatches(h, gregexpr("refuse ; donnees courantes conservees", h, fixed = TRUE)))
total773 <- c("annee,xt,yt", paste(c(2015:2022, "Total"), c(100:107, sum(100:107)),
                                   c(60:67, sum(60:67)), sep = ","))
garde773 <- function(output, st, av, d) {
  h <- html773(output)
  identical(st$ok, FALSE) && identical(st$avertissements, av) && n773(h) == 1L &&
    grepl(d$name, h, fixed = TRUE) && grepl(htmltools::htmlEscape(st$msg), h, fixed = TRUE) &&
    grepl(li773(av), h, fixed = TRUE) && !grepl("1E8449", h, fixed = TRUE) &&
    regexpr("Motif :", h, fixed = TRUE) < regexpr(TITRE773, h, fixed = TRUE)
}
sans773 <- function(output, st) identical(st$ok, FALSE) && !length(st$avertissements) &&
  !grepl("Avertissements", html773(output), fixed = TRUE)
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(fichier_import = depot(total773))
  av <- statut_import()$avertissements; d <- donnees()
  r1 <- depot(c("xt,zz", "100,60")); session$setInputs(fichier_import = r1)
  a("series : import sans colonne t avec une ligne de total, puis import refuse : motif du refus, information de lecture des donnees conservees dessous, 9 lignes gardees (#773)",
    length(av) == 1L && grepl("Aucune colonne t", av, fixed = TRUE) && nrow(d) == 9L &&
      identical(donnees(), d) && garde773(output, statut_import(), av, r1))
  r2 <- depot(character(0)); suppressMessages(session$setInputs(fichier_import = r2))
  a("series : second refus (fichier illisible) : un seul motif affiche, le dernier, information toujours la (#773)",
    garde773(output, statut_import(), av, r2) && !grepl(r1$name, html773(output), fixed = TRUE))
  session$setInputs(methode = "reserve2")
  session$setInputs(fichier_import = depot(c("j0,j1,j2", "1,300,960,1560", "1,310,980,", "1,320,,")))
  a("triangle refuse apres un avertissement des series : aucune information des series sous le triangle (#773)",
    sans773(output, statut_import()))
  session$setInputs(methode = "reserve1")
  a("retour aux series : refus et information des series intacts (#773)",
    garde773(output, statut_import(), av, r2))
  session$setInputs(fichier_import = depot(c("xt,yt", paste(100:107, 60:67, sep = ","))))
  ok <- identical(statut_import()$ok, TRUE) && !length(statut_import()$avertissements)
  session$setInputs(fichier_import = r1)
  a("series : import accepte sans avertissement, puis refus : l'ancienne information n'est plus affichee (#773)",
    ok && sans773(output, statut_import()))
  session$setInputs(fichier_import = depot(total773))
  session$setInputs(reinit = 2)
  efface <- is.null(statut_import())
  session$setInputs(fichier_import = r1)
  a("series : reinitialisation puis refus : information effacee (#773)",
    efface && sans773(output, statut_import()))
})
tri773 <- ea$triangle_defaut(8); tri773[row(tri773) + col(tri773) - 2L > 7L] <- 1000
testServer(app, {
  do.call(session$setInputs, c(base, list(reinit = 1)))
  session$setInputs(methode = "reserve2", reinit = 2)
  session$setInputs(fichier_import = fichier_tri(tri773))
  av <- statut_import()$avertissements; t0 <- triangle()
  r1 <- depot(c("j0,j1,j2", "1,300,960,1560", "1,310,980,", "1,320,,"))
  session$setInputs(fichier_import = r1)
  g1 <- garde773(output, statut_import(), av, r1)
  r2 <- fichier_tri(ea$triangle_defaut(41)); session$setInputs(fichier_import = r2)
  a("triangle : cellules sous la diagonale, puis deux refus (recevabilite, dimension) : un seul motif, avertissement garde, triangle garde (#773)",
    length(av) == 1L && grepl("sous la diagonale", av, fixed = TRUE) && g1 &&
      garde773(output, statut_import(), av, r2) && identical(triangle(), t0))
  session$setInputs(reinit = 3)
  session$setInputs(fichier_import = r1)
  a("triangle : reinitialisation puis refus : avertissement efface (#773)",
    sans773(output, statut_import()))
})
# Demarrage : l'information du fichier lu reste dans le statut de demarrage, et
# le refus ne la repete pas.
tmp <- tempfile("app773_"); dir.create(file.path(tmp, "R"), recursive = TRUE)
invisible(file.copy(c("app.R", "DESCRIPTION"), tmp))
invisible(file.copy(file.path("R", c("engine.R", "charger_moteur.R", "display_helpers.R")), file.path(tmp, "R")))
writeLines(total773, file.path(tmp, "usp_donnees_LN.csv"))
ici <- setwd(tmp); ed <- new.env(); app_d <- source("app.R", local = ed)$value; setwd(ici)
ea773 <- ea; ea <- ed
testServer(app_d, {
  do.call(session$setInputs, base)
  session$setInputs(fichier_import = depot(c("xt,zz", "100,60")))
  av <- statut_demarrage()$LN$avertissements
  a("demarrage a information de lecture, puis import refuse : information une seule fois, au statut de demarrage (#773)",
    length(av) == 1L && grepl(li773(av), as.character(output$statut_demarrage$html), fixed = TRUE) &&
      sans773(output, statut_import()))
})
ea <- ea773
ui773 <- paste(as.character(ea$ui), collapse = "")
bloc773 <- substring(ui773, regexpr('id="sigma_std"', ui773, fixed = TRUE),
                     regexpr('id="profondeur"', ui773, fixed = TRUE))
a("aide sur la virgule affichee sous le champ sigma standard, meme texte que sous les grilles (#773)",
  grepl("Dans un champ de nombre, un navigateur en anglais ne lit pas la virgule decimale (&laquo; 110,5 &raquo; devient 1105) : taper un point.",
        bloc773, fixed = TRUE) && grepl(ea$AIDE_VIRGULE, bloc773, fixed = TRUE))
)---"
  .script <- tempfile(fileext = ".R")
  writeLines(c(
    'suppressMessages(library(shiny))',
    sprintf('DATE_REFERENCE_TESTS <- %s', deparse(DATE_REFERENCE_TESTS)),
    'ea <- new.env(); app <- source("app.R", local = ea)$value',
    '# Navigateur simule (issue #637) : apres chaque setInputs() qui ne fixe pas',
    '# lui-meme le champ cache de version, la grille courante est tenue pour',
    '# liee (champ de version mis a version_grille(), puis un cycle), comme le',
    '# supposaient les blocs anterieurs a #637, ou la grille etait relue',
    '# aussitot. Les blocs de #637 posent liaison_auto <- FALSE pour exercer la',
    '# fenetre ou la grille n\'est pas encore liee.',
    'liaison_auto <- TRUE',
    'shiny:::MockShinySession$set("public", "setInputs_brut",',
    '                             shiny:::MockShinySession$public_methods$setInputs, overwrite = TRUE)',
    'shiny:::MockShinySession$set("public", "setInputs", overwrite = TRUE, function(...) {',
    '  noms <- names(rlang::dots_list(..., .homonyms = "error"))',
    '  self$setInputs_brut(...)',
    '  champ <- get("ea", envir = globalenv())$CHAMP_VERSION_GRILLE',
    '  if (isTRUE(get("liaison_auto", envir = globalenv())) && is.character(champ) && !(champ %in% noms) &&',
    '      is.function(self$env$version_grille)) {',
    '    v <- shiny::isolate(self$env$version_grille())',
    '    if (!identical(shiny::isolate(self$input[[champ]]), v)) do.call(self$setInputs_brut, setNames(list(v), champ))',
    '  }',
    '  invisible()',
    '})',
    'a <- function(nom, ok) cat(sprintf("ASSERT\\t%s\\t%s\\n", nom, isTRUE(ok)))',
    'xt <- c(98.10, 101.30, 104.20, 102.25, 109.34, 114.64, 118.41, 121.28, 132.40, 131.22)',
    'yt <- c(71.05,  66.40,  68.97,  76.76,  83.49,  95.38,  88.96,  70.22,  78.89, 117.37)',
    '# Fichier CSV de n annees, au format de l\'import (colonnes t, xt, yt).',
    'fichier <- function(n) {',
    '  f <- tempfile(fileext = ".csv")',
    '  utils::write.csv(data.frame(t = seq_len(n), xt = round(100 * 1.03^seq_len(n), 2),',
    '                              yt = round(70 * 1.03^seq_len(n) + 5 * (-1)^seq_len(n), 2)),',
    '                   f, row.names = FALSE)',
    '  data.frame(name = basename(f), size = file.size(f), type = "text/csv", datapath = f,',
    '             stringsAsFactors = FALSE)',
    '}',
    '# Le navigateur rend la grille de n lignes apres l\'import : ses champs',
    '# x_i, y_i sont relus, sans evenement du champ T.',
    'grille <- function(session, n) { d <- read.csv(fichier(n)$datapath)',
    '  do.call(session$setInputs, c(setNames(as.list(d$xt), paste0("x_", seq_len(n))),',
    '                               setNames(as.list(d$yt), paste0("y_", seq_len(n))))) }',
    '# Rendu de l\'apercu ; condition si le rendu est annule (req(cancelOutput)).',
    'apercu <- function(output) tryCatch(as.character(output$validation_live$html),',
    '                                    error = function(e) e)',
    'garde <- function(avant, apres) inherits(apres, "shiny.output.cancel") || identical(apres, avant)',
    'base <- list(annexe = "II", segment = "II-1", sigma_manuel = FALSE, B = 99, alpha = 0.10,',
    '             seed = 20260831, delta_apriori = FALSE, theta_equiv = 0.10,',
    '             methode = "premium", nature_donnees = "brutes", profondeur = 8,',
    '             date_reference = DATE_REFERENCE_TESTS)',
    .bloc_155, .bloc_212, .bloc_199, .bloc_240, .bloc_498, .bloc_236, .bloc_412, .bloc_483, .bloc_499, .bloc_497, .bloc_518, .bloc_556, .bloc_569, .bloc_567, .bloc_636, .bloc_634, .bloc_637, .bloc_725, .bloc_726, .bloc_773), .script)
  # Processus fils lance depuis la racine du depot : app.R y source
  # R/engine.R par chemin relatif. --vanilla ignore .Renviron et .Rprofile :
  # les bibliotheques de ce processus (.libPaths()) lui sont transmises par
  # R_LIBS, sans quoi un shiny installe dans une bibliotheque declaree par
  # .Renviron n'y est pas trouve (poste du mainteneur, R 4.3.3, PR #208).
  .ici <- setwd(.racine)
  .r_libs <- Sys.getenv("R_LIBS", unset = NA)
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
  .sortie <- tryCatch(suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                               c("--vanilla", shQuote(.script)),
                                               stdout = TRUE, stderr = TRUE)),
                      finally = {
                        if (is.na(.r_libs)) Sys.unsetenv("R_LIBS") else Sys.setenv(R_LIBS = .r_libs)
                        setwd(.ici)
                      })
  .lignes <- grep("^ASSERT\t", .sortie, value = TRUE)
  verifier("processus Shiny (partie 2 sur 2) : 281 assertions rendues", length(.lignes) == 281L)
  if (length(.lignes) != 281L) cat(utils::tail(.sortie, 10), sep = "\n")
  for (.l in strsplit(.lignes, "\t", fixed = TRUE))
    verifier(paste("Application :", .l[2]), identical(.l[3], "TRUE"))
  # Scenarios du processus fils que leur libelle seul dit sautes : sa sortie
  # est capturee, le saut est ecrit ici (#706).
  if (!requireNamespace("zip", quietly = TRUE) && !nzchar(Sys.which("zip")))
    cat("  [saute] imports xlsx de l'application (#483, #522) : ni paquet zip ni commande zip\n")
  if (!requireNamespace("plotly", quietly = TRUE))
    cat("  [saute] plotly absent : legende plotly du graphique des facteurs (#567) non exercee\n")
} else {
  cat("  [saute] shiny absent : scenarios de la partie 2 (dimension du triangle, imports, grilles) non exerces\n")
}

fin_fichier()

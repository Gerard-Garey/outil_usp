###############################################################################
#  tests/tableau_levee_mw04.R  --  TABLEAU AVANT / APRES DE LA LEVEE DU
#  MOTIF MW-04 ("Triangle non carre") SUR LES TRAPEZES I > J
#  (issue #567, branche S6, etape 6, commit moteur: C3)
#
#  OUTIL HORS CI : ce script n'est ni une batterie de tests ni un generateur
#  de references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom
#  sans prefixe test_), ni par test_reproductibilite.R. R base + stats ;
#  tools::md5sum() pour les empreintes. Il ne modifie ni R/, ni app.R, ni
#  tests/reference/. Fichier source ASCII : les libelles non ASCII sont
#  ecrits en echappements \u ; sortie en UTF-8, y compris sous LC_ALL=C.
#
#  Objet (consigne d'architect, docs/revues/20261120-s6-trapeze/
#  architect-6-forme-etape6-fable.md, par. 1.5) : resultat de run_engine()
#  avant et apres la levee de MW-04 (decision D2 (a') du mainteneur, ADR
#  0005 annote le 21/11/2026), sur les trapezes 8 x 5, 8 x 6 et 8 x 7 formes
#  des colonnes 0..J de tests/donnees/triangle_mw.csv (cas reserve2), plus le
#  cas reserve2 lui-meme (carre 8 x 8), dont l'objet doit etre identical()
#  avant et apres. Le 8 x 6 est le cas reserve2_trapeze de
#  tests/outils_tests.R (decision Q-F1 (a)) : la valeur de sa reference,
#  produite par la CI (mode creation), fait foi pour ce triangle.
#
#  Moteurs et fichiers figes (issue #710), en constantes qu'aucune option ne
#  remplace ; chacun est extrait par "git show" vers un repertoire temporaire
#  et controle par son md5, sans quoi le script s'arrete :
#    "avant" : R/engine.R de ac363b1 (tete de la branche S6 avant C3) ;
#    "apres" : R/engine.R de f9eaff76 (commit C3, qui a verse ce script et son
#              tableau ; son premier parent est ac363b1, controle) ;
#    a f9eaff76 aussi : R/charger_moteur.R, tests/donnees/triangle_mw.csv et le
#    tableau verse docs/tableaux/20261121-issue567-levee-mw04.md.
#  Les md5 des deux moteurs sont ceux que cite le tableau verse. Chaque moteur
#  est charge par charger_moteur(fichier, dans) (ADR 0016) dans un
#  environnement propre ; engine_table_tests() est celle du moteur "apres".
#  La date de reference des appels est figee ici.
#  Restent lus dans l'arbre de travail, et pourquoi : tests/outils_tests.R
#  (md5 imprime), pour les seuls garde_ecrasement(), commit_depot() et RACINE ;
#  aucune valeur calculee n'en vient, et le moteur de l'arbre qu'il charge
#  n'est pas employe.
#
#  Pourquoi "apres" n'est plus l'arbre de travail : des moteurs posterieurs ne
#  redonnent pas le tableau (releve du 28/12/2026, moteur de 7eb3096) :
#    414e723c (#612, colonne J-1 d'un trapeze simulee avec l'estimateur
#      direct) change l'intervalle bootstrap de sigma sur les trois trapezes
#      et des p-values des lignes 1 et 5 ; sigma_USP et verdicts inchanges ;
#    fa83766e (#634) ajoute metadata$activite_perequation et c5f3d1d2 (#660)
#      change le detail des lignes 22 a 25 : le carre reserve2 n'est plus
#      identical() a l'avant.
#
#  Appels : run_engine(methode = "reserve2", triangle, segment = 1,
#  annexe = "II", date_reference = "2026-12-31"), autres arguments par defaut
#  (B = 999, graine 20260831, alpha = 0,10), ceux du cas reserve2 de
#  tests/outils_tests.R a f9eaff76. Objets compares apres retrait de
#  horodatage, duree_sec et version_R.
#
#  Contenu : avant, ok et motifs (MW-04 seul attendu) ; apres, sigma_USP,
#  sigma estime, R, racine(MSEP), c, T, sigma2_(J-1) de la regle de minimum et
#  estimateur direct (I - J degres de liberte), intervalle bootstrap de
#  sigma, verdict et p-value retenue des lignes de engine_table_tests() (et,
#  pour lecture, celles du carre reserve2), avertissements de la validation ;
#  puis les controles du rejeu et les cas negatifs.
#
#  Controles (le script echoue sinon) :
#    avant : ok = FALSE et un seul motif, prefixe "Triangle non carre (", sur
#      chacun des trois trapezes ;
#    apres : ok = TRUE, sigma_USP rendu et avertissement de geometrie present
#      une fois sur chacun des trois trapezes ;
#    carre reserve2 : sigma_USP rendu et objets identical() avant / apres ;
#    memes lignes de tests, dans le meme ordre, sur les trapezes et le carre ;
#    tableau verse retrouve : chaque ligne du tableau calcule est egale, texte
#      pour texte, a celle du tableau verse, hors une liste fermee de lignes
#      d'execution (Date, Commande, Script, Moteur apres, Commit de l'arbre,
#      R plateforme, duree), presentes une fois chacune ;
#    le tableau verse cite les md5 des deux moteurs figes ;
#    le tableau verse de l'arbre de travail a le md5 de celui de f9eaff76.
#  Gardes : aucun jugement ne reussit sur un resultat NULL, une liste vide ou
#  une table vide ; chaque cas negatif, execute par les memes fonctions de
#  jugement que les controles reels, exige que l'entree intacte passe et que
#  l'entree alteree soit refusee.
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_levee_mw04.R [--sortie CHEMIN [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans CHEMIN, apres
#  garde_ecrasement() de tests/outils_tests.R, et seulement si tous les
#  controles passent. Le tableau verse n'est jamais ecrase, --remplacer
#  compris : une relance s'ecrit dans un autre fichier. Derniere ligne :
#  CONTROLES OK ou CONTROLES ECHEC ; code de sortie 0 ou 1. L'historique git
#  doit contenir les deux commits (un clone trop superficiel est refuse).
###############################################################################

t_debut <- Sys.time()

# --- Locale : sortie UTF-8 sous LC_ALL=C (#113) -------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8"))
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break

# --- Constantes figees ---------------------------------------------------------
SHA_AVANT <- "ac363b12efae038055af757c721778dba1c0c66e"
SHA_APRES <- "f9eaff76d07acf7a9ee83161bd57aa122e294257"
MD5_AVANT    <- "0c7bfe25c15ca2f177d70cac5a0f43fd"   # cite par le tableau verse
MD5_APRES    <- "f32e6514ff1cd5431a172bb6ae123c6c"   # cite par le tableau verse
MD5_CHARGEUR <- "5ed6226c768d5ad781ea03a7306ccc11"
MD5_TRIANGLE <- "3e9a584da42443f3816fb63deeffa95b"
MD5_VERSE    <- "23ecaa03e554afbd50b039f5ad1235d9"
CHEMIN_VERSE <- "docs/tableaux/20261121-issue567-levee-mw04.md"
DATE_REFERENCE <- "2026-12-31"
# Lignes d'execution ecartees de la comparaison au tableau verse (liste fermee,
# prefixes), et nombre de lignes du tableau verse une fois ces lignes retirees.
ECARTEES <- c("| Date |", "| Commande |", "| Script |", "| Moteur apr\u00e8s |",
              "| Commit de l'arbre |", "| R, plateforme |", "- dur\u00e9e :")
N_COMPAREES <- 93L

# --- Options -------------------------------------------------------------------
ARGS <- commandArgs(trailingOnly = TRUE)
lv_refuser <- function(...) { message("REFUS : ", ...); quit(status = 1L) }
local({
  i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (identical(a, "--sortie")) {
      if (sum(ARGS == a) > 1L) lv_refuser("option ", a, " donnee plusieurs fois")
      if (i == length(ARGS) || startsWith(ARGS[i + 1L], "--")) lv_refuser("option ", a, " sans valeur")
      i <- i + 2L
    } else if (a == "--remplacer") i <- i + 1L
    else lv_refuser("option inconnue : ", a)
  }
})
OPT_SORTIE <- if ("--sortie" %in% ARGS) ARGS[match("--sortie", ARGS) + 1L] else NA_character_
OPT_REMPL  <- "--remplacer" %in% ARGS
if (OPT_REMPL && is.na(OPT_SORTIE)) lv_refuser("--remplacer : reserve a --sortie")

# --- Outils communs ------------------------------------------------------------
OT <- new.env(parent = globalenv())
sys.source(if (file.exists("tests/outils_tests.R")) "tests/outils_tests.R" else "outils_tests.R",
           envir = OT)
RACINE <- OT$RACINE
md5 <- function(f) unname(tools::md5sum(f))
md5_conforme <- function(f, attendu)
  length(f) == 1L && file.exists(f) && identical(md5(f), attendu)

# Destination interdite : le tableau verse (chemin resolu, liens compris) ou
# tout fichier existant de meme contenu (lien physique, copie).
est_tableau_verse <- function(chemin, verse = file.path(RACINE, CHEMIN_VERSE)) {
  norm <- function(x) {
    p <- if (file.exists(x)) normalizePath(x, winslash = "/") else
      paste0(suppressWarnings(normalizePath(dirname(x), winslash = "/", mustWork = FALSE)),
             "/", basename(x))
    if (.Platform$OS.type == "windows") tolower(p) else p
  }
  identical(norm(chemin), norm(verse)) || md5_conforme(chemin, MD5_VERSE)
}
if (!is.na(OPT_SORTIE)) {
  dir_s <- dirname(OPT_SORTIE)
  if (!dir.exists(dir_s)) lv_refuser("dossier de --sortie introuvable : ", dir_s)
  if (est_tableau_verse(OPT_SORTIE))
    lv_refuser("--sortie designe le tableau verse (ou un fichier de meme contenu), jamais ecrase : ",
               "ecrire la relance dans un autre fichier")
  invisible(OT$garde_ecrasement(OPT_SORTIE, OPT_REMPL, RACINE))
}

# --- Fichiers figes : git show <SHA>:<chemin> ----------------------------------
lv_git <- function(...) {
  s <- tryCatch(suppressWarnings(system2("git", c("-C", shQuote(RACINE), ...), stdout = TRUE,
                                         stderr = FALSE)), error = function(e) character(0))
  if (!is.null(attr(s, "status"))) character(0) else s
}
juger_premier_parent <- function(commit, attendu) {
  p <- lv_git("rev-parse", shQuote(paste0(commit, "^1")))
  if (length(p) != 1L || length(attendu) != 1L) return("premier parent illisible ou attendu vide")
  if (!identical(p, attendu)) "premier parent different de celui attendu" else character(0)
}
DOSSIER_TMP <- tempfile("levee_mw04_")
dir.create(DOSSIER_TMP)
extraire <- function(sha, chemin, md5_attendu, nom) {
  f <- file.path(DOSSIER_TMP, nom)
  code <- suppressWarnings(system2("git", c("-C", shQuote(RACINE), "show",
                                            shQuote(paste0(sha, ":", chemin))),
                                   stdout = f, stderr = FALSE))
  if (!identical(as.integer(code), 0L))
    lv_refuser("git show ", sha, ":", chemin, " a echoue (clone superficiel ? git fetch --unshallow)")
  if (!md5_conforme(f, md5_attendu))
    lv_refuser("md5 de ", sha, ":", chemin, " : ", md5(f), " au lieu de ", md5_attendu)
  f
}
F_AVANT    <- extraire(SHA_AVANT, "R/engine.R", MD5_AVANT, "engine_avant.R")
F_APRES    <- extraire(SHA_APRES, "R/engine.R", MD5_APRES, "engine_apres.R")
F_CHARGEUR <- extraire(SHA_APRES, "R/charger_moteur.R", MD5_CHARGEUR, "charger_moteur.R")
F_TRIANGLE <- extraire(SHA_APRES, "tests/donnees/triangle_mw.csv", MD5_TRIANGLE, "triangle_mw.csv")
F_VERSE    <- extraire(SHA_APRES, CHEMIN_VERSE, MD5_VERSE, "tableau_verse.md")
E_PARENT <- juger_premier_parent(SHA_APRES, SHA_AVANT)
if (length(E_PARENT))
  lv_refuser(E_PARENT, " : le premier parent de ", SHA_APRES, " doit etre ", SHA_AVANT)

source(F_CHARGEUR, local = TRUE)
charger <- function(f) { e <- new.env(parent = globalenv()); charger_moteur(f, dans = e); e }
AVANT <- charger(F_AVANT)
APRES <- charger(F_APRES)

# --- Donnees et appels -----------------------------------------------------------
TRI <- local({
  df <- utils::read.csv(F_TRIANGLE)
  m <- as.matrix(df[, setdiff(names(df), "i")])
  storage.mode(m) <- "double"
  unname(m)
})
if (!identical(dim(TRI), c(8L, 8L))) lv_refuser("triangle fige : dimensions inattendues")
NOMS_JEUX <- c("8 x 5", "8 x 6", "8 x 7")
JEUX <- stats::setNames(list(TRI[, 1:5], TRI[, 1:6], TRI[, 1:7]), NOMS_JEUX)
lv_nettoyer <- function(res) {
  res$metadata[c("horodatage", "duree_sec", "version_R")] <- NULL
  res
}
lv_appel <- function(moteur, tri)
  lv_nettoyer(moteur$run_engine(methode = "reserve2", triangle = tri, segment = 1, annexe = "II",
                                date_reference = DATE_REFERENCE))
RES_AVANT <- lapply(JEUX, function(t) lv_appel(AVANT, t))
RES_APRES <- lapply(JEUX, function(t) lv_appel(APRES, t))
CARRE_AVANT <- lv_appel(AVANT, TRI)
CARRE_APRES <- lv_appel(APRES, TRI)

# --- Mise en forme ---------------------------------------------------------------
lv_num <- function(x, d = 10) if (is.null(x) || !length(x) || is.na(x)) "NA" else
  trimws(formatC(x, digits = d, format = "g", decimal.mark = ","))
lv_p <- function(x) if (is.na(x)) "\u2014" else trimws(formatC(x, digits = 4, format = "g", decimal.mark = ","))
# Ligne de tableau markdown : arguments mis bout a bout (vecteurs compris).
ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
lv_court <- function(s, n = 90) if (nchar(s) > n) paste0(substr(s, 1, n), "\u2026") else s
PREFIXE_MW04 <- "Triangle non carre ("
DEBUT_T1 <- "Triangle a "

# --- Jugements (vecteur des motifs d'echec, vide si l'attendu est tenu) --------
non_vide <- function(r) !is.null(r) && length(r) > 0L && length(unlist(r, use.names = FALSE)) > 0L
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
juger_avant <- function(r) {
  if (!non_vide(r)) return("resultat NULL ou vide")
  m <- r$validation$erreurs
  c(if (!isFALSE(r$ok)) "pas de refus (ok different de FALSE)",
    if (length(m) != 1L) "nombre de motifs different de 1"
    else if (!startsWith(m, PREFIXE_MW04)) "motif different de MW-04")
}
juger_apres <- function(r) {
  if (!non_vide(r)) return("resultat NULL ou vide")
  c(if (!rendu(r)) "pas de sigma_USP rendu",
    if (sum(startsWith(as.character(r$validation$avertissements), DEBUT_T1)) != 1L)
      "avertissement de geometrie absent ou repete")
}
# Les trois trapezes, et eux seuls.
juger_jeux <- function(liste, juge) {
  if (!identical(names(liste), NOMS_JEUX)) return("les trois trapezes ne sont pas tous la")
  unlist(lapply(NOMS_JEUX, function(g) paste(g, juge(liste[[g]]), sep = " : ", recycle0 = TRUE)))
}
juger_carre <- function(a, b) {
  if (!non_vide(a) || !non_vide(b)) return("resultat NULL ou vide")
  c(if (!rendu(a) || !rendu(b)) "pas de sigma_USP rendu",
    if (!identical(a, b)) "objets avant / apres differents")
}
ident <- function(t) paste(substr(t$famille, 1, 2), t$test)
juger_memes <- function(tables, carre) {
  if (length(tables) != length(NOMS_JEUX) || !length(ident(carre))) return("table vide ou absente")
  if (!all(vapply(tables, function(t) identical(ident(t), ident(carre)), logical(1))))
    return("lignes de tests differentes")
  character(0)
}
juger_tableau <- function(calcule, verse) {
  if (!length(calcule) || !length(verse)) return("tableau vide")
  calcule <- enc2utf8(calcule)
  verse <- enc2utf8(verse)
  une_fois <- function(l) all(vapply(ECARTEES, function(p) sum(startsWith(l, p)) == 1L, logical(1)))
  if (!une_fois(calcule) || !une_fois(verse)) return("ligne d'execution absente ou repetee")
  retirer <- function(l) l[!Reduce(`|`, lapply(ECARTEES, function(p) startsWith(l, p)))]
  a <- retirer(calcule)
  b <- retirer(verse)
  if (length(b) != N_COMPAREES) return("tableau verse : nombre de lignes comparees inattendu")
  if (length(a) != length(b)) return(sprintf("nombre de lignes : %d au lieu de %d", length(a), length(b)))
  k <- which(a != b)
  if (length(k)) sprintf("ligne differente : << %s >> au lieu de << %s >>", a[k], b[k]) else character(0)
}
juger_md5_cites <- function(lignes, md5s) {
  if (!length(lignes) || length(md5s) != 2L) return("comparaison vide")
  cites <- vapply(md5s, function(m) nzchar(m) && any(grepl(m, lignes, fixed = TRUE)), logical(1))
  if (all(cites)) character(0) else "md5 d'un moteur fige absent du tableau verse"
}
juger_verse_intact <- function(f) if (md5_conforme(f, MD5_VERSE)) character(0) else
  "tableau verse absent ou modifie dans l'arbre de travail"
# Ecriture : rien sans succes de tous les controles.
ecrire_si <- function(ok, lignes, chemin) {
  if (!isTRUE(ok) || !length(lignes)) return(invisible(FALSE))
  con <- file(chemin, open = "wb")
  on.exit(close(con))
  writeLines(enc2utf8(lignes), con, useBytes = TRUE, sep = "\n")
  invisible(TRUE)
}

# --- Tableau ------------------------------------------------------------------
# Corps du tableau, a la forme du tableau verse. Les arguments sont les
# resultats juges : un cas negatif le reconstruit sur un resultat altere.
tenus <- function(liste, juge) vapply(liste, function(r) !length(juge(r)), logical(1))
construire_corps <- function(res_avant, res_apres, carre_avant, carre_apres) {
  blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
  out <- c(
    "# Tableau avant / apr\u00e8s \u2014 lev\u00e9e du motif MW-04 sur les trap\u00e8zes I > J (issue #567, \u00e9tape 6 de S6, commit `moteur:` C3)",
    "",
    ligne_md("Grandeur", "Valeur"), ligne_md("---", "---"),
    ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
    ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 Rscript tests/tableau_levee_mw04.R%s` (racine du d\u00e9p\u00f4t)",
                                 paste0(if (length(ARGS)) " " else "", paste(ARGS, collapse = " ")))),
    ligne_md("Script", sprintf("`tests/tableau_levee_mw04.R`, md5 `%s`",
                               md5(file.path(RACINE, "tests", "tableau_levee_mw04.R")))),
    ligne_md("Moteur avant", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", SHA_AVANT, md5(F_AVANT))),
    ligne_md("Moteur apr\u00e8s", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", SHA_APRES, md5(F_APRES))),
    ligne_md("Commit de l'arbre", sprintf("`%s`", OT$commit_depot("tests/tableau_levee_mw04.R", RACINE))),
    ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string, utils::sessionInfo()$running,
                                      if (is.na(blas) || !nzchar(blas)) "non d\u00e9termin\u00e9" else blas)),
    ligne_md("Appels", sprintf(paste("`run_engine(methode = \"reserve2\", triangle, segment = 1, annexe = \"II\",",
                                     "date_reference = \"%s\")`, B = 999, graine 20260831, alpha = 0,10 (d\u00e9fauts,",
                                     "ceux du cas `reserve2`) ; triangles : colonnes 0..J de",
                                     "`tests/donnees/triangle_mw.csv` (8 x 6 = cas `reserve2_trapeze`)"),
                               DATE_REFERENCE)),
    "",
    "## 1. Avant la lev\u00e9e : refus",
    "",
    ligne_md("Trap\u00e8ze", "ok", "Motifs", "Motif"), ligne_md("---", "---", "---", "---"))
  for (g in names(JEUX)) {
    r <- res_avant[[g]]
    out <- c(out, ligne_md(g, r$ok, length(r$validation$erreurs),
                           paste(vapply(r$validation$erreurs, lv_court, ""), collapse = " / ")))
  }
  out <- c(out, "",
    "## 2. Apr\u00e8s la lev\u00e9e : param\u00e8tre (visa du mainteneur)", "",
    ligne_md("Grandeur", names(JEUX)), ligne_md("---", rep("---", length(JEUX))))
  gr <- function(lib, f) ligne_md(lib, vapply(res_apres, f, ""))
  aj <- function(r) r$ajustement
  out <- c(out,
    gr("ok", function(r) as.character(r$ok)),
    gr("\u03c3_USP", function(r) lv_num(r$parametre_final$sigma_usp)),
    gr("\u03c3 estim\u00e9 (\u221aMSEP / R)", function(r) lv_num(r$parametre_final$sigma_estime)),
    gr("R (r\u00e9serve chain-ladder)", function(r) lv_num(aj(r)$reserve)),
    gr("\u221aMSEP", function(r) lv_num(sqrt(r$msep$msep))),
    gr("c (cr\u00e9dibilit\u00e9)", function(r) lv_num(r$parametre_final$credibilite)),
    gr("T = I + 1 (dur\u00e9e, G(3)(c))", function(r) as.character(r$metadata$T)),
    gr("I, J", function(r) sprintf("%d, %d", r$metadata$I, r$metadata$J)),
    gr("\u03c3\u00b2_{J\u22121} de la r\u00e8gle de minimum (MSEP, simulation)",
       function(r) lv_num(aj(r)$sigma2[aj(r)$J])),
    gr("\u03c3\u00b2_{J\u22121} estimateur direct (r\u00e9sidus) ; degr\u00e9s de libert\u00e9",
       function(r) sprintf("%s ; %d", lv_num(aj(r)[["sigma2_Jm1_direct"]]), aj(r)$I - aj(r)$J)),
    gr("Intervalle bootstrap de \u03c3 (2,5 % ; 97,5 %)",
       function(r) sprintf("%s ; %s", lv_num(r$ic_bootstrap[["2.5%"]], 6), lv_num(r$ic_bootstrap[["97.5%"]], 6))),
    gr("Verdicts", function(r) {
      v <- table(factor(APRES$engine_table_tests(r)$verdict, levels = c("ALERTE", "ECHEC", "INFO", "OK")))
      paste(sprintf("%d %s", as.integer(v), names(v)), collapse = ", ")
    }))
  # Lignes de tests : verdict (p retenue), trapezes puis carre reserve2 (inchange)
  tb <- lapply(res_apres, APRES$engine_table_tests)
  tbc <- APRES$engine_table_tests(carre_apres)
  memes <- !length(juger_memes(tb, tbc))
  out <- c(out, "",
    "## 3. Lignes de tests apr\u00e8s la lev\u00e9e : verdict (p-value retenue)", "",
    sprintf("M\u00eames lignes, dans le m\u00eame ordre, pour les trois trap\u00e8zes et le carr\u00e9 `reserve2` : %s.",
            if (memes) "oui" else "NON"), "",
    ligne_md("#", "Famille", "Test", names(JEUX), "reserve2 8 x 8 (inchang\u00e9, pour lecture)"),
    ligne_md("---", "---", "---", rep("---", length(JEUX)), "---"))
  cel <- function(t, k) sprintf("%s (%s)", t$verdict[k], lv_p(t$p_retenue[k]))
  for (k in seq_len(nrow(tbc)))
    out <- c(out, ligne_md(k, substr(tbc$famille[k], 1, 2), tbc$test[k],
                           vapply(tb, function(t) if (k <= nrow(t)) cel(t, k) else "\u2014", ""), cel(tbc, k)))
  out <- c(out, "", "## 4. Avertissements de la validation apr\u00e8s la lev\u00e9e", "")
  for (g in names(JEUX)) {
    out <- c(out, sprintf("**%s** :", g), "")
    out <- c(out, paste0("- ", res_apres[[g]]$validation$avertissements), "")
  }
  out <- c(out, "## 5. Carr\u00e9 `reserve2` (8 x 8)", "",
    sprintf("Objet de `run_engine()` avant / apr\u00e8s : %s ; \u03c3_USP = %s.",
            if (identical(carre_avant, carre_apres)) "`identical()`, identique au bit" else "DIFF\u00c9RENT",
            lv_num(carre_apres$parametre_final$sigma_usp)), "",
    "## Contr\u00f4les", "",
    sprintf("- avant : ok = FALSE et MW-04 seul : %s", paste(sprintf("%s %s", names(JEUX), tenus(res_avant, juger_avant)), collapse = ", ")),
    sprintf("- apr\u00e8s : ok = TRUE et avertissement de g\u00e9om\u00e9trie une fois : %s",
            paste(sprintf("%s %s", names(JEUX), tenus(res_apres, juger_apres)), collapse = ", ")),
    sprintf("- reserve2 identical() avant / apr\u00e8s : %s", identical(carre_avant, carre_apres)),
    sprintf("- dur\u00e9e : %.0f s", as.numeric(difftime(Sys.time(), t_debut, units = "secs"))))
  out
}
CORPS <- construire_corps(RES_AVANT, RES_APRES, CARRE_AVANT, CARRE_APRES)

# --- Controles -------------------------------------------------------------------
VERSE <- readLines(F_VERSE, encoding = "UTF-8", warn = FALSE)
ARBRE_VERSE <- file.path(RACINE, CHEMIN_VERSE)
TAB_APRES <- lapply(RES_APRES, APRES$engine_table_tests)
TAB_CARRE <- APRES$engine_table_tests(CARRE_APRES)
CONTROLES <- list(
  "Avant : ok = FALSE et MW-04 seul, sur les trois trap\u00e8zes" =
    juger_jeux(RES_AVANT, juger_avant),
  "Apr\u00e8s : ok = TRUE, \u03c3_USP rendu et avertissement de g\u00e9om\u00e9trie une fois, sur les trois trap\u00e8zes" =
    juger_jeux(RES_APRES, juger_apres),
  "Carr\u00e9 `reserve2` : \u03c3_USP rendu, objets `identical()` avant / apr\u00e8s" =
    juger_carre(CARRE_AVANT, CARRE_APRES),
  "M\u00eames lignes de tests, dans le m\u00eame ordre, sur les trap\u00e8zes et le carr\u00e9" =
    juger_memes(TAB_APRES, TAB_CARRE),
  "Tableau vers\u00e9 retrouv\u00e9 ligne \u00e0 ligne (hors lignes d'ex\u00e9cution)" =
    juger_tableau(CORPS, VERSE),
  "Le tableau vers\u00e9 cite les md5 des deux moteurs fig\u00e9s" =
    juger_md5_cites(VERSE, c(MD5_AVANT, MD5_APRES)),
  "Tableau vers\u00e9 de l'arbre de travail : md5 de celui de `f9eaff76`" =
    juger_verse_intact(ARBRE_VERSE))

# --- Cas negatifs executes -------------------------------------------------------
# L'entree intacte doit passer, l'entree alteree (differente) doit etre refusee
# par la meme fonction de jugement, avec le motif attendu.
detecte <- function(juge, intact, altere, motif)
  !identical(intact, altere) && !length(juge(intact)) &&
    any(grepl(motif, juge(altere), fixed = TRUE))
modifier <- function(x, f) f(x)
# Remplace un texte dans la premiere ligne du prefixe. S'il n'y est pas, rien
# ne change : detecte() compte alors le cas comme non detecte, sans erreur R,
# et le rapport des controles en echec reste imprime.
substituer <- function(lignes, prefixe, ancien, neuf) {
  k <- which(startsWith(lignes, prefixe))
  if (length(k)) lignes[k[1L]] <- sub(ancien, neuf, lignes[k[1L]], fixed = TRUE)
  lignes
}
sans_titre_2 <- function(l) l[!startsWith(l, "## 2.")]
j_avant <- function(l) juger_jeux(l, juger_avant)
j_apres <- function(l) juger_jeux(l, juger_apres)
j_carre <- function(p) juger_carre(p[[1L]], p[[2L]])
j_memes <- function(t) juger_memes(t, TAB_CARRE)
j_calcule <- function(l) juger_tableau(l, VERSE)
j_verse <- function(v) juger_tableau(CORPS, v)
j_cites <- function(l) juger_md5_cites(l, c(MD5_AVANT, MD5_APRES))
j_parent_attendu <- function(a) juger_premier_parent(SHA_APRES, a)
j_parent_commit <- function(k) juger_premier_parent(k, SHA_AVANT)
CARRES <- list(CARRE_AVANT, CARRE_APRES)

# Moteur d'apres altere : mw_parametre() decale sigma_USP de 1e-6 en relatif
# (substitution dans l'environnement du moteur, ADR 0016).
MUTANT <- charger(F_APRES)
local({
  env <- environment(MUTANT$run_engine)
  origine <- get("mw_parametre", envir = env)
  assign("mw_parametre", function(...) {
    p <- origine(...)
    p$sigma_usp <- p$sigma_usp * (1 + 1e-6)
    p
  }, envir = env)
})
MUTANT_RES <- RES_APRES
MUTANT_RES[["8 x 5"]] <- lv_appel(MUTANT, JEUX[["8 x 5"]])
MUTANT_CARRE <- lv_appel(MUTANT, TRI)

altere_md5 <- local({
  f <- file.path(DOSSIER_TMP, "tableau_altere.md")
  writeLines(c(VERSE, ""), f, useBytes = TRUE)
  f
})
ecrit_non <- file.path(DOSSIER_TMP, "ecrit_non.md")
ecrit_oui <- file.path(DOSSIER_TMP, "ecrit_oui.md")

NEGATIFS <- list(
  "Avant : le r\u00e9sultat du moteur d'apr\u00e8s \u00e0 la place du refus (8 x 6)" =
    detecte(j_avant, RES_AVANT, modifier(RES_AVANT, function(l) { l[["8 x 6"]] <- RES_APRES[["8 x 6"]]; l }),
            "pas de refus"),
  "Avant : motif de refus autre que MW-04" =
    detecte(j_avant, RES_AVANT, modifier(RES_AVANT, function(l) {
      l[["8 x 5"]]$validation$erreurs <- "Triangle totalement degenere"; l }), "different de MW-04"),
  "Avant : un second motif de refus" =
    detecte(j_avant, RES_AVANT, modifier(RES_AVANT, function(l) {
      l[["8 x 7"]]$validation$erreurs <- rep(l[["8 x 7"]]$validation$erreurs, 2L); l }),
      "nombre de motifs"),
  "Avant : liste vide, puis un trap\u00e8ze NULL" =
    detecte(j_avant, RES_AVANT, list(), "trois trapezes") &&
    detecte(j_avant, RES_AVANT, modifier(RES_AVANT, function(l) { l["8 x 6"] <- list(NULL); l }),
            "NULL ou vide"),
  "Apr\u00e8s : le refus du moteur d'avant \u00e0 la place du r\u00e9sultat (8 x 6)" =
    detecte(j_apres, RES_APRES, modifier(RES_APRES, function(l) { l[["8 x 6"]] <- RES_AVANT[["8 x 6"]]; l }),
            "pas de sigma_USP rendu"),
  "Apr\u00e8s : avertissement de g\u00e9om\u00e9trie retir\u00e9, puis r\u00e9p\u00e9t\u00e9" =
    detecte(j_apres, RES_APRES, modifier(RES_APRES, function(l) {
      a <- l[["8 x 5"]]$validation$avertissements
      l[["8 x 5"]]$validation$avertissements <- a[!startsWith(a, DEBUT_T1)]; l }), "geometrie") &&
    detecte(j_apres, RES_APRES, modifier(RES_APRES, function(l) {
      a <- l[["8 x 5"]]$validation$avertissements
      l[["8 x 5"]]$validation$avertissements <- c(a, a[startsWith(a, DEBUT_T1)]); l }), "geometrie"),
  "Apr\u00e8s : liste vide, puis un trap\u00e8ze NULL" =
    detecte(j_apres, RES_APRES, list(), "trois trapezes") &&
    detecte(j_apres, RES_APRES, modifier(RES_APRES, function(l) { l["8 x 7"] <- list(NULL); l }),
            "NULL ou vide"),
  "Carr\u00e9 : un texte `detail` chang\u00e9 apr\u00e8s (ligne 22)" =
    detecte(j_carre, CARRES, modifier(CARRES, function(p) {
      p[[2L]]$tests[[22L]]$detail <- paste(p[[2L]]$tests[[22L]]$detail, "."); p }), "differents"),
  "Carr\u00e9 : moteur d'apr\u00e8s alt\u00e9r\u00e9, `mw_parametre()` d\u00e9cale \u03c3_USP de 1e-6 en relatif" =
    detecte(j_carre, CARRES, list(CARRE_AVANT, MUTANT_CARRE), "differents"),
  "Carr\u00e9 : deux r\u00e9sultats NULL, deux listes vides, deux refus identiques" =
    detecte(j_carre, CARRES, list(NULL, NULL), "NULL ou vide") &&
    detecte(j_carre, CARRES, list(list(), list()), "NULL ou vide") &&
    detecte(j_carre, CARRES, list(RES_AVANT[["8 x 5"]], RES_AVANT[["8 x 5"]]), "pas de sigma_USP rendu"),
  "Lignes de tests : une ligne retir\u00e9e d'un trap\u00e8ze, puis aucune table" =
    detecte(j_memes, TAB_APRES, modifier(TAB_APRES, function(t) { t[["8 x 6"]] <- t[["8 x 6"]][-1L, ]; t }),
            "lignes de tests differentes") &&
    detecte(j_memes, TAB_APRES, list(), "table vide"),
  "Tableau : moteur d'apr\u00e8s alt\u00e9r\u00e9 (\u03c3_USP \u00d7 (1 + 1e-6)) sur le trap\u00e8ze 8 x 5, tableau reconstruit" =
    detecte(j_calcule, CORPS, construire_corps(RES_AVANT, MUTANT_RES, CARRE_AVANT, CARRE_APRES),
            "ligne differente : << | \u03c3_USP |"),
  "Tableau : intervalle bootstrap 8 x 5 remplac\u00e9 par celui du moteur de `414e723c`" =
    detecte(j_calcule, CORPS,
            substituer(CORPS, "| Intervalle bootstrap", "0,0440536 ; 0,0518711", "0,0440571 ; 0,0519111"),
            "ligne differente"),
  "Tableau : un verdict ECHEC chang\u00e9 en ALERTE (ligne 1, 8 x 5)" =
    detecte(j_calcule, CORPS, substituer(CORPS, "| 1 | M1 |", "ECHEC", "ALERTE"), "ligne differente"),
  "Tableau : une ligne retir\u00e9e du tableau calcul\u00e9" =
    detecte(j_calcule, CORPS, sans_titre_2(CORPS), "nombre de lignes"),
  "Tableau : tableau calcul\u00e9 vide, tableau vers\u00e9 vide, tableau vers\u00e9 amput\u00e9 d'une ligne" =
    detecte(j_calcule, CORPS, character(0), "tableau vide") &&
    detecte(j_verse, VERSE, character(0), "tableau vide") &&
    detecte(j_verse, VERSE, sans_titre_2(VERSE), "inattendu"),
  "Tableau : une ligne d'ex\u00e9cution r\u00e9p\u00e9t\u00e9e (elle serait \u00e9cart\u00e9e deux fois)" =
    detecte(j_calcule, CORPS, c(CORPS, "- dur\u00e9e : 0 s"), "absente ou repetee"),
  "md5 cit\u00e9s : md5 du moteur d'apr\u00e8s absent du tableau vers\u00e9, puis tableau vide" =
    detecte(j_cites, VERSE, gsub(MD5_APRES, MD5_AVANT, VERSE, fixed = TRUE), "absent") &&
    detecte(j_cites, VERSE, character(0), "vide"),
  "Tableau vers\u00e9 de l'arbre : copie augment\u00e9e d'une ligne vide, puis fichier absent" =
    detecte(juger_verse_intact, ARBRE_VERSE, altere_md5, "modifie") &&
    detecte(juger_verse_intact, ARBRE_VERSE, file.path(DOSSIER_TMP, "absent.md"), "absent"),
  "Fichiers fig\u00e9s : md5 attendu faux, fichier absent" =
    md5_conforme(F_APRES, MD5_APRES) && !md5_conforme(F_APRES, MD5_AVANT) &&
    !md5_conforme(file.path(DOSSIER_TMP, "absent.R"), MD5_APRES),
  "Premier parent : autre parent attendu, commit introuvable, attendu et lecture vides" =
    detecte(j_parent_attendu, SHA_AVANT, SHA_APRES, "different") &&
    detecte(j_parent_commit, SHA_APRES, strrep("0", 40L), "illisible") &&
    length(juger_premier_parent(strrep("0", 40L), character(0))) > 0L,
  "\u00c9criture : rien n'est \u00e9crit si un contr\u00f4le \u00e9choue (t\u00e9moin : \u00e9crit s'ils passent)" =
    !ecrire_si(FALSE, CORPS, ecrit_non) && !ecrire_si(NA, CORPS, ecrit_non) && !file.exists(ecrit_non) &&
    ecrire_si(TRUE, CORPS, ecrit_oui) && file.exists(ecrit_oui),
  "\u00c9crasement : le tableau vers\u00e9, un chemin d\u00e9tourn\u00e9 et une copie sont refus\u00e9s comme destination" =
    est_tableau_verse(ARBRE_VERSE) &&
    est_tableau_verse(file.path(RACINE, "tests", "..", CHEMIN_VERSE)) &&
    est_tableau_verse(F_VERSE) &&
    !est_tableau_verse(file.path(RACINE, "docs", "tableaux", "autre.md")))
negatifs_ok <- vapply(NEGATIFS, isTRUE, logical(1))

OK <- length(CONTROLES) > 0L && !length(unlist(CONTROLES)) &&
  length(negatifs_ok) > 0L && all(negatifs_ok)

# --- Sortie ----------------------------------------------------------------------
out <- c(CORPS,
  "",
  "## Contr\u00f4les du rejeu (issue #710)",
  "",
  sprintf("Rejeu du tableau vers\u00e9 `%s` : aucun nouveau visa. Fig\u00e9s \u00e0 `%s` et contr\u00f4l\u00e9s par md5 : `R/charger_moteur.R` (`%s`), `tests/donnees/triangle_mw.csv` (`%s`), le tableau vers\u00e9 (`%s`). Lu dans l'arbre de travail : `tests/outils_tests.R` (`%s`), pour la garde d'\u00e9crasement et le commit imprim\u00e9 seulement.",
          CHEMIN_VERSE, SHA_APRES, MD5_CHARGEUR, MD5_TRIANGLE, MD5_VERSE,
          md5(file.path(RACINE, "tests", "outils_tests.R"))),
  "",
  ligne_md("Contr\u00f4le", "Tenu"), ligne_md("---", "---"),
  vapply(names(CONTROLES), function(n) ligne_md(n, if (length(CONTROLES[[n]])) "NON" else "oui"), ""),
  "",
  "## Cas n\u00e9gatifs ex\u00e9cut\u00e9s",
  "",
  ligne_md("Alt\u00e9ration", "D\u00e9tect\u00e9e"), ligne_md("---", "---"),
  vapply(names(NEGATIFS), function(n) ligne_md(n, if (negatifs_ok[[n]]) "oui" else "NON"), ""),
  "",
  sprintf("Cas n\u00e9gatifs d\u00e9tect\u00e9s : %d / %d.", sum(negatifs_ok), length(negatifs_ok)),
  if (length(unlist(CONTROLES)))
    c("", "## \u00c9checs", "",
      unlist(lapply(names(CONTROLES), function(n)
        paste("-", n, ":", CONTROLES[[n]], recycle0 = TRUE)))))
out <- enc2utf8(unname(out))
writeLines(c(out, "", if (OK) "CONTROLES OK" else "CONTROLES ECHEC"), stdout(), useBytes = TRUE)
if (!is.na(OPT_SORTIE)) {
  if (ecrire_si(OK, out, OPT_SORTIE)) message("Ecrit : ", OPT_SORTIE)
  else message("Controles en echec : ", OPT_SORTIE, " n'est pas ecrit.")
}
unlink(DOSSIER_TMP, recursive = TRUE)
quit(status = if (OK) 0L else 1L)

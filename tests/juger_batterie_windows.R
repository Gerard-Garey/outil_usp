###############################################################################
#  tests/juger_batterie_windows.R  --  CRITERE DE LA BATTERIE SOUS WINDOWS
#
#  Applique, sans jugement humain, les cinq points du "critere de la batterie
#  sous Windows" de l'ADR 0006 (annotation du 14/11/2026, note du 25/11/2026 ;
#  issue #656, decision CV-24) et la condition de la batterie unitaire complete
#  (annotation du 24/12/2026, point 4 ; issue #701) a un releve deja produit
#  sur le poste, et rend un seul verdict. Le script JUGE un releve : il ne
#  lance aucune batterie et n'ecrit aucun fichier.
#
#  Se lance depuis la racine du depot (outils_tests.R y cherche R/engine.R ;
#  le dossier du releve et --references sont relatifs au repertoire courant) :
#      Rscript tests/juger_batterie_windows.R <dossier du releve> \
#              [--references=<dossier>]
#  <dossier du releve> contient les sorties brutes, sous les noms de
#  docs/revues/20261130-js3-jalon/poste-windows/ :
#      codes_de_sortie.txt                              (SHA, arbre propre,
#                                                        commandes et codes)
#      sortie_comparer_references_deux_parts.txt
#      sortie_test_reproductibilite.txt
#      sortie_test_unitaires.txt                        (batterie unitaire
#                                                        complete ; le releve
#                                                        de JS3 ne l'a pas)
#  --references : dossier des <cas>.rds contre lesquels le releve a ete
#  produit (defaut : tests/reference/). Un releve se juge avec les references
#  de son SHA : apres une regeneration, designer celles de ce SHA. Sans
#  --references, git verifie que tests/reference/ est celui du SHA releve et
#  n'est pas modifie. Le releve est refuse si ce n'est pas le cas, ou si cet
#  accord n'est pas verifiable (SHA inconnu du depot, clone superficiel compris,
#  git absent ou `git status` en echec ; issue #706) : le motif donne le remede
#  (git fetch --unshallow, ou --references) et les md5 des .rds sont imprimes.
#  Avec --references, les md5 sont imprimes ; quand git connait le SHA releve,
#  les .rds designes doivent etre ceux de <SHA>:tests/reference (refus sinon) ;
#  SHA inconnu ou git absent : AVERTISSEMENT "accord non verifie".
#
#  Code de sortie : 0 si le releve est accepte, 1 s'il est refuse, y compris
#  releve absent, vide, tronque ou illisible, argument inconnu et erreur du
#  jugement.
#
#  Les cinq points, avec la regle qui les code (specification d'actuary,
#  docs/revues/20261224-b3-etiquettes-et-batterie/, regles R1 a R15 ; lectures
#  strictes L1 et L2) :
#    1. part non numerique et structure vides dans chaque cas ;
#    2. aucune feuille de parametre_final au-dela de TOLERANCE ; sigma_USP de
#       test_reproductibilite.R conforme a la reference a TOLERANCE ;
#    3. aucune p Monte-Carlo listee, meme au seuil 0 (R11, R12, R14) ; aucune
#       autre p-value, B_effectif ni p_mc_regime au-dela du seuil (R13, R15) ;
#    4. volet identical() vert : test_reproductibilite.R va a son terme, sans
#       "deux appels a graine identique different" ;
#    5. seule une feuille bootstrap$stats_boot[k] peut depasser le seuil (R1),
#       d'une statistique non discrete (R2, champ extremes du catalogue), dont
#       la replication reste strictement du meme cote de la statistique
#       observee, a la marge MARGE_STRICTE pres (R3 a R6). Aucune borne
#       d'ampleur (L3) : l'ecart et le rapport derive / distance a l'observee
#       sont imprimes pour chaque feuille.
#  Gardes (R7 a R10) : valeurs de reference imprimees egales a celles des .rds,
#  ecart et mesure de chaque ligne recalcules, decomptes de lignes egaux aux
#  syntheses, exactement les cas de CAS une fois chacun, codes de sortie et
#  sorties coherents entre eux. Toute ligne non reconnue de
#  codes_de_sortie.txt ou des deux sorties des cinq points refuse le releve. test_reproductibilite.R doit finir par "FIN : n echec(s)",
#  sauf pour les batteries anterieures a cette ligne (liste fermee
#  SHA_SANS_FIN, avec avertissement).
#
#  Controle ici : les deux sorties et, dans codes_de_sortie.txt, le SHA releve,
#  `git status --porcelain` vide avant et apres les commandes (le SHA et l'etat
#  "avant" precedent toutes les commandes, l'etat "apres" les suit toutes), les
#  deux commandes dans l'ordre et leurs codes,
#  une fin de commande qui ne precede pas son debut, et la batterie unitaire
#  complete (seconde condition de l'ADR 0006). Reste au releve : que ce SHA
#  soit celui de la batterie voulue, la plateforme (Windows, version de R,
#  locale), que les fichiers soient les sorties brutes de ces commandes, et
#  tout ce que le critere ne contient pas (releves informatifs).
#
#  Batterie unitaire : codes_de_sortie.txt porte une fois, et une seule, la
#  ligne "Rscript tests/test_unitaires.R | debut ... | fin ... | code de sortie
#  0", sans option (--lot et --fichiers ne lancent qu'une partie des
#  fichiers) ; absente, en double ou de code non nul, le releve est refuse.
#  Toute autre commande de codes_de_sortie.txt en code non nul est signalee par
#  un avertissement, sans effet sur le verdict ni sur le code de sortie.
#
#  Bilan de la batterie unitaire (issue #706), lu dans
#  sortie_test_unitaires.txt : aucune ligne d'un lancement partiel
#  ("Selection : ", "Bilan du lot ") ; un en-tete "== test_x.R" par fichier
#  tests/unitaires/test_*.R du SHA releve, une fois chacun, liste lue par git
#  (SHA inconnu ou git absent : AVERTISSEMENT avec le nombre d'en-tetes) ; une
#  seule ligne "TOTAL : ..." et, en derniere ligne, "OK" (sortie coupee
#  sinon) ; un nombre d'assertions non nul, sans echec ni succes inattendu ; chaque ligne "[saute]" (bloc non execute) dans
#  la liste admise SAUTS_ADMIS, courte et motivee ligne a ligne, imprimee avec
#  le verdict.
#
#  Source (plutot que lance par Rscript), le fichier ne juge rien : il definit
#  ses fonctions (testees par
#  tests/unitaires/test_juger_batterie_windows.R), apres avoir charge
#  comparer_references.R et, par lui, outils_tests.R et le moteur. R base
#  uniquement.
###############################################################################

# Dossier tests/ : meme logique que comparer_references.R.
DOSSIER_TESTS <- if (exists("DOSSIER_TESTS", envir = environment(), inherits = FALSE)) DOSSIER_TESTS else
  local({
    f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
    if (length(f) == 1L && basename(f) == "juger_batterie_windows.R") dirname(f)
    else if (file.exists("tests/outils_tests.R")) "tests" else "."
  })
# Charge aussi outils_tests.R (CAS, TOLERANCE, aplatir(), ecart_feuille(),
# neutraliser_instables(), chemin_reference()) et le moteur (catalogues).
source(file.path(DOSSIER_TESTS, "comparer_references.R"), local = TRUE)

# Marge de la stricte position d'une replication par rapport a la statistique
# observee (R3), en relatif de |replication| + |observee| : le releve imprime
# dix chiffres significatifs (erreur relative au plus 5e-10).
MARGE_STRICTE <- 1e-9

FICHIERS_RELEVE <- c(codes = "codes_de_sortie.txt",
                     comparer = "sortie_comparer_references_deux_parts.txt",
                     repro = "sortie_test_reproductibilite.txt",
                     unitaires = "sortie_test_unitaires.txt")

# Sauts admis dans la batterie unitaire du poste Windows (issue #706) : la
# ligne "[saute]" entiere (sans ses blancs de tete) doit verifier l'une de ces
# expressions. Liste close : un saut n'est admis que s'il ne peut pas etre
# evite sur ce poste (plateforme) ou porte sur un outil sans role dans le
# produit (temoin openxlsx, outils du depot et de la documentation). Ne sont
# donc pas admis, entre autres : shiny, plotly, boot, le paquet zip, la
# commande zip, git, capabilities("png").
# Libelles des sauts "paquet non installe" du temoin openxlsx, tels que les
# ecrit tests/unitaires/test_controles_entree.R.
SAUTS_OPENXLSX <- c(
  "temoin openxlsx, corpus naturel (ADR 0020)",
  "temoin openxlsx, absence de chargement (ADR 0020)",
  "xlsx (#574, D-S1-37), temoins lus (11.5) : classeur d'openxlsx::write.xlsx() a deux feuilles",
  "classeur ecrit par openxlsx::write.xlsx() (#574 R9)",
  "export xlsx (#488), relecture par le temoin openxlsx",
  "divergence &, <, > et logique (#488), temoin openxlsx",
  "nom de feuille a guillemet relu par le temoin openxlsx (#580)")

SAUTS_ADMIS <- list(
  list(motif = paste0("^\\[saute\\] temoin openxlsx, corpus naturel \\(ADR 0020\\) : ",
                      "liste des ecarts non datee pour la version [0-9.-]+$"),
       raison = paste("temoin de test seul ; sa liste d'ecarts est datee pour la version epinglee,",
                      "que joue le job \"Temoin openxlsx\" de la CI")),
  list(motif = paste0("^\\[saute\\] (",
                      paste(gsub("([][{}()+*^$|.?\\\\])", "\\\\\\1", SAUTS_OPENXLSX), collapse = "|"),
                      ") : paquet non installe$"),
       raison = "openxlsx facultatif (Suggests), temoin de test sans effet sur l'outil (ADR 0020)"),
  list(motif = "^\\[saute\\] \\.echapper_texte\\(\\) sous LC_ALL = C\\.UTF-8 \\(#588\\) : locale indisponible$",
       raison = "Windows n'a pas de locale C.UTF-8"),
  list(motif = "^\\[saute\\] chemin \"~\" \\(#580\\) : HOME non redirigeable sur ce systeme$",
       raison = "Windows : \"~\" ne suit pas la variable HOME"),
  list(motif = "^\\[saute\\] scripts de tests/outillage/ : bash >= 4\\.3 introuvable$",
       raison = "scripts de mesure du depot, hors de l'outil ; executes par la CI"),
  list(motif = "^\\[saute\\] garde_etiquette\\.sh.* : bash ou git introuvable$",
       raison = "scripts de pose des etiquettes, hors de l'outil ; executes par la CI (git exige par ailleurs)"),
  list(motif = paste0("^\\[saute\\] (passe de mesure reelle du remplissage|garde kpsewhich) ",
                      "\\(controle de la documentation\\) : .+$"),
       raison = "outils LaTeX et poppler du controle de la documentation, hors du calcul (#549)"),
  list(motif = "^\\[saute\\] faux pdftotext xpdf \\(#549\\) : systeme non Unix$",
       raison = "test par faux executables, systemes Unix seulement"))

# Batteries relevees avant la ligne "FIN : n echec(s)" de
# test_reproductibilite.R (JS3 et 3.1.1) : liste fermee.
SHA_SANS_FIN <- c("fc023a370359d93015730515c0d94b5045fb62ce",
                  "7ad4e2f7b9875c0692d5b7d3f32dae26173da8e4")

LIBELLES_POINTS <- c("1" = "structure et part non numerique vides",
                     "2" = "parametre_final et sigma_USP",
                     "3" = "p-values, B_effectif, p_mc_regime",
                     "4" = "volet identical()",
                     "5" = "feuilles au-dela du seuil expliquees")

# ---------------------------------------------------------------------------
#  Lecture des fichiers du releve
# ---------------------------------------------------------------------------

# Lignes d'un fichier du releve : UTF-8, BOM et fins de ligne CRLF retires.
# Renvoie list(lignes, motif) ; motif non NULL si le fichier est absent, vide
# ou illisible (UTF-16 d'une redirection PowerShell compris : octets nuls).
lire_sortie <- function(chemin) {
  refus <- function(m) list(lignes = character(0), motif = m)
  if (!file.exists(chemin) || dir.exists(chemin)) return(refus("fichier absent"))
  o <- readBin(chemin, "raw", n = file.size(chemin))
  if (!length(o)) return(refus("fichier vide"))
  if (any(o == as.raw(0L))) return(refus("fichier illisible : octet nul (UTF-16 ou binaire)"))
  txt <- rawToChar(o)
  Encoding(txt) <- "UTF-8"
  if (!validUTF8(txt)) return(refus("fichier illisible : UTF-8 invalide"))
  l <- strsplit(sub("^\ufeff", "", txt), "\n", fixed = TRUE)[[1L]]
  l <- sub("[ \t\r]+$", "", l)
  if (!any(nzchar(l))) return(refus("fichier vide"))
  list(lignes = l, motif = NULL)
}

lire_releve <- function(dossier)
  lapply(FICHIERS_RELEVE, function(f) lire_sortie(file.path(dossier, f)))

# Unique ligne conforme a l'expression rx, decomposee en ses groupes
# (character(0) si aucune ligne ou plusieurs).
groupes_uniques <- function(lignes, rx) {
  l <- grep(rx, lignes, value = TRUE, perl = TRUE)
  if (length(l) != 1L) return(character(0))
  regmatches(l, regexec(rx, l, perl = TRUE))[[1L]][-1L]
}

# codes_de_sortie.txt : SHA, arbre propre avant et apres, les deux commandes
# dans l'ordre, la batterie unitaire complete. Renvoie list(sha, code_comparer,
# code_repro, motifs, avertissements (autres commandes en code de sortie non
# nul, non jugees)).
lire_codes <- function(lignes) {
  motifs <- character(0)
  sha <- groupes_uniques(lignes, "^git rev-parse HEAD : ([0-9a-f]{40})$")
  if (!length(sha)) { motifs <- c(motifs, "SHA non releve (git rev-parse HEAD)"); sha <- NA_character_ }
  for (quand in c("avant", "apres")) {
    l <- grep(sprintf("^git status --porcelain \\(%s\\)", quand), lignes, value = TRUE)
    if (length(l) != 1L || !grepl("^git status --porcelain \\((avant|apres)\\) : \\[\\]$", l))
      motifs <- c(motifs, sprintf("arbre non propre ou non releve (git status --porcelain %s)", quand))
  }
  instant <- "([0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z)"
  commande <- function(cmd, motif_cmd) {
    g <- groupes_uniques(lignes, sprintf("^Rscript %s \\| debut %s \\| fin %s \\| code de sortie ([0-9]+)$",
                                         motif_cmd, instant, instant))
    n <- sum(grepl(sprintf("^Rscript %s", sub(" .*", "", motif_cmd)), lignes, perl = TRUE))
    if (!length(g) || n != 1L) {
      motifs <<- c(motifs, sprintf("commande non relevee ou relevee plusieurs fois : %s", cmd))
      return(NULL)
    }
    # Compare en texte : un code de Windows (3221225477) depasse les entiers.
    admis <- g[3L] %in% c("0", "1")
    if (!admis)
      motifs <<- c(motifs, sprintf("code de sortie %s inattendu : %s", g[3L], cmd))
    list(debut = g[1L], fin = g[2L], code = if (admis) as.integer(g[3L]))
  }
  cmp <- commande("comparer_references.R --deux-parts", "tests/comparer_references\\.R --deux-parts")
  rep <- commande("test_reproductibilite.R", "tests/test_reproductibilite\\.R")
  if (!is.null(cmp) && !is.null(rep) && rep$debut < cmp$fin)
    motifs <- c(motifs, "test_reproductibilite.R commence avant la fin de comparer_references.R")
  # Batterie unitaire complete (issue #701) : toute ligne qui lance le lanceur
  # compte ; la seule admise est la commande sans option, en code 0.
  unitaire <- grep("^Rscript [^|]*test_unitaires\\.R", lignes, value = TRUE)
  if (!length(unitaire)) {
    motifs <- c(motifs, paste("batterie unitaire complete non relevee : ligne",
                              "\"Rscript tests/test_unitaires.R\" exigee (ADR 0006)"))
  } else if (length(unitaire) > 1L) {
    motifs <- c(motifs, sprintf("batterie unitaire relevee plusieurs fois : %d lignes", length(unitaire)))
  } else {
    code <- groupes_uniques(unitaire, sprintf(
      "^Rscript tests/test_unitaires\\.R \\| debut %s \\| fin %s \\| code de sortie ([0-9]+)$",
      instant, instant))
    if (!length(code))
      motifs <- c(motifs, paste("batterie unitaire incomplete (option) ou ligne non conforme :",
                                texte_code(unitaire, 120L)))
    else if (code[3L] != "0")
      motifs <- c(motifs, sprintf("batterie unitaire en echec : code de sortie %s", code[3L]))
  }
  # Horodatage des commandes (format unique, comparable en texte) et position de
  # l'etat "apres".
  horaire <- sprintf("^(Rscript [^|]+) \\| debut %s \\| fin %s \\| code de sortie [0-9]+$", instant, instant)
  for (g in regmatches(lignes, regexec(horaire, lignes, perl = TRUE)))
    if (length(g) && g[4L] < g[3L])
      motifs <- c(motifs, paste("fin anterieure au debut :", g[2L]))
  commandes <- grep("^Rscript ", lignes)
  avant_commandes <- c("git rev-parse HEAD" = "^git rev-parse HEAD : ",
                       "git status --porcelain (avant)" = "^git status --porcelain \\(avant\\)")
  for (nom in names(avant_commandes)) {
    i <- grep(avant_commandes[[nom]], lignes)
    if (length(i) == 1L && length(commandes) && i > min(commandes))
      motifs <- c(motifs, paste(nom, "releve apres le debut des commandes"))
  }
  apres <- grep("^git status --porcelain \\(apres\\)", lignes)
  if (length(apres) == 1L && length(commandes) && apres < max(commandes))
    motifs <- c(motifs, "git status --porcelain (apres) releve avant la fin des commandes")
  reconnues <- c("^git rev-parse HEAD : [0-9a-f]{40}$",
                 "^git status --porcelain \\((avant|apres)\\) : \\[.*\\]$",
                 sprintf("^Rscript [^|]+ \\| debut %s \\| fin %s \\| code de sortie [0-9]+$", instant, instant))
  inconnues <- lignes[nzchar(lignes) & !grepl(paste(reconnues, collapse = "|"), lignes, perl = TRUE)]
  if (length(inconnues)) motifs <- c(motifs, paste("ligne non reconnue :", texte_code(inconnues, 120L)))
  autres <- grep(reconnues[3L], lignes, value = TRUE, perl = TRUE)
  autres <- autres[!grepl("^Rscript tests/(comparer_references|test_reproductibilite|test_unitaires)\\.R ", autres) &
                     !grepl("code de sortie 0+$", autres)]
  avertissements <- sprintf("autre commande en code de sortie non nul, non jugee par ce script : %s (code %s)",
                            sub(" \\| debut .*$", "", autres), sub("^.*code de sortie ", "", autres))
  list(sha = sha, code_comparer = cmp$code, code_repro = rep$code, motifs = motifs,
       avertissements = avertissements)
}

# Bloc d'un cas dans la sortie de comparer_references.R --deux-parts, lu ligne
# a ligne (lignes vides ignorees, aucune autre ligne ignoree). Renvoie
# list(erreur) si le bloc est illisible ou incomplet, sinon list(titre,
# structure (ligne presente), n_non_num_entete, feuilles (data.frame chemin,
# reference, obtenu, ecart, mesure : la part numerique, en texte), n_feuilles,
# n_num, ecart_max, n_au_dela, seuil, n_non_num, n_noeuds, refus (lignes
# "REFUS : ...")).
lire_bloc <- function(b) {
  illisible <- function(m) list(erreur = m)
  b <- b[nzchar(b)]
  titre <- sub("^=== \\S+ : ", "", b[1L])
  if (grepl("^ERREUR", titre)) return(illisible(paste("comparaison en erreur :", titre)))
  if (!titre %in% c("BASCULE REFUSEE", "derive numerique seule")) return(illisible("titre de cas illisible"))
  rx_nn <- "^--- Part non numerique \\(doit etre vide\\) : ([0-9]+) feuille\\(s\\)$"
  rx_str <- "^Structure \\(type ou attributs\\) differente : .+$"
  rx_num <- "^--- Part numerique \\(ecart decroissant\\) : ([0-9]+) feuille\\(s\\)$"
  rx_syn <- paste0("^Synthese : ([0-9]+) feuille\\(s\\) ; part numerique ([0-9]+), ",
                   "ecart maximal ([0-9]\\.[0-9]{3}e[-+][0-9]+), ",
                   "([0-9]+) au-dela du seuil (\\S+) de la CI ; part non numerique ([0-9]+) feuille\\(s\\), ",
                   "([0-9]+) noeud\\(s\\) de structure$")
  k <- 2L
  attendue <- function() illisible(if (k > length(b)) "bloc tronque" else
    paste("bloc tronque ou ligne non reconnue :", texte_code(b[k], 120L)))
  prendre <- function(rx) {
    if (k > length(b) || !grepl(rx, b[k], perl = TRUE)) return(NULL)
    g <- regmatches(b[k], regexec(rx, b[k], perl = TRUE))[[1L]][-1L]
    k <<- k + 1L
    g
  }
  nn <- prendre(rx_nn)
  if (is.null(nn)) return(attendue())
  # Lignes de la part non numerique : admises seulement si elle est annoncee
  # non vide (le cas est alors refuse au point 1).
  if (as.numeric(nn) > 0)
    while (k <= length(b) && !grepl(rx_num, b[k]) && !grepl(rx_str, b[k])) k <- k + 1L
  structure <- !is.null(prendre(rx_str))
  nu <- prendre(rx_num)
  if (is.null(nu)) return(attendue())
  j <- which(grepl(rx_syn, b) & seq_along(b) >= k)[1L]
  if (is.na(j)) return(illisible("bloc tronque : synthese absente"))
  corps <- b[seq_len(j - k) + k - 1L]
  entete <- grepl("^\\s*chemin\\s+reference\\s+obtenu\\s+ecart\\s+mesure$", corps, perl = TRUE)
  corps <- corps[!entete]
  rx <- "^\\s*(.*?)\\s+(\\S+)\\s+(\\S+)\\s+([0-9]\\.[0-9]{3}e[-+][0-9]+)\\s+(relatif|absolu)$"
  if (sum(entete) != (length(corps) > 0L) || !all(grepl(rx, corps, perl = TRUE)))
    return(illisible("ligne illisible dans la part numerique"))
  champ <- function(n) sub(rx, paste0("\\", n), corps, perl = TRUE)
  f <- data.frame(chemin = champ(1L), reference = champ(2L), obtenu = champ(3L),
                  ecart = champ(4L), mesure = champ(5L), stringsAsFactors = FALSE)
  if (anyNA(suppressWarnings(as.numeric(f$obtenu))))
    return(illisible("valeur du poste non numerique dans la part numerique"))
  k <- j
  sy <- prendre(rx_syn)
  refus <- if (k <= length(b)) b[k:length(b)] else character(0)
  if (!all(grepl("^REFUS : ", refus)))
    return(illisible(paste("ligne non reconnue apres la synthese :",
                           texte_code(refus[!grepl("^REFUS : ", refus)][1L], 120L))))
  list(titre = titre, structure = structure, n_non_num_entete = as.numeric(nn),
       n_num_entete = as.numeric(nu), feuilles = f,
       n_feuilles = as.numeric(sy[1L]), n_num = as.numeric(sy[2L]), ecart_max = sy[3L],
       n_au_dela = as.numeric(sy[4L]), seuil = sy[5L], n_non_num = as.numeric(sy[6L]),
       n_noeuds = as.numeric(sy[7L]), refus = refus)
}

# Sortie de comparer_references.R --deux-parts : list(blocs (nommes par cas,
# dans l'ordre du fichier, doublons compris), bilan_refus (ligne finale
# "BASCULE REFUSEE -- ..." presente), resume (ses lignes "  cas : motif"),
# motifs (lignes hors bloc non reconnues, bilan coupe)).
lire_comparer <- function(lignes) {
  motifs <- character(0)
  debuts <- grep("^=== \\S+ : ", lignes)
  i_bilan <- which(lignes == "BASCULE REFUSEE -- ne pas commiter ces references :")
  avant <- lignes[seq_len(min(c(debuts, i_bilan, length(lignes) + 1L)) - 1L)]
  if (any(nzchar(avant)))
    motifs <- c(motifs, paste("ligne non reconnue avant le premier cas :",
                              texte_code(avant[nzchar(avant)][1L], 120L)))
  blocs <- lapply(seq_along(debuts), function(k) {
    suite <- c(debuts[debuts > debuts[k]], i_bilan[i_bilan > debuts[k]], length(lignes) + 1L)
    lire_bloc(lignes[debuts[k]:(min(suite) - 1L)])
  })
  names(blocs) <- sub("^=== (\\S+) : .*$", "\\1", lignes[debuts])
  resume <- character(0)
  if (length(i_bilan)) {
    queue <- lignes[seq_along(lignes) > i_bilan[1L]]
    queue <- queue[nzchar(queue)]
    # Derniere ligne : le paragraphe d'explication de comparer_references.R.
    fin <- paste0("^Une feuille non numerique qui differe entre plateformes .* puis relancer la bascule\\.$")
    if (length(i_bilan) != 1L || !length(queue) || !grepl(fin, queue[length(queue)]))
      motifs <- c(motifs, "bilan BASCULE REFUSEE coupe ou non reconnu")
    resume <- queue[!grepl(fin, queue)]
    if (!all(grepl("^  \\S+ : ", resume)))
      motifs <- c(motifs, "ligne non reconnue dans le bilan BASCULE REFUSEE")
  }
  list(blocs = blocs, bilan_refus = length(i_bilan) > 0L, resume = resume, motifs = motifs)
}

# Sortie de test_reproductibilite.R, lue ligne a ligne (lignes vides ignorees,
# aucune autre) : les deux lignes de chaque cas, puis "OK : ..." ou "ECHEC" et
# ses entrees "  - cas : message" (lignes de detail indentees), puis
# "FIN : n echec(s)", en dernier. Renvoie list(cas (nomme : sigma, synthese,
# etat, n_feuilles, n_diff, n_ecarts, seuil, ecart_max), echec, n_ok, entrees,
# details (lignes de detail de chaque entree), fin (n, NA si la ligne manque),
# deux_appels, motifs).
lire_repro <- function(lignes) {
  motifs <- character(0); inconnues <- character(0)
  rx_sig <- "^(\\S+)\\s+sigma_USP = (\\S+)\\s+\\([0-9]+ s\\)$"
  rx_syn <- paste0("^\\s+((CONFORME|NON CONFORME) : ([0-9]+) feuille\\(s\\), ([0-9]+) non strictement ",
                   "identique\\(s\\), ([0-9]+) en ecart au seuil (\\S+) ; ",
                   "ecart maximal ([0-9]\\.[0-9]{3}e[-+][0-9]+)(?: \\((?:relatif|absolu), .+\\))?)$")
  rx_ok <- "^OK : reproductibilite et non-regression verifiees pour ([0-9]+) cas\\.$"
  rx_fin <- "^FIN : ([0-9]+) echec\\(s\\)$"
  cas <- list(); entrees <- character(0); details <- list()
  n_ok <- NULL; echec <- FALSE; fin <- NA_real_
  etat <- "cas"
  i <- 0L
  while (i < length(lignes)) {
    i <- i + 1L
    l <- lignes[i]
    if (!nzchar(l)) next
    if (etat %in% c("ok", "echec") && grepl(rx_fin, l)) {
      fin <- as.numeric(sub(rx_fin, "\\1", l)); etat <- "fin"
    } else if (etat == "cas" && grepl(rx_sig, l, perl = TRUE)) {
      g <- regmatches(l, regexec(rx_sig, l, perl = TRUE))[[1L]][-1L]
      s <- if (i < length(lignes))
        regmatches(lignes[i + 1L], regexec(rx_syn, lignes[i + 1L], perl = TRUE))[[1L]][-1L] else character(0)
      if (!length(s)) {
        motifs <- c(motifs, sprintf("%s : ligne de synthese absente apres sigma_USP", g[1L])); next
      }
      i <- i + 1L
      cas <- c(cas, stats::setNames(list(list(sigma = suppressWarnings(as.numeric(g[2L])), synthese = s[1L],
                                              etat = s[2L], n_feuilles = as.numeric(s[3L]),
                                              n_diff = as.numeric(s[4L]), n_ecarts = as.numeric(s[5L]),
                                              seuil = s[6L], ecart_max = s[7L])), g[1L]))
    } else if (etat == "cas" && grepl(rx_ok, l)) {
      n_ok <- as.numeric(sub(rx_ok, "\\1", l)); etat <- "ok"
    } else if (etat == "cas" && l == "ECHEC") {
      echec <- TRUE; etat <- "echec"
    } else if (etat == "echec" && startsWith(l, "  - ")) {
      entrees <- c(entrees, substring(l, 5L)); details <- c(details, list(character(0)))
    } else if (etat == "echec" && startsWith(l, "    ") && length(entrees)) {
      details[[length(details)]] <- c(details[[length(details)]], substring(l, 5L))
    } else inconnues <- c(inconnues, l)
  }
  if (is.null(n_ok) && !echec)
    motifs <- c(motifs, "sortie tronquee ou illisible : ni OK ni ECHEC final")
  if (echec && !length(entrees)) motifs <- c(motifs, "bilan ECHEC sans aucune entree")
  if (length(inconnues))
    motifs <- c(motifs, sprintf("%d ligne(s) non reconnue(s), dont : %s", length(inconnues),
                                texte_code(inconnues[1L], 120L)))
  list(cas = cas, echec = echec, n_ok = n_ok, entrees = entrees, details = details, fin = fin,
       deux_appels = grep("deux appels a graine identique diff", lignes, value = TRUE),
       motifs = motifs)
}

# Sortie de tests/test_unitaires.R (issue #706) : list(total (nombres de la
# ligne TOTAL : n, ok, echec, attendu, inattendu ; NULL si absente), sauts
# (data.frame ligne, raison ; raison NA si le saut n'est pas admis), entetes
# (fichiers lances), motifs, avertissements). fichiers : les test_*.R attendus
# (fichiers_unitaires()) ; NULL quand git ne peut pas les lister.
lire_unitaires <- function(lignes, fichiers) {
  motifs <- character(0)
  avertissements <- character(0)
  citer <- function(x) paste0(paste(utils::head(x, 3L), collapse = ", "), if (length(x) > 3L) ", ..." else "")
  # Lancement partiel : les options --fichiers et --lot du lanceur ecrivent
  # l'une de ces lignes ; la commande relevee ne suffit pas a l'exclure.
  partiel <- grep("^(Selection : |Bilan du lot )", lignes, value = TRUE)
  if (length(partiel))
    motifs <- c(motifs, paste("lancement partiel de la batterie :", texte_code(partiel[1L], 120L)))
  # Fichiers lances : l'en-tete "== test_x.R" de debut_fichier().
  entetes <- sub("^== ", "", grep("^== test_[^ ]*[.]R$", lignes, value = TRUE))
  doubles <- unique(entetes[duplicated(entetes)])
  if (length(doubles))
    motifs <- c(motifs, sprintf("%d fichier(s) de test en double : %s", length(doubles), citer(doubles)))
  if (is.null(fichiers)) {
    if (!length(entetes)) motifs <- c(motifs, "aucun en-tete \"== test_x.R\"")
    avertissements <- sprintf(paste0("liste des fichiers de test du SHA non verifiee (SHA inconnu du depot ou ",
                                     "git absent) : %d en-tete(s) \"== test_x.R\" dans la sortie"), length(entetes))
  } else {
    if (!length(fichiers)) motifs <- c(motifs, "aucun fichier de test au SHA releve (comparaison vide)")
    absents <- setdiff(fichiers, entetes)
    if (length(absents))
      motifs <- c(motifs, sprintf("%d fichier(s) de test du SHA absent(s) de la sortie : %s", length(absents),
                                  citer(absents)))
    inconnus <- setdiff(entetes, fichiers)
    if (length(inconnus) && length(fichiers))
      motifs <- c(motifs, sprintf("%d fichier(s) de test inconnu(s) du SHA releve : %s", length(inconnus),
                                  citer(inconnus)))
  }
  rx <- paste0("^TOTAL : ([0-9]+) assertions, ([0-9]+) ok, ([0-9]+) echec\\(s\\), ",
               "([0-9]+) echec\\(s\\) attendu\\(s\\) \\(defauts connus\\), ([0-9]+) succes inattendu\\(s\\)$")
  g <- groupes_uniques(lignes, rx)
  total <- NULL
  if (!length(g)) {
    motifs <- c(motifs, sprintf("ligne TOTAL absente ou repetee (%d ligne(s)) : batterie interrompue ou sortie coupee",
                                sum(grepl("^TOTAL ", lignes))))
  } else {
    total <- stats::setNames(as.numeric(g), c("n", "ok", "echec", "attendu", "inattendu"))
    if (total[["n"]] == 0) motifs <- c(motifs, "aucune assertion comptee (batterie vide)")
    if (total[["echec"]] > 0 || total[["inattendu"]] > 0)
      motifs <- c(motifs, sprintf("%.0f echec(s) et %.0f succes inattendu(s) au bilan", total[["echec"]],
                                  total[["inattendu"]]))
    if (total[["n"]] != sum(total[c("ok", "echec", "attendu", "inattendu")]))
      motifs <- c(motifs, "ligne TOTAL incoherente")
    if (!identical(utils::tail(lignes[nzchar(lignes)], 1L), "OK"))
      motifs <- c(motifs, "derniere ligne differente de \"OK\" : batterie en echec ou sortie coupee")
  }
  sauts <- trimws(grep("[saute]", lignes, value = TRUE, fixed = TRUE))
  raison <- vapply(sauts, function(l) {
    k <- which(vapply(SAUTS_ADMIS, function(a) grepl(a$motif, l), logical(1)))
    if (length(k)) SAUTS_ADMIS[[k[1L]]]$raison else NA_character_
  }, character(1), USE.NAMES = FALSE)
  for (l in sauts[is.na(raison)])
    motifs <- c(motifs, paste("saut hors de la liste admise :", texte_code(l, 200L)))
  list(total = total, sauts = data.frame(ligne = sauts, raison = raison, stringsAsFactors = FALSE),
       entetes = entetes, motifs = motifs, avertissements = avertissements)
}

# Lignes de detail d'une entree "ecart a la reference" : la synthese du cas,
# les feuilles qu'imprime resumer_comparaison() (au plus son n_max), la mention
# des autres et celle de la structure.
detail_complet <- function(d, r) {
  n_max <- formals(resumer_comparaison)$n_max
  n <- min(r$n_ecarts, n_max)
  # Les valeurs sont cadrees par des espaces (formatC() de comparer_objets()).
  rx <- paste0("^.+? \\[(relatif|absolu)\\] : +\\S+ -> +\\S+ \\(ecart [0-9]\\.[0-9]{3}e[-+][0-9]+\\)$|",
               "^.+? \\[(non numerique|non fini|absente|ajoutee|ordre ou doublons)\\] : .* -> .*$")
  if (length(d) < 1L + n || d[1L] != r$synthese || !all(grepl(rx, d[1L + seq_len(n)], perl = TRUE)))
    return(FALSE)
  reste <- d[seq_along(d) > 1L + n]
  if (r$n_ecarts > n_max) {
    if (!length(reste) || reste[1L] != sprintf("... et %d autre(s)", r$n_ecarts - n_max)) return(FALSE)
    reste <- reste[-1L]
  }
  length(reste) <= 1L && all(grepl("^structure \\(type ou attributs\\) differente : ", reste))
}

# ---------------------------------------------------------------------------
#  Jugement
# ---------------------------------------------------------------------------

# Ce que le jugement lit d'une reference : l'objet et ses feuilles, grandeurs
# neutralisees comme dans comparer_references.R.
vue_reference <- function(ref)
  list(ref = ref, feuilles = aplatir(neutraliser_instables(ref)))

# Vues des references d'un dossier ; NULL pour un cas absent ou illisible.
lire_vues <- function(dossier, cas = names(CAS)) {
  stats::setNames(lapply(cas, function(nom) {
    f <- file.path(dossier, basename(chemin_reference(nom)))
    if (!file.exists(f)) return(NULL)
    tryCatch(vue_reference(readRDS(f)), error = function(e) NULL, warning = function(w) NULL)
  }), cas)
}

# Position d'une replication v (poste) par rapport a l'observee o2, comparee
# a celle de la reference (r par rapport a o) : NA si la feuille est admise,
# sinon le motif (R3 a R6 ; meme predicat quel que soit le sens de rejet).
motif_position <- function(r, o, v, o2) {
  if (!isTRUE(is.finite(o)) || !isTRUE(is.finite(o2))) return("statistique observee non finie")
  if (!isTRUE(is.finite(r)) || r == o) return("replication egale a la statistique observee dans la reference")
  if (abs(v - o2) <= MARGE_STRICTE * (abs(v) + abs(o2)))
    return("replication du poste egale a la statistique observee (a la marge stricte pres)")
  if (sign(v - o2) != sign(r - o)) return("la replication franchit la statistique observee")
  NA_character_
}

# Une ligne du tableau des feuilles au-dela du seuil (point 5) pour la feuille
# f (une ligne de bloc$feuilles). statut : "admise" ou le motif de refus.
feuille_au_dela <- function(nom, f, vue, feuilles_listees) {
  t <- data.frame(cas = nom, chemin = f$chemin, ligne = NA_integer_, statistique = NA_character_,
                  reference = f$reference, poste = f$obtenu, observee = NA_real_,
                  observee_poste = NA_real_, ecart = f$ecart, mesure = f$mesure,
                  derive_sur_distance = NA_real_, statut = "admise", stringsAsFactors = FALSE)
  rx <- "^bootstrap\\$stats_boot\\[([0-9]+)\\]$"
  if (!grepl(rx, f$chemin)) {
    t$statut <- "feuille hors de bootstrap$stats_boot : seule admissible au-dela du seuil"
    return(t)
  }
  M <- vue$ref$bootstrap$stats_boot
  k <- as.integer(sub(rx, "\\1", f$chemin))
  a <- arrayInd(k, dim(M))
  s <- colnames(M)[a[1L, 2L]]
  t$ligne <- a[1L, 1L]; t$statistique <- s
  catalogue <- if (identical(vue$ref$metadata$methode, "reserve2")) MW_CATALOGUE_MC else USP_CATALOGUE_MC
  if (is.null(catalogue[[s]])) { t$statut <- "statistique absente du catalogue Monte-Carlo"; return(t) }
  if (!is.null(catalogue[[s]]$extremes)) {
    t$statut <- "statistique discrete (catalogue) : un ecart y est un changement de rang ou de signe"
    return(t)
  }
  o <- vue$ref$bootstrap$stats_obs[[s]]
  j <- match(paste0("bootstrap$stats_obs$", s), feuilles_listees$chemin)
  o2 <- if (is.na(j)) o else as.numeric(feuilles_listees$obtenu[j])
  r <- M[k]; v <- as.numeric(f$obtenu)
  t$observee <- o; t$observee_poste <- o2
  t$derive_sur_distance <- abs(v - r) / abs(r - o)
  m <- motif_position(r, o, v, o2)
  if (!is.na(m)) t$statut <- m
  t
}

# Points 1 a 3 et 5 et gardes d'un cas : list(motifs (data.frame point,
# motif), au_dela (tableau du point 5)). detail : lignes de feuilles de
# l'entree ECHEC du cas dans test_reproductibilite.R (NULL sans entree).
juger_cas <- function(nom, bloc, vue, repro, detail = NULL) {
  motifs <- list()
  refuser <- function(point, texte)
    motifs[[length(motifs) + 1L]] <<- data.frame(point = point, motif = texte, stringsAsFactors = FALSE)
  fin <- function(au_dela = NULL) list(motifs = do.call(rbind, motifs), au_dela = au_dela)
  if (!is.null(bloc$erreur)) { refuser("garde", bloc$erreur); return(fin()) }
  if (is.null(vue)) { refuser("garde", "reference absente ou illisible"); return(fin()) }
  f <- bloc$feuilles
  ref <- vue$ref
  ff <- vue$feuilles
  seuil <- sprintf("%g", TOLERANCE)

  # Gardes : meme etat que les references, rien de perdu (R9, R10).
  if (bloc$seuil != seuil)
    refuser("garde", sprintf("seuil du releve %s different de TOLERANCE %s", bloc$seuil, seuil))
  if (!length(ff) || bloc$n_feuilles != length(ff))
    refuser("garde", sprintf("%.0f feuille(s) au releve, %d dans la reference", bloc$n_feuilles, length(ff)))
  if (nrow(f) != bloc$n_num || bloc$n_num_entete != bloc$n_num)
    refuser("garde", sprintf("%d ligne(s) lue(s) pour une part numerique annoncee de %.0f (entete %.0f)",
                             nrow(f), bloc$n_num, bloc$n_num_entete))
  if (anyDuplicated(f$chemin)) refuser("garde", "chemin liste plusieurs fois")
  idx <- match(f$chemin, names(ff))
  valeurs <- ff[idx]
  num <- vapply(valeurs, function(v) is.numeric(v) && length(v) == 1L, logical(1))
  attendu <- rep(NA_character_, length(idx))
  # Format de comparer_objets().
  attendu[num] <- trimws(formatC(as.numeric(unlist(valeurs[num], use.names = FALSE)), digits = 10, format = "g"))
  faux <- which(is.na(attendu) | attendu != f$reference)
  if (length(faux)) {
    refuser("garde", sprintf(paste0("valeur de reference differente du .rds (ou chemin absent) sur %d ",
                                    "ligne(s), dont %s : releve et references ne sont pas du meme etat"),
                             length(faux), f$chemin[faux[1L]]))
    return(fin())
  }
  # Ecart et mesure recalcules : reference du .rds, valeur du poste a dix chiffres.
  r_ref <- vapply(idx, function(i) as.numeric(ff[[i]]), numeric(1))
  v_poste <- as.numeric(f$obtenu); e_imp <- as.numeric(f$ecart)
  relatif <- abs(r_ref) > TOLERANCE
  den <- ifelse(relatif, abs(r_ref), 1)
  tol_e <- 1e-9 * (abs(v_poste) + abs(r_ref)) / den + 1e-3 * e_imp
  incoherent <- !is.finite(v_poste) | abs(abs(v_poste - r_ref) / den - e_imp) > tol_e |
    f$mesure != ifelse(relatif, "relatif", "absolu")
  if (any(incoherent))
    refuser("garde", sprintf("ecart ou mesure imprime incoherent avec les valeurs sur %d ligne(s), dont %s",
                             sum(incoherent), f$chemin[which(incoherent)[1L]]))
  au_dela <- as.numeric(f$ecart) >= TOLERANCE
  if (sum(au_dela) != bloc$n_au_dela)
    refuser("garde", sprintf("%d ligne(s) au seuil ou au-dela pour %.0f annoncee(s) par la synthese",
                             sum(au_dela), bloc$n_au_dela))
  refusee <- bloc$n_au_dela > 0 || bloc$n_non_num > 0 || bloc$n_noeuds > 0
  if ((bloc$titre == "BASCULE REFUSEE") != refusee)
    refuser("garde", "titre du cas incoherent avec sa synthese")
  if (bloc$ecart_max != formatC(max(c(0, e_imp)), format = "e", digits = 3))
    refuser("garde", sprintf("ecart maximal de la synthese (%s) different de celui des lignes", bloc$ecart_max))
  if (bloc$n_non_num == 0 && bloc$n_noeuds == 0) {
    # Texte des lignes REFUS de comparer_references.R, par sa propre fonction.
    motif_refus <- refus_bascule(list(numerique = data.frame(ecart = rep(Inf, bloc$n_au_dela)),
                                      non_numerique = data.frame(mesure = character(0)),
                                      structure = character(0)))
    if (!identical(bloc$refus, if (length(motif_refus)) paste("REFUS :", motif_refus) else character(0)))
      refuser("garde", "lignes REFUS absentes, en trop ou alterees")
  }

  # Point 1.
  if (bloc$n_non_num != bloc$n_non_num_entete)
    refuser("garde", "part non numerique : entete et synthese differents")
  if (max(bloc$n_non_num, bloc$n_non_num_entete) > 0)
    refuser("1", sprintf("part non numerique non vide : %.0f feuille(s)",
                         max(bloc$n_non_num, bloc$n_non_num_entete)))
  if (bloc$n_noeuds > 0 || bloc$structure)
    refuser("1", sprintf("structure differente : %.0f noeud(s)", bloc$n_noeuds))

  # Point 2.
  par_final <- au_dela & grepl("^parametre_final\\$", f$chemin)
  if (any(par_final))
    refuser("2", paste("feuille de parametre_final au-dela du seuil :",
                       paste(f$chemin[par_final], collapse = ", ")))
  r <- repro$cas[[nom]]
  if (!is.null(r)) {
    sigma <- as.numeric(ref$parametre_final$sigma_usp)
    if (length(sigma) != 1L || !isTRUE(ecart_feuille(sigma, r$sigma)$conforme))
      refuser("2", sprintf("sigma_USP non conforme : poste %.10f, reference %.10f", r$sigma, sigma))
    # Coherence des deux sorties (deux executions du meme poste).
    if (r$seuil != seuil) refuser("garde", "seuil de test_reproductibilite.R different de TOLERANCE")
    if (r$n_feuilles != length(ff)) refuser("garde", "test_reproductibilite.R : nombre de feuilles different")
    if (bloc$n_non_num == 0 && bloc$n_noeuds == 0) {
      if (r$n_ecarts != bloc$n_au_dela || (r$etat == "CONFORME") != (bloc$n_au_dela == 0))
        refuser("garde", sprintf(paste0("sorties incoherentes : test_reproductibilite.R %s avec %.0f ecart(s), ",
                                        "comparer_references.R %.0f au-dela du seuil"),
                                 r$etat, r$n_ecarts, bloc$n_au_dela))
      if (r$n_diff != bloc$n_num)
        refuser("garde", sprintf(paste0("sorties incoherentes : %.0f feuille(s) non identique(s) pour ",
                                        "test_reproductibilite.R, %.0f pour comparer_references.R"),
                                 r$n_diff, bloc$n_num))
      if (r$ecart_max != bloc$ecart_max)
        refuser("garde", sprintf("sorties incoherentes : ecart maximal %s et %s", r$ecart_max, bloc$ecart_max))
      imprimables <- sprintf("%s [%s] : %s -> %s (ecart %s)", f$chemin, f$mesure, f$reference, f$obtenu,
                             f$ecart)[au_dela]
      if (!all(gsub(" {2,}", " ", detail) %in% imprimables))
        refuser("garde", "entree ECHEC : feuille absente des ecarts au-dela du seuil de la comparaison")
    }
  }

  # Point 3 : p Monte-Carlo listee, meme sous le seuil.
  mc <- grepl("^tests\\[\\[[0-9]+\\]\\]\\$p_(mc|min_mc)$|^bootstrap\\$p_(mc|min_mc)(\\[|$)|^lr_delta\\$borne[01]\\$p_mc$",
              f$chemin)
  for (i in which(grepl("^tests\\[\\[[0-9]+\\]\\]\\$p_retenue$", f$chemin))) {
    nature <- ref$tests[[as.integer(sub("^tests\\[\\[([0-9]+)\\]\\].*$", "\\1", f$chemin[i]))]]$nature_p
    if (length(nature) != 1L || is.na(nature))
      refuser("3", paste("p_retenue listee sans nature_p dans la reference :", f$chemin[i]))
    else if (startsWith(nature, "Monte-Carlo")) mc[i] <- TRUE
  }
  if (!identical(ref$metadata$permutation_pente$methode, "enumeration"))
    mc <- mc | f$chemin == "metadata$permutation_pente$p_bilateral"
  if (any(mc))
    refuser("3", sprintf("%d p Monte-Carlo listee(s) au seuil 0, dont %s", sum(mc), f$chemin[which(mc)[1L]]))
  p_autre <- au_dela & !mc &
    grepl(paste0("^tests\\[\\[[0-9]+\\]\\]\\$p_(exacte|asymptotique|retenue|min)$|",
                 "^bootstrap\\$(B_effectif|p_mc_regime)(\\[|\\$|$)|",
                 "^metadata\\$permutation_pente\\$p_bilateral$"), f$chemin)
  if (any(p_autre))
    refuser("3", paste("p-value, B_effectif ou p_mc_regime au-dela du seuil :",
                       paste(f$chemin[p_autre], collapse = ", ")))

  # Point 5 : toutes les feuilles au-dela du seuil sont listees ; celles deja
  # refusees au point 2 ou 3 n'y sont pas comptees une seconde fois.
  t5 <- NULL
  if (any(au_dela)) {
    t5 <- do.call(rbind, lapply(which(au_dela), function(i) feuille_au_dela(nom, f[i, ], vue, f)))
    mauvaises <- t5$statut != "admise" & !(par_final | mc | p_autre)[au_dela]
    for (i in which(mauvaises)) refuser("5", paste(t5$chemin[i], ":", t5$statut[i]))
  }
  fin(t5)
}

# Juge un releve (sortie de lire_releve()) contre les vues de references des
# cas attendus. Renvoie list(accepte, sha, motifs (data.frame cas, point,
# motif ; cas "-" pour le releve entier), points (matrice point x cas),
# au_dela (tableau du point 5, NULL si aucune feuille), avertissements,
# unitaires (sortie de lire_unitaires(), NULL si le fichier est illisible)).
# fichiers : voir lire_unitaires(), sans valeur par defaut.
juger_releve <- function(releve, vues, cas = names(CAS), fichiers) {
  motifs <- list()
  avertissements <- character(0)
  refuser <- function(nom, point, texte)
    motifs[[length(motifs) + 1L]] <<- data.frame(cas = rep(nom, length(texte)), point = rep_len(point, length(texte)),
                                                 motif = texte, stringsAsFactors = FALSE)
  if (!length(cas)) refuser("-", "garde", "aucun cas a juger (comparaison vide)")
  for (k in names(releve))
    if (!is.null(releve[[k]]$motif)) refuser("-", "garde", paste(FICHIERS_RELEVE[[k]], ":", releve[[k]]$motif))

  codes <- list(sha = NA_character_)
  if (is.null(releve$codes$motif)) {
    codes <- lire_codes(releve$codes$lignes)
    if (length(codes$motifs)) refuser("-", "releve", codes$motifs)
    avertissements <- c(avertissements, codes$avertissements)
  }
  # Bilan de la batterie unitaire (issue #706).
  unit <- NULL
  if (is.null(releve$unitaires)) {
    refuser("-", "unitaire", paste(FICHIERS_RELEVE[["unitaires"]], ": fichier absent"))
  } else if (is.null(releve$unitaires$motif)) {
    unit <- lire_unitaires(releve$unitaires$lignes, fichiers)
    avertissements <- c(avertissements, unit$avertissements)
    if (length(unit$motifs))
      refuser("-", "unitaire", paste(FICHIERS_RELEVE[["unitaires"]], ":", unit$motifs))
  }
  cmp <- lire_comparer(releve$comparer$lignes)
  rep <- lire_repro(releve$repro$lignes)
  if (length(cmp$motifs)) refuser("-", "garde", paste(FICHIERS_RELEVE[["comparer"]], ":", cmp$motifs))

  # Exactement les cas attendus, une fois chacun, dans les deux sorties.
  verifier_cas <- function(noms, ou) {
    for (nom in setdiff(cas, noms)) refuser(nom, "garde", paste("cas absent de", ou))
    for (nom in setdiff(noms, cas)) refuser(nom, "garde", paste("cas inattendu dans", ou))
    for (nom in unique(noms[duplicated(noms)])) refuser(nom, "garde", paste("cas en double dans", ou))
  }
  verifier_cas(names(cmp$blocs), FICHIERS_RELEVE[["comparer"]])
  verifier_cas(names(rep$cas), FICHIERS_RELEVE[["repro"]])
  if (length(rep$motifs)) refuser("-", "garde", paste(FICHIERS_RELEVE[["repro"]], ":", rep$motifs))
  if (!is.null(rep$n_ok) && rep$n_ok != length(cas))
    refuser("-", "garde", sprintf("bilan OK sur %.0f cas au lieu de %d", rep$n_ok, length(cas)))

  # Derniere ligne de test_reproductibilite.R : sortie non coupee.
  repro_entiere <- !length(rep$motifs)
  if (is.na(rep$fin)) {
    if (isTRUE(codes$sha %in% SHA_SANS_FIN)) {
      avertissements <- c(avertissements, paste0(
        "batterie anterieure a la ligne \"FIN : n echec(s)\" (SHA de la liste fermee) : la coupure de la ",
        "fin de ", FICHIERS_RELEVE[["repro"]], " n'est pas detectee"))
    } else {
      repro_entiere <- FALSE
      refuser("-", "garde", "derniere ligne \"FIN : n echec(s)\" absente : sortie tronquee")
    }
  } else if (rep$fin != length(rep$entrees)) {
    repro_entiere <- FALSE
    refuser("-", "garde", sprintf("ligne FIN : %.0f echec(s) annonce(s), %d entree(s) lue(s)",
                                  rep$fin, length(rep$entrees)))
  }

  # Point 4.
  if (length(rep$deux_appels))
    refuser("-", "4", paste("volet identical() en echec :", trimws(rep$deux_appels)))
  nom_entree <- sub(" : .*$", "", rep$entrees)
  message_entree <- sub("^\\S+ : ", "", rep$entrees)
  autres <- message_entree != "ecart a la reference" &
    !grepl("deux appels a graine identique diff", message_entree)
  if (any(autres))
    refuser("-", "garde", paste("echec de test_reproductibilite.R autre qu'un ecart a la reference :",
                                rep$entrees[autres]))
  # Detail de chaque "ecart a la reference" : ses lignes de feuilles.
  detail <- list()
  for (k in which(message_entree == "ecart a la reference")) {
    nom <- nom_entree[k]; r <- rep$cas[[nom]]
    if (is.null(r)) next
    if (!detail_complet(rep$details[[k]], r)) {
      refuser(nom, "garde", "lignes de detail absentes, incompletes ou non reconnues apres l'ecart a la reference")
      next
    }
    detail[[nom]] <- rep$details[[k]][1L + seq_len(min(r$n_ecarts, formals(resumer_comparaison)$n_max))]
  }
  non_conformes <- names(rep$cas)[vapply(rep$cas, function(x) x$etat == "NON CONFORME", logical(1))]
  if (!setequal(non_conformes, nom_entree[message_entree == "ecart a la reference"]))
    refuser("-", "garde", "test_reproductibilite.R : cas NON CONFORME et entrees ECHEC differents")

  # Codes de sortie coherents avec les sorties.
  lisibles <- Filter(function(b) is.null(b$erreur), cmp$blocs)
  refus_attendu <- any(vapply(lisibles, function(b) b$n_au_dela > 0 || b$n_non_num > 0 || b$n_noeuds > 0,
                              logical(1)))
  if (refus_attendu != cmp$bilan_refus)
    refuser("-", "garde", "bilan BASCULE REFUSEE absent ou en trop : sortie tronquee ou alteree")
  resume_attendu <- unlist(lapply(seq_along(cmp$blocs), function(k) {
    l <- cmp$blocs[[k]]$refus
    if (length(l)) paste0("  ", names(cmp$blocs)[k], " : ", sub("^REFUS : ", "", l))
  }))
  if (length(lisibles) == length(cmp$blocs) && !identical(cmp$resume, as.character(resume_attendu)))
    refuser("-", "garde", "bilan BASCULE REFUSEE different des lignes REFUS des cas")
  if (!is.null(codes$code_comparer) && codes$code_comparer != as.integer(refus_attendu))
    refuser("-", "releve", "code de sortie de comparer_references.R incoherent avec sa sortie")
  if (!is.null(codes$code_repro) && codes$code_repro != as.integer(rep$echec))
    refuser("-", "releve", "code de sortie de test_reproductibilite.R incoherent avec sa sortie")

  au_dela <- list()
  points <- matrix("non juge", nrow = length(LIBELLES_POINTS), ncol = length(cas),
                   dimnames = list(names(LIBELLES_POINTS), cas))
  for (nom in cas) {
    bloc <- cmp$blocs[[nom]]
    if (is.null(bloc)) next
    j <- juger_cas(nom, bloc, vues[[nom]], rep, detail[[nom]])
    if (!is.null(j$motifs)) refuser(nom, j$motifs$point, j$motifs$motif)
    au_dela[[nom]] <- j$au_dela
    if (!is.null(bloc$erreur) || is.null(vues[[nom]]) ||
        any(grepl("pas du meme etat", j$motifs$motif))) next
    points[c("1", "2", "3", "5"), nom] <- "tenu"
    if (is.null(j$au_dela)) points["5", nom] <- "sans objet"
    if (!is.null(rep$cas[[nom]]) && repro_entiere) points["4", nom] <- "tenu"
    for (p in intersect(j$motifs$point, names(LIBELLES_POINTS))) points[p, nom] <- "REFUSE"
    if (any(nom_entree == nom & grepl("deux appels", message_entree))) points["4", nom] <- "REFUSE"
  }
  m <- if (length(motifs)) do.call(rbind, motifs) else
    data.frame(cas = character(0), point = character(0), motif = character(0), stringsAsFactors = FALSE)
  # Accepte : aucun motif, et les cinq points juges pour chaque cas.
  list(accepte = nrow(m) == 0L && length(cas) > 0L && !any(points %in% c("non juge", "REFUSE")),
       sha = codes$sha, motifs = m, points = points, au_dela = do.call(rbind, unname(au_dela)),
       avertissements = avertissements, unitaires = unit)
}

# ---------------------------------------------------------------------------
#  Accord des references avec le SHA du releve
# ---------------------------------------------------------------------------

# Lecture de git dans racine : lignes de la sortie standard, NULL si la
# commande echoue ou si git est absent.
git_lecture <- function(racine, git) function(...) {
  o <- tryCatch(suppressWarnings(system2(git, c("-C", shQuote(racine), ...), stdout = TRUE, stderr = FALSE)),
                error = function(e) NULL)
  if (is.null(o) || !is.null(attr(o, "status"))) NULL else as.character(o)
}

# Fichiers tests/unitaires/test_*.R du SHA releve ; NULL si git ne peut pas les
# lister (SHA non releve ou inconnu, git absent), character(0) si le SHA n'en a
# aucun.
fichiers_unitaires <- function(sha, racine = RACINE, git = "git") {
  g <- git_lecture(racine, git)
  if (is.na(sha) || !identical(g("cat-file", "-t", sha), "commit")) return(NULL)
  # Echec de ls-tree (dossier absent du SHA) : liste vide, donc refus, et non
  # NULL, qui ne vaudrait qu'un avertissement.
  l <- g("ls-tree", "--name-only", paste0(sha, ":tests/unitaires"))
  as.character(l[grepl("^test_.*[.]R$", l)])
}

# Sans --references : tests/reference/ du SHA releve doit etre celui de HEAD et
# ne pas etre modifie. Renvoie list(motifs, verifie) ; verifie est FALSE quand
# l'accord ne peut pas etre etabli (git absent ou hors depot, SHA inconnu,
# `git status` en echec), et le motif, qui refuse le releve, donne le remede
# (issue #706).
controler_references <- function(sha, racine = RACINE, git = "git") {
  g <- git_lecture(racine, git)
  non_verifie <- function(m, remede)
    list(motifs = paste0(m, " : accord de tests/reference/ avec le SHA du releve non verifiable ; ", remede),
         verifie = FALSE)
  designer <- "juger avec les references de ce SHA (--references=<dossier>)"
  if (is.null(g("rev-parse", "--git-dir")))
    return(non_verifie("git indisponible ou hors depot", designer))
  if (!identical(g("cat-file", "-t", sha), "commit"))
    return(non_verifie(sprintf("SHA %s inconnu du depot (clone superficiel ?)", sha),
                       paste("git fetch --unshallow, ou", designer)))
  du_sha <- g("rev-parse", "--verify", "--quiet", paste0(sha, ":tests/reference"))
  de_head <- g("rev-parse", "--verify", "--quiet", "HEAD:tests/reference")
  etat <- g("status", "--porcelain", "--untracked-files=all", "--", "tests/reference")
  if (is.null(etat))
    return(non_verifie("git status en echec", paste("reparer le depot, ou", designer)))
  list(motifs = c(
    if (is.null(du_sha) || !identical(du_sha, de_head))
      sprintf(paste0("tests/reference/ du SHA %s differe de celui de HEAD : juger avec les references de ce ",
                     "SHA (--references)"), sha),
    if (length(etat)) "tests/reference/ modifie dans l'arbre de travail"), verifie = TRUE)
}

# Avec --references : quand git connait le SHA releve, chaque .rds designe doit
# etre, a l'octet, celui de <SHA>:tests/reference. SHA inconnu ou git absent :
# avertissement, sans motif. Renvoie list(motifs, avertissement).
controler_references_designees <- function(sha, fichiers_rds, racine = RACINE, git = "git") {
  g <- git_lecture(racine, git)
  if (!identical(g("cat-file", "-t", sha), "commit"))
    return(list(motifs = character(0), avertissement = sprintf(
      paste0("accord non verifie : SHA %s inconnu du depot ou git absent, les references designees ne sont ",
             "pas comparees a celles du SHA"), sha)))
  differe <- vapply(fichiers_rds, function(f) {
    du_sha <- g("rev-parse", "--verify", "--quiet", paste0(sha, ":tests/reference/", basename(f)))
    designe <- if (file.exists(f)) g("hash-object", "--no-filters", shQuote(normalizePath(f)))
    is.null(du_sha) || is.null(designe) || !identical(du_sha, designe)
  }, logical(1))
  list(motifs = if (any(differe))
    sprintf("--references differe de tests/reference/ du SHA %s sur %d fichier(s) : %s", sha, sum(differe),
            paste(basename(fichiers_rds)[differe], collapse = ", ")) else character(0),
    avertissement = NULL)
}

# Jugement d'un dossier de releve. references : dossier des .rds, ou NULL
# (tests/reference/ de racine) ; l'accord des references avec le SHA releve est
# controle par git dans les deux cas. Ajoute a juger_releve() les md5 des
# references (NULL sans --references quand git a verifie leur accord).
juger_dossier <- function(dossier, references = NULL, racine = RACINE, git = "git", cas = names(CAS)) {
  rep_ref <- if (is.null(references)) file.path(racine, "tests", "reference") else references
  releve <- lire_releve(dossier)
  sha <- if (is.null(releve$codes$motif)) lire_codes(releve$codes$lignes)$sha else NA_character_
  j <- juger_releve(releve, lire_vues(rep_ref, cas), cas, fichiers = fichiers_unitaires(sha, racine, git))
  rds <- file.path(rep_ref, basename(vapply(cas, chemin_reference, character(1))))
  verifie <- FALSE
  if (!is.na(j$sha)) {
    c_ref <- if (is.null(references)) controler_references(j$sha, racine, git) else
      controler_references_designees(j$sha, rds, racine, git)
    if (length(c_ref$motifs)) {
      j$motifs <- rbind(j$motifs, data.frame(cas = "-", point = "releve", motif = c_ref$motifs,
                                             stringsAsFactors = FALSE))
      j$accepte <- FALSE
    }
    j$avertissements <- c(j$avertissements, c_ref$avertissement)
    verifie <- is.null(references) && c_ref$verifie
  }
  if (!verifie) j$md5 <- stats::setNames(unname(tools::md5sum(rds)), basename(rds))
  j
}

imprimer_jugement <- function(j) {
  cat("SHA releve :", if (is.na(j$sha)) "(absent)" else j$sha, "\n")
  for (a in j$avertissements) cat("AVERTISSEMENT :", a, "\n")
  if (!is.null(j$md5)) {
    cat("md5 des references lues :\n")
    cat(sprintf("  %s %s\n", ifelse(is.na(j$md5), "(absent)", j$md5), names(j$md5)), sep = "")
  }
  u <- j$unitaires
  if (!is.null(u)) {
    if (!is.null(u$total))
      cat(sprintf("Batterie unitaire : %.0f assertions, %.0f echec(s), %d saut(s)\n", u$total[["n"]],
                  u$total[["echec"]], nrow(u$sauts)))
    for (i in seq_len(nrow(u$sauts)))
      cat(sprintf("  %s\n    %s\n", u$sauts$ligne[i],
                  if (is.na(u$sauts$raison[i])) "NON ADMIS" else paste("admis :", u$sauts$raison[i])))
  }
  cat("Points du critere de l'ADR 0006 :\n")
  for (p in names(LIBELLES_POINTS)) cat(sprintf("  %s. %s\n", p, LIBELLES_POINTS[[p]]))
  for (nom in colnames(j$points))
    cat(sprintf("%-18s %s\n", nom, paste0(rownames(j$points), ": ", j$points[, nom], collapse = " | ")))
  if (!is.null(j$au_dela)) {
    cat(sprintf("\nFeuilles au-dela du seuil %g : %d\n", TOLERANCE, nrow(j$au_dela)))
    for (i in seq_len(nrow(j$au_dela))) {
      t <- j$au_dela[i, ]
      cat(sprintf("  %s %s\n", t$cas, t$chemin))
      if (!is.na(t$statistique)) cat(sprintf("    statistique %s, ligne %d\n", t$statistique, t$ligne))
      cat(sprintf("    reference %s ; poste %s ; ecart %s (%s)\n", t$reference, t$poste, t$ecart, t$mesure))
      if (!is.na(t$observee))
        cat(sprintf("    observee %.10g (poste %.10g) ; derive / distance a l'observee %.2e\n",
                    t$observee, t$observee_poste, t$derive_sur_distance))
      cat("    ", t$statut, "\n", sep = "")
    }
    cat(paste0("  Ligne : ligne de la matrice bootstrap$stats_boot (a delta interieur, V3b : aussi de\n",
               "  z_boot_regime), et non de z_boot ni le numero de tirage b.\n"))
  }
  if (nrow(j$motifs)) {
    cat("\nMotifs de refus :\n")
    for (i in seq_len(nrow(j$motifs))) {
      m <- j$motifs[i, ]
      cat(sprintf("  - [%s] %s : %s\n", m$cas,
                  if (m$point %in% names(LIBELLES_POINTS)) paste("point", m$point) else m$point, m$motif))
    }
  }
  cat(sprintf("\nVERDICT : releve %s\n", if (j$accepte) "ACCEPTE" else "REFUSE"))
  invisible(j)
}

# ---------------------------------------------------------------------------
#  Programme principal : execute seulement par Rscript.
# ---------------------------------------------------------------------------

if (sys.nframe() == 0L) {
  code <- tryCatch({
    args <- commandArgs(trailingOnly = TRUE)
    rx <- "^--references="
    opt <- grep(rx, args, value = TRUE)
    reste <- args[!grepl(rx, args)]
    if (length(reste) != 1L || length(opt) > 1L || startsWith(reste[1L], "--"))
      stop("usage : Rscript tests/juger_batterie_windows.R <dossier du releve> [--references=<dossier>]")
    references <- if (length(opt)) sub(rx, "", opt) else NULL
    cat("Releve     :", reste, "\n")
    cat("References :", if (is.null(references)) DOSSIER_REF else references, "\n")
    j <- juger_dossier(reste, references)
    imprimer_jugement(j)
    if (j$accepte) 0L else 1L
  }, error = function(e) {
    cat("VERDICT : releve REFUSE (jugement impossible) :", conditionMessage(e), "\n")
    1L
  })
  quit(status = code)
}

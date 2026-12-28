###############################################################################
#  tests/unitaires/test_controle_doc_nd.R  --  CONTROLES DE CI SUR LA
#  DOCUMENTATION LATEX (branche ND, lot L0, issue #451)
#
#  Teste tests/controle_doc_nd.R sur des chaines et des fichiers construits en
#  memoire ou dans un dossier temporaire, sans lire docs/latex/ :
#    (a) motifs de la liste A : cas positifs (numero d'issue, ADR, Q-..., D1-...,
#        Mnn, sigle de branche, SHA, date de la vie du depot, decision du
#        mainteneur, nom d'agent, "jusqu'a cette issue") et cas negatifs
#        (QQ-plot, regle R14, M6, graine 20260831, fichier docs/tableaux/,
#        "valeurs issues du bootstrap", dates reglementaires 2015 et 2024,
#        \code{ND}, L-BFGS-B) ; liste B ; recouvrement de deux motifs d'un
#        meme id ; parties du document ; exception E3 (partie IV seulement) ;
#        exception sur mesure (perimee, levee, fenetre de lignes) ;
#    (b) plafond de pages : lecture d'un .aux synthetique, etendue, trois
#        verdicts (violation, a verifier, conforme), bornes, exception au
#        plafond (appliquee, perimee), budget en caracteres des exceptions
#        (#465), fiche indentee et decompte des fiches contre les labels du .aux,
#        repli sans labels -fin et sans .aux ;
#    (c) debordements : journal synthetique (Overfull hbox/vbox, borne de 1,5 pt) ;
#    (d) remplissage : marques et mots construits a la main (blanc, encadre
#        court coupe, titre, bandeau de section seul en bas de page, rubrique,
#        titre de fiche separe de la rubrique 1, pages en paysage), lecture d'un
#        fichier .remp, et passe de mesure reelle sur un petit document (pdflatex,
#        framed ; garde-fou du texte, dossier du document intact) ;
#    options : code de sortie sans et avec --bloquant (dont le code 2 d'un .aux
#    ou d'un .log absent, ou d'un .aux sans label -fin, #465 ; d'un seul label de fiche
#    absent ou illisible et d'un journal vide ou coupe, 8 m-4), arguments refuses.
#  L'etat reel du .tex n'est pas juge ici : c'est l'etape de la CI qui le
#  publie (avertissement jusqu'au lot L7).
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_controle_doc_nd.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
.script <- file.path(.dossier, "..", "controle_doc_nd.R")
nd <- new.env(parent = globalenv())
sys.source(.script, envir = nd)

motifs <- function(x, ...) nd$nd_motifs_de(x, ...)
# Chaines accentuees ecrites en \u pour ne pas dependre de la locale du fichier.
dec <- "d\u00e9cision du mainteneur"

# --- (a) Cas positifs : le motif attendu est detecte --------------------------------
verifier("A1 : issue~\\#169", "A1" %in% motifs("issue~\\#169"))
verifier("A1 : (\\#40, \\#55) enumeration", "A1" %in% motifs("voir \\#40, \\#55"))
verifier("A3 : ADR~0002", "A3" %in% motifs("ADR~0002"))
verifier("A5 : Q-D1-Fb-1", "A5" %in% motifs("Q-D1-Fb-1"))
verifier("A5 : Q-46-15", "A5" %in% motifs("Q-46-15"))
verifier("A6 : D1-Fb", "A6" %in% motifs("D1-Fb"))
verifier("A6 : D1-7", "A6" %in% motifs("la d\u00e9cision D1-7"))
verifier("A7 : M27", "A7" %in% motifs("M27"))
verifier("A8 : branche~Fk", "A8" %in% motifs("branche~Fk"))
verifier("A8 : branche~ND", "A8" %in% motifs("branche~ND"))
verifier("A8 : E2c isole", "A8" %in% motifs("la branche E2c"))
verifier("A11 : fee9968", "A11" %in% motifs("commit fee9968"))
verifier("A10 : 6~octobre 2026", "A10" %in% motifs("6~octobre 2026"))
verifier("A10 : le 6 octobre 2026 (espace entre jour et mois)", "A10" %in% motifs("le 6 octobre 2026"))
verifier("A10 : date en fin de ligne, annee 2026 a la ligne suivante", "A10" %in% motifs(c("la decision du 6 octobre", "2026 a ete prise")))
verifier("A10 negatif : date en fin de ligne suivie de 2015 a la ligne suivante",
         identical(motifs(c("publie le 17 janvier", "2015 au Journal officiel")), character(0)))
verifier("A10 negatif : date de l'annee 2015 avec espace", identical(motifs("du 17 janvier 2015"), character(0)))
verifier("A13 : decision du en fin de ligne, 9 octobre a la ligne suivante",
         "A13" %in% motifs(c("(issue~\\#1, d\u00e9cision du", "9~octobre)")) && identical(motifs(c("la d\u00e9cision du", "t\u00e9moin y est")), character(0)))
verifier("A13 : decision du 9 octobre (chiffre)", "A13" %in% motifs("d\u00e9cision du 9 octobre"))
verifier("A4 : \\code{docs/}\\allowbreak\\code{references/}", "A4" %in% motifs("\\code{docs/}\\allowbreak\\code{references/x.md}"))
verifier("A4 : docs/ suivi d'un retour a la ligne \\newline", "A4" %in% motifs("\\code{docs/}\\newline \\code{specifications/}"))
verifier("A4 negatif : \\code{docs/}\\allowbreak\\code{tableaux/} reste admis", identical(motifs("\\code{docs/}\\allowbreak\\code{tableaux/x.md}"), character(0)))
verifier("A8 negatif Unicode : Frequence, Frechet; positif Fk", identical(motifs("Fr\u00e9quence Fr\u00e9chet"), character(0)) && "A8" %in% motifs("branche Fk"))
verifier("A9 negatif Unicode : Opuse; positif Opus", identical(motifs("Opus\u00e9"), character(0)) && "A9" %in% motifs("le modele Opus"))
verifier("A10 : jour et mois sans annee", "A10" %in% motifs("le 6~octobre"))
verifier("A10 : 1\\textsuperscript{er}~octobre", "A10" %in% motifs("1\\textsuperscript{er}~octobre"))
verifier("A10 : 23/09/2026", "A10" %in% motifs("23/09/2026"))
verifier("A10 : 2026-10-08", "A10" %in% motifs("2026-10-08"))
verifier("A10 : ao\u00fbt", "A10" %in% motifs("12~ao\u00fbt 2026"))
verifier("A13 et A9 : decision du mainteneur",
         all(c("A13", "A9") %in% motifs(dec)))
verifier("A9 : \\code{actuary}", "A9" %in% motifs("\\code{actuary}"))
verifier("A9 : cas d'audit 176", "A9" %in% motifs("cas d'audit~176"))
verifier("A12 : jusqu'a cette issue", "A12" %in% motifs("jusqu'\u00e0 cette issue"))
verifier("A12 : le moteur de l'issue~, sans numero", "A12" %in% motifs("avant l'issue, un nom"))
verifier("A13 : visee par", "A13" %in% motifs("vis\u00e9e par"))
verifier("A2 : commentaire 6021758543 (espace) et commentaire~6021758543", all(c("A2") %in% motifs("commentaire 6021758543")) && "A2" %in% motifs("commentaire~6021758543"))
verifier("A14 : execution 39394706119, execution~39394706119, run 41886457559, actions/runs/41886457559",
         all(vapply(c("par l'ex\u00e9cution 39394706119 du", "ex\u00e9cution~39394706119", "le run 41886457559", "actions/runs/41886457559"),
                    function(x) "A14" %in% motifs(x), logical(1))))
verifier("A4 : CONTEXT.md, .github/, feuille-de-route, docs/specifications/",
         all(vapply(c("CONTEXT.md", ".github/ci.yml", "feuille-de-route", "docs/specifications/x.md"),
                    function(x) "A4" %in% motifs(x), logical(1))))
verifier("A4 : docs/suivi-documentation/ hors partie IV (sans exception)",
         "A4" %in% motifs("docs/suivi-documentation/I.md"))

# Faux negatifs de la liste A (#465) : chacun etait accepte avant le durcissement des motifs.
verifier("A1 : # non echappe dans un commentaire (% voir #452)", "A1" %in% motifs("% voir #452"))
verifier("A1 : # non echappe dans un commentaire apres du texte, numero a un chiffre",
         "A1" %in% motifs("texte % voir #7") && "A1" %in% motifs("\\emph{x} % cf. #452"))
verifier("A1 : # suivi d'au moins deux chiffres hors commentaire", "A1" %in% motifs("voir #452"))
verifier("A1 : (issue~452), issue 452, issues~12", all(vapply(c("(issue~452)", "l'issue 452", "issues~12"),
                                                           function(x) "A1" %in% motifs(x), logical(1))))
verifier("A1 : PR~459 et PR 459", "A1" %in% motifs("PR~459") && "A1" %in% motifs("PR 459"))
verifier("A1 : \\# 452 (espace), \\#~452, \\#\\,452 (espace fine)",
         all(vapply(c("\\# 452", "\\#~452", "\\#\\,452", "\\#\\;452"), function(x) "A1" %in% motifs(x), logical(1))))
verifier("A1 : le texte retenu d'un commentaire est le numero, pas le debut du commentaire",
         identical(nd$nd_chercher("a % voir #452", "Partie I", nd$MOTIFS_A)$texte[1L], "#452"))
verifier("A10 : mois et annee >= 2026 sans jour (en novembre 2026, novembre~2026, d\u00e9cembre 2030)",
         all(vapply(c("en novembre 2026", "novembre~2026", "d\u00e9cembre 2030"), function(x) "A10" %in% motifs(x), logical(1))))
verifier("A10 : mois en fin de ligne, annee 2026 a la ligne suivante", "A10" %in% motifs(c("en novembre", "2026 on")))
verifier("A10 negatif : mois et annee <= 2025 sans jour (novembre 2024, ao\u00fbt 2015)",
         identical(motifs("en novembre 2024, ao\u00fbt 2015"), character(0)))
verifier("A10 : 2026-11-06T10:00 (horodatage ISO)", "A10" %in% motifs("2026-11-06T10:00"))
verifier("A1 : Issue 452 et ISSUE~452 (casse indifferente pour issue), PR en majuscules seulement",
         "A1" %in% motifs("Issue 452") && "A1" %in% motifs("ISSUE~452") && identical(motifs("pr 12"), character(0)))
# Reprise de l'audit de R36 : faux positifs latents d'A1 et double comptage d'une date.
# #544, point 6 : le mot de definition ne compte qu'avant le premier % ; une definition de macro
# commentee n'est donc plus exemptee (son #1 est lu comme un numero, limite (i) d'A1).
verifier("A1 : definition de macro commentee (% \\newcommand{\\z}[1]{#1}), \\renewcommand, \\providecommand, \\def : relevee (#544, point 6)",
         all(vapply(c("% \\newcommand{\\z}[1]{#1}", "%\\renewcommand{\\z}[2]{#1 #2}", "% \\providecommand{\\z}[1]{#1}",
                     "% \\def\\z#1{#1}"), function(x) "A1" %in% motifs(x), logical(1))))
verifier("A1 : un commentaire sans definition de macro garde ses numeros (% cf. #1 de la liste), meme apres du texte",
         "A1" %in% motifs("% cf. #1 de la liste") && "A1" %in% motifs("\\emph{x} % \\newcommande #7"))
verifier("A1 negatif : ancre d'URL (\\url{https://ex.org/p#12}, \\href{https://ex.org/p#12}{x})",
         identical(motifs("\\url{https://ex.org/p#12}"), character(0)) &&
         identical(motifs("\\href{https://ex.org/p#12}{texte}"), character(0)))
verifier("A1 : un numero hors de l'argument de \\url, sur la meme ligne, reste detecte",
         "A1" %in% motifs("\\url{https://ex.org/p#12} et voir #452"))
verifier("A10 : \"6~novembre 2026\" est une seule occurrence (chevauchement fusionne), texte retenu entier",
         identical(nd$nd_chercher("Mesure du 6~novembre 2026 ici", "Partie I", nd$MOTIFS_A)$texte, "6~novembre 2026") &&
         identical(nd$nd_chercher("le 6 novembre 2026", "Partie I", nd$MOTIFS_A)$texte, "6 novembre 2026") &&
         identical(nd$nd_chercher("1\\textsuperscript{er}~novembre 2026", "Partie I", nd$MOTIFS_A)$texte,
                   "1\\textsuperscript{er}~novembre 2026"))
verifier("A10 : deux dates distinctes sur une ligne restent deux occurrences",
         nrow(nd$nd_chercher("du 6~novembre 2026 au 9~novembre 2026", "Partie I", nd$MOTIFS_A)) == 2L)
verifier("recouvrement : deux occurrences qui se touchent sans se chevaucher restent deux (\\#12\\#13), une qui en contient une autre n'en fait qu'une",
         identical(nd$nd_chercher("\\#12\\#13", "Partie I", nd$MOTIFS_A)$texte, c("\\#12", "\\#13")) &&
         nrow(nd$nd_chercher("\\#12 \\#13", "Partie I", nd$MOTIFS_A)) == 2L &&
         identical(nd$nd_chercher("issue~\\#12", "Partie I", nd$MOTIFS_A[1L])$texte, "\\#12"))

# --- Seconde reprise de R36 (#465) : A1, A12 ----------------------------------------------------
v <- nd$nd_verdict_fiche
.def_ligne <- c("\\newcommand{\\pct}[1]{#10\\,\\%}", "\\renewcommand{\\z}[2]{#12}", "\\NewDocumentCommand{\\z}{m}{#10}",
                "\\newenvironment{e}[1]{\\begin{x}#12}{}", "\\DeclareDocumentCommand{\\z}{m}{#10}", "\\gdef\\z#1{#12}")
verifier("A1 negatif : ligne de definition de macro, #1 suivi d'un chiffre (#10), toutes les formes de definition",
         all(vapply(.def_ligne, function(x) identical(motifs(x), character(0)), logical(1))))
verifier("A1 : deux numeros dans un meme commentaire, les deux relevees (% voir #1 et #2)",
         identical(nd$nd_chercher("% voir #1 et #2", "Partie I", nd$MOTIFS_A)$texte, c("#1", "#2")))
verifier("A1 : commentaire ouvert apres \\\\ (fin\\\\% voir #7), non apres \\% (pourcent litteral)",
         "A1" %in% motifs("fin\\\\% voir #7") && identical(motifs("remise de 5\\% voir #7"), character(0)))
verifier("A1 : % voir #7 \\def releve (le mot de definition ne precede pas le #)",
         "A1" %in% motifs("% voir #7 \\def") && "A1" %in% motifs("% voir #452 \\newcommand"))
verifier("A1 negatif : commentaires d'une definition de macro (\\newenvironment{fiche}[1]{% #1 = titre, \\NewDocumentCommand ... % #1, suite de definition)",
         all(vapply(c("\\newenvironment{fiche}[1]{% #1 = titre", "\\NewDocumentCommand{\\z}{m}{#1} % #1 est le titre",
                      "  \\textbf{#1} % rappel : #2 est le corps"), function(x) identical(motifs(x), character(0)), logical(1))))
verifier("A1 negatif : % encode dans un argument d'URL, hors commentaire (\\url{https://ex.org/a%20b#1})",
         identical(motifs("\\url{https://ex.org/a%20b#1}"), character(0)) &&
         identical(motifs("\\href{https://ex.org/a%20b#12}{texte}"), character(0)))
verifier("A1 : commentaire apres un argument d'URL relu (\\url{https://ex.org/a%20b#1} % voir #452)",
         identical(nd$nd_chercher("\\url{https://ex.org/a%20b#1} % voir #452", "Partie I", nd$MOTIFS_A)$texte, "#452"))
# #544 (revue S8, m1) : le % d'un argument de \url ou de \href n'ouvre pas de commentaire pour la
# regle de definition (.ligne_definition), comme pour la regex 3 : la definition qui suit reste active.
verifier("A1 negatif : definition de macro apres un % encode dans un \\url, un \\href (#544 m1)",
         identical(motifs("\\url{https://ex.org/a%20b}\\newcommand{\\z}[1]{#12}"), character(0)) &&
         identical(motifs("\\href{https://ex.org/a%20b}{lien} \\def\\z#1{#10}"), character(0)) &&
         identical(motifs("\\url{https://ex.org/a%20b} \\newenvironment{e}[1]{% #1 = titre"), character(0)))
verifier("A1 : un vrai commentaire apres l'URL ouvre le commentaire, la definition qui suit ne compte pas (#544 m1)",
         identical(nd$nd_chercher("\\url{https://ex.org/a%20b} % \\newcommand{\\z}[1]{#12}", "Partie I", nd$MOTIFS_A)$texte, "#12") &&
         identical(nd$nd_chercher("\\href{https://ex.org/a%20b}{lien} a % \\def\\z#1{#10}", "Partie I", nd$MOTIFS_A)$texte, c("#1", "#10")) &&
         identical(nd$nd_chercher("a % \\url{x} \\newcommand{\\z}[1]{#12}", "Partie I", nd$MOTIFS_A)$texte, "#12"))
verifier("A1 limite connue : \\verb|%| n'est pas lu comme un % litteral (\\verb|%| \\newcommand{\\z}[1]{#12} est relevee ; aucun \\verb dans le document, #544 m1)",
         "A1" %in% motifs("\\verb|%| \\newcommand{\\z}[1]{#12}"))
verifier("A1 limite connue : un # a un chiffre en commentaire est lu comme un numero (% le parametre #1 est le titre)",
         "A1" %in% motifs("% le parametre #1 est le titre"))
verifier("A1 : issue / PR et son numero sur deux lignes (fenetre de deux lignes)",
         "A1" %in% motifs(c("avant l'issue", "452 reste")) && "A1" %in% motifs(c("voir la PR", "459")))
verifier("A12 : l'issue suivie d'un numero relevee par A1 seul (l'issue 452, l'issue~452, l'issue~\\#452, l'issue \\# 452)",
         all(vapply(c("l'issue 452", "l'issue~452", "l'issue~\\#452", "l'issue \\# 452", "l'issue #452"),
                    function(x) { m <- motifs(x); "A1" %in% m && !("A12" %in% m) }, logical(1))))
verifier("A12 : l'issue sans numero reste relevee", "A12" %in% motifs("avant l'issue, un nom") && "A12" %in% motifs("l'issue~: voir"))

# --- #544, points 5 a 8 : limites de detection relevees par l'audit de R36 ------------------------
# Point 6 : le mot de definition ne compte qu'avant le premier % non echappe.
verifier("#544-6 : % \\newcommand{\\x}{#1} ancien code, issue #452 releve #1 et #452 (le commentaire n'est plus saute)",
         identical(nd$nd_chercher("% \\newcommand{\\x}{#1} ancien code, issue #452", "Partie I", nd$MOTIFS_A)$texte, c("#1", "#452")))
verifier("#544-6 : texte \\emph{x} % \\renewcommand{\\x}{#1}, voir #452 : #452 releve",
         "#452" %in% nd$nd_chercher("\\emph{x} % \\renewcommand{\\x}{#1}, voir #452", "Partie I", nd$MOTIFS_A)$texte)
verifier("#544-6 negatif : definition active avec son commentaire (\\newcommand{\\z}[1]{#1} % voir #452) : ligne de definition, rien n'est lu",
         identical(motifs("\\newcommand{\\z}[1]{#1} % voir #452"), character(0)))
verifier("#544-6 negatif : \\newenvironment{fiche}[1]{% #1 = titre et \\def\\z#1{% #12 : mot de definition avant le %, # apres",
         identical(motifs("\\newenvironment{fiche}[1]{% #1 = titre"), character(0)) &&
         identical(motifs("\\def\\z#1{% #12"), character(0)))
verifier("#544-6 negatif : \\% litteral ne ferme pas la partie code (\\% \\newcommand{\\z}[1]{#12} : ligne de definition)",
         identical(motifs("\\% \\newcommand{\\z}[1]{#12}"), character(0)))
verifier("#544-6 : le # d'un mot de definition en commentaire releve a deux chiffres aussi (% \\def\\z#1{#12})",
         "A1" %in% motifs("% \\def\\z#1{#12}"))
verifier("#544-6 : \\\\ n'echappe pas le % (a\\\\% \\newcommand{\\z}[1]{#1} : commentaire, releve)",
         "A1" %in% motifs("a\\\\% \\newcommand{\\z}[1]{#1}"))
verifier("#544-6 : un mot de definition apres un # sans # ensuite ne fait pas une ligne de definition (voir #452 \\def\\z)",
         "A1" %in% motifs("voir #452 \\def\\z"))
verifier("#544-6 negatif : \\definecolor n'est pas un mot de definition (\\definecolor{x}{rgb}{0,0,0} voir #452 releve)",
         "A1" %in% motifs("\\definecolor{x}{rgb}{0,0,0} voir #452"))

# Point 5 : lecture lineaire de la ligne de definition ; une erreur de PCRE est une erreur.
.long_def <- function(n, fin) paste0(strrep("\\def ", n %/% 5L), fin)
verifier("#544-5 : ligne de 19 009 caracteres de \\def repetes, # a la fin : ligne de definition, aucune erreur PCRE, aucune occurrence",
         identical(tryCatch(motifs(.long_def(19000L, "voir #452")), error = function(e) "ERREUR"), character(0)))
verifier("#544-5 : meme ligne, # en tete et \\def ensuite (19 009 caracteres) : #452 releve (l'ancienne forme rendait -1)",
         identical(tryCatch(nd$nd_chercher(paste0("voir #452", .long_def(19000L, "")), "Partie I", nd$MOTIFS_A)$texte,
                            error = function(e) "ERREUR"), "#452"))
verifier("#544-5 : lignes de 100 000 caracteres (\\def sans # ; \\def % repetes puis #452 ; \\\\\\% repetes puis #452), aucune erreur PCRE",
         identical(tryCatch(motifs(.long_def(100000L, "x")), error = function(e) "ERREUR"), character(0)) &&
         identical(tryCatch(motifs(paste0(strrep("% \\def ", 14000L), "x #452")), error = function(e) "ERREUR"), "A1") &&
         identical(tryCatch(motifs(paste0(strrep("\\\\\\%", 25000L), "x #452")), error = function(e) "ERREUR"), "A1"))
.rx_pcre <- "(*UCP)^(?:a+)+$"      # retour arriere catastrophique : "match limit exceeded" sur 41 caracteres
.x_pcre <- paste0(strrep("a", 40L), "b")
e_pcre <- tryCatch(nd$nd_gregexpr(.rx_pcre, c("sans objet", .x_pcre), "motif X, regex 1"), error = function(e) e)
verifier("#544-5 : nd_gregexpr leve une erreur de classe nd_erreur_pcre sur 'match limit exceeded' (l'avertissement de gregexpr, lui, ne leve rien)",
         inherits(e_pcre, "nd_erreur_pcre") &&
         identical(suppressWarnings(gregexpr(.rx_pcre, .x_pcre, perl = TRUE)[[1L]][1L]), -1L))
verifier("#544-5 : le message de l'erreur nomme le motif, la regex et la ligne en cause (ligne 2)",
         inherits(e_pcre, "nd_erreur_pcre") && grepl("motif X, regex 1", conditionMessage(e_pcre), fixed = TRUE) &&
         grepl("ligne 2", conditionMessage(e_pcre), fixed = TRUE) && grepl("match limit exceeded", conditionMessage(e_pcre), fixed = TRUE))
verifier("#544-5 : nd_gregexpr sans erreur rend le resultat de gregexpr, inchange",
         identical(nd$nd_gregexpr("b", c("abc", "xyz"), "t"), gregexpr("b", c("abc", "xyz"), perl = TRUE)))
verifier("#544-5 : nd_chercher laisse monter l'erreur PCRE d'un motif (jamais 'aucune occurrence')",
         inherits(tryCatch(nd$nd_chercher(.x_pcre, "Partie I", list(list(id = "X", regex = .rx_pcre))), error = function(e) e), "nd_erreur_pcre"))
verifier("#544-5 : une zone d'exception qui echoue sous PCRE leve aussi l'erreur (nd_appliquer_exceptions)",
         inherits(tryCatch(nd$nd_appliquer_exceptions(
           data.frame(ligne = 1L, partie = "Partie I", motif = "A4", debut = 1L, fin = 1L, texte = "a", stringsAsFactors = FALSE),
           .x_pcre, list(list(id = "EX", motifs = "A4", zone = .rx_pcre, fenetre = 1L, parties = NULL, actif = TRUE, raison = "t"))),
           error = function(e) e), "nd_erreur_pcre"))

# Lecture du message (m4) : numero de l'element = dernier entier du message, quelle que soit la langue.
d_en <- nd$nd_diagnostic_pcre("PCRE error\n\t'match limit exceeded'\n\tfor element 12")
d_fr <- nd$nd_diagnostic_pcre("Erreur PCRE\n\t'match limit exceeded'\n\tpour l'élément 3")
verifier("#544-5 : nd_diagnostic_pcre lit le numero de l'element dans le message anglais (12) et dans un message simule en francais (3)",
         identical(d_en$ligne, 12L) && identical(d_fr$ligne, 3L))
verifier("#544-5 : un message PCRE sans entier final donne une ligne NA (l'erreur est levee quand meme, sans numero de ligne)",
         is.na(nd$nd_diagnostic_pcre("PCRE error 'match limit exceeded'")$ligne) && !is.null(nd$nd_diagnostic_pcre("PCRE error 'x' 12 puis texte")))
verifier("#544-5 : \"PCRE JIT compilation error\" (R continue sans JIT) et un avertissement sans PCRE ne sont pas des erreurs",
         is.null(nd$nd_diagnostic_pcre("PCRE JIT compilation error\n\t'no more memory'")) &&
         is.null(nd$nd_diagnostic_pcre("erreur de compilation PCRE JIT\n\t'no more memory'")) &&
         is.null(nd$nd_diagnostic_pcre("input string 1 is invalid in this locale")))
# nd_gregexpr sur des avertissements simules : gregexpr est masque dans l'environnement du script charge.
.gregexpr_simule <- function(msg) {
  nd$gregexpr <- function(...) { warning(msg, call. = FALSE); base::gregexpr(...) }
  on.exit(rm("gregexpr", envir = nd))
  tryCatch(list(valeur = withCallingHandlers(nd$nd_gregexpr("b", c("abc", "xyz"), "t"), warning = function(w) { assign("vu", TRUE, envir = environment(.gregexpr_simule)); invokeRestart("muffleWarning") })),
           error = function(e) list(erreur = e))
}
vu <- FALSE
r_fr <- .gregexpr_simule("Erreur PCRE\n\t'match limit exceeded'\n\tpour l'élément 2")
verifier("#544-5 : avertissement PCRE simule en francais ('pour l'element 2') : erreur nd_erreur_pcre qui nomme la ligne 2",
         inherits(r_fr$erreur, "nd_erreur_pcre") && grepl("ligne 2", conditionMessage(r_fr$erreur), fixed = TRUE))
vu <- FALSE
r_jit <- .gregexpr_simule("PCRE JIT compilation error\n\t'no more memory'")
verifier("#544-5 : avertissement 'PCRE JIT compilation error' simule : pas d'erreur, le resultat de gregexpr est rendu, l'avertissement suit son cours",
         is.null(r_jit$erreur) && identical(r_jit$valeur, gregexpr("b", c("abc", "xyz"), perl = TRUE)) && isTRUE(vu))
verifier("#544-5 : le masque de gregexpr est retire de l'environnement du script charge",
         !exists("gregexpr", envir = nd, inherits = FALSE))

# Point 7 : fenetre de deux lignes d'A1 bornee a la locution.
verifier("#544-7 : \"a l'issue\" en fin de ligne, \"8 annees\" en tete de la suivante : ni A1 ni A12",
         identical(motifs(c("à l'issue", "8 années")), character(0)) &&
         identical(motifs(c("à~l'issue", "8 années")), character(0)) &&
         identical(motifs(c("À l'issue", "8 années")), character(0)))
verifier("#544-7 : \"avant l'issue\" / \"452 reste\" et \"voir la PR\" / \"459\" restent releves par A1 (fenetre de deux lignes gardee hors locution)",
         "A1" %in% motifs(c("avant l'issue", "452 reste")) && "A1" %in% motifs(c("voir la PR", "459")) &&
         "A1" %in% motifs(c("des issues", "452 et 453")) && "A1" %in% motifs(c("ISSUE", "12")))
verifier("#544-7 : la locution sur une seule ligne reste lue par la regex 4 (\"a l'issue 452\" : A1, detection inchangee)",
         "A1" %in% motifs("à l'issue 452"))
verifier("#544-7 negatif : \"a l'issue\" / \"du calcul\" et \"a l'issue de\" en fin de ligne : aucun motif",
         identical(motifs(c("à l'issue", "du calcul")), character(0)) && identical(motifs(c("à l'issue de", "la procédure")), character(0)))

verifier("#544-7 : plusieurs espaces dans la locution (\"a  l'issue\", trois espaces, ~ puis espace) / \"8 annees\" : ni A1 ni A12",
         all(vapply(c("à  l'issue", "à   l'issue", "à~ l'issue", "À l'issue"), function(x)
           identical(motifs(c(x, "8 années")), character(0)), logical(1))))
verifier("#544-7 : \"a l'issue\" / \"12 mois\" (nombre a deux chiffres) : aucun motif ; \"a l'issue\" / \"452 reste\", \"452\" et \"1000 repetitions\" : A1 seul (une occurrence, pas de A12)",
         identical(motifs(c("à l'issue", "12 mois")), character(0)) &&
         identical(nd$nd_chercher(c("à l'issue", "452 reste"), rep("Partie I", 2L), nd$MOTIFS_A)$motif, "A1") &&
         identical(nd$nd_chercher(c("à l'issue", "452"), rep("Partie I", 2L), nd$MOTIFS_A)$motif, "A1") &&
         identical(nd$nd_chercher(c("à  l'issue", "1000 répétitions"), rep("Partie I", 2L), nd$MOTIFS_A)$motif, "A1"))
verifier("#544-7 : \"voila l'issue\" / \"8 annees\" : ce n'est pas la locution (mot en \"a\" non isole), A1 relevee comme avant",
         "A1" %in% motifs(c("voilà l'issue", "8 années")))
# Pluriel : "issues?" possessif, sans retour arriere sur "issue" (#544, m5).
verifier("#544-7 : \"a l'issues\" / \"452\" (pluriel, numero a trois chiffres en ligne suivante) : A1 seul, une occurrence",
         identical(motifs(c("à l'issues", "452")), "A1") &&
         identical(nd$nd_chercher(c("à l'issues", "452"), rep("Partie I", 2L), nd$MOTIFS_A)$motif, "A1") &&
         identical(motifs(c("à~l'issues", "452 reste")), "A1") && identical(motifs(c("À l'issues", "452")), "A1") &&
         identical(motifs(c("à  l'issues", "1000 répétitions")), "A1"))
verifier("#544-7 : \"a l'issues\" / nombre d'un ou deux chiffres, ou sans nombre : aucun motif (comme le singulier) ; sur une ligne, \"a l'issues 452\" : A1",
         identical(motifs(c("à l'issues", "12 mois")), character(0)) && identical(motifs(c("à l'issues", "8 années")), character(0)) &&
         identical(motifs(c("à l'issues de", "452")), character(0)) && identical(motifs(c("à l'issues", "du calcul")), character(0)) &&
         identical(motifs("à l'issues 452"), "A1"))

# Point 8 : A1 et A12 apparies sur deux lignes, jamais comptes ensemble.
.m8 <- function(x) nd$nd_chercher(x, rep("Partie I", length(x)), nd$MOTIFS_A)
verifier("#544-8 : \"l'issue\" en fin de ligne, son numero en tete de la suivante : une seule occurrence, d'A1 (plus d'A12)",
         identical(.m8(c("avant l'issue", "452 reste"))$motif, "A1") && identical(.m8(c("avant l'issue", "\\#452"))$motif, "A1") &&
         identical(.m8(c("avant l'issue", "#452"))$motif, "A1") && identical(.m8(c("l'issue", "~452"))$motif, "A1"))
verifier("#544-8 : \"l'issue\" en fin de ligne sans numero a la suivante reste releve par A12 seul (avant l'issue / un nom ; derniere ligne)",
         identical(.m8(c("avant l'issue", "un nom"))$motif, "A12") && identical(.m8("avant l'issue")$motif, "A12"))
verifier("#544-8 : l'appariement ne compte que les occurrences de la ligne : le numero seul en tete de la 2e ligne ne fait aucun motif (452 reste)",
         identical(motifs(c("un texte", "452 reste")), character(0)))
verifier("#544-8 : \"l'issue\" / \"de ...\" ou \"du ...\" a la ligne suivante : exception de A12 lue aussi par-dessus le retour a la ligne",
         identical(motifs(c("avant l'issue", "de calcul")), character(0)) && identical(motifs(c("avant l'issue", "du calcul")), character(0)))
verifier("#544-8 : la phrase sur une seule ligne : l'issue 452 = A1 seul, l'issue seule = A12 seul (comptes inchanges)",
         identical(.m8("l'issue 452")$motif, "A1") && identical(.m8("avant l'issue, un nom")$motif, "A12"))
verifier("#544-8 : \"cette issue\" en fin de ligne suivie d'un nombre reste releve par A12 (regex 1, sans fenetre) ; A1 n'y lit que le numero apres \"issue\"",
         identical(sort(.m8(c("cette issue", "452"))$motif), c("A1", "A12")))

# Exception E4 de CONVENTIONS.md section 5 : dates et numeros reglementaires, hors motifs par
# construction. Cas negatifs de chaque forme de la liste (les cinq premieres sont aussi dans la
# liste `negatifs` plus bas), seules et dans une phrase.
.e4 <- c("17~janvier 2015", "14~novembre 2024", "25.3.2015", "30.1.2027", "18.2.2026", "10.11.2026", "12.11.2026",
         "2015/35", "2019/981", "2015/498", "2026/269", "EIOPA-BoS-14/178", "EIOPA-BoS-25/249")
verifier("E4 negatif : chaque date ou numero reglementaire de la liste, seul, ne releve aucun motif de la liste A",
         all(vapply(.e4, function(x) identical(motifs(x), character(0)), logical(1))))
verifier("E4 negatif : dans une phrase (règlement délégué (UE) 2026/269 du 18.2.2026, applicable au 30.1.2027 ; avis du 10.11.2026 et du 12.11.2026 ; orientations EIOPA-BoS-25/249)",
         identical(motifs(c("le règlement délégué (UE) 2026/269 du 18.2.2026, applicable au 30.1.2027,",
                            "modifie le règlement 2015/35 (JOUE du 17~janvier 2015, 2019/981, 2015/498) ; avis de",
                            "l'ACPR des 10.11.2026 et 12.11.2026 aux orientations EIOPA-BoS-25/249 et EIOPA-BoS-14/178.")),
                   character(0)))
verifier("E4 : les autres dates restent relevees (10/11/2026, 6~novembre 2026, novembre~2026, 2026-11-10) : l'exception ne couvre que les formes de la liste",
         all(vapply(c("10/11/2026", "6~novembre 2026", "novembre~2026", "2026-11-10"), function(x) "A10" %in% motifs(x), logical(1))))

# --- Verdict avec exception : jamais plus severe que sans exception (#465) ----------------------
.rang <- function(x) if (grepl("^conforme", x)) 1L else if (grepl("^a verifier", x)) 2L else 3L
.grille <- expand.grid(etendue = c(NA, 1:5), car = c(0L, 5000L, 10500L, 10501L, 11999L, 12000L, 12001L, 15004L, 25000L), stringsAsFactors = FALSE)
verifier("verdict avec exception (plafond 3, budget 12 000) jamais plus severe que sans exception, sur toute la grille etendue x caracteres",
         all(vapply(seq_len(nrow(.grille)), function(i) {
           e <- as.integer(.grille$etendue[i]); k <- .grille$car[i]
           .rang(v(e, k, 3L, budget_accorde = 12000L)) <= .rang(v(e, k))
         }, NA)))
verifier("verdict : fiche d'une page a 15 004 caracteres sous une exception de budget 14 990 = conforme (exception perimee, aucun effet); 3 pages = violation",
         identical(v(1L, 15004L, 3L, budget_accorde = 14990L), "conforme") &&
         identical(v(3L, 15004L, 3L, budget_accorde = 14990L), "violation") &&
         identical(v(3L, 14990L, 3L, budget_accorde = 14990L), "conforme (exception)") &&
         identical(v(NA_integer_, 15004L, 3L, budget_accorde = 14990L), "a verifier (sans pages)"))
verifier("A7 : decision M171 (trois chiffres), M100", "A7" %in% motifs("decision M171") && "A7" %in% motifs("M100"))

# --- (a) Cas negatifs : aucun motif de la liste A -----------------------------------------
negatifs <- c(
  "QQ-plot", "r\u00e8gle~R14", "M6", "20260831", "20260901",
  "docs/tableaux/20261008-issue220-pitman.md", "docs/tableaux/20260930-issue116-grille.tsv",
  "valeurs issues du bootstrap", "17~janvier 2015", "17~janvier~2015", "14~novembre 2024",
  "14 novembre 2024", "25.3.2015", "r\u00e8glement 2015/35", "EIOPA-BoS-14/178",
  "\\code{ND}", "\\code{annee,ND}", "L-BFGS-B", "AR(1)", "constat~C6", "J1 et J2",
  "\\annee", "Exercice 2026", "1961", "\u00e0 l'issue du calcul", "l'issue de la proc\u00e9dure",
  "mod\u00e8le d'effacee", "$0{,}1138150042$", "ex\u00e9cution du calcul", "ex\u00e9cutions de 1000 r\u00e9plications", "1.0000000000000011",
  "Fr\u00e9quence", "Fr\u00e9chet", "Opus\u00e9", "la d\u00e9cision du t\u00e9moin", "d\u00e9cision du jeu de contr\u00f4le",
  "ex\u00e9cution~12", "6021758543", "run de 200 r\u00e9plications", "0,99999899999999997124", "tests/reference/", "R/engine.R", "app.R",
  # parametres de macro du preambule (#1 a #9) : jamais un numero d'issue (#465)
  "\\newcommand{\\code}[1]{\\texttt{\\small #1}}", "\\def\\usp@coupe#1#2{%", "{\\color{greenline}\\selectfont #1\\par}",
  "\\textcolor{financeblue}{\\textbf{#1}} --- #2", "\\# des colonnes", "le num\u00e9ro \\# est un symbole",
  "mars", "M1 \u00e0 M6", "M5")
for (x in negatifs)
  verifier(paste0("negatif : ", x), identical(motifs(x), character(0)))

# --- Liste B ------------------------------------------------------------------------------------
.b <- function(x) nd$nd_chercher(x, rep("Partie I", length(x)), nd$MOTIFS_B)$motif
verifier("B1 : auparavant", "B1" %in% .b("Auparavant non; mais auparavant oui"))
verifier("B2 et B12 : d\u00e9sormais, commit", all(c("B2", "B12") %in% .b("d\u00e9sormais, au commit")))
verifier("B11 : dur\u00e9e ... ~s", "B11" %in% .b("dur\u00e9e $2\\,256$~s"))
verifier("liste B : pas de faux positif sur un texte neutre", length(.b("Texte neutre sur la statistique.")) == 0L)
verifier("liste B ne produit rien de la liste A", identical(motifs("auparavant, commit"), character(0)))

# --- Recouvrement, comptage et parties ---------------------------------------------------------
.occ <- function(x, partie = "Partie I") nd$nd_chercher(x, rep(partie, length(x)), nd$MOTIFS_A)
verifier("\\code{actuary} compte une seule occurrence de A9 (recouvrement)",
         sum(.occ("\\code{actuary}")$motif == "A9") == 1L)
verifier("deux numeros d'issue sur une ligne : deux occurrences de A1",
         sum(.occ("issues~\\#12 et~\\#13")$motif == "A1") == 2L)
.tex_p <- c("\\newcommand{\\partie}[2]{x}", "avant", "\\partie{Partie I}{A}", "p1",
            "\\partie{Partie II}{B}", "p2", "\\partie{Partie III}{C}", "p3",
            "\\partie{Partie IV}{D}", "p4", "\\partie{Annexe}{E}", "p5")
verifier("parties : preambule puis chaque \\partie{...}",
         identical(nd$nd_parties(.tex_p),
                   c("Preambule", "Preambule", "Partie I", "Partie I", "Partie II", "Partie II",
                     "Partie III", "Partie III", "Partie IV", "Partie IV", "Annexe", "Annexe")))
r <- nd$nd_controle_motifs(c("\\partie{Partie III}{C}", "issue~\\#7", "\\partie{Partie IV}{D}",
                             "issue~\\#8 et ADR~0001"), exceptions = list())
.t <- nd$nd_table_motifs(r$a, nd$MOTIFS_A)
verifier("nd_controle_motifs : decompte par motif et par partie",
         .t[.t$motif == "A1", "occurrences"] == 2L && .t[.t$motif == "A1", "Partie III"] == 1L &&
         .t[.t$motif == "A1", "Partie IV"] == 1L && .t[.t$motif == "A3", "Partie IV"] == 1L &&
         .t[.t$motif == "A2", "occurrences"] == 0L)

# --- Exceptions : E3, perimee, levee, fenetre ----------------------------------------------
# L'exception transitoire E7 est retiree au lot L1 (#452) : le moteur ne cite plus
# aucun numero d'issue ; E3, E10 (date figee, lot L7) et E11 (date de consultation, #607)
# forment la liste par defaut.
exc <- nd$exceptions_motifs_defaut()
verifier("liste par defaut : E3, E10 et E11 (E7 retiree au lot L1)",
         identical(vapply(exc, `[[`, character(1), "id"), c("E3", "E10", "E11")) &&
         identical(vapply(nd$EXCEPTIONS_MOTIFS, `[[`, character(1), "id"), c("E3", "E10", "E11")) &&
         !exists("E7_TRANSITOIRE", envir = nd, inherits = FALSE) &&
         !exists("nd_zones_moteur", envir = nd, inherits = FALSE))
verifier("E3 : docs/suivi-documentation/ exempte en partie IV",
         identical(motifs("docs/suivi-documentation/IV.md", exceptions = exc, partie_unique = "Partie IV"),
                   character(0)))
for (p in c("Partie I", "Partie II", "Partie III", "Annexe", "Preambule"))
  verifier(paste0("E3 : docs/suivi-documentation/ refuse en ", p),
           "A4" %in% motifs("docs/suivi-documentation/IV.md", exceptions = exc, partie_unique = p))
verifier("E3 : un autre chemin de docs/ reste refuse en partie IV",
         "A4" %in% motifs("docs/specifications/x.md", exceptions = exc, partie_unique = "Partie IV"))
verifier("E10 : ligne de definition de \\datedoc exemptee au preambule",
         identical(motifs("\\newcommand{\\datedoc}{6~novembre 2026}", exceptions = exc, partie_unique = "Preambule"),
                   character(0)))
.l10 <- "\\newcommand{\\datedoc}{6~novembre 2026}"
.b10 <- nd$nd_appliquer_exceptions(nd$nd_chercher(.l10, "Preambule", nd$MOTIFS_A), .l10, exc)$bilan
verifier("E10 : la ligne de definition de \\datedoc compte une seule occurrence exemptee (chevauchement fusionne)",
         identical(.b10$n[.b10$id == "E10"], 1L))
verifier("E10 : une date ecrite hors de la ligne de \\datedoc reste refusee au preambule",
         "A10" %in% motifs("\\newcommand{\\autredate}{6~novembre 2026}", exceptions = exc, partie_unique = "Preambule"))
for (p in c("Partie I", "Partie IV", "Annexe"))
  verifier(paste0("E10 : la ligne de \\datedoc refusee en ", p),
           "A10" %in% motifs("\\newcommand{\\datedoc}{6~novembre 2026}", exceptions = exc, partie_unique = p))
# E11 (#607) : date de consultation des sources, calquee sur E10.
.l11 <- "\\newcommand{\\dateconsultation}{19~novembre 2026}"
verifier("E11 : ligne de definition de \\dateconsultation exemptee au preambule",
         identical(motifs(.l11, exceptions = exc, partie_unique = "Preambule"), character(0)))
.b11 <- nd$nd_appliquer_exceptions(nd$nd_chercher(.l11, "Preambule", nd$MOTIFS_A), .l11, exc)$bilan
verifier("E11 : la ligne de definition de \\dateconsultation compte une seule occurrence exemptee, E10 aucune",
         identical(.b11$n[.b11$id == "E11"], 1L) && identical(.b11$n[.b11$id == "E10"], 0L))
verifier("E11 : une date ecrite hors de la ligne de \\dateconsultation reste refusee au preambule",
         "A10" %in% motifs("\\newcommand{\\autredate}{19~novembre 2026}", exceptions = exc, partie_unique = "Preambule") &&
         "A10" %in% motifs("\\newcommand{\\dateconsultation}{19~novembre 2026} puis 20~novembre 2026",
                           exceptions = exc, partie_unique = "Preambule") &&
         "A10" %in% motifs("Sources consultees le 19~novembre 2026", exceptions = exc, partie_unique = "Preambule"))
verifier("E11 : une autre macro que \\dateconsultation (\\renewcommand, \\datedocbis) reste refusee au preambule",
         "A10" %in% motifs("\\renewcommand{\\dateconsultation}{19~novembre 2026}", exceptions = exc, partie_unique = "Preambule") &&
         "A10" %in% motifs("\\newcommand{\\dateconsultationbis}{19~novembre 2026}", exceptions = exc, partie_unique = "Preambule"))
verifier("E10 n'exempte pas la ligne de \\dateconsultation (exceptions separees : E10 seule la refuse)",
         "A10" %in% motifs(.l11, exceptions = exc[vapply(exc, `[[`, character(1), "id") == "E10"], partie_unique = "Preambule"))
verifier("E11 n'exempte pas la ligne de \\datedoc (E11 seule la refuse)",
         "A10" %in% motifs("\\newcommand{\\datedoc}{6~novembre 2026}",
                           exceptions = exc[vapply(exc, `[[`, character(1), "id") == "E11"], partie_unique = "Preambule"))
for (p in c("Partie I", "Partie IV", "Annexe"))
  verifier(paste0("E11 : la ligne de \\dateconsultation (seconde definition hors preambule) refusee en ", p),
           "A10" %in% motifs(.l11, exceptions = exc, partie_unique = p))
verifier("ancienne chaine de E7 : un numero d'issue dans une phrase du moteur est refuse",
         "A1" %in% motifs("Restituee en diagnostic par decision (issue \\#299) : aucun verdict", exceptions = exc))
.bilan <- function(x, exceptions) {
  parties <- nd$nd_parties(x)
  nd$nd_appliquer_exceptions(nd$nd_chercher(x, parties, nd$MOTIFS_A), x, exceptions)$bilan
}
b <- .bilan(c("rien a signaler", "texte neutre"), exc)
verifier("E3, E10 et E11 (regles permanentes) en attente quand rien n'est a exempter", identical(b$statut, c("en attente", "en attente", "en attente")))
b <- .bilan(c("\\partie{Partie IV}{D}", "docs/suivi-documentation/IV.md"), exc)
verifier("exception appliquee : E3 compte une occurrence",
         identical(b$statut[b$id == "E3"], "appliquee") && identical(b$n[b$id == "E3"], 1L))
.ex <- function(actif = TRUE, fenetre = 1L)
  list(list(id = "EX", motifs = "A1", zone = "phrase[~\\s]+admise[~\\s]+\\(issue[~\\s]+\\\\#9\\)",
            fenetre = fenetre, parties = NULL, actif = actif, raison = "test"))
b <- .bilan("phrase admise (issue~\\#9)", .ex(actif = FALSE))
verifier("exception levee : statut 'levee', jamais perimee", identical(b$statut, "levee"))
verifier("exception levee : l'occurrence reste un motif",
         "A1" %in% motifs("phrase admise (issue~\\#9)", exceptions = .ex(actif = FALSE)))
verifier("exception a fenetre de deux lignes : zone coupee par un retour a la ligne, reconnue",
         identical(motifs(c("phrase admise", "(issue~\\#9)"), exceptions = .ex(fenetre = 2L)), character(0)) &&
         "A1" %in% motifs(c("phrase admise", "(issue~\\#9)"), exceptions = .ex(fenetre = 1L)))
verifier("exception : un numero d'issue hors de la zone, sur la meme ligne, reste refuse",
         identical(motifs("voir issue~\\#5 ; phrase admise (issue~\\#9)", exceptions = .ex()), "A1"))
b <- .bilan("issue~\\#9", list(list(id = "EX", motifs = "A1", zone = "ne correspond a rien",
                                    parties = NULL, actif = TRUE, raison = "test")))
verifier("exception sur mesure qui n'exempte rien : perimee", identical(b$statut, "PERIMEE"))
b <- .bilan("issue~\\#9 (cas admis)", list(list(id = "EX", motifs = "A1", zone = "issue~\\\\#9",
                                                parties = NULL, actif = TRUE, raison = "test")))
verifier("exception sur mesure qui exempte une occurrence : appliquee", identical(b$statut, "appliquee") && b$n == 1L)

# --- (b) Verdicts du plafond de pages ------------------------------------------------------------
v <- nd$nd_verdict_fiche
verifier("verdict : 3 pages et 12 000 caracteres = violation", identical(v(3L, 12000L), "violation"))
verifier("verdict : 3 pages et 9 000 caracteres = a verifier", identical(v(3L, 9000L), "a verifier"))
verifier("verdict : 2 pages et 20 000 caracteres = conforme", identical(v(2L, 20000L), "conforme"))
verifier("verdict : 1 page = conforme", identical(v(1L, 30000L), "conforme"))
verifier("verdict : bornes 10 500 (a verifier) et 10 501 (violation) a 3 pages",
         identical(v(3L, 10500L), "a verifier") && identical(v(3L, 10501L), "violation"))
verifier("verdict : 5 pages et source courte = a verifier", identical(v(5L, 4000L), "a verifier"))
verifier("verdict avec exception (plafond 3) : 3 pages conforme, 4 pages violation",
         identical(v(3L, 20000L, 3L), "conforme (exception)") && identical(v(4L, 20000L, 3L), "violation"))
# Budget en caracteres d'une exception (#465) : fiche:foc etait a 14 990 pour 15 000.
verifier("verdict avec exception et budget : dans le budget = conforme (exception); au-dela = violation (la fiche en etait une sans l'exception)",
         identical(v(3L, 14990L, 3L, budget_accorde = 15000L), "conforme (exception)") &&
         identical(v(3L, 15000L, 3L, budget_accorde = 15000L), "conforme (exception)") &&
         identical(v(3L, 15001L, 3L, budget_accorde = 15000L), "violation") &&
         identical(v(2L, 15001L, 3L, budget_accorde = 15000L), "conforme") &&
         identical(v(NA_integer_, 15001L, 3L, budget_accorde = 15000L), "a verifier (sans pages)"))
verifier("verdict : budget sans exception (plafond NA) ignore; exception sans budget (NA) : non controle",
         identical(v(3L, 20000L, budget_accorde = 15000L), "violation") &&
         identical(v(3L, 99999L, 3L), "conforme (exception)") &&
         identical(v(3L, 99999L, 3L, budget_accorde = NA_integer_), "conforme (exception)"))
verifier("verdict sans pages : caracteres seuls, jamais une violation",
         identical(v(NA_integer_, 20000L), "a verifier (sans pages)") &&
         identical(v(NA_integer_, 5000L), "conforme (sans pages)"))

# --- (b) .aux synthetique et etendue ---------------------------------------------------------------
fiche_tex <- function(lab, n) c(sprintf("\\begin{fiche}{Fiche %s}", lab), sprintf("\\label{fiche:%s}", lab),
                                strrep("x", n), "\\end{fiche}")
tex_b <- c("\\partie{Partie II}{Cadre}", fiche_tex("proc", 100),
           "\\partie{Partie III}{Fiches}", fiche_tex("a", 12000), fiche_tex("b", 9000),
           fiche_tex("c", 500), fiche_tex("d", 15000),
           "\\partie{Partie IV}{Validation}", fiche_tex("e", 20000))
dir_b <- tempfile("nd_"); dir.create(dir_b)
aux_complet <- c("\\relax", "\\newlabel{fiche:1}{{3.1}{8}{Proc}{subsection.3.1}{}}",
                 "\\newlabel{fiche:1-fin}{{3.1}{8}{}{subsection.3.1}{}}",
                 "\\newlabel{fiche:2}{{4.1}{10}{Titre {avec} accolades}{subsection.4.1}{}}",
                 "\\newlabel{fiche:2-fin}{{4.1}{12}{}{subsection.4.1}{}}",
                 "\\newlabel{fiche:3}{{4.2}{12}{B}{subsection.4.2}{}}",
                 "\\newlabel{fiche:3-fin}{{4.2}{14}{}{subsection.4.2}{}}",
                 "\\newlabel{fiche:4}{{4.3}{14}{C}{subsection.4.3}{}}",
                 "\\newlabel{fiche:4-fin}{{4.3}{14}{}{subsection.4.3}{}}",
                 "\\newlabel{fiche:5}{{4.4}{15}{D}{subsection.4.4}{}}",
                 "\\newlabel{fiche:5-fin}{{4.4}{15}{}{subsection.4.4}{}}",
                 "\\newlabel{fiche:6}{{5.1}{50}{E}{subsection.5.1}{}}",
                 "\\newlabel{fiche:6-fin}{{5.1}{60}{}{subsection.5.1}{}}",
                 "\\newlabel{sec:autre}{{2}{3}{x}{section.2}{}}")
f_aux <- file.path(dir_b, "complet.aux"); writeLines(aux_complet, f_aux)
aux <- nd$nd_lire_aux(f_aux)
verifier("nd_lire_aux : seuls les labels fiche: sont lus, avec leur page",
         identical(aux$label[aux$label == "fiche:2"], "fiche:2") && aux$page[aux$label == "fiche:2"] == 10L &&
         aux$page[aux$label == "fiche:2-fin"] == 12L && !any(grepl("sec:", aux$label)) && nrow(aux) == 12L)
verifier("nd_lire_aux : fichier absent = NULL", is.null(nd$nd_lire_aux(file.path(dir_b, "absent.aux"))))
res <- nd$nd_controle_pages(tex_b, aux, exceptions = list())
f <- res$fiches
verifier("pages : seules les fiches de la partie III sont examinees (a, b, c, d)",
         identical(f$label, paste0("fiche:", c("a", "b", "c", "d"))))
verifier("pages : etendue = fin - debut + 1", identical(f$etendue, c(3L, 3L, 1L, 1L)))
verifier("pages : caracteres de \\begin a \\end inclus",
         identical(f$caracteres, vapply(list(fiche_tex("a", 12000), fiche_tex("b", 9000), fiche_tex("c", 500),
                                             fiche_tex("d", 15000)),
                                        function(z) as.integer(sum(nchar(z) + 1L)), integer(1))))
verifier("pages : les trois verdicts (violation, a verifier, conforme)",
         identical(f$verdict, c("violation", "a verifier", "conforme", "conforme")))
verifier("pages : aucun avis quand le .aux est complet", length(res$avis) == 0L)

# Repli sans labels -fin, puis sans .aux.
f_sans_fin <- file.path(dir_b, "sans_fin.aux")
writeLines(grep("-fin", aux_complet, fixed = TRUE, invert = TRUE, value = TRUE), f_sans_fin)
res2 <- nd$nd_controle_pages(tex_b, nd$nd_lire_aux(f_sans_fin), exceptions = list())
verifier("repli sans labels -fin : avis, caracteres seuls, aucune violation",
         length(res2$avis) == 1L && grepl("-fin", res2$avis, fixed = TRUE) &&
         identical(res2$fiches$verdict, c("a verifier (sans pages)", "conforme (sans pages)",
                                          "conforme (sans pages)", "a verifier (sans pages)")) &&
         all(is.na(res2$fiches$etendue)))
res3 <- nd$nd_controle_pages(tex_b, NULL, exceptions = list())
verifier("repli sans .aux : avis, memes verdicts que sans labels -fin",
         length(res3$avis) == 1L && grepl(".aux", res3$avis, fixed = TRUE) &&
         identical(res3$fiches$verdict, res2$fiches$verdict))

# Exceptions au plafond.
res4 <- nd$nd_controle_pages(tex_b, aux, exceptions = list(
  list(label = "fiche:a", pages = 3L, raison = "test"),
  list(label = "fiche:c", pages = 3L, raison = "test"),
  list(label = "fiche:absente", pages = 3L, raison = "test"),
  list(label = "fiche:3", pages = 3L, raison = "test (numero automatique)")))
verifier("exception au plafond : appliquee (conforme (exception)) sur la fiche a, 3 pages accordees",
         identical(res4$fiches$verdict[1L], "conforme (exception)"))
verifier("exception au plafond designee par son numero automatique (fiche:3 = fiche b)",
         identical(res4$fiches$verdict[2L], "conforme (exception)"))
verifier("exception au plafond periee : fiche conforme sans elle, ou introuvable",
         identical(res4$exceptions$statut,
                   c("appliquee", "PERIMEE (conforme sans exception)",
                     "PERIMEE (fiche introuvable en partie III)", "appliquee")))
res_b <- nd$nd_controle_pages(tex_b, aux, exceptions = list(
  list(label = "fiche:a", pages = 3L, caracteres = 12000L, raison = "test"),     # 12 004 caracteres, 3 pages : depasse
  list(label = "fiche:b", pages = 3L, caracteres = 12000L, raison = "test"),     # 9 004 caracteres, 3 pages : tient
  list(label = "fiche:d", pages = 3L, caracteres = 14990L, raison = "test")))   # 15 004 caracteres, 1 page : exception perimee
verifier("exception au plafond : budget tenu = conforme (exception); depasse = violation (fiche en violation sans l'exception)",
         identical(res_b$fiches$verdict, c("violation", "conforme (exception)", "conforme", "conforme")) &&
         identical(res_b$exceptions$caracteres, c(12000L, 12000L, 14990L)) &&
         identical(res_b$fiches$budget_accorde, c(12000L, 12000L, NA, 14990L)))
verifier("exception au plafond : fiche d'une page au budget depasse = exception PERIMEE ET verdict conforme (jamais l'une sans l'autre)",
         identical(res_b$exceptions$statut, c("appliquee", "appliquee", "PERIMEE (conforme sans exception)")) &&
         identical(res_b$fiches$verdict[4L], "conforme"))
# Aucune fiche en partie III : pas de plantage (paste0("fiche:", integer(0)) valait "fiche:").
res_0 <- tryCatch(nd$nd_controle_pages(c("\\partie{Partie II}{P}", fiche_tex("p", 50), "\\partie{Partie III}{F}", "texte"),
                                       data.frame(label = c("fiche:1", "fiche:1-fin"), page = c(8L, 8L), stringsAsFactors = FALSE)),
                  error = function(e) e)
verifier("pages : aucune fiche en partie III (exceptions par defaut), aucun plantage, exceptions toutes introuvables",
         !inherits(res_0, "error") && nrow(res_0$fiches) == 0L &&
           all(grepl("^PERIMEE [(]fiche introuvable", res_0$exceptions$statut)) && nrow(res_0$exceptions) == length(nd$EXCEPTIONS_PLAFOND))
verifier("exception au plafond sans champ caracteres : budget non controle (NA), comportement inchange",
         all(is.na(res4$exceptions$caracteres)) && identical(res4$fiches$verdict[1L], "conforme (exception)"))
# Budget ecrit une seule fois dans le script (#475) : champ `caracteres`, entier ; la raison
# stockee ne le porte pas, le texte "source au plus N caracteres" est construit a l'impression.
verifier("EXCEPTIONS_PLAFOND : chaque exception porte un budget entier en caracteres, et sa raison stockee ne porte pas le nombre",
         all(vapply(nd$EXCEPTIONS_PLAFOND, function(e)
           is.integer(e$caracteres) && length(e$caracteres) == 1L && !is.na(e$caracteres) && !grepl("source au plus", e$raison, fixed = TRUE),
           NA)))
verifier("nd_raison_imprimee : budget construit depuis `caracteres` (milliers separes par une espace), raison seule si budget non controle",
         identical(nd$nd_raison_imprimee("motif", 13000L), "motif ; source au plus 13 000 caracteres") &&
         identical(nd$nd_raison_imprimee("motif", 15500L), "motif ; source au plus 15 500 caracteres") &&
         identical(nd$nd_raison_imprimee("motif", 900L), "motif ; source au plus 900 caracteres") &&
         identical(nd$nd_raison_imprimee("motif", NA_integer_), "motif"))
.imp_pages <- capture.output(nd$nd_imprimer_pages(res_0))
verifier("nd_imprimer_pages : la raison imprimee de chaque exception finit par 'source au plus N caracteres', N lu dans `caracteres`",
         all(vapply(nd$EXCEPTIONS_PLAFOND, function(e) {
           l <- grep(paste0("^  ", e$label, " : "), .imp_pages, value = TRUE, fixed = FALSE)
           length(l) == 1L && endsWith(l, sprintf("; source au plus %s caracteres", format(e$caracteres, big.mark = " ", trim = TRUE)))
         }, NA)))
verifier("regle imprimee du controle (b) : cite le critere du budget en caracteres des exceptions, avec les seuils lus dans les constantes",
         any(grepl("budget accorde en caracteres", .imp_pages, fixed = TRUE)) &&
         any(grepl(sprintf("source > %d caracteres", nd$SEUIL_CARACTERES_PLAFOND), .imp_pages, fixed = TRUE)) &&
         identical(sum(startsWith(.imp_pages, "Regle :")), 1L) && identical(sub("\n$", "", nd$nd_texte_regle_pages()), grep("^Regle :", .imp_pages, value = TRUE)))
# Le budget du controle est celui de la colonne Budget de CONVENTIONS.md (section 1) : lu, non recopie.
conv <- file.path(.dossier, "..", "..", "docs", "latex", "CONVENTIONS.md")
if (file.exists(conv)) {
  l_conv <- readLines(conv, warn = FALSE, encoding = "UTF-8")
  rg <- regmatches(l_conv, regexec("^ *[|] `([^`]+)` [|] 3 pages, \u2264 ([0-9 ]+) caract", l_conv))
  rg <- Filter(length, rg)
  budgets_conv <- stats::setNames(as.integer(gsub("[^0-9]", "", vapply(rg, `[`, "", 3L))), vapply(rg, `[`, "", 2L))
  budgets_ctl <- stats::setNames(vapply(nd$EXCEPTIONS_PLAFOND, function(e) e$caracteres, 1L),
                                 vapply(nd$EXCEPTIONS_PLAFOND, `[[`, "", "label"))
  verifier("EXCEPTIONS_PLAFOND : labels et budgets identiques a la liste des exceptions de CONVENTIONS.md (section 1)",
           length(budgets_conv) > 0L && setequal(names(budgets_conv), names(budgets_ctl)) &&
             identical(budgets_ctl[names(budgets_conv)], budgets_conv))
}
verifier("EXCEPTIONS_PLAFOND : quatre fiches de L4, huit de L5 et une de L6, 3 pages accordees, raison non vide",
         identical(vapply(nd$EXCEPTIONS_PLAFOND, `[[`, "", "label"),
                   c("fiche:student-pente", "fiche:foc", "fiche:rosner-esd", "fiche:ic-bootstrap",
                     "mw:m1", "mw:m1a", "mw:m1c", "mw:m1d", "mw:m1id", "mw:m2bp", "mw:m2b", "mw:m3cal", "mw:m4gr")) &&
           all(vapply(nd$EXCEPTIONS_PLAFOND, function(e) identical(e$pages, 3L), NA)) &&
           all(vapply(nd$EXCEPTIONS_PLAFOND, function(e) is.character(e$raison) && length(e$raison) == 1L && nzchar(e$raison), NA)))
# Fiche indentee (#465) : comptee, sans decaler l'appariement avec les labels fiche:N.
tex_ind <- c("\\partie{Partie III}{F}", fiche_tex("a", 50), paste0("  ", fiche_tex("b", 50)), fiche_tex("c", 50))
fi <- nd$nd_fiches(tex_ind)
verifier("nd_fiches : un \\begin{fiche} indente est une fiche (3 fiches, rangs 1 a 3, titres lus)",
         nrow(fi) == 3L && identical(fi$id, 1:3) && identical(fi$label, paste0("fiche:", c("a", "b", "c"))) &&
         identical(fi$titre, paste("Fiche", c("a", "b", "c"))))
res_i <- nd$nd_controle_pages(tex_ind, data.frame(label = paste0("fiche:", rep(1:3, each = 2), c("", "-fin")),
                                                  page = rep(c(8L, 9L, 10L), each = 2), stringsAsFactors = FALSE),
                              exceptions = list())
verifier("pages : fiche indentee, etendue de la fiche b lue sur son label (fiche:2), aucun avis de decompte",
         identical(res_i$fiches$debut, c(8L, 9L, 10L)) && length(res_i$avis) == 0L)
# Decompte : 4 labels fiche:N dans le .aux pour 3 fiches du .tex (fiche non reconnue dans le .tex) = avis.
res_d <- nd$nd_controle_pages(tex_ind, data.frame(label = paste0("fiche:", rep(1:4, each = 2), c("", "-fin")),
                                                  page = rep(8:11, each = 2), stringsAsFactors = FALSE), exceptions = list())
verifier("pages : decompte des fiches du .tex different du decompte des labels fiche:N du .aux = avis d'appariement douteux",
         any(grepl("3 fiche[(]s[)] dans le .tex pour 4 label[(]s[)]", res_d$avis)))
tex_mid <- c("\\partie{Partie III}{F}", "texte \\begin{fiche}{Fiche m}", "\\label{fiche:m}", "x \\end{fiche}", fiche_tex("c", 50))
res_m <- nd$nd_controle_pages(tex_mid, data.frame(label = paste0("fiche:", rep(1:2, each = 2), c("", "-fin")),
                                                  page = rep(8:9, each = 2), stringsAsFactors = FALSE), exceptions = list())
verifier("pages : \\begin{fiche} et \\end{fiche} en milieu de ligne (non reconnus) decalent l'appariement : avis (1 fiche pour 2 labels)",
         any(grepl("appariement douteux", res_m$avis)))
verifier("nd_fiches : fiches mal appariees refusees",
         leve_erreur(nd$nd_fiches(c("\\begin{fiche}{A}", "\\begin{fiche}{B}", "\\end{fiche}"))))

# --- Options et code de sortie (script lance en processus) ---------------------------------------
# Variables du fils posees par Sys.setenv() le temps de l'appel (nd_avec_env), jamais par
# l argument env de system2(), ignore ou en echec sous Windows (#477). LC_ALL=C.UTF-8 n'est posee que
# hors Windows : cette locale n'y existe pas necessairement (le fils R pourrait ecrire
# "Setting LC_... failed" sur stderr, capture et compare), et R y est en UTF-8 natif
# depuis R 4.2 (choix prudent, non verifie sous Windows depuis cette session).
env_fils <- if (identical(.Platform$OS.type, "windows")) character(0) else c(LC_ALL = "C.UTF-8")
lancer <- function(...) {
  s <- nd$nd_avec_env(env_fils, suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(c(.script, ...)),
                                                         stdout = TRUE, stderr = TRUE)))
  st <- attr(s, "status")
  list(sortie = as.character(s), statut = if (is.null(st)) 0L else as.integer(st))
}
f_sale <- file.path(dir_b, "sale.tex"); f_sale_aux <- file.path(dir_b, "sale.aux")
writeLines(c(tex_b[1:3], "voir issue~\\#12", tex_b[4:length(tex_b)]), f_sale)
# Le .aux de sale.tex : meme fiches (une ligne de texte de plus ne change pas les ids).
writeLines(aux_complet, f_sale_aux)
f_propre <- file.path(dir_b, "propre.tex"); f_propre_aux <- file.path(dir_b, "propre.aux")
writeLines(c("\\partie{Partie III}{F}", fiche_tex("a", 500)), f_propre)
writeLines(c("\\newlabel{fiche:1}{{4.1}{10}{A}{x}{}}", "\\newlabel{fiche:1-fin}{{4.1}{10}{}{x}{}}"), f_propre_aux)
# Journal sans debordement a cote de chaque .tex lance sous --bloquant : sans journal, le
# controle (c) ne lit rien et --bloquant rend le code 2 (#465).
# Derniere ligne qu'ecrit pdfTeX a la fin d'une composition : sans elle, le journal est
# tenu pour coupe et --bloquant rend le code 2 (8 m-4).
FIN_JOURNAL <- "Output written on doc.pdf (1 page, 1000 bytes)."
journal_propre <- function(tex) writeLines(c("This is pdfTeX", FIN_JOURNAL), sub("[.]tex$", ".log", tex))
journal_propre(f_sale); journal_propre(f_propre)

r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", f_sale_aux))
verifier("sans --bloquant : code 0 malgre violations de A et du plafond",
         r$statut == 0L && any(grepl("BILAN : 1 occurrence", r$sortie)) && any(grepl("1 violation", r$sortie)))
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", f_sale_aux), "--bloquant")
verifier("--bloquant : code 1 en cas de violation", r$statut == 1L)
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", f_sale_aux), "--bloquant", "--pages-seules")
verifier("--bloquant --pages-seules : code 1 sur la seule violation du plafond",
         r$statut == 1L && !any(grepl("Liste A", r$sortie)))
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", f_sale_aux), "--bloquant", "--motifs-seuls")
verifier("--bloquant --motifs-seuls : code 1 sur la seule liste A, sans controle (b)",
         r$statut == 1L && !any(grepl("Plafond de pages", r$sortie)))
r <- lancer(paste0("--tex=", f_propre), paste0("--aux=", f_propre_aux), "--bloquant")
verifier("--bloquant sur un .tex propre : code 0", r$statut == 0L && any(grepl("BILAN : 0 occurrence", r$sortie)))
r <- lancer(paste0("--tex=", f_sale), "--motifs-seuls", "--max-lignes=0")
verifier("--max-lignes=0 : aucune ligne en cause imprimee", !any(grepl("^  l[.][0-9]+ ", r$sortie)))
r <- lancer(paste0("--tex=", f_sale), "--motifs-seuls", "--max-lignes=1")
verifier("--max-lignes=1 : une ligne en cause pour A1", sum(grepl("^  l[.]4 ", r$sortie)) >= 1L)
r <- lancer("--inconnue")
verifier("argument inconnu : code 2", r$statut == 2L)
r <- lancer("--motifs-seuls", "--pages-seules")
verifier("--motifs-seuls et --pages-seules s'excluent : code 2", r$statut == 2L)
r <- lancer(paste0("--tex=", file.path(dir_b, "absent.tex")))
verifier("fichier .tex introuvable : code 2", r$statut == 2L)
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", file.path(dir_b, "absent.aux")), "--pages-seules")
verifier("sans .aux : le controle (b) le signale et retombe sur les caracteres, code 0",
         r$statut == 0L && any(grepl("AVERTISSEMENT : aucun fichier .aux", r$sortie, fixed = TRUE)))

# --- Environnement de l'appelant restaure apres un lancement (#477) ------------------------------
# nd_avec_env() : variable absente avant = absente apres, variable presente = valeur retrouvee,
# variables visibles pendant l'appel, restauration aussi quand l'expression leve une erreur.
.v_abs <- "USP_TEST_ND_ABSENTE"; .v_pre <- "USP_TEST_ND_PRESENTE"
Sys.unsetenv(.v_abs); Sys.setenv(USP_TEST_ND_PRESENTE = "valeur_initiale")
pendant <- nd$nd_avec_env(c(USP_TEST_ND_ABSENTE = "posee", USP_TEST_ND_PRESENTE = "ecrasee"),
                          c(Sys.getenv(.v_abs), Sys.getenv(.v_pre)))
verifier("nd_avec_env : variables posees pendant l'appel", identical(pendant, c("posee", "ecrasee")))
verifier("nd_avec_env : variable absente avant, absente apres (pas posee a vide)",
         is.na(Sys.getenv(.v_abs, unset = NA_character_)))
verifier("nd_avec_env : variable presente avant, valeur initiale retrouvee", identical(Sys.getenv(.v_pre), "valeur_initiale"))
verifier("nd_avec_env : la valeur de l'expression est rendue", identical(nd$nd_avec_env(c(USP_TEST_ND_ABSENTE = "x"), 42L), 42L))
suppressWarnings(try(nd$nd_avec_env(c(USP_TEST_ND_ABSENTE = "posee", USP_TEST_ND_PRESENTE = "ecrasee"), stop("echec voulu")),
                     silent = TRUE))
verifier("nd_avec_env : etat restaure aussi apres une erreur dans l'expression",
         is.na(Sys.getenv(.v_abs, unset = NA_character_)) && identical(Sys.getenv(.v_pre), "valeur_initiale"))
verifier("nd_avec_env : vecteur vide = aucun effet (l'environnement entier n'est pas relu)",
         identical(nd$nd_avec_env(character(0), 7L), 7L) && identical(Sys.getenv(.v_pre), "valeur_initiale"))
Sys.unsetenv(c(.v_abs, .v_pre))
# lancer() : LC_ALL (posee hors Windows) restituee comme avant l'appel, absente ou presente.
.lc_avant <- Sys.getenv("LC_ALL", unset = NA_character_)
Sys.unsetenv("LC_ALL")
invisible(lancer("--inconnue"))
verifier("lancer : LC_ALL absente avant, absente apres", is.na(Sys.getenv("LC_ALL", unset = NA_character_)))
Sys.setenv(LC_ALL = "valeur_initiale")
invisible(lancer("--inconnue"))
verifier("lancer : LC_ALL presente avant, valeur initiale retrouvee apres", identical(Sys.getenv("LC_ALL"), "valeur_initiale"))
if (is.na(.lc_avant)) Sys.unsetenv("LC_ALL") else Sys.setenv(LC_ALL = .lc_avant)
verifier("lancer : environnement de la session de test remis en l'etat", identical(Sys.getenv("LC_ALL", unset = NA_character_), .lc_avant))

# --- (c) Debordements : journal LaTeX ---------------------------------------------------------------
log_c <- c("This is pdfTeX", "Overfull \\hbox (0.68134pt too wide) in paragraph at lines 14605--14605",
           " []\\T1/ntxtt/m/n/10 xxxx", "Overfull \\hbox (23.45457pt too wide) in paragraph at lines 23028--23040",
           "Underfull \\hbox (badness 10000) in paragraph at lines 5--6",
           "Overfull \\vbox (1.2pt too high) has occurred while \\output is active []",
           "Overfull \\vbox (1.5pt too high) has occurred while \\output is active []",
           "Overfull \\vbox (1.51pt too high) has occurred while \\output is active []",
           "Overfull \\vbox (22.09131pt too high) has occurred while \\output is active []",
           "Overfull \\hbox (3.0pt too wide) in alignment at lines 7--9")
f_log <- file.path(dir_b, "complet.log"); writeLines(c(log_c, FIN_JOURNAL), f_log)
j <- nd$nd_lire_journal(f_log)
verifier("journal : 7 debordements lus, Underfull ignore", nrow(j) == 7L && sum(j$type == "hbox") == 3L && sum(j$type == "vbox") == 4L)
verifier("journal : tailles et lignes sources", identical(round(j$taille[1:2], 2), c(0.68, 23.45)) &&
         identical(j$ligne_tex[1:2], c(14605L, 23028L)) && is.na(j$ligne_tex[4L]) && j$ligne_tex[7L] == 7L)
verifier("journal : tout Overfull \\hbox est une violation, meme de 0,68 pt",
         identical(j$verdict[j$type == "hbox"], rep("violation", 3L)))
verifier("journal : Overfull \\vbox = avertissement jusqu'a 1,5 pt (borne incluse), violation au-dela",
         identical(j$verdict[j$type == "vbox"], c("avertissement", "avertissement", "violation", "violation")))
verifier("verdict de debordement : fonction", identical(nd$nd_verdict_debordement("vbox", 1.5), "avertissement") &&
         identical(nd$nd_verdict_debordement("hbox", 0.01), "violation") && identical(nd$nd_verdict_debordement("vbox", NA_real_), "violation"))
verifier("journal absent = NULL, avis", is.null(nd$nd_lire_journal(file.path(dir_b, "absent.log"))) &&
         length(nd$nd_controle_debordements(NULL)$avis) == 1L)
f_log0 <- file.path(dir_b, "vide.log"); writeLines("This is pdfTeX", f_log0)
verifier("journal sans debordement : table vide", nrow(nd$nd_lire_journal(f_log0)) == 0L)
f_log_v <- file.path(dir_b, "vbox_tolere.log")
writeLines(c("Overfull \\vbox (1.0pt too high) has occurred while \\output is active []", FIN_JOURNAL), f_log_v)
r <- lancer(paste0("--tex=", f_propre), "--debordements", paste0("--log=", f_log))
verifier("--debordements : code 0 sans --bloquant malgre les violations", r$statut == 0L && any(grepl("TOTAL [(]c[)]", r$sortie)) &&
         any(grepl("5 violation", r$sortie)) && !any(grepl("Liste A", r$sortie)))
r <- lancer(paste0("--tex=", f_propre), "--debordements", paste0("--log=", f_log), "--bloquant")
verifier("--debordements --bloquant : code 1 (Overfull \\hbox)", r$statut == 1L)
r <- lancer(paste0("--tex=", f_propre), "--debordements", paste0("--log=", f_log_v), "--bloquant")
verifier("--debordements --bloquant : un \\vbox de 1,0 pt seul reste un avertissement, code 0", r$statut == 0L)
r <- lancer(paste0("--tex=", f_propre), paste0("--aux=", f_propre_aux), paste0("--log=", f_log), "--bloquant")
verifier("sans selecteur : les debordements font partie des controles par defaut, code 1 avec --bloquant",
         r$statut == 1L && any(grepl("[(]c[)] Debordements", r$sortie)))
r <- lancer(paste0("--tex=", f_propre), "--debordements", paste0("--log=", file.path(dir_b, "absent.log")))
verifier("--debordements sans journal, sans --bloquant : avis, code 0", r$statut == 0L && any(grepl("AVERTISSEMENT : aucun journal", r$sortie)))
r <- lancer(paste0("--tex=", f_propre), "--debordements", paste0("--log=", file.path(dir_b, "absent.log")), "--bloquant")
verifier("--debordements --bloquant sans journal : code 2, le controle n'a rien lu (#465)",
         r$statut == 2L && any(grepl("journal LaTeX .log introuvable", r$sortie, fixed = TRUE)))
r <- lancer("--debordements", "--remplissage")
verifier("deux selecteurs s'excluent : code 2", r$statut == 2L)

# Appel de la CI (L7) : --bloquant sans selecteur, les trois controles actifs. Chacune des trois
# causes (liste A, plafond de pages, debordement) fait seule le code 1 ; sans cause, le code 0
# malgre la liste B, une fiche "a verifier", un \vbox toleré et un journal absent (avertissements).
f_a_seul <- file.path(dir_b, "a_seul.tex")
writeLines(c("\\partie{Partie III}{F}", "voir issue~\\#12", fiche_tex("a", 500)), f_a_seul)
journal_propre(f_a_seul)
r <- lancer(paste0("--tex=", f_a_seul), paste0("--aux=", f_propre_aux), "--bloquant")
verifier("--bloquant sans selecteur : la seule liste A fait le code 1",
         r$statut == 1L && any(grepl("BILAN : 1 occurrence[(]s[)] de la liste A, 0 fiche[(]s[)] en violation du plafond, 0 debordement", r$sortie)))
f_b_seul <- file.path(dir_b, "b_seul.tex"); f_b_seul_aux <- file.path(dir_b, "b_seul.aux")
writeLines(c("\\partie{Partie III}{F}", fiche_tex("a", 12000)), f_b_seul)
writeLines(c("\\newlabel{fiche:1}{{4.1}{10}{A}{x}{}}", "\\newlabel{fiche:1-fin}{{4.1}{12}{}{x}{}}"), f_b_seul_aux)
journal_propre(f_b_seul)
r <- lancer(paste0("--tex=", f_b_seul), paste0("--aux=", f_b_seul_aux), "--bloquant")
verifier("--bloquant sans selecteur : le seul plafond de pages fait le code 1",
         r$statut == 1L && any(grepl("BILAN : 0 occurrence[(]s[)] de la liste A, 1 fiche[(]s[)] en violation du plafond, 0 debordement", r$sortie)))
r <- lancer(paste0("--tex=", f_propre), paste0("--aux=", f_propre_aux), paste0("--log=", f_log), "--bloquant")
verifier("--bloquant sans selecteur : le seul debordement fait le code 1",
         r$statut == 1L && any(grepl("BILAN : 0 occurrence[(]s[)] de la liste A, 0 fiche[(]s[)] en violation du plafond, 5 debordement", r$sortie)))
f_tolere <- file.path(dir_b, "tolere.tex"); f_tolere_aux <- file.path(dir_b, "tolere.aux")
writeLines(c("\\partie{Partie III}{F}", "il faut d\u00e9sormais compter.", fiche_tex("a", 5000)), f_tolere)
writeLines(c("\\newlabel{fiche:1}{{4.1}{10}{A}{x}{}}", "\\newlabel{fiche:1-fin}{{4.1}{12}{}{x}{}}"), f_tolere_aux)
journal_propre(f_tolere)
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_tolere_aux), paste0("--log=", f_log_v), "--bloquant")
verifier("--bloquant sans selecteur : liste B, fiche a verifier (3 pages, source courte) et \\vbox de 1,0 pt, code 0",
         r$statut == 0L && any(grepl("BILAN : 0 occurrence[(]s[)] de la liste A, 0 fiche[(]s[)] en violation du plafond, 0 debordement", r$sortie)) &&
         any(grepl("TOTAL liste B : [1-9]", r$sortie)) && any(grepl("1 a verifier", r$sortie)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_tolere_aux), paste0("--log=", file.path(dir_b, "absent.log")), "--bloquant")
verifier("--bloquant sans selecteur : journal absent, code 2 (aucun controle (c) lu, #465)",
         r$statut == 2L && any(grepl("journal LaTeX .log introuvable", r$sortie, fixed = TRUE)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_tolere_aux), paste0("--log=", file.path(dir_b, "absent.log")))
verifier("sans --bloquant, sans selecteur : journal absent, avertissement seul, code 0",
         r$statut == 0L && any(grepl("AVERTISSEMENT : aucun journal", r$sortie)))
# .aux absent, ou sans label -fin, sous --bloquant (#465). Mesure avant : code 0 et deux avertissements.
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", file.path(dir_b, "absent.aux")), paste0("--log=", file.path(dir_b, "absent.log")), "--bloquant")
verifier("--bloquant, .aux et .log absents : code 2, les deux fichiers cites (#465)",
         r$statut == 2L && any(grepl("fichier .aux introuvable", r$sortie, fixed = TRUE)) &&
           any(grepl("journal LaTeX .log introuvable", r$sortie, fixed = TRUE)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", file.path(dir_b, "absent.aux")), paste0("--log=", file.path(dir_b, "absent.log")))
verifier("sans --bloquant, .aux et .log absents : avertissements, code 0", r$statut == 0L)
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", file.path(dir_b, "absent.aux")), "--pages-seules", "--bloquant")
verifier("--bloquant --pages-seules, .aux absent : code 2", r$statut == 2L)

# Une SEULE fiche sans etendue, ou un journal vide ou coupe, sous --bloquant (revue de
# version, 8 m-4). Mesure avant : code 0.
f_deux <- file.path(dir_b, "deux.tex"); f_deux_aux <- file.path(dir_b, "deux.aux")
writeLines(c("\\partie{Partie III}{F}", fiche_tex("a", 500), fiche_tex("b", 500)), f_deux)
aux_deux <- c("\\newlabel{fiche:1}{{4.1}{10}{A}{x}{}}", "\\newlabel{fiche:1-fin}{{4.1}{10}{}{x}{}}",
              "\\newlabel{fiche:2}{{4.2}{11}{B}{x}{}}", "\\newlabel{fiche:2-fin}{{4.2}{11}{}{x}{}}")
journal_propre(f_deux)
lancer_deux <- function(aux, ...) {
  writeLines(aux, f_deux_aux)
  lancer(paste0("--tex=", f_deux), paste0("--aux=", f_deux_aux), ...)
}
r <- lancer_deux(aux_deux, "--bloquant")
verifier("8 m-4 : temoin, deux fiches et leurs quatre labels, journal entier : code 0", r$statut == 0L)
.refus_fiche <- function(r) r$statut == 2L && any(grepl("pour 1 fiche(s) de la partie III (fiche:2)", r$sortie, fixed = TRUE))
verifier("8 m-4 : un seul label fiche:N-fin absent : code 2, fiche nommee", .refus_fiche(lancer_deux(aux_deux[-4L], "--bloquant")))
verifier("8 m-4 : un label fiche:N-fin en chiffres romains : code 2",
         .refus_fiche(lancer_deux(sub("{4.2}{11}{}", "{4.2}{xi}{}", aux_deux, fixed = TRUE), "--bloquant")))
verifier("8 m-4 : ligne d'un label fiche:N-fin coupee (illisible) : code 2",
         .refus_fiche(lancer_deux(c(aux_deux[-4L], substr(aux_deux[4L], 1L, 30L)), "--bloquant")))
verifier("8 m-4 : meme .aux sans --bloquant : avertissement seul, code 0",
         lancer_deux(aux_deux[-4L])$statut == 0L)
.refus_journal <- function(lignes, ...) {
  f <- file.path(dir_b, "essai.log")
  if (length(lignes)) writeLines(lignes, f) else file.create(f)
  r <- lancer_deux(aux_deux, paste0("--log=", f), ...)
  list(statut = r$statut, coupe = any(grepl("vide ou coupe", r$sortie, fixed = TRUE)))
}
verifier("8 m-4 : journal vide sous --bloquant : code 2",
         identical(.refus_journal(character(0), "--bloquant"), list(statut = 2L, coupe = TRUE)))
verifier("8 m-4 : journal coupe avant la fin de la composition : code 2",
         identical(.refus_journal(c("This is pdfTeX", "[1] [2"), "--debordements", "--bloquant"),
                   list(statut = 2L, coupe = TRUE)))
verifier("8 m-4 : composition arretee sur une erreur (aucun PDF) : code 2",
         identical(.refus_journal(c("This is pdfTeX", "! Undefined control sequence.",
                                    "!  ==> Fatal error occurred, no output PDF file produced!"), "--bloquant"),
                   list(statut = 2L, coupe = TRUE)))
verifier("8 m-4 : journal coupe sans --bloquant : code 0",
         identical(.refus_journal("This is pdfTeX"), list(statut = 0L, coupe = FALSE)))
verifier("8 m-4 : journal coupe, controle (c) non lance (--pages-seules) : code 0",
         identical(.refus_journal(character(0), "--pages-seules", "--bloquant"), list(statut = 0L, coupe = FALSE)))

# Erreur PCRE sous nd_main (#544, point 5) : le motif catastrophique est pose dans le script charge
# (nd$MOTIFS_A), qui n'est jamais celui du depot ; restaure ensuite. Code 2 avec et sans --bloquant,
# aucun BILAN : le controle (a) n'a pas tout lu et ne passe pas pour vert.
.motifs_a_sain <- nd$MOTIFS_A
f_pcre <- file.path(dir_b, "pcre.tex")
writeLines(c("\\partie{Partie I}{P}", paste0(strrep("a", 40L), "b")), f_pcre)
.main_pcre <- function(...) {
  nd$MOTIFS_A <- list(list(id = "AX", desc = "motif catastrophique", regex = "(*UCP)^(?:a+)+$"))
  on.exit(nd$MOTIFS_A <- .motifs_a_sain)
  sortie <- NULL
  code <- NULL
  sortie <- capture.output(code <- nd$nd_main(c(paste0("--tex=", f_pcre), ...)))
  list(sortie = sortie, statut = code)
}
r <- .main_pcre("--motifs-seuls", "--bloquant")
verifier("erreur PCRE, --motifs-seuls --bloquant : code 2, message ERREUR nommant le motif, la regex et la ligne, aucun BILAN",
         identical(r$statut, 2L) && any(grepl("^ERREUR : controle \\(a\\) interrompu", r$sortie)) &&
         any(grepl("motif AX, regex 1), ligne 2", r$sortie, fixed = TRUE)) && !any(grepl("BILAN", r$sortie)))
r <- .main_pcre("--bloquant", paste0("--aux=", f_propre_aux), paste0("--log=", sub("[.]tex$", ".log", f_propre)))
verifier("erreur PCRE, --bloquant sans selecteur : code 2", identical(r$statut, 2L) && any(grepl("ERREUR", r$sortie)))
r <- .main_pcre("--motifs-seuls")
verifier("erreur PCRE sans --bloquant : code 2 aussi, jamais un silence (code 0)", identical(r$statut, 2L) && any(grepl("ERREUR", r$sortie)))
verifier("le motif d'essai est restaure (MOTIFS_A du script charge inchange apres l'essai)", identical(nd$MOTIFS_A, .motifs_a_sain))
r <- lancer(paste0("--tex=", f_propre), paste0("--aux=", f_propre_aux), "--motifs-seuls", "--bloquant")
verifier("negatif : sans erreur PCRE, --bloquant --motifs-seuls sur un .tex propre : code 0, BILAN ou TOTAL imprime",
         r$statut == 0L && any(grepl("TOTAL liste A : 0 occurrence", r$sortie)))
# Liste A imprimee avant le refus en code 2 (#475) : (a) n'a besoin ni du .aux ni du .log.
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", file.path(dir_b, "absent.aux")), "--bloquant")
i_a <- grep("Liste A (interdits)", r$sortie, fixed = TRUE); i_ref <- grep("controle impossible", r$sortie, fixed = TRUE)
verifier("--bloquant, .aux absent : code 2 inchange, la liste A est controlee et imprimee AVANT le refus (rapport et ligne en cause d'A1)",
         r$statut == 2L && length(i_a) == 1L && length(i_ref) == 1L && i_a < i_ref &&
           any(grepl("Liste A controlee avant le refus : 1 occurrence", r$sortie, fixed = TRUE)) &&
           any(grepl("^  l[.]4 \\[Partie II\\] ", r$sortie)) && !any(grepl("BILAN", r$sortie, fixed = TRUE)))
r <- lancer(paste0("--tex=", f_propre), paste0("--aux=", file.path(dir_b, "absent.aux")), "--bloquant")
verifier("--bloquant, .aux absent, liste A propre : code 2 aussi (le refus ne depend pas du resultat de (a)), rapport de (a) imprime",
         r$statut == 2L && any(grepl("Liste A controlee avant le refus : 0 occurrence", r$sortie, fixed = TRUE)))
# Annotation GitHub Actions du refus en code 2 (#475) : emise comme par le chemin normal, une
# seule fois, pour les occurrences de la liste A ; GITHUB_ACTIONS est posee dans les deux sens
# (l'environnement de la CI la fixe a "true") par nd_avec_env.
.aux_abs <- paste0("--aux=", file.path(dir_b, "absent.aux"))
.ga <- function(v, ...) nd$nd_avec_env(c(GITHUB_ACTIONS = v), lancer(...))
.n_ann <- function(s) sum(startsWith(s, "::warning title=Controle ND::"))
r <- .ga("true", paste0("--tex=", f_sale), .aux_abs, "--bloquant")
verifier("GITHUB_ACTIONS=true, --bloquant, .aux absent, .tex sale : code 2, une seule annotation (1 occurrence de la liste A), apres le refus",
         r$statut == 2L && .n_ann(r$sortie) == 1L &&
           any(grepl("^::warning title=Controle ND::1 occurrence[(]s[)] de la liste A", r$sortie)) &&
           which(startsWith(r$sortie, "::warning")) > grep("controle impossible", r$sortie, fixed = TRUE))
r <- .ga("", paste0("--tex=", f_sale), .aux_abs, "--bloquant")
verifier("hors GITHUB_ACTIONS, --bloquant, .aux absent, .tex sale : code 2, aucune annotation",
         r$statut == 2L && .n_ann(r$sortie) == 0L)
r <- .ga("true", paste0("--tex=", f_propre), .aux_abs, "--bloquant")
verifier("GITHUB_ACTIONS=true, --bloquant, .aux absent, liste A propre : code 2, aucune annotation (rien a signaler)",
         r$statut == 2L && .n_ann(r$sortie) == 0L)
r <- .ga("true", paste0("--tex=", f_sale), paste0("--aux=", f_sale_aux), "--bloquant")
verifier("GITHUB_ACTIONS=true, --bloquant, fichiers presents, .tex sale : code 1, une seule annotation (chemin normal inchange)",
         r$statut == 1L && .n_ann(r$sortie) == 1L)
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", file.path(dir_b, "absent.aux")), "--bloquant", "--pages-seules")
verifier("--bloquant --pages-seules, .aux absent : le controle (a) n'est pas lance (aucune liste A), code 2",
         r$statut == 2L && !any(grepl("Liste A", r$sortie, fixed = TRUE)))
r <- lancer(paste0("--tex=", f_sale), "--debordements", paste0("--log=", file.path(dir_b, "absent.log")), "--bloquant")
verifier("--bloquant --debordements, journal absent : le controle (a) n'est pas lance (aucune liste A), code 2",
         r$statut == 2L && !any(grepl("Liste A", r$sortie, fixed = TRUE)))
r <- lancer(paste0("--tex=", f_sale), paste0("--aux=", f_sale_aux), "--bloquant", "--pages-seules")
verifier("regle imprimee par le script lance : cite le budget des exceptions en caracteres",
         any(grepl("^Regle : .*budget accorde en caracteres", r$sortie)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", file.path(dir_b, "absent.aux")), "--motifs-seuls", "--bloquant")
verifier("--bloquant --motifs-seuls, .aux absent : code 0 (le controle (b) n'est pas lance)", r$statut == 0L)
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", file.path(dir_b, "absent.aux")), "--debordements", paste0("--log=", f_log_v), "--bloquant")
verifier("--bloquant --debordements, .aux absent mais journal present : code 0", r$statut == 0L)
f_sans_fin_b <- file.path(dir_b, "tolere_sans_fin.aux")
writeLines("\\newlabel{fiche:1}{{4.1}{10}{A}{x}{}}", f_sans_fin_b)
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_sans_fin_b), paste0("--log=", f_log_v), "--bloquant")
verifier("--bloquant, .aux sans aucun label fiche:N-fin : code 2 (plafond desarme par le preambule, #465)",
         r$statut == 2L && any(grepl("aucun label fiche:N-fin", r$sortie, fixed = TRUE)))
# Appariement des fiches du .tex et des labels du .aux : code 2 sous --bloquant (decision du 07/11/2026).
f_desacc_aux <- file.path(dir_b, "desaccord.aux")
writeLines(c("\\newlabel{fiche:1}{{4.1}{10}{A}{x}{}}", "\\newlabel{fiche:1-fin}{{4.1}{12}{}{x}{}}",
             "\\newlabel{fiche:2}{{4.2}{12}{B}{x}{}}", "\\newlabel{fiche:2-fin}{{4.2}{13}{}{x}{}}"), f_desacc_aux)
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_desacc_aux), paste0("--log=", f_log_v), "--bloquant")
verifier("--bloquant, 1 fiche dans le .tex pour 2 labels fiche:N dans le .aux : code 2, decompte cite",
         r$statut == 2L && any(grepl("1 fiche[(]s[)] dans le .tex pour 2 label[(]s[)]", r$sortie)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_desacc_aux), paste0("--log=", f_log_v))
verifier("sans --bloquant, decompte different : avis d'appariement, code 0",
         r$statut == 0L && any(grepl("appariement douteux", r$sortie, fixed = TRUE)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_desacc_aux), "--motifs-seuls", "--bloquant")
verifier("--bloquant --motifs-seuls : le decompte du .aux n'est pas lu, code 0", r$statut == 0L)
f_sans_fiche <- file.path(dir_b, "sans_fiche.tex"); f_sans_fiche_aux <- file.path(dir_b, "sans_fiche.aux")
writeLines(c("\\partie{Partie III}{F}", "texte"), f_sans_fiche); writeLines("\\relax", f_sans_fiche_aux); journal_propre(f_sans_fiche)
r <- lancer(paste0("--tex=", f_sans_fiche), paste0("--aux=", f_sans_fiche_aux), "--bloquant")
verifier("document sans aucune fiche : aucun plantage, code 0 sous --bloquant (aucun label -fin n'est attendu)",
         r$statut == 0L && any(grepl("0 fiche[(]s[)] en partie III", r$sortie)))
r <- lancer(paste0("--tex=", f_tolere), paste0("--aux=", f_sans_fin_b), paste0("--log=", f_log_v))
verifier("sans --bloquant, .aux sans label -fin : avertissement, code 0",
         r$statut == 0L && any(grepl("AVERTISSEMENT : aucun label fiche:N-fin", r$sortie, fixed = TRUE)))

# --- (d) Remplissage : marques et analyse (geometrie construite a la main) -----------------------------
g_ <- list(feuille = 842, haut = 71, hauteur_utile = 700, interligne = 14.7)   # bas = 771
mot_ <- function(page, y0, txt = "texte", x0 = 71, h = 10) data.frame(page = page, x0 = x0, y0 = y0, x1 = x0 + 30, y1 = y0 + h,
                                                                   mot = txt, stringsAsFactors = FALSE)
lignes_ <- function(page, y_debut, n, pas = 14.7) do.call(rbind, lapply(seq_len(n), function(i) mot_(page, y_debut + (i - 1L) * pas)))
mots_ <- function(...) { m <- do.call(rbind, list(...)); attr(m, "paysage") <- integer(0); m }
marq_ <- function(nb_pages, voulues = integer(0), titres = NULL, debut = NULL, fin = NULL, inmes = integer(0)) {
  list(pages = data.frame(page = seq_len(nb_pages), volontaire = seq_len(nb_pages) %in% voulues),
       encadres = list(debut = if (is.null(debut)) data.frame(id = integer(0), page = integer(0), y = numeric(0)) else debut,
                       fin = if (is.null(fin)) data.frame(id = integer(0), page = integer(0), y = numeric(0)) else fin,
                       inmesurables = inmes),
       titres = if (is.null(titres)) data.frame(niveau = character(0), page = integer(0), y = numeric(0), texte = character(0),
                                                stringsAsFactors = FALSE) else titres,
       geometrie = g_)
}
cons <- function(r, type) r$constats[r$constats$type == type, , drop = FALSE]

# Blancs : page 2 finit a 300 (blanc de 67 %), page 3 aussi mais saut voulu, page 4 finit a 700 (10 %), page 5 a 570 (28 %).
m_blanc <- mots_(lignes_(1, 71, 48), lignes_(2, 71, 16), lignes_(3, 71, 16), lignes_(4, 71, 43), lignes_(5, 71, 34), lignes_(6, 71, 10))
r <- nd$nd_analyser_remplissage(marq_(6, voulues = 3L), m_blanc)
verifier("blanc : page 2 signalee (> 30 %), page 3 exemptee (saut voulu), pages 4 et 5 sous le seuil",
         identical(cons(r, "blanc")$page, c(2L, 6L)) && grepl("^6[0-9] %", cons(r, "blanc")$detail[1L]))
verifier("blanc : une page sans aucun mot compte 100 %", identical(cons(nd$nd_analyser_remplissage(marq_(2), mots_(lignes_(1, 71, 40))), "blanc")$page, 2L))

# Encadres : n.1 coupe a 2 lignes en bas (court), n.2 long coupe en deux gros morceaux, n.3 sur une page, n.4 inmesurable.
yb <- function(td) 842 - td   # ordonnee depuis le bas de la feuille
deb <- data.frame(id = 1:4, page = c(1L, 3L, 5L, 5L), y = c(yb(745), yb(500), yb(300), yb(300)))
fin <- data.frame(id = 1:4, page = c(2L, 4L, 5L, 6L), y = c(yb(100), yb(600), yb(400), yb(100)))
m_enc <- mots_(lignes_(1, 735, 3), lignes_(1, 71, 45), lignes_(2, 71, 8),
               lignes_(3, 490, 20), lignes_(4, 71, 36), lignes_(5, 71, 40), lignes_(6, 71, 8))
r <- nd$nd_analyser_remplissage(marq_(6, debut = deb, fin = fin, inmes = 4L), m_enc)
e <- cons(r, "encadre")
verifier("encadre court coupe en deux morceaux de 2 et 8 lignes signale; encadre long, encadre d'une page et encadre inmesurable non signales",
         nrow(e) == 1L && e$page == 1L && grepl("encadre n. 1", e$detail) && grepl("court", e$detail))
deb3 <- data.frame(id = 1L, page = 3L, y = yb(700)); fin3 <- data.frame(id = 1L, page = 5L, y = yb(300))
r <- nd$nd_analyser_remplissage(marq_(6, debut = deb3, fin = fin3), mots_(lignes_(3, 695, 5), lignes_(4, 71, 48), lignes_(5, 71, 20),
                                                                           lignes_(1, 71, 48), lignes_(2, 71, 48), lignes_(6, 71, 48)))
verifier("encadre long coupe, premier morceau de 5 lignes : conforme", nrow(cons(r, "encadre")) == 0L)
deb4 <- data.frame(id = 1L, page = 3L, y = yb(745)); fin4 <- data.frame(id = 1L, page = 5L, y = yb(300))
r <- nd$nd_analyser_remplissage(marq_(6, debut = deb4, fin = fin4), mots_(lignes_(3, 735, 2), lignes_(4, 71, 48), lignes_(5, 71, 20),
                                                                           lignes_(1, 71, 48), lignes_(2, 71, 48), lignes_(6, 71, 48)))
verifier("encadre long (3 pages) dont le premier morceau n'a que 2 lignes : signale pour le morceau, non comme court",
         nrow(cons(r, "encadre")) == 1L && grepl("moins de 3 lignes", cons(r, "encadre")$detail))

# Titres : sous-section en bas de page (2 lignes dessous) / confortable (5 lignes) / sur la derniere page / en paysage.
ti <- data.frame(niveau = rep("subsection", 4L), page = c(1L, 2L, 5L, 4L),
                 y = c(yb(735), yb(300), yb(750), yb(740)), texte = c("Titre orphelin", "Titre confortable", "Titre de la fin", "Titre paysage"),
                 stringsAsFactors = FALSE)
m_t <- mots_(lignes_(1, 71, 45), lignes_(2, 71, 40), lignes_(3, 71, 10), lignes_(4, 71, 5), lignes_(5, 71, 5))
m_t <- rbind(m_t, mot_(1, 740, "a"), mot_(1, 755, "b"))
attr(m_t, "paysage") <- 4L
r <- nd$nd_analyser_remplissage(marq_(5, titres = ti), m_t)
verifier("titre : orphelin signale, confortable et titre de la derniere page non signales, page en paysage non mesuree",
         identical(cons(r, "titre")$page, 1L) && grepl("Titre orphelin", cons(r, "titre")$detail) && r$resume$paysage == 1L)

# Bandeau de section seul en bas de page : sa marque est posee en tete de la page suivante.
hb_ <- 16.88
bandeau_ <- function(page, y0) mot_(page, y0, "Bandeau", h = hb_)
ti <- data.frame(niveau = "section", page = c(2L, 4L), y = c(yb(175), yb(86)), texte = c("Section normale", "Section au bandeau isole"),
                 stringsAsFactors = FALSE)
m_b <- mots_(lignes_(1, 71, 48), bandeau_(2, 122), lignes_(2, 180, 20), lignes_(3, 71, 40), bandeau_(3, 735), lignes_(4, 100, 20), lignes_(5, 71, 5))
r <- nd$nd_analyser_remplissage(marq_(5, titres = ti), m_b)
verifier("bandeau de section : seul en bas de la page 3 (marque en tete de la page 4) = signale; bandeau suivi de texte = non signale",
         identical(cons(r, "titre")$page, 3L) && grepl("0 ligne", cons(r, "titre")$detail))

# Rubriques lues dans le texte du PDF, titre de fiche separe de la rubrique 1.
rub_ <- function(page, y0, n) rbind(mot_(page, y0, paste0(n, "."), x0 = 71), mot_(page, y0, nd$RUBRIQUES_FICHE[[as.character(n)]], x0 = 90))
m_r <- mots_(lignes_(1, 71, 40), rub_(1, 650, 3), lignes_(1, 665, 6),            # rubrique 3 suivie de 7 lignes : conforme
             rub_(1, 757, 5),                                                   # rubrique 5 : une seule ligne en bas de page
             lignes_(2, 71, 40), rub_(3, 71, 1), lignes_(3, 90, 30), lignes_(4, 71, 10))
ti <- data.frame(niveau = "subsection", page = 2L, y = yb(600), texte = "Test de la fiche", stringsAsFactors = FALSE)
r <- nd$nd_analyser_remplissage(marq_(4, titres = ti), m_r)
verifier("rubrique commencee par une seule ligne en bas de page signalee, rubrique suivie de lignes non signalee",
         identical(cons(r, "rubrique")$page, 1L) && grepl("rubrique 5", cons(r, "rubrique")$detail) && r$resume$rubriques == 3L)
verifier("titre de fiche en page 2, rubrique 1 en page 3 : signale a la page du titre",
         identical(cons(r, "titre")$page, 2L) && grepl("separe de la rubrique 1 [(]page 3[)]", cons(r, "titre")$detail))
r <- nd$nd_analyser_remplissage(marq_(2), mots_(lignes_(1, 71, 3), lignes_(2, 71, 3)))
verifier("document sans constat : table vide, aucune erreur", is.data.frame(r$constats) && nrow(cons(r, "rubrique")) == 0L)
verifier("pages du PDF en surplus des marques : avis, rien n'est mesure",
         is.null(nd$nd_analyser_remplissage(marq_(1), mots_(lignes_(2, 71, 3)))$constats))

# Lecture d'un fichier .remp (ordonnees en sp depuis le bas de la feuille).
f_remp <- file.path(dir_b, "t.remp")
writeLines(c("P 1 1 0 10000", "P 2 2 1 -10000", "B 1 1 3276800", "F 1 2 6553600", "X 2",
             "T section 2 6553600 \\ifttl@toclabel Titre", "T paragraph 2 1 x",
             "G 845.04684pt 71.13188pt 702.78308pt 14.68802pt"), f_remp)
mq <- nd$nd_lire_marques(f_remp)
verifier("marques : pages, volontaire, encadres (sp -> bp), inmesurables, titres, geometrie",
         identical(mq$pages$volontaire, c(FALSE, TRUE)) && abs(mq$encadres$debut$y - 50 * 72 / 72.27) < 1e-9 &&
         identical(mq$encadres$fin$page, 2L) && identical(mq$encadres$inmesurables, 2L) && nrow(mq$titres) == 1L &&
         abs(mq$geometrie$hauteur_utile - 702.78308 * 72 / 72.27) < 1e-6)

# Entites HTML de pdftotext -bbox : &amp; decode en dernier (#465).
verifier("entites : &amp;lt; (texte '&lt;') est decode en '&lt;', une seule fois; &lt; en '<'; &amp;amp; en '&amp;'",
         identical(nd$nd_decoder_entites(c("&amp;lt;", "&lt;", "&amp;amp;", "&amp;", "a&quot;b&#39;c&gt;d")),
                   c("&lt;", "<", "&amp;", "&", "a\"b'c>d")))

# Blancs en bas de page : le numero de page vient de la ligne P, non de son rang (#465).
# Pages P : 1, 2, 2 (ligne dupliquee), 3. Seule la page 3 a un grand blanc (16 lignes sur 48).
m_dup <- mots_(lignes_(1, 71, 48), lignes_(2, 71, 48), lignes_(3, 71, 16))
mq_dup <- marq_(4); mq_dup$pages <- data.frame(page = c(1L, 2L, 2L, 3L), volontaire = FALSE)
r <- nd$nd_analyser_remplissage(mq_dup, m_dup)
verifier("blanc : ligne P dupliquee, l'avertissement porte sur la page 3 (et non sur le rang 4, page sans mot)",
         identical(cons(r, "blanc")$page, 3L) && grepl("^6[0-9] %", cons(r, "blanc")$detail))

# Nombre de pages : pages distinctes des marques, non le nombre de lignes P (#465).
r <- nd$nd_analyser_remplissage(mq_dup, m_dup)
verifier("remplissage : ligne P dupliquee, le resume compte 3 pages (et non 4)", r$resume$pages == 3L)
mq_man <- marq_(2); mq_man$pages <- data.frame(page = c(1L, 3L), volontaire = FALSE)
r <- nd$nd_analyser_remplissage(mq_man, mots_(lignes_(1, 71, 16), lignes_(3, 71, 16)))
verifier("remplissage : ligne P de la page 2 manquante, pas d'avis ni d'echec, blancs signales aux pages 1 et 3",
         !is.null(r$constats) && length(r$avis) == 0L && identical(cons(r, "blanc")$page, c(1L, 3L)) && r$resume$pages == 3L)

# --- (d) Remplissage : passe de mesure reelle sur un petit document (pdflatex, framed) ---------------
# L'environnement `encadre` du petit document est celui du preambule de
# docs/latex/doc_tests_usp.tex (bloc lu tel quel, de "% Encadre generique" a
# "% Fiches de test" : \MakeFramed, regle de coupe \usp@coupe), pour que la
# passe de mesure juge l'interaction reelle des marques de
# marques_remplissage.tex (\remp@premier ajoute a \everypar apres
# \MakeFramed, qui pose le sien) avec cet environnement.
tex_doc <- file.path(.dossier, "..", "..", "docs", "latex", "doc_tests_usp.tex")
bloc_encadre <- if (file.exists(tex_doc)) {
  l_doc <- readLines(tex_doc, warn = FALSE, encoding = "UTF-8")
  i0 <- grep("^% Encadre generique", l_doc); i1 <- grep("^% Fiches de test", l_doc)
  if (length(i0) == 1L && length(i1) == 1L && i1 > i0) l_doc[i0:(i1 - 1L)] else NULL
} else NULL
if (file.exists(tex_doc)) {
  # Aucun faux positif d'A1 sur les definitions de macros du preambule du document (#1 a #9).
  l_pre <- l_doc[seq_len(min(grep("^\\\\partie[{]", l_doc)[1L], length(l_doc)) - 1L)]
  verifier("A1 (motifs elargis) : aucune occurrence dans le preambule reel du document (parametres de macro #1 a #9)",
           length(l_pre) > 100L && any(grepl("#1", l_pre, fixed = TRUE)) &&
             !any(nd$nd_chercher(l_pre, rep("Preambule", length(l_pre)), nd$MOTIFS_A[1L])$motif == "A1"))
}
verifier("bloc de l'environnement encadre repere dans le preambule du document (definition lue, non recopiee)",
         !is.null(bloc_encadre) && any(grepl("\\newenvironment{encadre}", bloc_encadre, fixed = TRUE)) &&
           any(grepl("\\MakeFramed", bloc_encadre, fixed = TRUE)))
# Fichier TeX present selon kpsewhich. Sans le fichier, kpsewhich ne rend rien :
# character(0)[1L] vaut NA, et nzchar(NA) vaut TRUE (isTRUE n'y change rien) ; la garde
# lit donc la longueur de la sortie, non nzchar(...[1L]) (#465).
fichier_tex_present <- function(nom) {
  if (!nzchar(Sys.which("kpsewhich"))) return(FALSE)
  chemin <- suppressWarnings(system2("kpsewhich", nom, stdout = TRUE, stderr = FALSE))
  length(chemin) > 0L && !is.na(chemin[1L]) && nzchar(chemin[1L])
}
if (nzchar(Sys.which("kpsewhich"))) {
  verifier("garde kpsewhich : un fichier TeX inexistant est absent (FALSE), et non present par nzchar(NA)",
           isFALSE(fichier_tex_present("fichier_tex_inexistant_r36.sty")) &&
           identical(nzchar(suppressWarnings(system2("kpsewhich", "fichier_tex_inexistant_r36.sty", stdout = TRUE, stderr = FALSE))[1L]), TRUE))
} else cat("  [saute] garde kpsewhich (controle de la documentation) : kpsewhich introuvable\n")
# pdftotext doit etre poppler (-bbox) : un xpdf en tete du PATH (Git Bash sous Windows) ferait
# echouer la passe de mesure reelle ; garde alignee sur l'avis de nd_controle_remplissage() (#549).
tex_dispo <- nzchar(Sys.which("pdflatex")) && nzchar(Sys.which("pdftotext")) && nzchar(Sys.which("pdfinfo")) &&
             nd$nd_pdftotext_poppler() && fichier_tex_present("framed.sty") && !is.null(bloc_encadre)
if (tex_dispo) {
  dir_t <- file.path(dir_b, "tex"); dir.create(dir_t)
  # Encadre long (40 lignes, plus d'une demi-page) pose a 12 lignes du bas de la page 1 :
  # la regle de coupe le coupe, premier morceau de plus de 3 lignes.
  doc <- c("\\documentclass[a4paper,11pt]{article}", "\\usepackage[utf8]{inputenc}", "\\usepackage{framed}",
           "\\usepackage{xcolor}", "\\usepackage[margin=2.5cm]{geometry}", "\\usepackage{titlesec}",
           "\\definecolor{tablerow}{RGB}{245,245,245}", bloc_encadre,
           "\\begin{document}", "\\section{Un}", "Debut.\\par", "\\vspace*{\\dimexpr\\textheight-12\\baselineskip}",
           "\\begin{encadre}", "Premiere ligne de l'encadre coupe", paste0("\\par Ligne ", 1:40, " de l'encadre."), "\\end{encadre}",
           "Fin du document.", "\\end{document}")
  f_doc <- file.path(dir_t, "mini.tex"); writeLines(doc, f_doc)
  for (i in 1:2) system2("pdflatex", c("-interaction=nonstopmode", "-halt-on-error", paste0("-output-directory=", shQuote(dir_t)), shQuote(f_doc)),
                         stdout = FALSE, stderr = FALSE)
  marq_tex <- file.path(.dossier, "..", "marques_remplissage.tex")
  rr <- nd$nd_controle_remplissage(f_doc, file.path(dir_t, "mini.pdf"), marq_tex)
  verifier("passe de mesure reelle : texte identique (garde-fou), un encadre mesure", length(rr$avis) == 0L && !is.null(rr$constats) &&
           rr$resume$encadres == 1L)
  ps <- nd$nd_passe_mesure(f_doc, marq_tex)
  mq_r <- if (is.null(ps$erreur)) nd$nd_lire_marques(ps$remp) else NULL
  if (!is.null(ps$tmp)) unlink(ps$tmp, recursive = TRUE)
  verifier("passe de mesure reelle : marque de debut (page 1) et de fin (page 2) de l'encadre coupe, aucun encadre inmesurable",
           !is.null(mq_r) && identical(mq_r$encadres$debut$page, 1L) && identical(mq_r$encadres$fin$page, 2L) &&
             length(mq_r$encadres$inmesurables) == 0L)
  verifier("passe de mesure reelle : encadre long coupe par la regle de coupe, aucun constat d'encadre (morceaux d'au moins 3 lignes)",
           nrow(rr$constats[rr$constats$type == "encadre", , drop = FALSE]) == 0L)
  writeLines(sub("Fin du document.", "Fin du document, modifie.", doc, fixed = TRUE), f_doc)
  rr <- nd$nd_controle_remplissage(f_doc, file.path(dir_t, "mini.pdf"), marq_tex)
  verifier("garde-fou : PDF qui n'a pas le texte de la passe de mesure = avis, rien n'est mesure",
           is.null(rr$constats) && grepl("meme texte", rr$avis))
  verifier("la passe de mesure ne laisse rien dans le dossier du document (hors fichiers de la compilation normale)",
           setequal(list.files(dir_t), c("mini.tex", "mini.pdf", "mini.aux", "mini.log")))
  rr <- nd$nd_controle_remplissage(f_doc, file.path(dir_t, "absent.pdf"), marq_tex)
  verifier("PDF normal absent : avis", is.null(rr$constats) && length(rr$avis) == 1L)
} else cat("  [saute] passe de mesure reelle du remplissage (controle de la documentation) : pdflatex, pdftotext poppler, pdfinfo, framed ou bloc encadre du document absents\n")


# --- Outils PDF absents (pdftotext, pdfinfo) : avis et pas d'erreur (C3) ---------------------------
chemin_avant <- Sys.getenv("PATH")
Sys.setenv(PATH = file.path(dir_b, "vide_de_binaires"))
f_pdf_bidon <- file.path(dir_b, "bidon.pdf"); writeLines("%PDF-1.4", f_pdf_bidon)
f_remp_bidon <- file.path(dir_b, "bidon.remp"); writeLines("G 1pt 1pt 1pt 1pt", f_remp_bidon)
rr <- tryCatch(nd$nd_controle_remplissage(f_sale, f_pdf_bidon, file.path(.dossier, "..", "marques_remplissage.tex"),
                                          remp = f_remp_bidon, pdf_mesure = f_pdf_bidon), error = function(e) e)
mots_abs <- tryCatch(nd$nd_lire_mots(f_pdf_bidon), error = function(e) e)
manq <- nd$nd_outils_pdf_manquants()
Sys.setenv(PATH = chemin_avant)
verifier("pdftotext et pdfinfo absents : avis, aucune erreur, rien n'est mesure",
         !inherits(rr, "error") && is.null(rr$constats) && length(rr$avis) == 1L && grepl("pdftotext et pdfinfo absent", rr$avis) &&
         setequal(manq, c("pdftotext", "pdfinfo")))
verifier("nd_lire_mots sans pdftotext : NULL, aucune erreur", is.null(mots_abs))

# --- pdftotext sans -bbox (xpdf) : avis explicite, aucune erreur de connexion (#549) -----------------
# Faux pdftotext et pdfinfo (scripts sh, systemes de type Unix) places en tete du PATH le temps du
# test, PATH restaure ensuite : le premier imite xpdf 4.06 (banniere sans poppler, -bbox refuse,
# aucun fichier ecrit), le second une banniere poppler dont -bbox n'ecrirait rien.
if (.Platform$OS.type == "unix") {
  faux_outils <- function(nom, banniere, ecrit_layout = FALSE) {
    d <- file.path(dir_b, nom); dir.create(d)
    # ecrit_layout : -layout ecrit le fichier de sortie (dernier argument), pour atteindre
    # dans nd_controle_remplissage() le retour sur -bbox sans sortie
    layout <- if (ecrit_layout) "-layout) for a; do der=$a; done; echo texte > \"$der\"; exit 0;;" else NULL
    writeLines(c("#!/bin/sh", sprintf("if [ \"$1\" = \"-v\" ]; then echo \"%s\" >&2; exit 0; fi", banniere),
                 "case \"$1\" in", layout, "-bbox) echo \"Error: Unknown option\" >&2; exit 99;;", "esac", "exit 0"),
               file.path(d, "pdftotext"))
    writeLines(c("#!/bin/sh", "exit 0"), file.path(d, "pdfinfo"))
    Sys.chmod(file.path(d, c("pdftotext", "pdfinfo")), "755")
    d
  }
  d_xpdf <- faux_outils("faux_xpdf", "pdftotext version 4.06 Copyright 1996-2025 Glyph & Cog, LLC")
  d_pop <- faux_outils("faux_poppler", "pdftotext version 24.04.0 Copyright 2005-2024 The Poppler Developers",
                       ecrit_layout = TRUE)
  chemin_avant <- Sys.getenv("PATH")
  # PATH restaure meme en cas d'erreur imprevue (le lanceur sequentiel partage le processus)
  tryCatch({
    Sys.setenv(PATH = paste(d_xpdf, chemin_avant, sep = .Platform$path.sep))
    poppler_xpdf <- nd$nd_pdftotext_poppler()
    rr_xpdf <- tryCatch(nd$nd_controle_remplissage(f_sale, f_pdf_bidon, file.path(.dossier, "..", "marques_remplissage.tex"),
                                                   remp = f_remp_bidon, pdf_mesure = f_pdf_bidon), error = function(e) e)
    mots_xpdf <- tryCatch(nd$nd_lire_mots(f_pdf_bidon), error = function(e) e)
    Sys.setenv(PATH = paste(d_pop, chemin_avant, sep = .Platform$path.sep))
    poppler_pop <- nd$nd_pdftotext_poppler()
    mots_pop <- tryCatch(nd$nd_lire_mots(f_pdf_bidon), error = function(e) e)
    rr_pop <- tryCatch(nd$nd_controle_remplissage(f_sale, f_pdf_bidon, file.path(.dossier, "..", "marques_remplissage.tex"),
                                                  remp = f_remp_bidon, pdf_mesure = f_pdf_bidon), error = function(e) e)
  }, finally = Sys.setenv(PATH = chemin_avant))
  verifier("pdftotext xpdf (sans -bbox) : banniere non poppler, avis 'poppler requis', aucune erreur, rien n'est mesure",
           isFALSE(poppler_xpdf) && !inherits(rr_xpdf, "error") && is.null(rr_xpdf$constats) && length(rr_xpdf$avis) == 1L &&
             grepl("pdftotext sans -bbox : poppler requis", rr_xpdf$avis, fixed = TRUE))
  verifier("pdftotext xpdf : nd_lire_mots rend NULL (aucun fichier produit), non une erreur de connexion",
           is.null(mots_xpdf))
  verifier("banniere poppler reconnue ; si -bbox n'ecrit aucun fichier, nd_lire_mots rend NULL sans erreur",
           isTRUE(poppler_pop) && is.null(mots_pop))
  verifier("banniere poppler sans sortie -bbox : nd_controle_remplissage rend l'avis 'poppler requis', aucune erreur",
           !inherits(rr_pop, "error") && is.null(rr_pop$constats) && length(rr_pop$avis) == 1L &&
             grepl("pdftotext sans -bbox : poppler requis", rr_pop$avis, fixed = TRUE))
  verifier("PATH restaure apres les faux outils", identical(Sys.getenv("PATH"), chemin_avant))
} else cat("  [saute] faux pdftotext xpdf (#549) : systeme non Unix\n")

# --- Pages en chiffres romains dans le .aux : avis ------------------------------------------------------
f_aux_rom <- file.path(dir_b, "romain.aux")
writeLines(c("\\newlabel{fiche:2}{{4.1}{xiv}{T}{x}{}}", "\\newlabel{fiche:2-fin}{{4.1}{xv}{}{x}{}}",
             "\\newlabel{fiche:3}{{4.2}{16}{T}{x}{}}", "\\newlabel{fiche:3-fin}{{4.2}{16}{}{x}{}}"), f_aux_rom)
ar <- nd$nd_lire_aux(f_aux_rom)
verifier("aux : page romaine lue NA", is.na(ar$page[ar$label == "fiche:2"]) && ar$page[ar$label == "fiche:3"] == 16L)
res_r <- nd$nd_controle_pages(tex_b, ar, exceptions = list())
verifier("aux : avis sur les pages non numeriques, fiches concernees sans etendue (caracteres seuls)",
         any(grepl("non numerique", res_r$avis)) && is.na(res_r$fiches$etendue[1L]) && res_r$fiches$etendue[2L] == 1L &&
         res_r$fiches$verdict[1L] == "a verifier (sans pages)")

unlink(dir_b, recursive = TRUE)
fin_fichier()

###############################################################################
#  tests/unitaires/test_juger_batterie_windows.R  --  CRITERE DE LA BATTERIE
#  SOUS WINDOWS CODE (tests/juger_batterie_windows.R ; issue #656)
#
#  Le releve accepte de JS3 (docs/revues/20261130-js3-jalon/poste-windows/,
#  SHA fc023a3), intact puis altere en memoire selon le tableau A0 a G3 de la
#  specification (docs/revues/20261224-b3-etiquettes-et-batterie/) : chaque
#  refus est verifie par son MOTIF, et aucune autre regle ne doit se
#  declencher (sauf indication), pour qu'une garde ne masque pas la regle
#  visee. Une alteration qui change la part numerique est propagee aux lignes
#  derivees (syntheses, REFUS, bilans, codes) par resynchroniser() ; les
#  gardes sont eprouvees en n'alterant qu'une ligne derivee.
#
#  Le releve de JS3 ne contient pas la batterie unitaire complete, exigee
#  depuis l'issue #701 (ligne de codes_de_sortie.txt) et #706 (sa sortie) : les
#  tests le completent en memoire (completer()) de la ligne et de la sortie
#  reelle de la batterie du poste Windows du 27/11/2026 (jalon 3.1.1, quatre
#  sauts reels), sans modifier les releves verses ; ecrit sur disque, il ne
#  l'est qu'en repertoire temporaire. Tel quel, il est refuse (teste).
#  La sortie du 27/11 est d'un autre SHA : la liste des fichiers de test
#  attendus est celle de ses en-tetes "== test_x.R" (FICHIERS_FIXTURE), et les
#  depots temporaires portent des fichiers de ces noms. Les cas qui dependent
#  de git passent par un depot temporaire, par un SHA inconnu partout
#  (AUTRE_SHA) ou par HEAD : meme resultat avec ou sans historique (CI).
#
#  Un releve se juge avec les references de son SHA (R9) : les tests lisent
#  l'extrait fige js3_references_extrait.rds (references de JS3 dont seuls les
#  vecteurs lus par le jugement gardent leurs valeurs, les autres elements
#  etant a NA), et non tests/reference/, qui change a chaque regeneration.
#  Tant que le md5 d'une reference est celui de JS3, le test exige que
#  l'extrait soit identical() a la reduction de cette reference ; apres
#  regeneration, ce controle n'a plus d'objet et le dit.
#
#  Construction de l'extrait (seulement avec les references de JS3, le
#  script refusant sinon) :
#      Rscript tests/unitaires/test_juger_batterie_windows.R --construire-extrait
###############################################################################

if (!exists("verifier", mode = "function")) {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  source(file.path(if (length(.f)) dirname(.f) else "tests/unitaires", "outils_unitaires.R"))
}
debut_fichier("test_juger_batterie_windows.R")

.dossier <- if (exists("DOSSIER_UNITAIRES", inherits = TRUE)) DOSSIER_UNITAIRES else {
  .f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
  if (length(.f)) dirname(.f) else "tests/unitaires"
}
jb <- new.env(parent = globalenv())
jb$DOSSIER_TESTS <- file.path(.dossier, "..")
sys.source(file.path(jb$DOSSIER_TESTS, "juger_batterie_windows.R"), envir = jb)

RACINE_DEPOT <- normalizePath(file.path(.dossier, "..", ".."))
RELEVE_JS3 <- file.path(RACINE_DEPOT, "docs", "revues", "20261130-js3-jalon", "poste-windows")
FICHIER_EXTRAIT <- file.path(.dossier, "js3_references_extrait.rds")

fmt <- function(v) trimws(formatC(v, digits = 10, format = "g"))

# Indice lineaire, dans bootstrap$stats_boot, de la replication n de la
# statistique s.
indice <- function(ref, n, s) {
  M <- ref$bootstrap$stats_boot
  (match(s, colnames(M)) - 1L) * nrow(M) + n
}

# Reduction d'une reference : les vecteurs de reels de plus d'un element ne
# gardent que les valeurs des chemins de garder (NA ailleurs) ; structure,
# noms, dimensions, scalaires, chaines et entiers inchanges.
reduire <- function(o, garder, chemin = "") {
  if (is.list(o)) {
    nm <- names(o)
    for (k in seq_along(o)) {
      etiq <- if (!is.null(nm) && nzchar(nm[k])) paste0("$", nm[k]) else sprintf("[[%d]]", k)
      o[k] <- list(reduire(o[[k]], garder, paste0(chemin, etiq)))
    }
  } else if (is.double(o) && length(o) > 1L) {
    o[!names(jb$aplatir(o, chemin)) %in% garder] <- NA_real_
  }
  o
}

# Chemins gardes pour un cas : ceux que liste le releve de JS3, plus ceux que
# les alterations ci-dessous ajoutent.
chemins_gardes <- function(nom, ref, blocs) {
  stats_boot <- function(n, s) sprintf("bootstrap$stats_boot[%d]", indice(ref, n, s))
  extras <- switch(nom,
    premium_interieur = c('bootstrap$p_mc["BP"]', "bootstrap$sigma_boot[5]", "lr_delta$borne0$lr_boot[1]",
                          stats_boot(483L, "Runs")),
    reserve2 = c(stats_boot(1L, "Calendrier"), stats_boot(1L, "MinP4")))
  c(blocs[[nom]]$feuilles$chemin, extras)
}

blocs_js3 <- function()
  jb$lire_comparer(jb$lire_releve(RELEVE_JS3)$comparer$lignes)$blocs

# Ligne de codes_de_sortie.txt de la batterie unitaire (issue #701), et releve
# de JS3 complete de cette ligne, avant son etat "apres".
ligne_unitaire <- function(code = 0L, debut = "2026-11-30T19:36:41Z", fin = "2026-11-30T20:10:00Z",
                           options = "")
  sprintf("Rscript tests/test_unitaires.R%s | debut %s | fin %s | code de sortie %d",
          options, debut, fin, code)
SORTIE_UNITAIRE <- file.path(RACINE_DEPOT, "docs", "revues", "20261126-jalon-3.1.1", "poste-windows",
                             "information-main", "sortie_test_unitaires.txt")
# Fichiers de test de la sortie du 27/11 (63 au SHA de ce releve).
FICHIERS_FIXTURE <- sub("^== ", "", grep("^== test_[^ ]*[.]R$", jb$lire_sortie(SORTIE_UNITAIRE)$lignes,
                                         value = TRUE))
completer <- function(r) {
  r$unitaires <- jb$lire_sortie(SORTIE_UNITAIRE)
  l <- r$codes$lignes
  i <- grep("^git status --porcelain \\(apres\\)", l)
  stopifnot(length(i) == 1L, !any(grepl("test_unitaires", l, fixed = TRUE)))
  r$codes$lignes <- append(l, ligne_unitaire(), after = i - 1L)
  r
}

if ("--construire-extrait" %in% commandArgs(TRUE)) {
  local({
    j <- jb$juger_releve(completer(jb$lire_releve(RELEVE_JS3)), jb$lire_vues(jb$DOSSIER_REF),
                         fichiers = FICHIERS_FIXTURE)
    if (!j$accepte) stop("les references courantes n'acceptent pas le releve de JS3 : extrait non construit")
    blocs <- blocs_js3()
    extrait <- lapply(stats::setNames(names(blocs), names(blocs)), function(nom) {
      ref <- readRDS(jb$chemin_reference(nom))
      list(md5 = unname(tools::md5sum(jb$chemin_reference(nom))),
           ref = reduire(ref, chemins_gardes(nom, ref, blocs)))
    })
    saveRDS(extrait, FICHIER_EXTRAIT, version = 3, compress = "xz")
    cat("Extrait ecrit :", FICHIER_EXTRAIT, "(", file.size(FICHIER_EXTRAIT), "octets )\n")
  })
  quit(status = 0)
}

EXTRAIT <- readRDS(FICHIER_EXTRAIT)
CAS_JS3 <- names(EXTRAIT)
VUES <- lapply(EXTRAIT, function(e) jb$vue_reference(e$ref))

## --- Accord de l'extrait avec les references tant qu'elles sont celles de JS3 -
verifier("extrait : sept cas", length(CAS_JS3) == 7L && !anyDuplicated(CAS_JS3))
local({
  blocs <- blocs_js3()
  perimes <- character(0)
  for (nom in CAS_JS3) {
    f <- jb$chemin_reference(nom)
    if (!file.exists(f) || !identical(unname(tools::md5sum(f)), EXTRAIT[[nom]]$md5)) {
      perimes <- c(perimes, nom)
      next
    }
    ref <- readRDS(f)
    verifier(sprintf("extrait %s : identique a la reduction de la reference de JS3", nom),
             identical(reduire(ref, chemins_gardes(nom, ref, blocs)), EXTRAIT[[nom]]$ref))
  }
  if (length(perimes))
    cat("   references regenerees depuis JS3, accord de l'extrait sans objet pour :",
        paste(perimes, collapse = ", "), "\n")
})

## --- Alterations du releve -----------------------------------------------------
BRUT_JS3 <- jb$lire_releve(RELEVE_JS3)   # tel que verse : sans batterie unitaire
R0 <- completer(BRUT_JS3)
avec <- function(r, partie, lignes) { r[[partie]]$lignes <- lignes; r }

# Indices des lignes du bloc d'un cas.
plage <- function(l, cas) {
  i <- grep(sprintf("^=== %s : ", cas), l)
  fins <- c(grep("^=== ", l), grep("^BASCULE REFUSEE -- ", l), length(l) + 1L)
  stopifnot(length(i) == 1L)
  i:(min(fins[fins > i]) - 1L)
}
# Position de la ligne du chemin donne dans le bloc du cas (une et une seule).
position <- function(r, cas, chemin) {
  l <- r$comparer$lignes
  p <- plage(l, cas)
  j <- p[startsWith(l[p], paste0(" ", chemin, " "))]
  stopifnot(length(j) == 1L)
  j
}
champs <- function(ligne) strsplit(trimws(ligne), "[ ]+")[[1L]]
# Ligne de la part numerique : ecart et mesure de comparer_objets(), calcules
# sur la reference exacte et la valeur du poste a dix chiffres (ecart impose
# par l'argument s'il est donne).
une_feuille <- function(chemin, reference, poste, ecart = NULL) {
  relatif <- abs(reference) > jb$TOLERANCE
  if (is.null(ecart))
    ecart <- abs(as.numeric(fmt(poste)) - reference) / (if (relatif) abs(reference) else 1)
  sprintf(" %s %s %s %s %s", chemin, fmt(reference), fmt(poste), formatC(ecart, format = "e", digits = 3),
          if (relatif) "relatif" else "absolu")
}
ENTETE <- " chemin reference obtenu ecart mesure"
EXPLICATION <- grep("^Une feuille non numerique", jb$lire_releve(RELEVE_JS3)$comparer$lignes, value = TRUE)

# Lignes de la part numerique d'un bloc (sans l'entete du tableau).
lignes_numeriques <- function(b) {
  i <- grep("^--- Part numerique", b); j <- grep("^Synthese", b)
  l <- b[seq_len(j - i - 1L) + i]
  l[!grepl("^\\s*chemin\\s+reference", l)]
}
entier <- function(rx, l) as.numeric(sub(paste0("^.*?", rx, ".*$"), "\\1", grep(rx, l, value = TRUE), perl = TRUE))

# Recalcule, a partir des lignes de la part numerique d'un cas, tout ce qui en
# derive : synthese, titre et REFUS du bloc, bilan final, synthese et entrees
# de test_reproductibilite.R, ligne FIN s'il y en a une, codes de sortie.
resynchroniser <- function(r, cas) {
  l <- r$comparer$lignes
  p <- plage(l, cas)
  b <- l[p]
  num <- lignes_numeriques(b)
  i_num <- grep("^--- Part numerique", b)
  entete <- grep("^\\s*chemin\\s+reference\\s+obtenu", b[seq_along(b) > i_num], value = TRUE)
  ecarts <- vapply(num, function(x) as.numeric(champs(x)[4L]), numeric(1), USE.NAMES = FALSE)
  n <- length(num); au <- sum(ecarts >= jb$TOLERANCE)
  nn <- entier("\\(doit etre vide\\) : ([0-9]+) feuille", b)
  noeuds <- entier("([0-9]+) noeud\\(s\\) de structure", grep("^Synthese", b, value = TRUE))
  n_feuilles <- entier("^Synthese : ([0-9]+) feuille", b)
  emax <- formatC(max(c(0, ecarts)), format = "e", digits = 3)
  refus <- jb$refus_bascule(list(numerique = data.frame(ecart = ecarts),
                                 non_numerique = data.frame(mesure = rep("non numerique", nn)),
                                 structure = character(noeuds)))
  vides <- b[seq_along(b) > max(which(nzchar(b)))]
  bloc <- c(sprintf("=== %s : %s", cas, if (length(refus)) "BASCULE REFUSEE" else "derive numerique seule"),
            b[seq_len(i_num - 1L)[-1L]],
            sprintf("--- Part numerique (ecart decroissant) : %d feuille(s)", n),
            if (n) c(if (length(entete)) entete[1L] else ENTETE, num),
            sprintf(paste0("Synthese : %.0f feuille(s) ; part numerique %d, ecart maximal %s, %d au-dela du ",
                           "seuil 1e-06 de la CI ; part non numerique %.0f feuille(s), %.0f noeud(s) de structure"),
                    n_feuilles, n, emax, au, nn, noeuds),
            if (length(refus)) paste("REFUS :", refus), vides)
  l <- c(l[seq_len(p[1L] - 1L)], bloc, l[seq_along(l) > p[length(p)]])
  # Bilan final.
  i <- grep("^BASCULE REFUSEE -- ", l)
  if (length(i)) l <- l[seq_len(i[1L] - 1L)]
  noms <- sub("^=== (\\S+) : .*$", "\\1", grep("^=== ", l, value = TRUE))
  bilan <- unlist(lapply(noms, function(nom) {
    x <- grep("^REFUS : ", l[plage(l, nom)], value = TRUE)
    if (length(x)) paste0("  ", nom, " : ", sub("^REFUS : ", "", x))
  }))
  if (length(bilan))
    l <- c(l, "BASCULE REFUSEE -- ne pas commiter ces references :", bilan, EXPLICATION)
  r <- avec(r, "comparer", l)
  # test_reproductibilite.R.
  lr <- r$repro$lignes
  j <- grep(sprintf("^%s\\s+sigma_USP = ", cas), lr) + 1L
  ancienne <- lr[j]
  suffixe <- if (sub("^.*ecart maximal (\\S+).*$", "\\1", ancienne) == emax)
    sub("^.*ecart maximal \\S+", "", ancienne) else
      if (max(c(0, ecarts)) > 0) {
        m <- champs(num[which.max(ecarts)])
        sprintf(" (%s, %s)", m[5L], m[1L])
      } else ""
  lr[j] <- sprintf(paste0("            %s : %.0f feuille(s), %.0f non strictement identique(s), %.0f en ecart ",
                          "au seuil 1e-06 ; ecart maximal %s%s"),
                   if (au + nn + noeuds > 0) "NON CONFORME" else "CONFORME",
                   n_feuilles, n + nn, au + nn, emax, suffixe)
  fin_presente <- any(grepl("^FIN : ", lr))
  k <- grep("^ECHEC$|^OK : ", lr)[1L]
  sig <- grep("^\\S+\\s+sigma_USP = ", lr)
  tous <- sub("\\s.*$", "", lr[sig])
  entrees <- list()
  for (m in seq_along(sig)) {
    synthese <- sub("^\\s+", "", lr[sig[m] + 1L])
    if (!startsWith(synthese, "NON CONFORME")) next
    b <- l[plage(l, tous[m])]
    hors <- Filter(function(x) as.numeric(champs(x)[4L]) >= jb$TOLERANCE, lignes_numeriques(b))
    det <- vapply(hors, function(x) {
      y <- champs(x)
      sprintf("    %s [%s] : %s -> %s (ecart %s)", y[1L], y[5L], y[2L], y[3L], y[4L])
    }, character(1), USE.NAMES = FALSE)
    det <- c(det, rep("    tests[[1]]$verdict [non numerique] : OK -> ALERTE",
                      entier("\\(doit etre vide\\) : ([0-9]+) feuille", b)))
    if (length(det) > 10L) det <- c(det[1:10], sprintf("    ... et %d autre(s)", length(det) - 10L))
    if (entier("([0-9]+) noeud\\(s\\) de structure", grep("^Synthese", b, value = TRUE)) > 0)
      det <- c(det, "    structure (type ou attributs) differente : tests")
    entrees[[tous[m]]] <- c(sprintf("  - %s : ecart a la reference", tous[m]), paste0("    ", synthese), det)
  }
  lr <- c(lr[seq_len(k - 1L)],
          if (length(entrees)) c("ECHEC", unlist(entrees, use.names = FALSE))
          else sprintf("OK : reproductibilite et non-regression verifiees pour %d cas.", length(sig)),
          if (fin_presente) sprintf("FIN : %d echec(s)", length(entrees)))
  r <- avec(r, "repro", lr)
  lc <- r$codes$lignes
  code <- function(lc, rx, valeur) sub(sprintf("(%s .*code de sortie )[0-9]+", rx), sprintf("\\1%d", valeur), lc)
  lc <- code(lc, "comparer_references.R", as.integer(length(bilan) > 0L))
  avec(r, "codes", code(lc, "test_reproductibilite.R", as.integer(length(entrees) > 0L)))
}

# Remplace la ligne d'un chemin (nouvelle = character(0) : la supprime) et
# propage (remplacer) ou non (alterer) aux lignes derivees.
alterer <- function(r, cas, chemin, nouvelle) {
  l <- r$comparer$lignes
  j <- position(r, cas, chemin)
  avec(r, "comparer", c(l[seq_len(j - 1L)], nouvelle, l[-seq_len(j)]))
}
remplacer <- function(r, cas, chemin, nouvelle) resynchroniser(alterer(r, cas, chemin, nouvelle), cas)
# Ajoute une feuille a la part numerique d'un cas.
ajouter <- function(r, cas, chemin, reference, poste, ecart = NULL) {
  l <- r$comparer$lignes
  p <- plage(l, cas)
  j <- p[grepl("^\\s*chemin\\s+reference\\s+obtenu", l[p])]
  r <- avec(r, "comparer", append(l, une_feuille(chemin, reference, poste, ecart), after = j[length(j)]))
  resynchroniser(r, cas)
}
# Remplace, dans une sortie, la premiere ligne conforme a rx.
ligne <- function(r, partie, rx, remplacement, apres = 0L) {
  l <- r[[partie]]$lignes
  i <- grep(rx, l)
  i <- i[i > apres][1L]
  stopifnot(!is.na(i))
  l[i] <- sub(rx, remplacement, l[i])
  avec(r, partie, l)
}
# La meme, dans le bloc d'un cas de la comparaison.
ligne_cas <- function(r, cas, rx, remplacement)
  ligne(r, "comparer", rx, remplacement, apres = plage(r$comparer$lignes, cas)[1L] - 1L)

# TRUE si le releve est refuse, avec au moins un motif conforme a chaque
# expression de rx (exclusif : aux seuls points donnes, et tout motif conforme
# a l'une d'elles) ; sinon un message.
refuse <- function(r, points, rx, vues = VUES, cas = CAS_JS3, exclusif = TRUE, fichiers = FICHIERS_FIXTURE) {
  j <- jb$juger_releve(r, vues, cas, fichiers = fichiers)
  m <- j$motifs
  ok <- !j$accepte && nrow(m) > 0L && all(vapply(rx, function(x) any(grepl(x, m$motif)), logical(1))) &&
    if (exclusif) setequal(m$point, points) && all(grepl(paste(rx, collapse = "|"), m$motif))
    else all(points %in% m$point)
  if (ok) TRUE else
    paste(c(sprintf("accepte = %s", j$accepte), sprintf("[%s] %s : %s", m$cas, m$point, m$motif)),
          collapse = " | ")
}
accepte <- function(r, vues = VUES, cas = CAS_JS3, fichiers = FICHIERS_FIXTURE) {
  j <- jb$juger_releve(r, vues, cas, fichiers = fichiers)
  if (j$accepte && !nrow(j$motifs)) TRUE else paste(j$motifs$motif, collapse = " | ")
}

PI <- "premium_interieur"
REF_PI <- EXTRAIT[[PI]]$ref
SEUIL <- jb$TOLERANCE

## --- A0 : releve intact --------------------------------------------------------
J0 <- jb$juger_releve(R0, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)
verifier("A0 : le releve de JS3 est accepte, sans motif", J0$accepte && !nrow(J0$motifs))
verifier("A0 : les cinq points juges pour les sept cas (point 5 tenu sur premium_interieur seul)",
         identical(dim(J0$points), c(5L, 7L)) && all(J0$points[1:4, ] == "tenu") &&
         identical(unname(J0$points["5", ]), ifelse(CAS_JS3 == PI, "tenu", "sans objet")))
verifier("A0 : SHA releve et deux feuilles au-dela (BP et BP79, ligne 483), rapport derive / distance",
         identical(J0$sha, "fc023a370359d93015730515c0d94b5045fb62ce") &&
         identical(J0$au_dela$chemin, c("bootstrap$stats_boot[13470]", "bootstrap$stats_boot[14469]")) &&
         identical(J0$au_dela$statistique, c("BP", "BP79")) && all(J0$au_dela$ligne == 483L) &&
         all(J0$au_dela$statut == "admise") &&
         isTRUE(all.equal(J0$au_dela$derive_sur_distance, c(4.85e-07, 8.02e-08), tolerance = 0.01)))
verifier("A0 (garde Q-79-5) : la part numerique jugee n'est pas vide (9734 lignes confrontees aux references)",
         sum(vapply(blocs_js3(), function(b) nrow(b$feuilles), integer(1))) == 9734L)
verifier("A0 : des p non simulees listees sous le seuil sont tolerees (R13)",
         any(grepl("^tests\\[\\[[0-9]+\\]\\]\\$p_(asymptotique|retenue)$",
                   unlist(lapply(blocs_js3(), function(b) b$feuilles$chemin)))))

verifier("outil d'alteration : resynchroniser() un releve intact ne change rien",
         all(vapply(c("premium", "reserve2", "premium_interieur"), function(nom) {
           r <- resynchroniser(R0, nom)
           identical(r$comparer$lignes, R0$comparer$lignes) && identical(r$repro$lignes, R0$repro$lignes) &&
             identical(r$codes$lignes, R0$codes$lignes)
         }, logical(1))))

## --- A1, A2 : points 1 et 2 ----------------------------------------------------
verifier("A1 : une feuille non numerique -> point 1", {
  r <- ligne_cas(R0, "premium", "(\\(doit etre vide\\) : )0", "\\11")
  l <- r$comparer$lignes
  r <- avec(r, "comparer", append(l, c(ENTETE, " tests[[1]]$verdict OK ALERTE  non numerique"),
                                  after = plage(l, "premium")[2L]))
  refuse(resynchroniser(r, "premium"), "1", "part non numerique non vide : 1 feuille")
})
verifier("A1 : un noeud de structure -> point 1", {
  r <- ligne_cas(R0, "premium", "0 noeud", "1 noeud")
  l <- r$comparer$lignes
  r <- avec(r, "comparer", append(l, "Structure (type ou attributs) differente : tests",
                                  after = plage(l, "premium")[2L]))
  refuse(resynchroniser(r, "premium"), "1", "structure differente : 1 noeud")
})
verifier("A2 : parametre_final$sigma_usp a 1,5e-6 -> point 2", {
  v <- EXTRAIT$premium$ref$parametre_final$sigma_usp
  refuse(ajouter(R0, "premium", "parametre_final$sigma_usp", v, v * (1 + 1.5e-6)),
         "2", "parametre_final au-dela du seuil : parametre_final\\$sigma_usp")
})
verifier("A2 bis : sigma_USP de test_reproductibilite.R a 1,5e-6 de la reference -> point 2", {
  s <- EXTRAIT$premium$ref$parametre_final$sigma_usp
  l <- R0$repro$lignes
  i <- grep("^premium\\s+sigma_USP = ", l)
  l[i] <- sub("= [0-9.]+", sprintf("= %.10f", s * (1 + 1.5e-6)), l[i])
  refuse(avec(R0, "repro", l), "2", "sigma_USP non conforme")
})

## --- A3 : point 3 --------------------------------------------------------------
p1 <- REF_PI$tests[[1]]$p_retenue
verifier("A3 (premisse) : tests[[1]]$p_retenue de premium_interieur est Monte-Carlo",
         startsWith(REF_PI$tests[[1]]$nature_p, "Monte-Carlo"))
R_A3 <- ajouter(R0, PI, "tests[[1]]$p_retenue", p1, p1, 1e-16)
verifier("A3 : p_retenue Monte-Carlo listee a 1e-16 -> point 3",
         refuse(R_A3, "3", "p Monte-Carlo listee\\(s\\) au seuil 0, dont tests\\[\\[1\\]\\]\\$p_retenue"))
verifier("A3 : p_retenue listee d'une ligne sans nature_p -> point 3", {
  v <- VUES
  v[[PI]]$ref$tests[[1]]$nature_p <- NA_character_
  refuse(R_A3, "3", "p_retenue listee sans nature_p", vues = v)
})
verifier("A3 bis : bootstrap$p_mc[\"BP\"] decalee d'un pas 1/1000 -> point 3", {
  p <- REF_PI$bootstrap$p_mc[["BP"]]
  refuse(ajouter(R0, PI, 'bootstrap$p_mc["BP"]', p, p + 1 / 1000),
         "3", "p Monte-Carlo listee.*bootstrap\\$p_mc")
})
verifier("A3 ter : lr_delta$borne0$p_mc listee a 1e-16 -> point 3 (R11)", {
  p <- REF_PI$lr_delta$borne0$p_mc
  refuse(ajouter(R0, PI, "lr_delta$borne0$p_mc", p, p, 1e-16),
         "3", "p Monte-Carlo listee.*lr_delta\\$borne0\\$p_mc")
})
verifier("A3 : p non simulee au-dela du seuil -> point 3 (R13)", {
  listes <- blocs_js3()[[PI]]$feuilles$chemin
  k <- Filter(function(k) isTRUE(REF_PI$tests[[k]]$p_asymptotique > 1e-3) &&
                !sprintf("tests[[%d]]$p_asymptotique", k) %in% listes, seq_along(REF_PI$tests))[1L]
  p <- REF_PI$tests[[k]]$p_asymptotique
  refuse(ajouter(R0, PI, sprintf("tests[[%d]]$p_asymptotique", k), p, p * (1 + 1.5e-6)),
         "3", "p-value, B_effectif ou p_mc_regime au-dela du seuil : tests")
})
R14 <- local({
  p <- REF_PI$metadata$permutation_pente$p_bilateral
  ajouter(R0, PI, "metadata$permutation_pente$p_bilateral", p, p, 1e-16)
})
verifier("R14 : p_bilateral de permutation listee sous le seuil, methode enumeration -> accepte",
         identical(REF_PI$metadata$permutation_pente$methode, "enumeration") && isTRUE(accepte(R14)))
verifier("R14 : meme ligne, methode aleatoire (Monte-Carlo) -> point 3", {
  v <- VUES
  v[[PI]]$ref$metadata$permutation_pente$methode <- "aleatoire"
  refuse(R14, "3", "p Monte-Carlo listee.*p_bilateral", vues = v)
})

## --- A4 : point 4 --------------------------------------------------------------
verifier("A4 : deux appels a graine identique differents -> point 4",
         refuse(avec(R0, "repro", c(R0$repro$lignes,
                                    "  - premium : deux appels a graine identique different")),
                "4", "volet identical\\(\\) en echec.*premium"))
local({
  l <- R0$repro$lignes
  coupe <- avec(R0, "repro", l[seq_len(grep("^ECHEC$", l) - 1L)])
  verifier("A4 bis : sortie de test_reproductibilite.R sans bilan final (tronquee) -> refus",
           refuse(coupe, "garde", "ni OK ni ECHEC final", exclusif = FALSE))
  verifier("A4 bis : sortie tronquee -> le point 4 n'est tenu pour aucun cas",
           all(jb$juger_releve(coupe, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)$points["4", ] == "non juge"))
  verifier("A4 bis : moins de sept lignes sigma_USP -> refus",
           refuse(avec(R0, "repro", l[-(grep("^reserve2_trapeze\\s", l) + 0:1)]), "garde",
                  "cas absent de sortie_test_reproductibilite"))
  verifier("A4 bis : ligne de synthese absente apres sigma_USP -> refus",
           refuse(avec(R0, "repro", l[-(grep("^premium\\s+sigma_USP", l) + 1L)]), "garde",
                  "ligne de synthese absente", exclusif = FALSE))
  verifier("A4 bis : echec d'une autre nature (ok = FALSE) -> refus",
           refuse(avec(R0, "repro", c(l, "  - premium : run_engine() a renvoye ok = FALSE")), "garde",
                  "autre qu'un ecart a la reference"))
})

## --- A5 : point 5 --------------------------------------------------------------
F1 <- "bootstrap$stats_boot[13470]"
r1 <- REF_PI$bootstrap$stats_boot[13470L]
poste_f1 <- function(poste) remplacer(R0, PI, F1, une_feuille(F1, r1, poste))
verifier("A5a : la replication du poste franchit la statistique observee (0,076) -> point 5",
         refuse(poste_f1(0.076), "5", "13470.*franchit la statistique observee"))
verifier("A5b : la replication du poste egale l'observee a dix chiffres -> point 5",
         refuse(poste_f1(REF_PI$bootstrap$stats_obs$BP), "5",
                "13470.*egale a la statistique observee \\(a la marge"))
# Valeur du poste a 1,5e-6 de la reference (en absolu quand elle est quasi
# nulle) : au-dela du seuil.
au_dela_de <- function(v) if (abs(v) > jb$TOLERANCE) v * (1 + 1.5e-6) else v + 1.5e-6
# A5c a A5e : une autre feuille prend la place de [13470] au-dela du seuil.
a_la_place <- function(chemin, v) remplacer(R0, PI, F1, une_feuille(chemin, v, au_dela_de(v)))
verifier("A5c : bootstrap$sigma_boot[5] au-dela du seuil -> point 5",
         refuse(a_la_place("bootstrap$sigma_boot[5]", REF_PI$bootstrap$sigma_boot[5]), "5",
                "sigma_boot\\[5\\] : feuille hors de bootstrap\\$stats_boot"))
verifier("A5d : lr_delta$borne0$lr_boot[1] au-dela du seuil -> point 5 (L1)",
         refuse(a_la_place("lr_delta$borne0$lr_boot[1]", REF_PI$lr_delta$borne0$lr_boot[1]), "5",
                "lr_boot\\[1\\] : feuille hors de bootstrap\\$stats_boot"))
verifier("A5e : colonne a statistique discrete (Runs, ligne 483) -> point 5 (L2)", {
  k <- indice(REF_PI, 483L, "Runs")
  refuse(a_la_place(sprintf("bootstrap$stats_boot[%d]", k), REF_PI$bootstrap$stats_boot[k]), "5",
         "statistique discrete")
})
# A5f : l'observee est placee juste au-dessus de la replication (dans l'objet
# et dans ses feuilles) ; celle du poste passe juste en dessous.
verifier("A5f : stats_obs$BP du poste passe sous la replication -> point 5 (R6)", {
  o <- 0.01583627
  v <- VUES
  v[[PI]]$ref$bootstrap$stats_obs$BP <- o
  v[[PI]]$feuilles[["bootstrap$stats_obs$BP"]] <- o
  refuse(ajouter(R0, PI, "bootstrap$stats_obs$BP", o, 0.015836262), "5",
         "13470.*franchit la statistique observee", vues = v)
})
verifier("point 5 : statistique observee non finie -> refus", {
  v <- VUES
  v[[PI]]$ref$bootstrap$stats_obs$BP <- NA_real_
  refuse(R0, "5", "13470.*statistique observee non finie", vues = v)
})
verifier("R5 : replication egale a l'observee dans la reference -> point 5", {
  v <- VUES
  v[[PI]]$ref$bootstrap$stats_obs$BP <- v[[PI]]$ref$bootstrap$stats_boot[13470L]
  refuse(R0, "5", "13470.*egale a la statistique observee dans la reference", vues = v)
})

## --- G : gardes ----------------------------------------------------------------
# Dossier de releve temporaire, a partir des lignes d'un releve.
ecrire_releve <- function(r, eol = "\n", bom = FALSE) {
  d <- tempfile("releve_"); dir.create(d)
  for (k in names(jb$FICHIERS_RELEVE)) {
    con <- file(file.path(d, jb$FICHIERS_RELEVE[[k]]), "wb")
    if (bom) writeBin(as.raw(c(0xef, 0xbb, 0xbf)), con)
    writeLines(r[[k]]$lignes, con, sep = eol, useBytes = TRUE)
    close(con)
  }
  d
}
verifier("G1 : releve en CRLF avec BOM (Windows) accepte",
         { d <- ecrire_releve(R0, eol = "\r\n", bom = TRUE); on.exit(unlink(d, recursive = TRUE))
           accepte(jb$lire_releve(d)) })
local({
  cas_fichier <- function(nom, k, alterer, rx) {
    d <- ecrire_releve(R0); on.exit(unlink(d, recursive = TRUE))
    alterer(file.path(d, jb$FICHIERS_RELEVE[[k]]))
    r <- jb$lire_releve(d)
    verifier(sprintf("G1 : %s (%s) -> refus", nom, jb$FICHIERS_RELEVE[[k]]),
             refuse(r, "garde", paste0(jb$FICHIERS_RELEVE[[k]], " : ", rx), exclusif = FALSE))
  }
  for (k in names(jb$FICHIERS_RELEVE)) {
    cas_fichier("fichier vide", k, function(f) writeLines(character(0), f), "fichier vide")
    cas_fichier("fichier absent", k, unlink, "fichier absent")
    cas_fichier("fichier en UTF-16", k, function(f) writeBin(as.raw(c(0xff, 0xfe, 0x67, 0x00)), f),
                "fichier illisible : octet nul")
  }
})
local({
  l <- R0$comparer$lignes
  verifier("G1 : un cas absent de la comparaison -> refus",
           refuse(avec(R0, "comparer", l[-plage(l, "reserve2_trapeze")]), "garde",
                  "cas absent de sortie_comparer"))
  verifier("G1 : un cas en double -> refus",
           refuse(avec(R0, "comparer", append(l, l[plage(l, "reserve2")], after = 0L)), "garde",
                  "cas en double"))
  verifier("G1 : comparaison tronquee au milieu -> refus",
           refuse(avec(R0, "comparer", l[seq_len(length(l) %/% 2L)]), "garde",
                  "bloc tronque|cas absent", exclusif = FALSE))
  verifier("G1 : bilan BASCULE REFUSEE coupe -> refus",
           refuse(avec(R0, "comparer", l[seq_len(grep("^BASCULE REFUSEE -- ", l) - 1L)]), "garde",
                  c("bilan BASCULE REFUSEE absent ou en trop", "different des lignes REFUS")))
})
verifier("G1 (garde Q-79-5) : aucun cas a juger -> refus",
         refuse(R0, "garde", "aucun cas a juger", cas = character(0), exclusif = FALSE))
verifier("G1 : reference absente -> refus", {
  v <- VUES; v[["reserve2"]] <- NULL
  refuse(R0, "garde", "reference absente", vues = v)
})
F2 <- "bootstrap$stats_boot[652]"
verifier("G2 : une ligne supprimee -> refus (decompte different de la synthese)",
         refuse(alterer(R0, "premium", F2, character(0)), "garde",
                "1583 ligne\\(s\\) lue\\(s\\) pour une part numerique annoncee de 1584"))
c2 <- champs(R0$comparer$lignes[position(R0, "premium", F2)])
verifier("G3 : valeur de reference imprimee modifiee -> refus (R9)",
         refuse(alterer(R0, "premium", F2, sprintf(" %s 0.25 %s %s relatif", F2, c2[3L], c2[4L])),
                "garde", "pas du meme etat"))
verifier("R10 : ecart imprime 1.000e-06 non compte par la synthese -> refus",
         refuse(alterer(R0, "premium", F2, sprintf(" %s %s %s 1.000e-06 relatif", F2, c2[2L], c2[3L])),
                "garde", c("1 ligne\\(s\\) au seuil ou au-dela pour 0", "incoherent avec les valeurs",
                           "ecart maximal de la synthese")))

## --- Ecart et mesure recalcules (relecture d'actuary) --------------------------
INCOHERENT <- "ecart ou mesure imprime incoherent avec les valeurs sur 1 ligne\\(s\\), dont "
verifier("ecart : stats_boot[652] du poste a 5,5 sous un ecart imprime 1.724e-09 -> refus",
         refuse(alterer(R0, "premium", F2, sprintf(" %s %s 5.5 %s relatif", F2, c2[2L], c2[4L])),
                "garde", paste0(INCOHERENT, "bootstrap\\$stats_boot\\[652\\]")))
verifier("ecart : sigma_boot[883] du poste a 0,5 sous un ecart imprime 6.868e-10 -> refus", {
  f <- "bootstrap$sigma_boot[883]"
  c3 <- champs(R0$comparer$lignes[position(R0, "premium", f)])
  refuse(alterer(R0, "premium", f, sprintf(" %s %s 0.5 %s relatif", f, c3[2L], c3[4L])),
         "garde", paste0(INCOHERENT, "bootstrap\\$sigma_boot\\[883\\]"))
})
verifier("ecart : [13470] du poste a 0,05 sous un ecart imprime 1.814e-06 -> refus", {
  c1 <- champs(R0$comparer$lignes[position(R0, PI, F1)])
  refuse(alterer(R0, PI, F1, sprintf(" %s %s 0.05 %s relatif", F1, c1[2L], c1[4L])),
         "garde", c(paste0(INCOHERENT, "bootstrap\\$stats_boot\\[13470\\]"),
                    "entree ECHEC : feuille absente des ecarts"))
})
verifier("mesure : absolu imprime a la place de relatif -> refus",
         refuse(alterer(R0, "premium", F2, sprintf(" %s %s %s %s absolu", F2, c2[2L], c2[3L], c2[4L])),
                "garde", INCOHERENT))

## --- Controles de structure et de coherence ------------------------------------
# Releve tout vert : aucune feuille au-dela du seuil, et un cas (reserve2) sans
# aucune feuille differente.
VERT <- local({
  r <- remplacer(R0, PI, F1, character(0))
  r <- remplacer(r, PI, "bootstrap$stats_boot[14469]", character(0))
  l <- r$comparer$lignes
  p <- plage(l, "reserve2")
  r <- avec(r, "comparer", l[-p[startsWith(l[p], " ")]])
  resynchroniser(r, "reserve2")
})
verifier("tout vert : releve sans aucune feuille au-dela du seuil (et un cas sans ecart) accepte",
         any(grepl("^OK : ", VERT$repro$lignes)) && !any(grepl("^BASCULE|^REFUS", VERT$comparer$lignes)) &&
         identical(accepte(VERT), TRUE) && is.null(jb$juger_releve(VERT, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)$au_dela))
verifier("tout vert : bilan OK sur six cas au lieu de sept -> refus",
         refuse(ligne(VERT, "repro", "pour 7 cas", "pour 6 cas"), "garde", "bilan OK sur 6 cas au lieu de 7"))
verifier("tout vert : texte apres le bilan OK -> refus",
         refuse(avec(VERT, "repro", c(VERT$repro$lignes, "Execution halted")), "garde",
                "non reconnue.*Execution halted"))
verifier("nombre de feuilles de la synthese different de la reference -> refus",
         refuse(ligne_cas(R0, "premium", "Synthese : 58061", "Synthese : 58060"), "garde",
                "58060 feuille\\(s\\) au releve, 58061 dans la reference"))
verifier("nombre de feuilles de test_reproductibilite.R different -> refus",
         refuse(ligne(R0, "repro", "CONFORME : 58061", "CONFORME : 58060"), "garde",
                "test_reproductibilite.R : nombre de feuilles different"))
verifier("seuil imprime par la comparaison different de TOLERANCE -> refus",
         refuse(ligne_cas(R0, "premium", "seuil 1e-06", "seuil 1e-05"), "garde",
                "seuil du releve 1e-05 different de TOLERANCE"))
verifier("seuil imprime par test_reproductibilite.R different de TOLERANCE -> refus",
         refuse(ligne(R0, "repro", "seuil 1e-06", "seuil 1e-05"), "garde",
                "seuil de test_reproductibilite.R different"))
verifier("chemin liste plusieurs fois -> refus",
         refuse(ajouter(R0, "premium", F2, as.numeric(c2[2L]), as.numeric(c2[3L]), as.numeric(c2[4L])),
                "garde", "chemin liste plusieurs fois|valeur de reference differente", exclusif = FALSE) &&
         isTRUE(refuse(local({
           f <- EXTRAIT$premium$ref$bootstrap$stats_boot[652L]
           ajouter(R0, "premium", F2, f, as.numeric(c2[3L]), as.numeric(c2[4L]))
         }), "garde", "chemin liste plusieurs fois")))
verifier("titre d'un cas incoherent avec sa synthese -> refus",
         refuse(ligne_cas(R0, "premium", "derive numerique seule", "BASCULE REFUSEE"), "garde",
                "titre du cas incoherent"))
verifier("en-tete de la part non numerique different de la synthese -> refus",
         refuse(ligne_cas(R0, "premium", "(\\(doit etre vide\\) : )0", "\\11"), c("garde", "1"),
                c("entete et synthese differents", "part non numerique non vide")))
verifier("cas en ERREUR dans la comparaison -> refus, cas non juge", {
  l <- R0$comparer$lignes
  r <- avec(R0, "comparer", c("=== premium : ERREUR -- reference absente : x", "", l[-plage(l, "premium")]))
  isTRUE(refuse(r, "garde", "comparaison en erreur")) &&
    all(jb$juger_releve(r, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)$points[, "premium"] == "non juge")
})
verifier("cas non juge : reference absente ou d'un autre etat -> aucun point tenu", {
  v <- VUES; v[["reserve2"]] <- NULL
  w <- alterer(R0, "premium", F2, sprintf(" %s 0.25 %s %s relatif", F2, c2[3L], c2[4L]))
  all(jb$juger_releve(R0, v, CAS_JS3, fichiers = FICHIERS_FIXTURE)$points[, "reserve2"] == "non juge") &&
    all(jb$juger_releve(w, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)$points[, "premium"] == "non juge")
})
# Catalogue de Merz-Wuthrich : une statistique continue qui lui est propre est
# admise, une statistique discrete propre refusee.
REF_R2 <- EXTRAIT$reserve2$ref
r2_au_dela <- function(s) {
  k <- indice(REF_R2, 1L, s)
  v <- REF_R2$bootstrap$stats_boot[k]
  ajouter(R0, "reserve2", sprintf("bootstrap$stats_boot[%d]", k), v, au_dela_de(v))
}
verifier("reserve2 : MinP4 (catalogue Merz-Wuthrich, continue) au-dela du seuil -> admise",
         is.null(jb$USP_CATALOGUE_MC[["MinP4"]]) && identical(accepte(r2_au_dela("MinP4")), TRUE))
verifier("reserve2 : Calendrier (catalogue Merz-Wuthrich, discrete) au-dela du seuil -> point 5",
         is.null(jb$USP_CATALOGUE_MC[["Calendrier"]]) &&
         isTRUE(refuse(r2_au_dela("Calendrier"), "5", "statistique discrete")))

## --- Toute ligne non reconnue refuse le releve ---------------------------------
verifier("ligne inconnue dans codes_de_sortie.txt -> refus",
         refuse(avec(R0, "codes", c(R0$codes$lignes, "Erreur : arret")), "releve",
                "ligne non reconnue : Erreur"))
verifier("ligne inconnue dans un bloc de la comparaison -> refus",
         refuse(avec(R0, "comparer", append(R0$comparer$lignes, "Execution halted",
                                            after = plage(R0$comparer$lignes, "premium")[10L])),
                "garde", "ligne illisible|non reconnue", exclusif = FALSE))
verifier("ligne inconnue apres la synthese d'un cas -> refus", {
  l <- R0$comparer$lignes
  j <- grep("^Synthese", l)[1L]
  refuse(avec(R0, "comparer", append(l, "Error in f() : x", after = j)), "garde",
         "non reconnue apres la synthese", exclusif = FALSE)
})
verifier("lignes sous une part non numerique annoncee vide -> refus", {
  l <- R0$comparer$lignes
  refuse(avec(R0, "comparer", append(l, " tests[[1]]$verdict OK ALERTE  non numerique",
                                     after = plage(l, "premium")[2L])),
         "garde", "bloc tronque ou ligne non reconnue", exclusif = FALSE)
})
verifier("ligne avant le premier cas -> refus",
         refuse(avec(R0, "comparer", c("Error : x", R0$comparer$lignes)), "garde",
                "avant le premier cas"))
local({
  l <- R0$comparer$lignes
  i <- grep("^  premium_interieur : ", l)
  verifier("bilan final de la comparaison : ligne du cas coupee -> refus",
           refuse(avec(R0, "comparer", l[-i]), "garde", "different des lignes REFUS"))
  verifier("bilan final de la comparaison : autre cas cite -> refus",
           refuse(ligne(R0, "comparer", "^  premium_interieur : ", "  premium : "), "garde",
                  "different des lignes REFUS"))
  verifier("bilan final de la comparaison : explication coupee -> refus",
           refuse(avec(R0, "comparer", l[seq_len(i)]), "garde", "bilan BASCULE REFUSEE coupe"))
  verifier("ligne REFUS d'un cas absente -> refus",
           refuse(avec(R0, "comparer", l[!startsWith(l, "REFUS : ")]), "garde",
                  c("lignes REFUS absentes", "different des lignes REFUS")))
})
verifier("ecart maximal de la synthese faux -> refus",
         refuse(ligne_cas(R0, "premium", "ecart maximal 3.454e-08", "ecart maximal 3.454e-09"), "garde",
                c("ecart maximal de la synthese", "sorties incoherentes : ecart maximal")))
verifier("decompte des feuilles non identiques different entre les deux sorties -> refus",
         refuse(ligne(R0, "repro", "1584 non strictement", "1583 non strictement"), "garde",
                "1583 feuille\\(s\\) non identique\\(s\\) pour test_reproductibilite.R, 1584"))

## --- Gardes que les cas ci-dessus ne distinguaient pas (N8-4, #709) ------------
# Chacune est recouverte par une autre : le cas est juge sur le motif de la
# garde visee. Un seul cas juge (les six autres sortent alors en "cas
# inattendu"), pour la duree.
refuse_un <- function(r, rx) refuse(r, "garde", rx, cas = "premium", exclusif = FALSE)
verifier("N8-4 juger : ligne parasite dans le bilan BASCULE REFUSEE -> motif propre", {
  l <- R0$comparer$lignes
  i <- grep("^Une feuille non numerique", l)
  refuse_un(avec(R0, "comparer", append(l, "  ligne parasite", after = i - 1L)),
            "ligne non reconnue dans le bilan BASCULE REFUSEE")
})
verifier("N8-4 juger : bilan ECHEC sans aucune entree -> motif propre",
         refuse_un(ligne(VERT, "repro", "^OK : .*$", "ECHEC"), "bilan ECHEC sans aucune entree"))
i_premium <- grep("^premium\\s+sigma_USP", R0$repro$lignes)
verifier("N8-4 juger : ecarts au seuil de test_reproductibilite.R sans feuille au-dela pour la comparaison -> incoherentes",
         refuse_un(ligne(R0, "repro", "0 en ecart", "1 en ecart", apres = i_premium),
                   "sorties incoherentes : test_reproductibilite.R CONFORME avec 1 ecart"))
verifier("N8-4 juger : cas NON CONFORME sans ecart au seuil pour aucune des deux sorties -> incoherentes",
         refuse_un(ligne(R0, "repro", "CONFORME :", "NON CONFORME :", apres = i_premium),
                   "sorties incoherentes : test_reproductibilite.R NON CONFORME avec 0 ecart"))
verifier("N8-4 juger : cas des deux sorties non attendu -> cas inattendu, dans chacune",
         refuse_un(R0, paste("cas inattendu dans", jb$FICHIERS_RELEVE[c("comparer", "repro")])))
verifier("N8-4 juger : cas NON CONFORME sans entree ECHEC -> ensembles differents",
         refuse_un(ligne(VERT, "repro", "CONFORME :", "NON CONFORME :"),
                   "cas NON CONFORME et entrees ECHEC differents"))

## --- Ligne FIN : sortie de test_reproductibilite.R non coupee ------------------
avec_fin <- function(r, n) avec(r, "repro", c(r$repro$lignes, sprintf("FIN : %d echec(s)", n)))
AUTRE_SHA <- strrep("a", 40L)
sha <- function(r, s) ligne(r, "codes", "[0-9a-f]{40}", s)
avertit <- function(r) any(grepl("FIN : n echec", jb$juger_releve(r, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)$avertissements))
verifier("FIN : liste fermee des batteries sans cette ligne (JS3, 3.1.1)",
         identical(jb$SHA_SANS_FIN, c("fc023a370359d93015730515c0d94b5045fb62ce",
                                      "7ad4e2f7b9875c0692d5b7d3f32dae26173da8e4")))
verifier("FIN : releve de JS3 sans la ligne accepte avec avertissement", avertit(R0))
verifier("FIN : ligne presente et juste -> accepte, sans avertissement",
         identical(accepte(avec_fin(R0, 1L)), TRUE) && !avertit(avec_fin(R0, 1L)))
verifier("FIN : decompte different des entrees -> refus",
         refuse(avec_fin(R0, 2L), "garde", "2 echec\\(s\\) annonce\\(s\\), 1 entree"))
verifier("FIN : absente hors de la liste fermee -> refus",
         refuse(sha(R0, AUTRE_SHA), "garde", "derniere ligne \"FIN : n echec\\(s\\)\" absente"))
verifier("FIN : presente hors de la liste fermee -> accepte (echec et tout vert)",
         identical(accepte(sha(avec_fin(R0, 1L), AUTRE_SHA)), TRUE) &&
         identical(accepte(sha(avec_fin(VERT, 0L), AUTRE_SHA)), TRUE))
verifier("FIN : suivie d'une ligne -> refus",
         refuse(avec(R0, "repro", c(avec_fin(R0, 1L)$repro$lignes, "  - premium : x")), "garde",
                "non reconnue", exclusif = FALSE))
# Perte de la derniere entree (volet identical()) par coupure de la sortie.
verifier("FIN : bilan ECHEC coupe avant une entree \"deux appels\" -> refus", {
  r <- sha(R0, AUTRE_SHA)
  entiere <- c(r$repro$lignes, "  - premium : deux appels a graine identique different", "FIN : 2 echec(s)")
  isTRUE(refuse(avec(r, "repro", entiere), "4", "volet identical")) &&
    isTRUE(refuse(avec(r, "repro", entiere[seq_len(length(entiere) - 2L)]), "garde", "absente"))
})
local({
  l <- R0$repro$lignes
  n <- length(l)
  verifier("detail : lignes de feuilles absentes apres \"ecart a la reference\" -> refus",
           refuse(avec(R0, "repro", l[seq_len(n - 2L)]), "garde", "lignes de detail absentes"))
  verifier("detail : valeurs cadrees par des espaces (formatC) reconnues",
           identical(accepte(avec(R0, "repro", sub(" -> ", " ->     ", sub("\\] : ", "] :     ", l)))), TRUE))
  verifier("detail : derniere ligne de feuille absente -> refus",
           refuse(avec(R0, "repro", l[-n]), "garde", "lignes de detail absentes"))
  verifier("detail : derniere ligne coupee au milieu -> refus",
           refuse(avec(R0, "repro", c(l[-n], substr(l[n], 1L, 60L))), "garde", "lignes de detail absentes"))
  verifier("detail : feuille citee absente de la comparaison -> refus",
           refuse(avec(R0, "repro", sub("stats_boot\\[14469\\] \\[", "stats_boot[14470] [", l)), "garde",
                  "entree ECHEC : feuille absente"))
})

## --- test_reproductibilite.R : sa sortie reelle, sur des cas factices ----------
# Le script tel quel, avec un outils_tests.R factice (le vrai, puis des cas
# reduits a une liste) : derniere ligne FIN, et sortie lue sans motif.
local({
  d <- tempfile("repro_"); dir.create(d)
  on.exit(unlink(d, recursive = TRUE))
  file.copy(file.path(RACINE_DEPOT, "tests", "test_reproductibilite.R"), d)
  ref <- list(ok = TRUE, parametre_final = list(sigma_usp = 0.1), x = as.numeric(1:20))
  saveRDS(ref, file.path(d, "juste.rds"))
  writeLines(c(
    sprintf("ici <- getwd(); setwd(%s); source(\"tests/outils_tests.R\"); setwd(ici)", deparse(RACINE_DEPOT)),
    "chemin_reference <- function(nom) file.path(ici, paste0(nom, \".rds\"))",
    "executer_cas <- function(nom) { r <- readRDS(file.path(ici, \"juste.rds\"))",
    "  if (nom == \"faux\") { r$x <- r$x * 2; r$z <- 1 }; r }",
    "noms <- readLines(file.path(ici, \"cas.txt\"))",
    "CAS <- stats::setNames(vector(\"list\", length(noms)), noms)"),
    file.path(d, "outils_tests.R"))
  lancer <- function(noms) {
    writeLines(noms, file.path(d, "cas.txt"))
    for (n in noms) file.copy(file.path(d, "juste.rds"), file.path(d, paste0(n, ".rds")))
    owd <- setwd(d); on.exit(setwd(owd))
    o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), "test_reproductibilite.R",
                                  stdout = TRUE, stderr = FALSE))
    s <- attr(o, "status")
    list(statut = if (is.null(s)) 0L else s, lignes = sub("[ \t\r]+$", "", o))
  }
  a <- lancer("juste")
  p <- jb$lire_repro(a$lignes)
  verifier("test_reproductibilite.R (succes) : FIN : 0 echec(s) en derniere ligne, code 0, lu sans motif",
           a$statut == 0L && identical(a$lignes[length(a$lignes)], "FIN : 0 echec(s)") &&
           !length(p$motifs) && identical(p$fin, 0) && identical(p$n_ok, 1) && identical(names(p$cas), "juste"))
  b <- lancer(c("juste", "faux"))
  q <- jb$lire_repro(b$lignes)
  verifier("test_reproductibilite.R (echec) : FIN : 1 echec(s) en derniere ligne, code 1, lu sans motif",
           b$statut == 1L && identical(b$lignes[length(b$lignes)], "FIN : 1 echec(s)") &&
           !length(q$motifs) && identical(q$fin, 1) && identical(q$entrees, "faux : ecart a la reference"))
  verifier("lignes de detail reelles (plus de dix ecarts, structure) reconnues completes",
           q$cas$faux$n_ecarts > 10 && any(grepl("autre\\(s\\)$", q$details[[1L]])) &&
           any(grepl("^structure ", q$details[[1L]])) && jb$detail_complet(q$details[[1L]], q$cas$faux) &&
           !jb$detail_complet(utils::head(q$details[[1L]], 5L), q$cas$faux))
})

## --- Accord des references avec le SHA du releve (sans --references) -----------
local({
  git_ok <- nzchar(Sys.which("git")) &&
    identical(suppressWarnings(system2("git", "--version", stdout = FALSE, stderr = FALSE)), 0L)
  if (!git_ok) {
    cat("   [saute] git absent : accord des references avec le SHA non teste\n")
    if (identical(Sys.getenv("GITHUB_ACTIONS"), "true")) verifier("git disponible (obligatoire en CI)", FALSE)
    return(invisible())
  }
  d <- tempfile("depot git_"); dir.create(file.path(d, "tests", "reference"), recursive = TRUE)
  on.exit(unlink(d, recursive = TRUE))
  for (nom in CAS_JS3) saveRDS(EXTRAIT[[nom]]$ref, file.path(d, "tests", "reference", paste0(nom, ".rds")))
  dir.create(file.path(d, "tests", "unitaires"))
  for (f in FICHIERS_FIXTURE) writeLines("# vide", file.path(d, "tests", "unitaires", f))
  git <- function(...) suppressWarnings(system2("git", c("-C", shQuote(d), ...), stdout = TRUE, stderr = FALSE))
  commiter <- function(m) {
    git("add", "-A")
    git("-c", "user.name=t", "-c", "user.email=t@t", "-c", "commit.gpgsign=false", "commit", "-q", "-m", shQuote(m))
    git("rev-parse", "HEAD")
  }
  git("init", "-q")
  s1 <- commiter("references")
  controle <- function(s, ...) jb$controler_references(s, d, ...)
  verifier("git : SHA de HEAD, tests/reference/ propre -> ni motif ni avertissement",
           { x <- controle(s1); !length(x$motifs) && is.null(x$avertissement) })
  # #706 : un accord non verifiable refuse le releve, et le motif dit le remede.
  verifier("git : SHA inconnu du depot -> motif de refus, remedes git fetch --unshallow et --references (#706)",
           { x <- controle(strrep("0", 40L))
             !x$verifie && length(x$motifs) == 1L && grepl("inconnu du depot", x$motifs) &&
               grepl("git fetch --unshallow", x$motifs, fixed = TRUE) && grepl("--references=", x$motifs, fixed = TRUE) })
  verifier("git : commande absente -> motif de refus, remede --references (#706)",
           { x <- controle(s1, git = "git_absent_656")
             !x$verifie && length(x$motifs) == 1L && grepl("git indisponible", x$motifs) &&
               grepl("--references=", x$motifs, fixed = TRUE) })
  verifier("git : SHA verifie -> verifie = TRUE", controle(s1)$verifie)
  verifier("git : git status en echec (index corrompu) -> motif de refus, remede --references (#706)", {
    index <- file.path(d, ".git", "index")
    intact <- readBin(index, "raw", n = file.size(index))
    on.exit(writeBin(intact, index))
    writeBin(charToRaw("index corrompu"), index)
    x <- controle(s1)
    if (!x$verifie && length(x$motifs) == 1L && grepl("^git status en echec", x$motifs) &&
          grepl("--references=", x$motifs, fixed = TRUE)) TRUE else paste(c(x$motifs, "(aucun autre)"), collapse = " | ")
  })
  # Releve de JS3 sous le SHA du depot temporaire, avec sa ligne FIN.
  releve <- ecrire_releve(sha(avec_fin(R0, 1L), s1))
  js3 <- ecrire_releve(R0)
  on.exit(unlink(c(releve, js3), recursive = TRUE), add = TRUE)
  juger <- function(dossier, ...) jb$juger_dossier(dossier, ..., cas = CAS_JS3)
  verifier("juger_dossier : references verifiees par git -> accepte, sans md5 ni avertissement",
           { j <- juger(releve, racine = d); j$accepte && is.null(j$md5) && !length(j$avertissements) })
  verifier("juger_dossier : SHA inconnu (clone superficiel) -> refus par ce seul motif, md5 imprimes (#706)",
           { j <- juger(js3, racine = d)
             !j$accepte && nrow(j$motifs) == 1L && j$motifs$point == "releve" &&
             grepl("inconnu du depot.*git fetch --unshallow", j$motifs$motif) && length(j$md5) == 7L &&
             !anyNA(j$md5) })
  verifier("juger_dossier : git absent -> refus par ce seul motif, md5 imprimes (#706)",
           { j <- juger(releve, racine = d, git = "git_absent_656")
             !j$accepte && nrow(j$motifs) == 1L && grepl("^git indisponible", j$motifs$motif) &&
             length(j$md5) == 7L })
  designees <- file.path(d, "tests", "reference")
  verifier("juger_dossier : SHA inconnu et references designees -> accepte, AVERTISSEMENT \"accord non verifie\" et liste des tests non verifiee",
           { j <- juger(js3, references = designees, racine = d)
             j$accepte && length(j$md5) == 7L && length(j$avertissements) >= 2L &&
             sum(grepl("^accord non verifie : SHA ", j$avertissements)) == 1L &&
             sum(grepl(sprintf("liste des fichiers de test du SHA non verifiee.*: %d en-tete", length(FICHIERS_FIXTURE)),
                       j$avertissements)) == 1L })
  verifier("juger_dossier : references designees identiques a celles du SHA -> accepte, md5, aucun avertissement",
           { j <- juger(releve, references = designees, racine = d)
             j$accepte && length(j$md5) == 7L && !length(j$avertissements) })
  # --references ne contourne pas l'accord quand git connait le SHA.
  autres_refs <- tempfile("autres_references_"); dir.create(autres_refs)
  on.exit(unlink(autres_refs, recursive = TRUE), add = TRUE)
  file.copy(list.files(designees, full.names = TRUE), autres_refs)
  modifiee <- EXTRAIT$premium$ref; modifiee$ajout <- 1
  saveRDS(modifiee, file.path(autres_refs, "premium.rds"))
  verifier("juger_dossier : references designees differentes de celles du SHA connu -> refus, fichier nomme",
           { j <- juger(releve, references = autres_refs, racine = d)
             !j$accepte && any(grepl(sprintf(
               "^--references differe de tests/reference/ du SHA %s sur 1 fichier\\(s\\) : premium[.]rds$", s1),
               j$motifs$motif)) })
  # La liste des fichiers de test est lue au SHA releve.
  verifier("git : fichiers de test du SHA = en-tetes de la sortie ; SHA inconnu ou git absent -> NULL",
           setequal(jb$fichiers_unitaires(s1, d), FICHIERS_FIXTURE) && is.null(jb$fichiers_unitaires(AUTRE_SHA, d)) &&
             is.null(jb$fichiers_unitaires(NA_character_, d)) &&
             is.null(jb$fichiers_unitaires(s1, d, git = "git_absent_656")))
  writeLines("# vide", file.path(d, "tests", "unitaires", "test_ajoute.R"))
  s_plus <- commiter("un fichier de test de plus")
  plus <- ecrire_releve(sha(avec_fin(R0, 1L), s_plus))
  on.exit(unlink(plus, recursive = TRUE), add = TRUE)
  verifier("juger_dossier : un fichier de test du SHA absent de la sortie -> refus",
           { j <- juger(plus, racine = d)
             !j$accepte && nrow(j$motifs) == 1L && j$motifs$point == "unitaire" &&
             grepl("1 fichier\\(s\\) de test du SHA absent\\(s\\) de la sortie : test_ajoute[.]R", j$motifs$motif) })
  unlink(file.path(d, "tests", "unitaires"), recursive = TRUE)
  s_sans <- commiter("aucun fichier de test")
  sans <- ecrire_releve(sha(avec_fin(R0, 1L), s_sans))
  on.exit(unlink(sans, recursive = TRUE), add = TRUE)
  verifier("juger_dossier : aucun fichier de test au SHA releve -> refus (comparaison vide)",
           { j <- juger(sans, racine = d)
             !j$accepte && any(grepl("aucun fichier de test au SHA releve", j$motifs$motif)) })
  writeLines("x", file.path(d, "tests", "reference", "autre.txt"))
  verifier("juger_dossier : tests/reference/ modifie (fichier non suivi) -> refus",
           { j <- juger(releve, racine = d)
             !j$accepte && identical(j$motifs$motif, "tests/reference/ modifie dans l'arbre de travail") })
  s2 <- commiter("autre reference")
  verifier("juger_dossier : tests/reference/ du SHA different de celui de HEAD -> refus",
           { j <- juger(releve, racine = d)
             !j$accepte && nrow(j$motifs) == 1L && grepl("differe de celui de HEAD", j$motifs$motif) })
})

## --- Conditions du releve : arbre propre, SHA, commandes et codes --------------
local({
  l <- R0$codes$lignes
  cas_codes <- function(nom, lignes, rx)
    verifier(paste("releve :", nom), refuse(avec(R0, "codes", lignes), "releve", rx))
  cas_codes("arbre non propre avant", sub("(avant\\) : \\[)\\]", "\\1 M R/engine.R]", l),
            "arbre non propre ou non releve \\(git status --porcelain avant\\)")
  cas_codes("etat apres la batterie absent", l[!grepl("\\(apres\\)", l)], "porcelain apres")
  verifier("releve : SHA absent (et la sortie sans ligne FIN n'est alors plus exemptee)",
           refuse(avec(R0, "codes", l[!grepl("rev-parse", l)]), c("releve", "garde"),
                  c("SHA non releve", "derniere ligne \"FIN : n echec\\(s\\)\" absente")))
  cas_codes("commande absente", l[!grepl("comparer_references", l)],
            "commande non relevee.*comparer_references")
  cas_codes("comparaison restreinte a un cas", sub("--deux-parts", "--deux-parts premium", l),
            "commande non relevee.*comparer_references")
  cas_codes("code de sortie de comparer_references.R incoherent",
            sub("(--deux-parts .*code de sortie )1", "\\10", l), "comparer_references.R incoherent")
  cas_codes("code de sortie de test_reproductibilite.R incoherent",
            sub("(reproductibilite.R .*code de sortie )1", "\\10", l), "reproductibilite.R incoherent")
  # Le SHA et l'etat "avant" precedent toutes les commandes. Le releve de JS3
  # porte ces deux lignes en tete.
  for (quoi in list(c("^git rev-parse HEAD : ", "git rev-parse HEAD"),
                    c("^git status --porcelain \\(avant\\)", "git status --porcelain \\(avant\\)"))) {
    x <- grep(quoi[1L], l, value = TRUE); reste <- l[!grepl(quoi[1L], l)]
    premiere <- min(grep("^Rscript ", reste))
    for (position in c(premiere, length(reste)))
      cas_codes(sprintf("%s place apres %s", gsub("\\", "", quoi[2L], fixed = TRUE),
                        if (position == premiere) "la premiere commande" else "toutes les lignes"),
                append(reste, x, after = position), paste(quoi[2L], "releve apres le debut des commandes"))
  }
  # Code de sortie de Windows hors des entiers : refus motive, sans erreur.
  for (cmd in list(c("(--deux-parts .*code de sortie )[0-9]+", "code de sortie 3221225477 inattendu : comparer"),
                   c("(reproductibilite[.]R .*code de sortie )[0-9]+", "code de sortie 3221225477 inattendu : test_repro"),
                   c("(test_unitaires[.]R .*code de sortie )[0-9]+",
                     "batterie unitaire en echec : code de sortie 3221225477")))
    cas_codes(paste("code de sortie 3221225477 :", cmd[2L]), sub(cmd[1L], "\\13221225477", l), cmd[2L])
  cas_codes("batterie lancee avant la fin de la comparaison",
            sub("(reproductibilite.R \\| debut )[^ ]+", "\\12026-11-30T19:00:00Z", l),
            "commence avant la fin")
})

## --- Batterie unitaire complete : seconde condition du verdict (#701) ----------
local({
  j <- jb$juger_releve(BRUT_JS3, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)
  verifier("#701, #706 : le releve de JS3 tel que verse (sans batterie unitaire) est refuse, par ces deux motifs",
           !j$accepte && nrow(j$motifs) == 2L &&
             setequal(j$motifs$point, c("garde", "releve")) &&
             any(grepl("^batterie unitaire complete non relevee", j$motifs$motif)) &&
             any(j$motifs$motif == "sortie_test_unitaires.txt : fichier absent"))
  l <- BRUT_JS3$codes$lignes
  i <- grep("\\(apres\\)", l)
  # Releve de JS3 complete des lignes donnees, avant l'etat "apres".
  avec_unitaires <- function(...) avec(R0, "codes", append(l, c(...), after = i - 1L))
  verifier("#701 : batterie unitaire en code 0, relevee une fois -> accepte, sans avertissement",
           { k <- jb$juger_releve(avec_unitaires(ligne_unitaire(0L)), VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)
             k$accepte && !nrow(k$motifs) && !any(grepl("code de sortie non nul", k$avertissements)) })
  for (code in c(1L, 2L, 137L))
    verifier(sprintf("#701 : batterie unitaire en code %d -> refus", code),
             refuse(avec_unitaires(ligne_unitaire(code)), "releve",
                    sprintf("^batterie unitaire en echec : code de sortie %d$", code)))
  verifier("#701 : ligne de la batterie unitaire en double (les deux en code 0) -> refus",
           refuse(avec_unitaires(ligne_unitaire(), ligne_unitaire()), "releve",
                  "^batterie unitaire relevee plusieurs fois : 2 lignes$"))
  verifier("#701 : batterie en echec puis relancee en succes -> refus (en double)",
           refuse(avec_unitaires(ligne_unitaire(1L), ligne_unitaire(0L)), "releve",
                  "relevee plusieurs fois"))
  for (option in c(" --lot=1/3", " --fichiers=test_bartels", " --parallele"))
    verifier(sprintf("#701 : batterie unitaire lancee avec%s -> refus", option),
             refuse(avec_unitaires(ligne_unitaire(options = option)), "releve",
                    "^batterie unitaire incomplete \\(option\\) ou ligne non conforme"))
  verifier("#701 : les seuls fichiers de test relances un a un (test_perequation.R, test_bartels.R) ne suffisent pas",
           any(grepl("test_bartels", l)) &&
           isTRUE(refuse(avec(R0, "codes", l), "releve", "^batterie unitaire complete non relevee")))
  # La commande unitaire, meme en echec, n'est pas traitee comme une commande
  # informative ; une autre commande en echec reste un avertissement.
  verifier("releve : autre commande en code non nul -> avertissement, sans effet sur le verdict",
           { r <- avec(R0, "codes", sub("(test_bartels\\.R .*code de sortie )0", "\\11", R0$codes$lignes))
             k <- jb$juger_releve(r, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)
             k$accepte && identical(grep("code de sortie non nul", k$avertissements, value = TRUE),
                                    paste0("autre commande en code de sortie non nul, non jugee par ce script : ",
                                           "Rscript tests/unitaires/test_bartels.R (code 1)")) })
  # Mineur 8 m-1 (revue de version) : horodatages et position de l'etat "apres".
  verifier("releve : fin anterieure au debut (batterie unitaire) -> refus",
           refuse(avec_unitaires(ligne_unitaire(fin = "2026-11-30T19:36:40Z")), "releve",
                  "^fin anterieure au debut : Rscript tests/test_unitaires\\.R$"))
  verifier("releve : fin anterieure au debut (comparer_references.R) -> refus",
           refuse(avec(R0, "codes", sub("(--deux-parts .*\\| fin )[^ ]+", "\\12026-11-30T19:26:21Z",
                                        R0$codes$lignes)),
                  "releve", "^fin anterieure au debut : Rscript tests/comparer_references\\.R --deux-parts$"))
  verifier("releve : fin egale au debut -> admise",
           identical(accepte(avec_unitaires(ligne_unitaire(fin = "2026-11-30T19:36:41Z"))), TRUE))
  APRES <- "^git status --porcelain \\(apres\\)"
  lr <- R0$codes$lignes
  apres <- grep(APRES, lr, value = TRUE); reste <- lr[!grepl(APRES, lr)]
  for (position in c(2L, length(reste) - 1L))
    verifier(sprintf("releve : etat \"apres\" place avant %s -> refus",
                     if (position == 2L) "les commandes" else "la derniere commande"),
             refuse(avec(R0, "codes", append(reste, apres, after = position)), "releve",
                    "porcelain \\(apres\\) releve avant la fin des commandes"))
  verifier("releve : verdict imprime une fois, sans rappel a part", {
    s <- utils::capture.output(jb$imprimer_jugement(jb$juger_releve(R0, VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)))
    identical(grep("VERDICT|RAPPEL", s, value = TRUE), "VERDICT : releve ACCEPTE")
  })
})

## --- Bilan de la batterie unitaire (#706) --------------------------------------
local({
  l <- R0$unitaires$lignes
  i_total <- grep("^TOTAL : ", l)
  avec_sortie <- function(lignes) avec(R0, "unitaires", lignes)
  total <- function(n, ok, echec = 0L, attendu = 0L, inattendu = 0L)
    avec_sortie(replace(l, i_total, sprintf(paste0("TOTAL : %d assertions, %d ok, %d echec(s), %d echec(s) ",
      "attendu(s) (defauts connus), %d succes inattendu(s)"), n, ok, echec, attendu, inattendu)))
  verifier("#706 : sortie reelle du poste Windows : 4611 assertions, quatre sauts, tous admis", {
    u <- J0$unitaires
    u$total[["n"]] == 4611 && nrow(u$sauts) == 4L && !anyNA(u$sauts$raison) && !length(u$motifs) })
  verifier("#706 : ligne TOTAL absente (fichier interrompu) -> refus",
           refuse(avec_sortie(l[-i_total]), "unitaire", "ligne TOTAL absente ou repetee \\(0 ligne"))
  verifier("#706 : ligne TOTAL en double -> refus",
           refuse(avec_sortie(append(l, l[i_total], after = i_total)), "unitaire",
                  "ligne TOTAL absente ou repetee \\(2 ligne"))
  verifier("#706 : aucune assertion au bilan -> refus",
           refuse(total(0L, 0L), "unitaire", "aucune assertion comptee"))
  verifier("#706 : un echec au bilan sous un code de sortie 0 -> refus",
           refuse(total(4611L, 4610L, 1L), "unitaire", "1 echec\\(s\\) et 0 succes inattendu"))
  verifier("#706 : un succes inattendu au bilan -> refus",
           refuse(total(4611L, 4610L, inattendu = 1L), "unitaire", "0 echec\\(s\\) et 1 succes inattendu"))
  verifier("#706 : ligne TOTAL incoherente -> refus",
           refuse(total(4611L, 4600L), "unitaire", "ligne TOTAL incoherente"))
  verifier("#706 : derniere ligne differente de OK (sortie coupee) -> refus",
           refuse(avec_sortie(l[seq_len(i_total)]), "unitaire", "derniere ligne differente de \"OK\""))
  saut <- function(x) avec_sortie(append(l, paste0("  [saute] ", x), after = i_total - 2L))
  # Un exemple par expression de SAUTS_ADMIS, avec le fichier qui l'ecrit et un
  # extrait de son texte source.
  admis <- list(
    c("temoin openxlsx, corpus naturel (ADR 0020) : liste des ecarts non datee pour la version 4.2.9",
      "test_controles_entree.R", "temoin openxlsx, corpus naturel (ADR 0020)"),
    c(".echapper_texte() sous LC_ALL = C.UTF-8 (#588) : locale indisponible",
      "test_controles_entree.R", ".echapper_texte() sous LC_ALL = %s (#588) : locale indisponible"),
    c("chemin \"~\" (#580) : HOME non redirigeable sur ce systeme",
      "test_controles_entree.R", "(#580) : HOME non redirigeable sur ce systeme"),
    c("scripts de tests/outillage/ : bash >= 4.3 introuvable",
      "test_outillage_mesure.R", "scripts de tests/outillage/ : bash >= 4.3 introuvable"),
    c("garde_etiquette.sh, poser_etiquettes.sh et poser_etiquette_repli.sh sur depots git temporaires : bash ou git introuvable",
      "test_garde_etiquettes.R", "sur depots git temporaires : bash ou git introuvable"),
    c(paste("passe de mesure reelle du remplissage (controle de la documentation) : pdflatex, pdftotext",
            "poppler, pdfinfo, framed ou bloc encadre du document absents"),
      "test_controle_doc_nd.R", "passe de mesure reelle du remplissage (controle de la documentation) : "),
    c("garde kpsewhich (controle de la documentation) : kpsewhich introuvable",
      "test_controle_doc_nd.R", "garde kpsewhich (controle de la documentation) : kpsewhich introuvable"),
    c("faux pdftotext xpdf (#549) : systeme non Unix",
      "test_controle_doc_nd.R", "faux pdftotext xpdf (#549) : systeme non Unix"))
  # Les sept libelles "paquet non installe" du temoin, chacun ecrit par le
  # fichier de test.
  admis <- c(admis, lapply(jb$SAUTS_OPENXLSX, function(x)
    c(paste(x, ": paquet non installe"), "test_controles_entree.R", x)))
  verifier("#706 : sept libelles openxlsx admis", length(jb$SAUTS_OPENXLSX) == 7L && !anyDuplicated(jb$SAUTS_OPENXLSX))
  for (x in admis)
    verifier(sprintf("#706 : saut admis, ecrit par %s : %s", x[2L], x[1L]),
             isTRUE(accepte(saut(x[1L]))) &&
             any(grepl(x[3L], readLines(file.path(.dossier, x[2L]), warn = FALSE), fixed = TRUE, useBytes = TRUE)))
  verifier("#706 : chaque expression de SAUTS_ADMIS a un exemple (liste sans ligne morte)",
           all(vapply(jb$SAUTS_ADMIS, function(a)
             nzchar(a$raison) && any(vapply(admis, function(x) grepl(a$motif, paste0("[saute] ", x[1L])), NA)), NA)))
  refuses <- c("shiny absent : scenarios de la partie 2 (dimension du triangle, imports, grilles) non exerces",
               "plotly absent : branche interactive non exercee (attendu en CI, issue #53).",
               "paquet boot absent : comparaison a boot::envelope() non exercee.",
               "capabilities(\"png\") vaut FALSE : rapport fige PNG de #386 non exerce.",
               "export xlsx (#488), voie du paquet zip : paquet non installe",
               "repli de zip::zipr() (#488) : paquet zip non installe",
               "export xlsx (#488), voie utils::zip() : commande zip indisponible",
               "refus motive du lecteur xlsx (#522) : ni paquet zip ni commande zip",
               "commit_depot() sur depot git temporaire : git introuvable",
               ".echapper_texte() sous LC_ALL = C (#588) : locale indisponible",
               "nouveau bloc openxlsx : paquet non installe",
               "temoin openxlsx, absence de chargement (ADR 0020) : paquet non installe, et un autre saut",
               "assertion sous locale UTF-8 (#99) : aucune locale UTF-8 disponible",
               "un saut nouveau")
  for (x in refuses)
    verifier(sprintf("#706 : saut hors liste -> refus : %s", x),
             refuse(saut(x), "unitaire", "saut hors de la liste admise : "))
  verifier("#706 : sauts listes a l'impression, admis avec leur raison, les autres NON ADMIS", {
    s <- utils::capture.output(jb$imprimer_jugement(jb$juger_releve(saut("un saut nouveau"), VUES, CAS_JS3, fichiers = FICHIERS_FIXTURE)))
    any(s == "Batterie unitaire : 4611 assertions, 0 echec(s), 5 saut(s)") &&
      sum(grepl("^    admis : ", s)) == 4L && s[which(s == "  [saute] un saut nouveau") + 1L] == "    NON ADMIS" &&
      any(s == "VERDICT : releve REFUSE")
  })
})

## --- Lanceur : batterie vide, et bilan reel relu par le jugement (#706) --------
local({
  d <- tempfile("lanceur_"); dir.create(file.path(d, "unitaires"), recursive = TRUE)
  on.exit(unlink(d, recursive = TRUE))
  file.copy(file.path(RACINE_DEPOT, "tests", "test_unitaires.R"), d)
  file.copy(file.path(.dossier, "outils_unitaires.R"), file.path(d, "unitaires"))
  lancer <- function(args = character(0)) {
    owd <- setwd(RACINE_DEPOT); on.exit(setwd(owd))
    o <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                  c(shQuote(file.path(d, "test_unitaires.R")), args), stdout = TRUE, stderr = TRUE))
    statut <- attr(o, "status")
    list(statut = if (is.null(statut)) 0L else statut, sortie = sub("[ \t\r]+$", "", o))
  }
  for (args in list(character(0), "--parallele=2")) {
    a <- lancer(args)
    verifier(sprintf("#706 : lanceur sans fichier de test%s -> code 1, message, aucun OK",
                     if (length(args)) " (--parallele)" else ""),
             a$statut == 1L && any(grepl("batterie vide", a$sortie)) && !any(a$sortie == "OK"))
  }
  # Preambule des fichiers de test : en mode parallele, chacun se lance seul.
  ecrire_test <- function(nom, corps = "verifier(\"vrai\", TRUE)")
    writeLines(c("if (!exists(\"verifier\", mode = \"function\")) {",
                 "  .f <- sub(\"^--file=\", \"\", grep(\"^--file=\", commandArgs(FALSE), value = TRUE))",
                 "  source(file.path(dirname(.f), \"outils_unitaires.R\"))",
                 "}",
                 sprintf("debut_fichier(\"%s\")", nom), corps, "fin_fichier()"),
               file.path(d, "unitaires", nom))
  ecrire_test("test_a.R")
  ecrire_test("test_b.R")
  LISTE <- c("test_a.R", "test_b.R")
  juger_sortie <- function(x, fichiers = LISTE) jb$lire_unitaires(x$sortie, fichiers)$motifs
  for (args in list(character(0), "--parallele=2")) {
    b <- lancer(args)
    u <- jb$lire_unitaires(b$sortie, LISTE)
    verifier(sprintf("#706 : sortie reelle du lanceur%s, deux fichiers -> code 0, relue sans motif",
                     if (length(args)) " (--parallele)" else ""),
             b$statut == 0L && !length(u$motifs) && u$total[["n"]] == 2 && setequal(u$entetes, LISTE))
  }
  # Sorties reelles d'un lancement partiel : code 0 et "OK", mais refusees.
  f <- lancer("--fichiers=test_a")
  verifier("#706 : sortie reelle d'un lancement --fichiers -> code 0, refusee (Selection, fichier absent)",
           f$statut == 0L && any(f$sortie == "OK") &&
             any(grepl("^lancement partiel de la batterie : .*Selection : ", juger_sortie(f))) &&
             any(juger_sortie(f) == "1 fichier(s) de test du SHA absent(s) de la sortie : test_b.R"))
  for (args in list("--lot=1/2", c("--lot=2/2", "--parallele=2"))) {
    l <- lancer(args)
    verifier(sprintf("#706 : sortie reelle d'un lancement %s -> code 0, refusee (Bilan du lot, fichier absent)",
                     paste(args, collapse = " ")),
             l$statut == 0L && any(l$sortie == "OK") &&
               any(grepl("^lancement partiel de la batterie : .*Bilan du lot ", juger_sortie(l))) &&
               any(grepl("^1 fichier\\(s\\) de test du SHA absent", juger_sortie(l))))
  }
  e <- lancer("--lot=1/1")
  verifier("#706 : --lot=1/1 (tous les fichiers) -> refusee par la seule ligne de lot",
           e$statut == 0L && length(juger_sortie(e)) == 1L && grepl("^lancement partiel", juger_sortie(e)))
  b <- lancer()
  verifier("#706 : un fichier de test manquant -> refus",
           identical(juger_sortie(b, c(LISTE, "test_c.R")),
                     "1 fichier(s) de test du SHA absent(s) de la sortie : test_c.R"))
  verifier("#706 : un fichier de test inconnu du SHA -> refus",
           identical(juger_sortie(b, "test_a.R"), "1 fichier(s) de test inconnu(s) du SHA releve : test_b.R"))
  i <- grep("^== test_b[.]R$", b$sortie)
  verifier("#706 : un fichier de test en double -> refus",
           identical(jb$lire_unitaires(append(b$sortie, b$sortie[i], after = i), LISTE)$motifs,
                     "1 fichier(s) de test en double : test_b.R"))
  verifier("#706 : liste du SHA inconnue -> avertissement avec le nombre d'en-tetes, sans motif ; doublon et absence d'en-tete refuses", {
    u <- jb$lire_unitaires(b$sortie, NULL)
    !length(u$motifs) && grepl("non verifiee.*: 2 en-tete", u$avertissements) &&
      length(jb$lire_unitaires(append(b$sortie, b$sortie[i], after = i), NULL)$motifs) == 1L &&
      any(grepl("^aucun en-tete", jb$lire_unitaires(b$sortie[!grepl("^== ", b$sortie)], NULL)$motifs))
  })
  ecrire_test("test_b.R", "quit(status = 0)")
  ecrire_test("test_c.R", "verifier(\"faux\", FALSE)")
  g <- lancer()
  verifier("#706 : quit(status = 0) dans un fichier (mode sequentiel) : code 0, mais sortie refusee par le jugement",
           g$statut == 0L && any(grepl("^ligne TOTAL absente", juger_sortie(g, c(LISTE, "test_c.R")))))
})

# Sans l'en-tete "== test_x.R" de chaque fichier, le releve serait refuse.
verifier("#706 : chaque fichier tests/unitaires/test_*.R appelle debut_fichier() avec son nom", {
  f <- list.files(.dossier, pattern = "^test_.*[.]R$")
  manque <- f[!vapply(f, function(x)
    any(grepl(sprintf("debut_fichier(\"%s\")", x), readLines(file.path(.dossier, x), warn = FALSE),
              fixed = TRUE, useBytes = TRUE)), NA)]
  if (length(f) && !length(manque)) TRUE else paste(manque, collapse = ", ")
})

## --- Script lance par Rscript : codes de sortie --------------------------------
local({
  references <- tempfile("references_"); dir.create(references)
  # SHA inconnu de tout depot : meme resultat avec ou sans historique ; la
  # ligne FIN est alors exigee.
  altere <- ecrire_releve(sha(avec_fin(poste_f1(0.076), 1L), AUTRE_SHA))
  complet <- ecrire_releve(sha(avec_fin(R0, 1L), AUTRE_SHA), eol = "\r\n", bom = TRUE)
  on.exit(unlink(c(references, altere, complet), recursive = TRUE))
  for (nom in CAS_JS3) saveRDS(EXTRAIT[[nom]]$ref, file.path(references, paste0(nom, ".rds")))
  lancer <- function(args) {
    owd <- setwd(RACINE_DEPOT); on.exit(setwd(owd))
    sortie <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"),
                                       c("tests/juger_batterie_windows.R", args), stdout = TRUE, stderr = TRUE))
    statut <- attr(sortie, "status")
    list(statut = if (is.null(statut)) 0L else statut, sortie = sortie)
  }
  opt <- shQuote(paste0("--references=", references))
  a <- lancer(c(shQuote(complet), opt))
  # CAS peut gagner un cas apres JS3 : le releve de JS3 est alors refuse par
  # la ligne de commande, qui juge les cas de CAS.
  verifier("Rscript : releve complet en CRLF -> code 0 (tant que CAS est celui de JS3)",
           if (setequal(names(jb$CAS), CAS_JS3))
             a$statut == 0L && any(a$sortie == "VERDICT : releve ACCEPTE") &&
             sum(grepl("derive / distance a l'observee", a$sortie)) == 2L
           else a$statut == 1L && any(grepl("cas absent de", a$sortie)))
  if (setequal(names(jb$CAS), CAS_JS3))
    verifier("Rscript : SHA inconnu et --references -> AVERTISSEMENT accord non verifie et liste des tests non verifiee",
             any(grepl("^AVERTISSEMENT : accord non verifie : SHA a{40} inconnu", a$sortie)) &&
             any(grepl("^AVERTISSEMENT : liste des fichiers de test du SHA non verifiee", a$sortie)))
  b <- lancer(c(shQuote(altere), opt))
  verifier("Rscript : releve altere -> code 1, motif imprime",
           b$statut == 1L && any(b$sortie == "VERDICT : releve REFUSE") &&
           any(grepl("point 5 : bootstrap\\$stats_boot\\[13470\\] : la replication franchit", b$sortie)))
  # HEAD, connu meme d'un clone superficiel : --references ne contourne pas
  # l'accord.
  tete <- if (nzchar(Sys.which("git")))
    suppressWarnings(system2("git", c("-C", shQuote(RACINE_DEPOT), "rev-parse", "HEAD"),
                             stdout = TRUE, stderr = FALSE)) else character(0)
  if (length(tete) == 1L && grepl("^[0-9a-f]{40}$", tete)) {
    connu <- ecrire_releve(sha(avec_fin(R0, 1L), tete))
    on.exit(unlink(connu, recursive = TRUE), add = TRUE)
    h <- lancer(c(shQuote(connu), opt))
    verifier("Rscript : SHA connu (HEAD), --references d'un autre etat -> code 1, motif imprime",
             h$statut == 1L && any(grepl(paste0("--references differe de tests/reference/ du SHA ", tete),
                                         h$sortie, fixed = TRUE)))
  } else cat("  [saute] --references sur un SHA connu en ligne de commande : git absent ou hors depot\n")
  d <- lancer(c(shQuote(file.path(references, "absent")), opt))
  verifier("Rscript : dossier de releve inexistant -> code 1, fichier absent",
           d$statut == 1L && any(grepl("codes_de_sortie.txt : fichier absent", d$sortie)))
  e <- lancer(character(0))
  verifier("Rscript : sans argument -> code 1, usage",
           e$statut == 1L && any(grepl("usage :", e$sortie)))
  f <- lancer(c(shQuote(RELEVE_JS3), opt))
  verifier("Rscript : releve de JS3 tel que verse -> code 1, batterie unitaire non relevee (#701)",
           f$statut == 1L && any(f$sortie == "VERDICT : releve REFUSE") &&
           any(grepl("batterie unitaire complete non relevee", f$sortie)))
})

fin_fichier()

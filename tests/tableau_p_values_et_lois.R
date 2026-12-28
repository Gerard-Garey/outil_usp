###############################################################################
#  tests/tableau_p_values_et_lois.R  --  TABLEAUX AVANT / APRES DE LA BRANCHE
#  C2-2 (p-values et lois) : une section par issue (#715 ; #712, #713 et #714
#  a venir)
#
#  OUTIL HORS CI : ce script n'est ni une batterie de tests ni un generateur
#  de references. Il n'est lance ni par la CI, ni par test_unitaires.R (nom
#  sans prefixe test_), ni par test_reproductibilite.R. R base + stats ;
#  tools::md5sum() pour les empreintes, parallel (livre avec R). Il ne
#  modifie ni R/, ni app.R, ni tests/reference/. Fichier source ASCII : les
#  libelles non ASCII sont ecrits en echappements \u ; sortie en UTF-8.
#
#  Moteurs :
#    avant : R/engine.R du commit fige dans la section (SHA et md5, champs
#            avant et md5 de SECTIONS), extrait par "git show" et controle par
#            son md5, sans quoi le script s'arrete. --avant SHA --md5-avant MD5,
#            toujours ensemble, remplacent ces deux valeurs ;
#    apres : R/engine.R de l'arbre de travail, md5 imprime ; refuse s'il est
#            celui d'avant. Le releve vaut pour ce md5 seul.
#  Chacun est charge par charger_moteur(fichier, dans) (ADR 0016) dans un
#  environnement propre. Le chargeur et les cas viennent de l'arbre de travail.
#
#  Section #715 (LR nul a volumes constants) : volumes dans la bande de
#  tolerance, volumes exactement constants, temoins a volumes ordinaires ou
#  juste hors de la bande, un appel direct a B = 40 (LR > 0 sans p
#  Monte-Carlo), et les cinq references lognormales de tests/outils_tests.R
#  (appels de CAS, B = 999). Controles :
#    bande : LR et LR* nuls, p du melange 1, p_mc absente ; lignes egales a
#      celles des memes pertes a volumes exactement constants, estimation
#      exceptee ; seules changent les grandeurs du LR et surface$au_bord
#      (liste fermee CHEMINS_LR) ; parametre final, types, verdicts et p
#      retenues identical() ;
#    volumes exactement constants : ne changent que surface$au_bord (NA) et le
#      commentaire des deux lignes du LR ;
#    temoins et references : objets identical(), commentaires compris (aucune
#      ligne a LR = 0 sans p Monte-Carlo ne s'y trouve) ;
#    commentaires : chaque commentaire d'apres est, au caractere pres, celui
#      d'avant ou la seule lecture du LR (LECTURE_AVANT, presente une fois) est
#      remplacee par LECTURE_NULLE (LR = 0) ou LECTURE_NEUTRE (LR > 0 sans p
#      Monte-Carlo) ; dans la bande, "avant" est le commentaire du moteur
#      d'avant pour les memes pertes a volumes exactement constants.
#
#  Ajouter une section : un element de SECTIONS nomme par le numero de l'issue,
#  liste(titre, avant, md5, executer). avant est le commit qui precede celui de
#  l'issue (ADR 0011, visas groupes) ; executer(AVANT, APRES) rend
#  list(lignes, blocs, temoins, negatifs, jugements) : corps markdown ; blocs de
#  controles list(n, attendu, echecs) ; jugements rendus sur des entrees non
#  alterees (aucun motif attendu) ; cas negatifs neg(motifs attendus, motifs
#  rendus) ; fonctions de jugement, dont chaque motif doit figurer dans un cas
#  negatif.
#
#  Gardes (Q-79-5) : aucune comparaison sur un resultat NULL ou presque vide ;
#  nombre de cas compare au nombre attendu ; chaque motif de jugement a au
#  moins un cas negatif execute par la meme fonction, dont les motifs rendus
#  sont compares exactement a l'attendu.
#
#  Usage (racine du depot, LC_ALL=C.UTF-8 sous Linux) :
#      Rscript tests/tableau_p_values_et_lois.R --issue N
#          [--avant SHA --md5-avant MD5] [--sortie CHEMIN [--remplacer]]
#  Sortie markdown sur la console ; --sortie l'ecrit aussi dans CHEMIN, apres
#  garde_ecrasement() de tests/outils_tests.R, et seulement si tous les
#  controles passent. Derniere ligne : CONTROLES OK ou CONTROLES ECHEC ; code
#  de sortie 0 ou 1. L'historique git doit contenir le commit d'avant.
###############################################################################

t_debut <- Sys.time()

# --- Locale : sortie UTF-8 sous LC_ALL=C (#113) -------------------------------
if (!isTRUE(l10n_info()[["UTF-8"]]))
  for (loc in c("C.UTF-8", "en_US.UTF-8", "fr_FR.UTF-8"))
    if (nzchar(suppressWarnings(Sys.setlocale("LC_CTYPE", loc)))) break

# --- Options -------------------------------------------------------------------
ARGS <- commandArgs(trailingOnly = TRUE)
pv_refuser <- function(...) { message("REFUS : ", ...); quit(status = 1L) }
AVEC_VALEUR <- c("--issue", "--avant", "--md5-avant", "--sortie")
OPT <- local({
  o <- list(); i <- 1L
  while (i <= length(ARGS)) {
    a <- ARGS[i]
    if (!is.null(o[[a]])) pv_refuser("option ", a, " donnee plusieurs fois")
    if (a %in% AVEC_VALEUR) {
      if (i == length(ARGS) || startsWith(ARGS[i + 1L], "--")) pv_refuser("option ", a, " sans valeur")
      o[[a]] <- ARGS[i + 1L]; i <- i + 2L
    } else if (identical(a, "--remplacer")) { o[[a]] <- TRUE; i <- i + 1L }
    else pv_refuser("option inconnue : ", a)
  }
  o
})
ISSUE <- OPT[["--issue"]]; SORTIE <- OPT[["--sortie"]]
if (is.null(OPT[["--avant"]]) != is.null(OPT[["--md5-avant"]]))
  pv_refuser("--avant et --md5-avant se donnent ensemble")
if (!is.null(OPT[["--remplacer"]]) && is.null(SORTIE)) pv_refuser("--remplacer : reserve a --sortie")

# --- Outils communs aux sections -------------------------------------------------
# outils_tests.R fournit les jeux (.ln, .ln_int), nettoyer(), CAS, le
# comparateur, garde_ecrasement(), commit_depot() et RACINE.
OT <- new.env(parent = globalenv())
sys.source(if (file.exists("tests/outils_tests.R")) "tests/outils_tests.R" else "outils_tests.R",
           envir = OT)
RACINE <- OT$RACINE
source(file.path(RACINE, "R", "charger_moteur.R"), local = TRUE)
GRAINE <- 20260831       # graine par defaut du moteur, passee explicitement
B_MESURE <- 99L          # reduit (999 au dossier) ; references a 999
N_FEUILLES_MIN <- 1000L  # sous ce nombre de feuilles, resultat presque vide
md5 <- function(f) unname(tools::md5sum(f))

# motifs("motif" = condition d'echec, ...) : noms des conditions qui ne valent
# pas FALSE (TRUE, NA et resultat de longueur differente de 1 compris).
motifs <- function(...) {
  x <- list(...)
  names(x)[!vapply(x, identical, logical(1), FALSE)]
}
relever <- function(nom, m) paste(nom, m, sep = " -- ", recycle0 = TRUE)
neg <- function(attendu, obtenu) list(attendu = attendu, obtenu = as.vector(obtenu))
rendu <- function(r) {
  s <- r$parametre_final$sigma_usp
  isTRUE(r$ok) && is.numeric(s) && length(s) == 1L && is.finite(s)
}
n_feuilles <- function(r) length(unlist(r, use.names = FALSE))
# Objet dont l'element de chemin (vecteur de noms ou de rangs) vaut valeur.
modifier <- function(o, chemin, valeur) {
  k <- chemin[[1L]]
  if (length(chemin) > 1L) o[[k]] <- modifier(o[[k]], chemin[-1L], valeur)
  else if (is.list(o)) o[k] <- list(valeur)
  else o[[k]] <- valeur
  o
}
# Motifs communs a deux resultats de run_engine() : rendus, et non vides.
motifs_rendus <- function(a, b) {
  e <- motifs("avant sans sigma_USP" = !rendu(a), "apres sans sigma_USP" = !rendu(b))
  if (length(e)) return(e)
  motifs("resultat presque vide" = min(n_feuilles(a), n_feuilles(b)) < N_FEUILLES_MIN)
}
juger_inchange <- function(a, b) {
  e <- motifs_rendus(a, b)
  if (length(e)) return(e)
  motifs("objets differents" = !identical(a, b))
}
# Chemins des feuilles et des noeuds non identiques entre deux objets.
chemins_changes <- function(a, b) {
  k <- OT$comparer_objets(a, b, tol = 0)
  union(k$ecarts$chemin, k$structure)
}
appel_ln <- function(moteur, x, y, B = B_MESURE)
  OT$nettoyer(suppressWarnings(moteur$run_engine(
    xt = x, yt = y, methode = "premium", segment = 1, annexe = "II", nature_donnees = "brutes",
    B = B, seed = GRAINE, date_reference = OT$DATE_REFERENCE_TESTS)))
# Cas de CAS (tests/outils_tests.R) calcule par un moteur donne : meme appel,
# seul run_engine() est substitue.
appel_cas <- function(moteur, nom) {
  f <- OT$CAS[[nom]]
  e <- new.env(parent = OT); e$run_engine <- moteur$run_engine
  environment(f) <- e
  OT$nettoyer(f())
}
CAS_LN <- c("premium", "reserve1", "premium_ii6", "premium_net", "premium_interieur")
# Chaque appel pose sa graine : le resultat ne depend ni du nombre de processus
# ni de l'ordre des cas.
COEURS <- if (.Platform$OS.type == "windows") 1L else
  max(1L, min(4L, parallel::detectCores(), na.rm = TRUE))
executer_tout <- function(liste, f) {
  r <- parallel::mclapply(liste, f, mc.cores = COEURS, mc.preschedule = FALSE)
  rates <- !vapply(r, is.list, logical(1))
  if (length(r) != length(liste) || any(rates)) {
    for (i in which(rates)) message(names(liste)[i], " : ", paste(as.character(r[[i]]), collapse = " "))
    pv_refuser("execution de ", sum(rates), " cas en echec")
  }
  stats::setNames(r, names(liste))
}

ligne_md <- function(...) paste0("| ", paste(c(...), collapse = " | "), " |")
entete <- function(...) c(ligne_md(...), ligne_md(rep("---", length(c(...)))))
cel <- function(x, d = 4) if (is.null(x) || !length(x) || is.na(x)) "\u2014" else
  sub("^-", "\u2212", trimws(formatC(x, digits = d, format = "g", decimal.mark = ",")))
oui <- function(x) if (isTRUE(x)) "oui" else "NON"
fleche <- function(a, b) if (identical(a, b)) paste(a, "(inchang\u00e9)") else paste(a, "\u2192", b)

# --- Section #715 : LR nul a volumes constants ------------------------------------
section_715 <- function(AVANT, APRES) {
  N_LR <- c("Rapport de vraisemblance : delta = 0 (variance lineaire en volume)",
            "Rapport de vraisemblance : delta = 1 (variance quadratique en volume)")
  yb <- c(68.97, 76.76, 83.49, 95.38, 88.96, 70.22, 78.89, 10)   # derniere annee faible
  y1 <- c(10, yb[2:7], 81)                                       # premiere annee faible
  xb <- function(e) 100 * (1 + e * (0:7) / 7)                    # etendue relative e
  ln <- OT$.ln; ln_int <- OT$.ln_int
  # lr : rang de la borne ou l'ancien moteur rendait un LR > 0 (0 : aucune).
  CAS_715 <- list(
    "bande, 3,4e-7, derni\u00e8re ann\u00e9e faible"     = list(type = "bande", x = xb(3.4e-7), y = yb, lr = 1L),
    "bande, 3,4e-7, premi\u00e8re ann\u00e9e faible"     = list(type = "bande", x = xb(3.4e-7), y = y1, lr = 2L),
    "bande, 9e-7, derni\u00e8re ann\u00e9e faible"       = list(type = "bande", x = xb(9e-7), y = yb, lr = 1L),
    "bande, 3,4e-7, pertes du jeu de contr\u00f4le" = list(type = "bande", x = xb(3.4e-7), y = ln$yt, lr = 0L),
    "constants, derni\u00e8re ann\u00e9e faible"         = list(type = "constants", x = rep(100, 8), y = yb),
    "constants, pertes du jeu de contr\u00f4le"     = list(type = "constants", x = rep(100, 8), y = ln$yt),
    "hors bande, 1,05e-6, derni\u00e8re ann\u00e9e faible" = list(type = "temoin", x = xb(1.05e-6), y = yb),
    "hors bande, 3e-6, derni\u00e8re ann\u00e9e faible"  = list(type = "temoin", x = xb(3e-6), y = yb),
    "jeu de contr\u00f4le (\u03b4\u0302 = 1)"                  = list(type = "temoin", x = ln$xt, y = ln$yt),
    "jeu \u00e0 \u03b4\u0302 int\u00e9rieur"                        = list(type = "temoin", x = ln_int$xt, y = ln_int$yt))
  rang_lr <- function(r) match(N_LR, vapply(r$tests, `[[`, "", "test"))
  lignes_lr <- function(r) r$tests[rang_lr(r)]
  bornes <- function(r) r$lr_delta[c("borne0", "borne1")]
  verdicts <- function(r) lapply(r$tests, `[`, c("test", "type", "verdict", "nature_p", "p_retenue", "inoperant"))
  FAUSSE <- "incompatibilite du modele avec les donnees"
  AU_BORD <- "plots_data$surface$au_bord"
  LECTURE_AVANT <- "LR = 0 : borne atteinte par l'estimation"
  LECTURE_NULLE <- "LR = 0 : borne aussi vraisemblable que delta estime"
  LECTURE_NEUTRE <- "LR > 0 sans p Monte-Carlo : ecart a la borne non juge"
  # Commentaire d'avant dont la seule lecture du LR est remplacee ; NA (donc
  # jamais egal a un commentaire) si elle n'y figure pas exactement une fois.
  relire <- function(d, lecture) ifelse(
    lengths(regmatches(d, gregexpr(LECTURE_AVANT, d, fixed = TRUE))) == 1L,
    mapply(function(x, l) sub(LECTURE_AVANT, l, x, fixed = TRUE), d, lecture, USE.NAMES = FALSE), NA_character_)
  details <- function(r) vapply(lignes_lr(r), `[[`, "", "detail")
  CHEMINS_LR <- c(
    "^lr_delta\\$borne[01]\\$(lr|p_asymptotique|p_mc|err_mc|granularite|motif_mc|part_lr_nul)$",
    "^lr_delta\\$borne[01]\\$lr_boot\\[[0-9]+\\]$",
    "^plots_data\\$lr_delta\\$(lr|quantile_bootstrap)\\[\"delta[01]\"\\]$",
    "^plots_data\\$surface\\$au_bord$")
  hors_liste <- function(ch, r) {
    lr <- sprintf("^tests\\[\\[(%s)\\]\\]\\$(stat|p_asymptotique|p_mc|err_mc|detail)$",
                  paste(rang_lr(r), collapse = "|"))
    ch[!grepl(paste(c(CHEMINS_LR, lr), collapse = "|"), ch)]
  }

  # a, b : avant et apres ; ex : list(avant, apres), memes pertes a volumes
  # exactement constants ; lr : voir CAS_715.
  juger_bande <- function(a, b, ex, lr) {
    e <- c(motifs_rendus(a, b),
           motifs("volumes constants sans sigma_USP" = !rendu(ex$avant) || !rendu(ex$apres)))
    if (length(e)) return(e)
    exa <- ex$avant; ex <- ex$apres
    if (anyNA(c(rang_lr(a), rang_lr(b), rang_lr(exa), rang_lr(ex)))) return(motifs("lignes du LR absentes" = TRUE))
    sans <- function(l) l[names(l) != "estim"]
    estim <- function(r) vapply(lignes_lr(r), `[[`, 0, "estim")
    motifs(
      "LR d'avant inattendu" = !identical(unname(which(vapply(bornes(a), function(z) z$lr > 0, NA))),
                                          if (lr) lr else integer(0)),
      "LR ou LR* non nul" = !all(vapply(bornes(b), function(z)
        identical(z$lr, 0) && length(z$lr_boot) == B_MESURE && all(z$lr_boot == 0), NA)),
      "p du melange differente de 1 ou p Monte-Carlo presente" =
        !all(vapply(bornes(b), function(z) identical(z$p_asymptotique, 1) && is.na(z$p_mc), NA)),
      "phrase d'incompatibilite" = any(vapply(lignes_lr(b), function(l) grepl(FAUSSE, l$detail, fixed = TRUE), NA)),
      "commentaire change ailleurs qu'a la lecture du LR" =
        !identical(details(b), relire(details(exa), LECTURE_NULLE)),
      "lignes differentes des volumes exactement constants" =
        !identical(lapply(lignes_lr(b), sans), lapply(lignes_lr(ex), sans)),
      "estimation eloignee des volumes exactement constants" = any(abs(estim(b) / estim(ex) - 1) > 1e-5),
      "surface dite au bord" = !identical(b$plots_data$surface$au_bord, NA),
      "parametre final different" = !identical(a$parametre_final, b$parametre_final),
      "types, verdicts ou p retenues differents" = !identical(verdicts(a), verdicts(b)),
      "changement hors de la liste fermee" = length(hors_liste(chemins_changes(a, b), b)) > 0L)
  }
  juger_constants <- function(a, b) {
    e <- motifs_rendus(a, b)
    if (length(e)) return(e)
    if (anyNA(c(rang_lr(a), rang_lr(b)))) return(motifs("lignes du LR absentes" = TRUE))
    motifs("changement autre que surface$au_bord et les deux commentaires" =
             !setequal(chemins_changes(a, b), c(AU_BORD, sprintf("tests[[%d]]$detail", rang_lr(a)))),
           "surface dite au bord" = !identical(b$plots_data$surface$au_bord, NA),
           "commentaire change ailleurs qu'a la lecture du LR" =
             !identical(details(b), relire(details(a), LECTURE_NULLE)))
  }
  # Appel direct a B = 40 : r = list(lr = LR des deux bornes, p_mc, detail).
  juger_direct <- function(a, b) {
    e <- motifs("appel direct vide" = length(a$detail) != 2L || length(b$detail) != 2L ||
                  !all(is.finite(c(a$lr, b$lr))))
    if (length(e)) return(e)
    motifs("LR ou p Monte-Carlo differents" = !identical(a[c("lr", "p_mc")], b[c("lr", "p_mc")]),
           "aucune borne a LR > 0" = !any(b$lr > 0),
           "p Monte-Carlo presente" = any(is.finite(b$p_mc)),
           "commentaire change ailleurs qu'a la lecture du LR" =
             !identical(b$detail, relire(a$detail, ifelse(b$lr == 0, LECTURE_NULLE, LECTURE_NEUTRE))))
  }
  direct <- function(m) {
    f <- m$usp_ajuster(ln$xt, ln$yt); b <- m$usp_bootstrap(f, B = B_MESURE, seed = GRAINE)
    l <- m$usp_lr_delta(f, B = 40, seed = GRAINE)
    t <- m$usp_tests(f, b, methode = "premium", lr_delta = l)
    d <- t[match(N_LR, vapply(t, `[[`, "", "test"))]
    list(lr = unname(vapply(bornes(list(lr_delta = l)), `[[`, 0, "lr")),
         p_mc = unname(vapply(bornes(list(lr_delta = l)), `[[`, 0, "p_mc")),
         detail = vapply(d, `[[`, "", "detail"))
  }

  # Calculs : jeux a B = 99, references a B = 999, appel direct.
  taches <- c(
    lapply(stats::setNames(CAS_LN, CAS_LN), function(n) function(m) appel_cas(m, n)),
    list(direct = direct),
    lapply(CAS_715, function(k) function(m) appel_ln(m, k$x, k$y)))
  plan <- c(stats::setNames(taches, paste("avant", names(taches))),
            stats::setNames(taches, paste("apres", names(taches))))
  noms <- stats::setNames(names(plan), names(plan))
  r <- executer_tout(noms, function(n) plan[[n]](if (startsWith(n, "avant ")) AVANT else APRES))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  du_type <- function(t) names(Filter(function(k) k$type == t, CAS_715))
  # Memes pertes a volumes exactement constants (100), avant et apres : jeu du
  # type "constants" s'il existe, calcul propre sinon.
  EX <- lapply(stats::setNames(nm = du_type("bande")), function(n) {
    memes <- Filter(function(m) identical(CAS_715[[m]]$y, CAS_715[[n]]$y), du_type("constants"))
    if (length(memes)) list(avant = A(memes[1L]), apres = P(memes[1L])) else
      lapply(list(avant = AVANT, apres = APRES), appel_ln, x = rep(100, 8), y = CAS_715[[n]]$y)
  })
  juger_cas <- function(n) switch(CAS_715[[n]]$type,
    bande = juger_bande(A(n), P(n), EX[[n]], CAS_715[[n]]$lr),
    constants = juger_constants(A(n), P(n)), temoin = juger_inchange(A(n), P(n)))
  releve <- function(noms, juge) unlist(lapply(noms, function(n) relever(n, juge(n))))
  juger_ref <- function(n) juger_inchange(A(n), P(n))
  blocs <- list(
    "volumes dans la bande" = list(n = length(du_type("bande")), attendu = 4L, echecs = releve(du_type("bande"), juger_cas)),
    "volumes exactement constants" = list(n = length(du_type("constants")), attendu = 2L,
                                          echecs = releve(du_type("constants"), juger_cas)),
    "t\u00e9moins, objets identiques au bit" = list(n = length(du_type("temoin")), attendu = 4L,
                                               echecs = releve(du_type("temoin"), juger_cas)),
    "r\u00e9f\u00e9rences lognormales, objets identiques au bit" = list(n = length(CAS_LN), attendu = 5L,
                                                              echecs = releve(CAS_LN, juger_ref)),
    "appel direct, B = 40" = list(n = 1L, attendu = 1L, echecs = juger_direct(A("direct"), P("direct"))))

  # Cas negatifs : resultats reels alteres d'une seule chose.
  nb <- du_type("bande")[1L]; nc <- du_type("constants")[1L]; nt <- "jeu de contr\u00f4le (\u03b4\u0302 = 1)"
  a0 <- A(nb); b0 <- P(nb); x0 <- EX[[nb]]
  bande <- function(a = a0, b = b0, ex = x0, lr = 1L) juger_bande(a, b, ex, lr)
  i1 <- rang_lr(b0)[1L]; autre <- which(vapply(b0$tests, function(l) identical(l$verdict, "OK"), NA))[1L]
  LISTE <- "changement hors de la liste fermee"
  DIFF <- "lignes differentes des volumes exactement constants"
  AU_BORD_L <- list("plots_data", "surface", "au_bord")
  court <- function(o) o[c("ok", "parametre_final")]
  TEXTE <- "commentaire change ailleurs qu'a la lecture du LR"
  AUTRE <- "changement autre que surface$au_bord et les deux commentaires"
  detail_modifie <- function(r, i, f) modifier(r, list("tests", i, "detail"), f(r$tests[[i]]$detail))
  point <- function(d) sub("Aucun verdict", "aucun verdict", d, fixed = TRUE)
  c1 <- rang_lr(P(nc))[1L]
  ad <- A("direct"); bd <- P("direct")
  negatifs <- list(
    "r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" =
      neg(c("LR ou LR* non nul", "p du melange differente de 1 ou p Monte-Carlo presente",
            "phrase d'incompatibilite", TEXTE, DIFF, "surface dite au bord"), bande(b = a0)),
    "borne o\u00f9 l'ancien LR est positif mal d\u00e9clar\u00e9e" = neg("LR d'avant inattendu", bande(lr = 2L)),
    "un LR simul\u00e9 non nul" = neg("LR ou LR* non nul", bande(
      b = modifier(b0, list("lr_delta", "borne1", "lr_boot", 7L), 1e-6))),
    "estimation d'une ligne d\u00e9cal\u00e9e de 1 %" =
      neg(c("estimation eloignee des volumes exactement constants", LISTE),
          bande(b = modifier(b0, list("tests", i1, "estim"), b0$tests[[i1]]$estim * 1.01))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" =
      neg(c("parametre final different", LISTE),
          bande(b = modifier(b0, list("parametre_final", "sigma_usp"),
                             b0$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)))),
    "verdict d'une autre ligne chang\u00e9" =
      neg(c("types, verdicts ou p retenues differents", LISTE),
          bande(b = modifier(b0, list("tests", autre, "verdict"), "ALERTE"))),
    "lignes du LR retir\u00e9es" = neg("lignes du LR absentes", bande(b = modifier(b0, "tests", b0$tests[-rang_lr(b0)]))),
    "bande : une lettre du commentaire chang\u00e9e" =
      neg(c(TEXTE, DIFF), bande(b = detail_modifie(b0, i1, point))),
    "bande : la m\u00eame lettre chang\u00e9e aussi \u00e0 volumes exactement constants" =
      neg(TEXTE, bande(b = detail_modifie(b0, i1, point),
                       ex = list(avant = x0$avant, apres = detail_modifie(x0$apres, rang_lr(x0$apres)[1L], point)))),
    "volumes constants sans r\u00e9sultat" = neg("volumes constants sans sigma_USP", bande(ex = NULL)),
    "volumes constants : r\u00e9sultat d'avant des deux c\u00f4t\u00e9s (aucun changement)" =
      neg(c(AUTRE, "surface dite au bord", TEXTE), juger_constants(A(nc), A(nc))),
    "volumes constants : une lettre du commentaire chang\u00e9e" =
      neg(TEXTE, juger_constants(A(nc), detail_modifie(P(nc), c1, point))),
    "volumes constants : lecture du LR absente du commentaire d'avant" =
      neg(TEXTE, juger_constants(detail_modifie(A(nc), c1, function(d) sub(LECTURE_AVANT, "", d, fixed = TRUE)), P(nc))),
    "volumes constants : commentaire d'une autre ligne chang\u00e9" =
      neg(AUTRE, juger_constants(A(nc), detail_modifie(P(nc), 1L, function(d) paste0(d, ".")))),
    "volumes constants : surface dite int\u00e9rieure" =
      neg("surface dite au bord", juger_constants(A(nc), modifier(P(nc), AU_BORD_L, FALSE))),
    "deux r\u00e9sultats NULL" = neg(c("avant sans sigma_USP", "apres sans sigma_USP"), juger_inchange(NULL, NULL)),
    "objets r\u00e9duits \u00e0 leur param\u00e8tre final" =
      neg("resultat presque vide", juger_inchange(court(A(nt)), court(P(nt)))),
    "une r\u00e9plication bootstrap d\u00e9cal\u00e9e de deux \u00e9carts machine" =
      neg("objets differents", juger_inchange(A(nt), modifier(P(nt), list("bootstrap", "sigma_boot", 1L),
        P(nt)$bootstrap$sigma_boot[1L] * (1 + 2 * .Machine$double.eps)))),
    "appel direct vide" = neg("appel direct vide", juger_direct(list(), list())),
    "appel direct : textes d'avant" = neg(TEXTE, juger_direct(ad, ad)),
    "appel direct : lecture nulle \u00e9crite sur un LR positif" =
      neg(TEXTE, juger_direct(ad, modifier(bd, "detail", relire(ad$detail, LECTURE_NULLE)))),
    "appel direct : LR d\u00e9cal\u00e9" = neg("LR ou p Monte-Carlo differents", juger_direct(ad, modifier(bd, "lr", bd$lr * 1.01))),
    "appel direct : aucun LR positif" = neg("aucune borne a LR > 0", local({
      z <- modifier(ad, "lr", c(0, 0)); juger_direct(z, modifier(z, "detail", relire(ad$detail, LECTURE_NULLE))) })),
    "appel direct : p Monte-Carlo pr\u00e9sente" = neg("p Monte-Carlo presente",
      juger_direct(modifier(ad, "p_mc", c(0.5, NA)), modifier(bd, "p_mc", c(0.5, NA)))))
  temoins <- list(bande(), juger_constants(A(nc), P(nc)), juger_inchange(A(nt), P(nt)),
                  juger_direct(A("direct"), P("direct")))

  # Mise en forme.
  lignes_cas <- unlist(lapply(c(du_type("bande"), du_type("constants"), du_type("temoin")), function(n) {
    a <- A(n); b <- P(n)
    vapply(1:2, function(k) {
      u <- bornes(a)[[k]]; v <- bornes(b)[[k]]; la <- lignes_lr(a)[[k]]; lb <- lignes_lr(b)[[k]]
      ligne_md(n, k - 1L, fleche(cel(u$lr), cel(v$lr)), fleche(cel(u$p_asymptotique), cel(v$p_asymptotique)),
               fleche(cel(u$p_mc), cel(v$p_mc)),
               fleche(if (is.na(u$motif_mc)) "\u2014" else u$motif_mc, if (is.na(v$motif_mc)) "\u2014" else v$motif_mc),
               fleche(sum(u$lr_boot > 0), sum(v$lr_boot > 0)),
               fleche(paste(la$type, la$verdict, sep = ", "), paste(lb$type, lb$verdict, sep = ", ")))
    }, "")
  }))
  au_bord <- function(r) { z <- r$plots_data$surface$au_bord; if (is.na(z)) "NA (\u03b4 non identifi\u00e9)" else as.character(z) }
  lignes_sigma <- vapply(c(names(CAS_715), CAS_LN), function(n) ligne_md(
    if (n %in% CAS_LN) sprintf("r\u00e9f\u00e9rence `%s`, B = 999", n) else n,
    cel(A(n)$parametre_final$sigma_usp, 10), cel(P(n)$parametre_final$sigma_usp, 10),
    oui(identical(A(n)$parametre_final, P(n)$parametre_final)), oui(identical(verdicts(A(n)), verdicts(P(n)))),
    if (identical(A(n), P(n))) "aucune" else length(chemins_changes(A(n), P(n))),
    fleche(au_bord(A(n)), au_bord(P(n)))), "")
  # Commentaires changes, regroupes par paire de textes distincte (avant, apres).
  paires <- do.call(rbind, lapply(c(du_type("bande"), du_type("constants"), "direct"), function(n) {
    da <- if (n == "direct") A(n)$detail else details(A(n))
    db <- if (n == "direct") P(n)$detail else details(P(n))
    k <- which(da != db)
    data.frame(cas = rep(if (n == "direct") "jeu de contr\u00f4le, appel direct, B = 40" else n, length(k)),
               borne = k - 1L, avant = da[k], apres = db[k])
  }))
  cles <- paste(paires$avant, paires$apres, sep = "\n")
  textes <- unlist(lapply(seq_along(unique(cles)), function(g) {
    q <- paires[cles == unique(cles)[g], ]
    concernes <- vapply(unique(q$cas), function(n)
      sprintf("%s (\u03b4\u2080 = %s)", n, paste(q$borne[q$cas == n], collapse = " et ")), "")
    c(sprintf("**Texte %d**, %d ligne%s : %s", g, nrow(q), if (nrow(q) > 1L) "s" else "", paste(concernes, collapse = " ; ")),
      "", paste("- avant :", q$avant[1L]), paste("- apr\u00e8s :", q$apres[1L]), "")
  }))
  lignes <- c(
    "## Ce qui change",
    "",
    "Volumes \u00e9gaux \u00e0 la tol\u00e9rance relative `TOL_DELTA_BORD` = 1e-6 pr\u00e8s : \u03b4 n'est pas identifi\u00e9, et le rapport de vraisemblance (LR), qui n'y mesurait que l'effet d'un \u00e9cart de volumes inf\u00e9rieur \u00e0 la tol\u00e9rance, est rendu nul, \u00e0 l'observ\u00e9 et dans les r\u00e9plications. La ligne est alors celle des volumes exactement constants. \u00ab LR = 0 \u00bb n'est plus \u00e9crit que si le LR vaut 0 ; sa lecture, \u00ab borne atteinte par l'estimation \u00bb, devient \u00ab borne aussi vraisemblable que delta estime \u00bb, et un LR > 0 sans p Monte-Carlo re\u00e7oit \u00ab ecart a la borne non juge \u00bb. \u00c0 volumes exactement constants, aucun nombre ne change : seuls changent cette lecture et l'indicateur de la surface. \u00c0 volumes constants, le graphique de la surface ne dit plus \u03b4 au bord (`surface$au_bord` = NA).",
    "",
    "Les lignes du LR sont des diagnostics sans verdict ni p-value retenue ; \u03c3_USP, types, verdicts et p-values retenues sont inchang\u00e9s sur tous les cas.",
    "",
    sprintf("## 1. Lignes du rapport de vraisemblance (B = %d)", B_MESURE),
    "",
    "\u00ab Bande \u00bb, \u00ab hors bande \u00bb : \u00e9tendue relative des volumes, \u00e0 comparer \u00e0 1e-6. \u00ab LR* > 0 \u00bb : nombre de r\u00e9plications \u00e0 LR non nul.",
    "",
    entete("Cas", "\u03b4\u2080", "LR", "p du m\u00e9lange (non retenue)", "p Monte-Carlo (non retenue)",
           "Motif d'absence de p Monte-Carlo", "LR* > 0", "Type, verdict"),
    lignes_cas,
    "",
    "## 2. \u03c3_USP, verdicts et \u00e9tendue du changement",
    "",
    entete("Cas", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Param\u00e8tre final identique", "Types, verdicts et p retenues identiques",
           "Feuilles chang\u00e9es", "`surface$au_bord`"),
    lignes_sigma,
    "",
    "Toutes les feuilles chang\u00e9es appartiennent \u00e0 la liste ferm\u00e9e du script : `lr_delta`, les deux lignes du LR (`stat`, `p_asymptotique`, `p_mc`, `err_mc`, `detail`), `plots_data$lr_delta` et `plots_data$surface$au_bord`.",
    "",
    "## 3. Commentaires chang\u00e9s",
    "",
    textes)
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       jugements = list(motifs_rendus, juger_inchange, juger_bande, juger_constants, juger_direct))
}

# --- Sections ----------------------------------------------------------------------
SECTIONS <- list(
  "715" = list(titre = "rapport de vraisemblance nul \u00e0 volumes constants (issue #715 ; mineur 3 m-4 de #736)",
               avant = "2218ceeeae0fa5eb993011023396d4781ccfeaa2", md5 = "e276d6edad3021fb1e2069d0255aadbb",
               executer = section_715))
if (is.null(ISSUE) || !ISSUE %in% names(SECTIONS))
  pv_refuser("--issue obligatoire, parmi : ", paste(names(SECTIONS), collapse = ", "))
SECTION <- SECTIONS[[ISSUE]]
if (!is.null(OPT[["--avant"]])) {
  SECTION$avant <- OPT[["--avant"]]; SECTION$md5 <- OPT[["--md5-avant"]]
}
if (!grepl("^[0-9a-f]{40}$", SECTION$avant)) pv_refuser("--avant : SHA complet (40 caracteres) attendu")
if (!grepl("^[0-9a-f]{32}$", SECTION$md5)) pv_refuser("--md5-avant : md5 de 32 caracteres attendu")
if (!is.null(SORTIE)) {
  if (!dir.exists(dirname(SORTIE))) pv_refuser("dossier de --sortie introuvable : ", dirname(SORTIE))
  invisible(OT$garde_ecrasement(SORTIE, isTRUE(OPT[["--remplacer"]]), RACINE))
}

# --- Moteurs -----------------------------------------------------------------------
F_AVANT <- tempfile("engine_avant_", fileext = ".R")
F_APRES <- file.path(RACINE, "R", "engine.R")
local({
  code <- suppressWarnings(system2("git", c("-C", shQuote(RACINE), "show",
                                            shQuote(paste0(SECTION$avant, ":R/engine.R"))),
                                   stdout = F_AVANT, stderr = FALSE))
  if (!identical(as.integer(code), 0L))
    pv_refuser("git show ", SECTION$avant, ":R/engine.R a echoue (clone superficiel ?)")
  if (!identical(md5(F_AVANT), SECTION$md5))
    pv_refuser("md5 du moteur d'avant : ", md5(F_AVANT), " au lieu de ", SECTION$md5)
})
MD5_APRES <- md5(F_APRES)
if (identical(MD5_APRES, SECTION$md5)) pv_refuser("le moteur de l'arbre de travail est celui d'avant")
charger <- function(f) { e <- new.env(parent = globalenv()); charger_moteur(f, dans = e); e }
RES <- SECTION$executer(charger(F_AVANT), charger(F_APRES))
if (!identical(md5(F_APRES), MD5_APRES)) pv_refuser("moteur modifie en cours de route")

# --- Controles d'ensemble ------------------------------------------------------------
motifs_ecrits <- function(e) if (is.call(e)) c(if (identical(e[[1L]], quote(motifs))) names(e)[-1L],
                                               unlist(lapply(as.list(e), motifs_ecrits)))
MOTIFS <- unique(unlist(lapply(RES$jugements, function(f) motifs_ecrits(body(f)))))
sans_negatif <- setdiff(MOTIFS, unlist(lapply(RES$negatifs, `[[`, "attendu")))
negatifs_ok <- vapply(RES$negatifs, function(x) length(x$attendu) > 0L &&
                        identical(sort(x$attendu), sort(x$obtenu)), logical(1))
blocs_ok <- vapply(RES$blocs, function(b) b$n > 0L && identical(as.integer(b$n), as.integer(b$attendu)) &&
                     !length(b$echecs), logical(1))
temoins_ok <- lengths(RES$temoins) == 0L
OK <- length(blocs_ok) > 0L && all(blocs_ok) && length(temoins_ok) > 0L && all(temoins_ok) &&
  length(negatifs_ok) > 0L && all(negatifs_ok) && length(MOTIFS) > 0L && !length(sans_negatif)
ECHECS <- c(unlist(lapply(names(RES$blocs), function(n) if (!blocs_ok[[n]])
              c(sprintf("%s : %d cas pour %d attendus", n, RES$blocs[[n]]$n, RES$blocs[[n]]$attendu), RES$blocs[[n]]$echecs))),
            relever("t\u00e9moin", unlist(RES$temoins)),
            unlist(lapply(names(RES$negatifs)[!negatifs_ok], function(n)
              sprintf("cas n\u00e9gatif \u00ab %s \u00bb : rendu %s", n, paste(RES$negatifs[[n]]$obtenu, collapse = " ; ")))),
            relever("motif sans cas n\u00e9gatif", sans_negatif))
blas <- tryCatch(extSoftVersion()[["BLAS"]], error = function(e) NA_character_)
out <- c(
  paste("# Tableau avant / apr\u00e8s \u2014", SECTION$titre),
  "",
  RES$lignes,
  "## Contr\u00f4les",
  "",
  entete("Contr\u00f4le", "Cas", "R\u00e9sultat"),
  vapply(names(RES$blocs), function(n) ligne_md(n, sprintf("%d / %d attendus", RES$blocs[[n]]$n, RES$blocs[[n]]$attendu),
                                                if (blocs_ok[[n]]) "tenu" else "\u00c9CHEC"), ""),
  ligne_md("T\u00e9moins des cas n\u00e9gatifs (entr\u00e9es non alt\u00e9r\u00e9es, aucun motif)", length(temoins_ok), oui(all(temoins_ok))),
  ligne_md("Cas n\u00e9gatifs d\u00e9tect\u00e9s (motifs rendus exactement \u00e9gaux aux attendus)", length(negatifs_ok), oui(all(negatifs_ok))),
  ligne_md("Motifs de jugement couverts par un cas n\u00e9gatif", length(MOTIFS), oui(!length(sans_negatif))),
  "",
  entete("Alt\u00e9ration", "Motifs attendus", "D\u00e9tect\u00e9e"),
  vapply(names(RES$negatifs), function(n)
    ligne_md(n, paste(RES$negatifs[[n]]$attendu, collapse = " ; "), oui(negatifs_ok[[n]])), ""),
  "",
  "## Provenance",
  "",
  entete("Grandeur", "Valeur"),
  ligne_md("Date", format(Sys.time(), "%Y-%m-%d", tz = "UTC")),
  ligne_md("Commande", sprintf("`LC_ALL=C.UTF-8 Rscript tests/tableau_p_values_et_lois.R %s` (racine du d\u00e9p\u00f4t)",
                               paste(ARGS, collapse = " "))),
  ligne_md("Moteur avant", sprintf("`R/engine.R` de `%s` (`git show`), md5 `%s`", SECTION$avant, md5(F_AVANT))),
  ligne_md("Moteur apr\u00e8s", sprintf("`R/engine.R` de l'arbre de travail, md5 `%s` (le relev\u00e9 ne vaut que pour ce fichier)", MD5_APRES)),
  ligne_md("Autres fichiers (arbre de travail)", paste(vapply(
    c("R/charger_moteur.R", "tests/outils_tests.R", "tests/tableau_p_values_et_lois.R"),
    function(f) sprintf("`%s` md5 `%s`", f, md5(file.path(RACINE, f))), ""), collapse = " ; ")),
  ligne_md("HEAD \u00e0 l'ex\u00e9cution", sprintf("`%s`", OT$commit_depot("tests/tableau_p_values_et_lois.R", RACINE))),
  ligne_md("R, plateforme", sprintf("%s ; %s ; BLAS : %s", R.version.string, utils::sessionInfo()$running, blas)),
  ligne_md("Param\u00e8tres", sprintf("primes, segment II-1, donn\u00e9es brutes, B = %d (r\u00e9f\u00e9rences : appels de `CAS`, B = 999) ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                                 B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS)),
  ligne_md("Processus, dur\u00e9e", sprintf("%d ; %.0f s", COEURS, as.numeric(difftime(Sys.time(), t_debut, units = "secs")))),
  "",
  if (length(ECHECS)) c("## \u00c9checs", "", paste("-", ECHECS), ""),
  if (OK) "CONTROLES OK" else "CONTROLES ECHEC")
out <- enc2utf8(unname(out))
writeLines(out, useBytes = TRUE)
if (!is.null(SORTIE)) {
  if (OK) {
    con <- file(SORTIE, open = "wb")
    writeLines(out, con, useBytes = TRUE)
    close(con)
    message("Ecrit : ", SORTIE)
  } else message("Controles en echec : ", SORTIE, " n'est pas ecrit.")
}
quit(status = if (OK) 0L else 1L)

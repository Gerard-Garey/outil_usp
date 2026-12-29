###############################################################################
#  tests/tableau_p_values_et_lois.R  --  TABLEAUX AVANT / APRES DE LA BRANCHE
#  C2-2 (p-values et lois) : une section par issue (#715, #712, #713 et
#  #714)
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
#  Rejeu : la section 713 se rejoue sur l'arbre du commit 68a0e9ef, avec le
#  present script copie a la place du sien, qui cite 5ecc3cb4 ; a partir du
#  moteur de #714, CONTROLES ECHEC est attendu, #714 changeant en plus le
#  champ loi de Mann-Kendall (liste fermee).
#  Les tableaux verses de #713 et #714
#  (docs/revues/20261228-c2-2-p-values-et-lois) citent comme moteur d'avant
#  5ecc3cb4 et 516bdd8f, commits de la branche de regeneration, aux moteurs de
#  meme md5 que ceux des SHA de SECTIONS.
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

# --- Section #712 : egalites comptees a la tolerance dans la p Monte-Carlo --------
# Section #712 (egalites comptees a 1e-12 pres), B = 999 : coins 7 x 7
# (graine 12 et graine par defaut) et 6 x 6 du triangle de controle, Smirnov a
# T = 11, et les sept references (reserve2 est le triangle 8 x 8). Controles :
#   lignes changees : p et verdict d'avant et d'apres egaux aux valeurs ecrites
#     en dur ; p d'avant = comptage exact au bit, p d'apres = comptage
#     independant (egalites a 1e-9), sur des simulations identiques ; seuls
#     changent p_mc, err_mc, p_retenue et verdict de la ligne nommee, et ses
#     deux valeurs de bootstrap (liste fermee) ; parametre final, p de famille
#     et p globale identical() ;
#   ligne de lecture conjointe changee (coin 6 x 6, graine 8, B = 199) : p
#     d'avant et d'apres ecrites en dur, et recalculees sans fonction du moteur
#     (egalites au bit, puis a 1e-9) ; seuls changent p_mc et err_mc de cette
#     ligne ;
#   coin 7 x 7, 21 graines (1 a 20 et graine par defaut), moteur d'apres seul :
#     p d'avant = comptage exact au bit sur ses simulations (egalite aux p du
#     moteur d'avant controlee aux graines 12 et par defaut, ci-dessus) ;
#     graines qui passent de moins de alpha/2 a alpha/2 ou plus en dur ;
#   coin 6 x 6 (graine par defaut) et references : objets identical().
section_712 <- function(AVANT, APRES) {
  B712 <- 999L
  coin <- function(n) { t <- OT$.tri[seq_len(n), seq_len(n)]; t[row(t) + col(t) > n + 1L] <- NA; t }
  mw <- function(n, graine, B = B712) function(m) OT$nettoyer(suppressWarnings(m$run_engine(
    methode = "reserve2", triangle = coin(n), segment = 1, annexe = "II",
    B = B, seed = graine, date_reference = OT$DATE_REFERENCE_TESTS)))
  # T = 11, 5 volumes au-dessus de la mediane contre 6 : D de Smirnov = 13/30,
  # qui a deux ecritures flottantes selon la partition ; delta estime a 1.
  x11 <- c(100, 140, 90, 180, 120, 220, 160, 250, 200, 280, 240)
  y11 <- c(69.15, 116.91, 57.92, 134.37, 85.29, 126.85, 107.54, 191.02, 131.96, 164.97, 178.26)
  # Cas a p changee : cle mc_nom de la ligne, p Monte-Carlo et verdict attendus.
  CHANGES <- list(
    "coin 7 \u00d7 7, graine 12" = list(calc = mw(7L, 12), cle = "CorrDev", p = c(0.042, 0.050),
                                     verdict = c("ECHEC", "ALERTE")),
    "coin 7 \u00d7 7, graine par d\u00e9faut" = list(calc = mw(7L, GRAINE), cle = "CorrDev", p = c(0.046, 0.048),
                                               verdict = c("ECHEC", "ECHEC")),
    "Smirnov, T = 11" = list(calc = function(m) appel_ln(m, x11, y11, B = B712), cle = "Smirnov",
                             p = c(0.530, 0.592), verdict = c("INFO", "INFO")))
  INCHANGES <- list("coin 6 \u00d7 6, graine par d\u00e9faut" = mw(6L, GRAINE))
  # Ligne de lecture conjointe changee : prefixe de famille, p attendues, B.
  CONJOINTS <- list("coin 6 \u00d7 6, graine 8, B = 199" = list(calc = mw(6L, 8, B = 199L), fam = "LC", p = c(0.100, 0.095)))
  # Graines du coin 7 x 7, et p d'avant et d'apres des franchissements attendus.
  GRAINES <- c(1:20, GRAINE)
  FRANCHIS <- list("12" = c(0.042, 0.050), "18" = c(0.044, 0.052), "20" = c(0.046, 0.052))
  REFS <- names(OT$CAS)

  rang <- function(r, cle) which(vapply(r$tests, function(l) identical(l$mc_nom, cle), NA))
  conjointes <- function(r) Filter(function(l) identical(l$fonction, "engine_p_famille"), r$tests)
  # Nombre de simulations au moins aussi extremes que l'observee et p, egalites
  # jugees a tol pres (0 : comptage exact au bit), sans fonction du moteur.
  compter <- function(r, cle, tol) {
    d <- r$bootstrap$stats_boot[, cle] - r$bootstrap$stats_obs[[cle]]
    d <- d[is.finite(d)]; n <- length(d) + 1
    haut <- (1 + sum(d >= -tol)) / n; bas <- (1 + sum(d <= tol)) / n
    c(egales = sum(abs(d) <= tol),
      p = switch(QUEUES[[cle]], haut = haut, bas = bas, deux = min(1, 2 * min(haut, bas))))
  }
  QUEUES <- c(CorrDev = "deux", Smirnov = "haut")
  EPS <- 1e-9          # loin au-dessus de l'arrondi, loin sous l'ecart de deux valeurs distinctes
  simules <- function(r) r$bootstrap[c("stats_boot", "stats_obs")]
  # k : element de CHANGES.
  juger_change <- function(a, b, k) {
    e <- motifs_rendus(a, b)
    if (length(e)) return(e)
    i <- rang(b, k$cle)
    e <- motifs("ligne attendue absente" = length(i) != 1L || !identical(i, rang(a, k$cle)),
                "p de famille ou p globale absente" = !length(conjointes(a)) || !length(conjointes(b)))
    if (length(e)) return(e)
    la <- a$tests[[i]]; lb <- b$tests[[i]]
    liste <- c(sprintf("tests[[%d]]$%s", i, c("p_mc", "err_mc", "p_retenue", "verdict")),
               sprintf("bootstrap$%s[\"%s\"]", c("p_mc", "err_mc"), k$cle))
    motifs(
      "simulations differentes" = !identical(simules(a), simules(b)),
      "p d'avant inattendue" = !identical(la$p_mc, k$p[1L]),
      "p d'apres inattendue" = !identical(lb$p_mc, k$p[2L]),
      "p d'avant differente du comptage exact au bit" = !identical(la$p_mc, compter(a, k$cle, 0)[["p"]]),
      "p d'apres differente du comptage independant" = !identical(lb$p_mc, compter(b, k$cle, EPS)[["p"]]),
      "verdict inattendu" = !identical(c(la$verdict, lb$verdict), k$verdict),
      "parametre final different" = !identical(a$parametre_final, b$parametre_final),
      "p de famille ou p globale differente" = !identical(conjointes(a), conjointes(b)),
      "changement hors de la liste fermee" = !all(chemins_changes(a, b) %in% liste))
  }

  # p d'une ligne de lecture conjointe (minP), egalites jugees a tol pres, par
  # comparaison de chaque valeur a toutes les autres ; membres : regle ecrite
  # en tete d'engine_p_famille(), relue sur les lignes.
  recompter <- function(r, fam, tol) {
    m <- Filter(function(l) identical(l$type, "test") && identical(l$variante, "principale") &&
                  identical(l$sens, "ne pas rejeter") && !is.na(l$mc_nom) && is.finite(l$p_mc) &&
                  (fam == "LC" || startsWith(l$famille, fam)), r$tests)
    cles <- unique(vapply(m, `[[`, "", "mc_nom"))
    X <- r$bootstrap$stats_boot[, cles, drop = FALSE]
    X <- rbind(unlist(r$bootstrap$stats_obs[cles]), X[rowSums(!is.finite(X)) == 0L, , drop = FALSE])
    N <- nrow(X)
    k <- vapply(cles, function(cle) {
      d <- outer(X[, cle], X[, cle], "-")                      # item en colonne
      haut <- colSums(d >= -tol); bas <- colSums(d <= tol)
      switch(APRES$MW_CATALOGUE_MC[[cle]]$queue, haut = haut, bas = bas, deux = pmin(2 * pmin(haut, bas), N))
    }, numeric(N))
    m_i <- apply(k, 1L, min)
    sum(m_i <= m_i[1L]) / N
  }
  juger_conjoint <- function(a, b, k) {
    e <- motifs_rendus(a, b)
    if (length(e)) return(e)
    qui <- function(r) which(vapply(r$tests, function(l) identical(l$fonction, "engine_p_famille") &&
                                      startsWith(l$famille, k$fam), NA))
    i <- qui(b)
    e <- motifs("ligne conjointe attendue absente" = length(i) != 1L || !identical(i, qui(a)))
    if (length(e)) return(e)
    la <- a$tests[[i]]; lb <- b$tests[[i]]
    motifs(
      "conjointe : simulations differentes" = !identical(simules(a), simules(b)),
      "conjointe : p d'avant inattendue" = !identical(la$p_mc, k$p[1L]),
      "conjointe : p d'apres inattendue" = !identical(lb$p_mc, k$p[2L]),
      "conjointe : p d'avant differente du recalcul exact au bit" = !identical(la$p_mc, recompter(a, k$fam, 0)),
      "conjointe : p d'apres differente du recalcul independant" = !identical(lb$p_mc, recompter(b, k$fam, EPS)),
      "conjointe : parametre final different" = !identical(a$parametre_final, b$parametre_final),
      "conjointe : changement hors de la liste fermee" =
        !all(chemins_changes(a, b) %in% sprintf("tests[[%d]]$%s", i, c("p_mc", "err_mc"))))
  }
  # g : data.frame graine, avant, apres (p du moteur), recompte, verdict.
  relever_graine <- function(g) {
    r <- if (g == 12) P(names(CHANGES)[1L]) else if (g == GRAINE) P(names(CHANGES)[2L]) else mw(7L, g)(APRES)
    l <- r$tests[[rang(r, "CorrDev")]]
    data.frame(graine = g, avant = compter(r, "CorrDev", 0)[["p"]], apres = l$p_mc,
               recompte = compter(r, "CorrDev", EPS)[["p"]], verdict = l$verdict)
  }
  franchis <- function(g) { h <- g[g$avant < 0.05 & g$apres >= 0.05, ]
    stats::setNames(Map(c, h$avant, h$apres), h$graine) }
  juger_graines <- function(g) {
    e <- motifs("graines manquantes" = !identical(as.numeric(g$graine), as.numeric(GRAINES)) ||
                  !all(is.finite(c(g$avant, g$apres, g$recompte))))
    if (length(e)) return(e)
    motifs("graines : p d'apres differente du comptage independant" = !identical(g$apres, g$recompte),
           "graines : p en baisse" = any(g$apres < g$avant),
           "graines : franchissements inattendus" = !identical(franchis(g), FRANCHIS),
           "graines : verdict incoherent avec alpha/2" = !identical(g$verdict == "ECHEC", g$apres < 0.05))
  }

  taches <- c(lapply(CHANGES, `[[`, "calc"), lapply(CONJOINTS, `[[`, "calc"), INCHANGES,
              lapply(stats::setNames(REFS, REFS), function(n) function(m) appel_cas(m, n)))
  plan <- c(stats::setNames(taches, paste("avant", names(taches))),
            stats::setNames(taches, paste("apres", names(taches))))
  noms <- stats::setNames(names(plan), names(plan))
  r <- executer_tout(noms, function(n) plan[[n]](if (startsWith(n, "avant ")) AVANT else APRES))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  G <- do.call(rbind, unname(executer_tout(stats::setNames(GRAINES, GRAINES), relever_graine)))
  releve <- function(noms, juge) unlist(lapply(noms, function(n) relever(n, juge(n))))
  juger_ident <- function(n) juger_inchange(A(n), P(n))
  blocs <- list(
    "cas \u00e0 p chang\u00e9e" = list(n = length(CHANGES), attendu = 3L,
      echecs = releve(names(CHANGES), function(n) juger_change(A(n), P(n), CHANGES[[n]]))),
    "cas \u00e0 p globale chang\u00e9e" = list(n = length(CONJOINTS), attendu = 1L,
      echecs = releve(names(CONJOINTS), function(n) juger_conjoint(A(n), P(n), CONJOINTS[[n]]))),
    "coin 7 \u00d7 7, graines" = list(n = nrow(G), attendu = 21L, echecs = juger_graines(G)),
    "coin 6 \u00d7 6, graine par d\u00e9faut, objets identiques au bit" = list(n = length(INCHANGES), attendu = 1L,
      echecs = releve(names(INCHANGES), juger_ident)),
    "r\u00e9f\u00e9rences, objets identiques au bit" = list(n = length(REFS), attendu = 7L,
      echecs = releve(REFS, juger_ident)))

  # Cas negatifs : resultats reels alteres d'une seule chose.
  n0 <- names(CHANGES)[1L]; k0 <- CHANGES[[n0]]; a0 <- A(n0); b0 <- P(n0); i0 <- rang(b0, k0$cle)
  ch <- function(a = a0, b = b0, k = k0) juger_change(a, b, k)
  LISTE <- "changement hors de la liste fermee"
  k_modifie <- function(champ, v) { z <- k0; z[[champ]] <- v; z }
  sans_conj <- function(o) modifier(o, "tests", Filter(function(l) !identical(l$fonction, "engine_p_famille"), o$tests))
  ig <- rev(which(vapply(b0$tests, function(l) identical(l$fonction, "engine_p_famille"), NA)))[1L]
  autre <- which(vapply(b0$tests, function(l) identical(l$verdict, "OK"), NA))[1L]
  simu <- list("bootstrap", "stats_boot", which(abs(b0$bootstrap$stats_boot[, k0$cle] -
                                                     b0$bootstrap$stats_obs[[k0$cle]]) > 0.1)[1L] +
                 nrow(b0$bootstrap$stats_boot) * (match(k0$cle, colnames(b0$bootstrap$stats_boot)) - 1L))
  court <- function(o) o[c("ok", "parametre_final")]
  nj <- names(CONJOINTS)[1L]; kj <- CONJOINTS[[nj]]; aj <- A(nj); bj <- P(nj)
  cj <- function(a = aj, b = bj, k = kj) juger_conjoint(a, b, k)
  LISTE_J <- "conjointe : changement hors de la liste fermee"
  AVANT_J <- c("conjointe : p d'avant inattendue", "conjointe : p d'avant differente du recalcul exact au bit")
  APRES_J <- c("conjointe : p d'apres inattendue", "conjointe : p d'apres differente du recalcul independant")
  # Simulation d'une statistique hors de la batterie des tests : le recalcul n'en depend pas.
  hors <- setdiff(colnames(bj$bootstrap$stats_boot),
                  vapply(Filter(function(l) identical(l$type, "test"), bj$tests), function(l) l$mc_nom, ""))[1L]
  simu_j <- list("bootstrap", "stats_boot", 1L + nrow(bj$bootstrap$stats_boot) * (match(hors, colnames(bj$bootstrap$stats_boot)) - 1L))
  G_modifie <- function(i, champ, v) { z <- G; z[[champ]][i] <- v; z }
  g12 <- match(12, G$graine)
  negatifs <- list(
    "p globale : r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" = neg(APRES_J, cj(b = aj)),
    "p globale : r\u00e9sultat d'apr\u00e8s pris pour celui d'avant" = neg(AVANT_J, cj(a = bj)),
    "p globale : \u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" =
      neg(c("conjointe : parametre final different", LISTE_J),
          cj(b = modifier(bj, list("parametre_final", "sigma_usp"),
                          bj$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)))),
    "p globale : une simulation d'une autre statistique d\u00e9cal\u00e9e" =
      neg(c("conjointe : simulations differentes", LISTE_J),
          cj(b = modifier(bj, simu_j, bj$bootstrap$stats_boot[[simu_j[[3L]]]] + 1e-6))),
    "p globale : famille absente du calcul" = neg("ligne conjointe attendue absente", cj(k = modifier(kj, "fam", "ZZ"))),
    "graines : une graine retir\u00e9e" = neg("graines manquantes", juger_graines(G[-1L, ])),
    "graines : relev\u00e9 vide" = neg("graines manquantes", juger_graines(G[0L, ])),
    "graines : p d'avant prise pour celle d'apr\u00e8s \u00e0 la graine 12" =
      neg(c("graines : p d'apres differente du comptage independant", "graines : franchissements inattendus",
            "graines : verdict incoherent avec alpha/2"), juger_graines(G_modifie(g12, "apres", G$avant[g12]))),
    "graines : p d'avant au-dessus de celle d'apr\u00e8s" =
      neg("graines : p en baisse", juger_graines(G_modifie(1L, "avant", G$apres[1L] + 0.002))),
    "r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" =
      neg(c("p d'apres inattendue", "p d'apres differente du comptage independant", "verdict inattendu"), ch(b = a0)),
    "r\u00e9sultat d'apr\u00e8s pris pour celui d'avant" =
      neg(c("p d'avant inattendue", "p d'avant differente du comptage exact au bit", "verdict inattendu"), ch(a = b0)),
    "verdict attendu inchang\u00e9" = neg("verdict inattendu", ch(k = k_modifie("verdict", c("ECHEC", "ECHEC")))),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" =
      neg(c("parametre final different", LISTE),
          ch(b = modifier(b0, list("parametre_final", "sigma_usp"),
                          b0$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)))),
    "p globale d\u00e9cal\u00e9e d'un pas" =
      neg(c("p de famille ou p globale differente", LISTE),
          ch(b = modifier(b0, list("tests", ig, "p_mc"), b0$tests[[ig]]$p_mc + 0.001))),
    "verdict d'une autre ligne chang\u00e9" =
      neg(LISTE, ch(b = modifier(b0, list("tests", autre, "verdict"), "ALERTE"))),
    "une simulation de la statistique d\u00e9cal\u00e9e de 1e-6" =
      neg(c("simulations differentes", LISTE),
          ch(b = modifier(b0, simu, b0$bootstrap$stats_boot[[simu[[3L]]]] + 1e-6))),
    "ligne attendue absente du calcul" = neg("ligne attendue absente", ch(k = k_modifie("cle", "Smirnov"))),
    "lignes de lecture conjointe retir\u00e9es" =
      neg("p de famille ou p globale absente", ch(a = sans_conj(a0), b = sans_conj(b0))),
    "deux r\u00e9sultats NULL" = neg(c("avant sans sigma_USP", "apres sans sigma_USP"), ch(NULL, NULL)),
    "objets r\u00e9duits \u00e0 leur param\u00e8tre final" =
      neg("resultat presque vide", juger_inchange(court(A("reserve2")), court(P("reserve2")))),
    "cas inchang\u00e9 remplac\u00e9 par un cas \u00e0 p chang\u00e9e" = neg("objets differents", juger_inchange(a0, b0)))
  temoins <- list(ch(), cj(), juger_graines(G), juger_ident("reserve2"))

  # Mise en forme.
  tous <- c(names(CHANGES), names(CONJOINTS), names(INCHANGES), REFS)
  nom_cas <- function(n) if (n == "reserve2") "r\u00e9f\u00e9rence `reserve2` (triangle 8 \u00d7 8)" else
    if (n %in% REFS) sprintf("r\u00e9f\u00e9rence `%s`", n) else n
  mil <- function(x) if (length(x) != 1L || is.na(x)) "\u2014" else sprintf("%s", sub(".", ",", sprintf("%.3f", x), fixed = TRUE))
  lignes_p <- vapply(names(CHANGES), function(n) {
    k <- CHANGES[[n]]; i <- rang(P(n), k$cle); la <- A(n)$tests[[i]]; lb <- P(n)$tests[[i]]
    ligne_md(n, sprintf("%s (%s)", lb$test, lb$type), cel(lb$stat, 6),
             compter(P(n), k$cle, EPS)[["egales"]], compter(P(n), k$cle, 0)[["egales"]],
             mil(la$p_mc), mil(lb$p_mc), fleche(mil(la$p_exacte), mil(lb$p_exacte)),
             fleche(mil(la$p_retenue), mil(lb$p_retenue)), fleche(la$verdict, lb$verdict))
  }, "")
  n_lignes <- function(n) sum(!mapply(identical, A(n)$tests, P(n)$tests))
  n_verdicts <- function(n) { v <- function(r) vapply(r$tests, `[[`, "", "verdict"); sum(v(A(n)) != v(P(n))) }
  lignes_sigma <- vapply(tous, function(n) ligne_md(
    nom_cas(n), cel(A(n)$parametre_final$sigma_usp, 10), cel(P(n)$parametre_final$sigma_usp, 10),
    oui(identical(A(n)$parametre_final, P(n)$parametre_final)),
    sprintf("%d sur %d", n_lignes(n), length(P(n)$tests)), n_verdicts(n)), "")
  lignes_lc <- unlist(lapply(tous, function(n) mapply(function(la, lb)
    ligne_md(nom_cas(n), lb$famille, mil(la$p_mc), mil(lb$p_mc), oui(identical(la, lb))),
    conjointes(A(n)), conjointes(P(n)))), use.names = FALSE)
  lignes <- c(
    "## Ce qui change",
    "",
    "La p-value Monte-Carlo compte les simulations au moins aussi extr\u00eames que l'observ\u00e9e, \u00e9galit\u00e9 comprise. Pour une statistique discr\u00e8te, deux valeurs th\u00e9oriquement \u00e9gales peuvent diff\u00e9rer au dernier bit : le comptage exact perdait une partie de ces \u00e9galit\u00e9s. L'observ\u00e9e et les simulations sont maintenant aplaties ensemble \u00e0 1e-12 pr\u00e8s avant le comptage, dans la p de chaque ligne comme dans les p de famille.",
    "",
    "- **p d'une ligne** : elle \u00e9tait trop petite quand une \u00e9galit\u00e9 \u00e9tait perdue ; elle ne peut que monter ou rester la m\u00eame.",
    "- **p de famille et p globale** : elles peuvent varier dans les deux sens, parce que les simulations changent de rang elles aussi. Un cas de baisse est au \u00a7 2 ; elles sont inchang\u00e9es sur les autres cas du \u00a7 5.",
    "- **\u03c3_USP** : identique avant et apr\u00e8s sur chacun des cas du \u00a7 4. Les sept r\u00e9f\u00e9rences sont identiques au bit.",
    "",
    sprintf("## 1. Lignes chang\u00e9es (B = %d)", B712),
    "",
    "\u00ab \u00c9gales \u00bb : simulations \u00e0 moins de 1e-9 de l'observ\u00e9e ; \u00ab vues avant \u00bb : celles que l'ancien comptage reconnaissait, \u00e9gales au bit.",
    "",
    entete("Cas", "Ligne (type)", "Statistique", "\u00c9gales", "Vues avant", "p Monte-Carlo avant", "p Monte-Carlo apr\u00e8s",
           "p exacte", "p retenue", "Verdict"),
    lignes_p,
    "",
    vapply(names(CHANGES), function(n) {
      k <- CHANGES[[n]]; eg <- compter(P(n), k$cle, EPS)[["egales"]]; vu <- compter(P(n), k$cle, 0)[["egales"]]
      pas <- if (QUEUES[[k$cle]] == "deux") 2 else 1
      sprintf("- **%s** : \u00e9galit\u00e9s retrouv\u00e9es, %d ; hausse de p, %d \u00d7 %d/%d%s.", n, as.integer(eg - vu), as.integer(pas),
              as.integer(eg - vu), B712 + 1L,
              if (k$verdict[1L] != k$verdict[2L]) sprintf(" ; la p n'est plus sous alpha/2 = 0,05, d'o\u00f9 %s au lieu d'%s",
                                                          k$verdict[2L], k$verdict[1L]) else "")
    }, ""),
    "",
    "Dans ces trois cas, aucune autre ligne ne change (liste ferm\u00e9e du script : `p_mc`, `err_mc`, `p_retenue` et `verdict` de la ligne nomm\u00e9e, et ses deux valeurs dans `bootstrap`).",
    "",
    "## 2. P globale chang\u00e9e, en baisse (B = 199)",
    "",
    entete("Cas", "B", "Ligne", "Plus petite p observ\u00e9e", "p globale avant", "p globale apr\u00e8s", "Verdict"),
    vapply(names(CONJOINTS), function(n) {
      k <- CONJOINTS[[n]]; f <- function(r) Filter(function(l) startsWith(l$famille, k$fam), conjointes(r))[[1L]]
      la <- f(A(n)); lb <- f(P(n))
      ligne_md(sub(", B = 199", "", n, fixed = TRUE), 199, lb$famille, fleche(mil(la$stat), mil(lb$stat)), mil(la$p_mc), mil(lb$p_mc),
               fleche(la$verdict, lb$verdict))
    }, ""),
    "",
    "La plus petite p observ\u00e9e ne change pas, mais celle d'une simulation monte : une simulation de moins l'\u00e9gale ou passe dessous. Diagnostic sans p retenue ni verdict. Aucune autre ligne ne change (liste ferm\u00e9e : `p_mc` et `err_mc` de cette ligne).",
    "",
    sprintf("## 3. Coin 7 \u00d7 7 : la graine 12 n'est pas isol\u00e9e (B = %d)", B712),
    "",
    sprintf("Corr\u00e9lation entre ann\u00e9es de d\u00e9veloppement, %d graines (1 \u00e0 20 et %d) : %d p changent, toutes en hausse ; %d passent de moins de alpha/2 = 0,05 \u00e0 0,050 ou plus, donc d'ECHEC \u00e0 ALERTE (graines %s). \u00ab Avant \u00bb est ici le comptage exact au bit refait sur les simulations du moteur d'apr\u00e8s ; son \u00e9galit\u00e9 avec le moteur d'avant est contr\u00f4l\u00e9e au \u00a7 1 pour les graines 12 et %d.",
            nrow(G), GRAINE, sum(G$apres != G$avant), length(franchis(G)), paste(names(franchis(G)), collapse = ", "), GRAINE),
    "",
    entete("Graine", "p avant", "p apr\u00e8s", "Verdict apr\u00e8s", "Franchit 0,05"),
    vapply(seq_len(nrow(G)), function(i) ligne_md(G$graine[i], mil(G$avant[i]), mil(G$apres[i]), G$verdict[i],
      if (as.character(G$graine[i]) %in% names(franchis(G))) "**oui**" else "non"), ""),
    "",
    "## 4. \u03c3_USP et \u00e9tendue du changement",
    "",
    entete("Cas (B = 999 sauf mention)", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Param\u00e8tre final identique", "Lignes de test chang\u00e9es", "Verdicts chang\u00e9s"),
    lignes_sigma,
    "",
    "## 5. P de famille et p globale",
    "",
    entete("Cas (B = 999 sauf mention)", "Famille", "p avant", "p apr\u00e8s", "Ligne identique"),
    lignes_lc,
    "")
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("coins du triangle de contr\u00f4le : r\u00e9serve n\u00b0 2, segment II-1 ; Smirnov : primes, segment II-1, donn\u00e9es brutes ; r\u00e9f\u00e9rences : appels de `CAS` ; B = %d sauf mention ; graine %d sauf mention ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B712, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(motifs_rendus, juger_inchange, juger_change, juger_conjoint, juger_graines))
}

# --- Outils des sections #713 et #714 : lignes attendues, valeurs ecrites en dur ------
conjointes_de <- function(r) Filter(function(l) identical(l$fonction, "engine_p_famille"), r$tests)
rang_cle <- function(r, cle) which(vapply(r$tests, function(l) identical(l$mc_nom, cle), NA))
meme_valeur <- function(v, w) length(v) == 1L && (if (is.na(w)) is.na(v) else
  if (is.numeric(w)) is.numeric(v) && isTRUE(abs(v / w - 1) < 1e-9) else identical(v, w))
# Cas k : lignes = list(cle mc_nom = list(champ = c(avant, apres))) ; conj =
# c(avant, apres) de la p Monte-Carlo, par prefixe de famille ("E.", "LC") ;
# chemins : autres champs dont le changement est admis pour ces lignes
# (libres) et expressions regulieres des chemins admis hors de tests
# (hors_tests). Les lignes de lecture conjointe non nommees et tout le reste
# doivent etre identical().
CHAMPS_CONJ <- c("stat", "estim", "p_mc", "err_mc", "detail")
juger_lignes <- function(a, b, k) {
  e <- motifs_rendus(a, b)
  if (length(e)) return(e)
  ra <- lapply(names(k$lignes), rang_cle, r = a); rb <- lapply(names(k$lignes), rang_cle, r = b)
  ca <- conjointes_de(a); cb <- conjointes_de(b)
  e <- motifs("ligne attendue absente" = !all(lengths(ra) == 1L) || !identical(ra, rb),
              "p de famille ou p globale absente" = !length(ca) || length(ca) != length(cb))
  if (length(e)) return(e)
  valeurs <- function(r, rangs, i) all(mapply(function(att, rg)
    all(mapply(function(champ, v) meme_valeur(r$tests[[rg]][[champ]], v[[i]]), names(att), att)), k$lignes, rangs))
  pref <- function(l) substr(l$famille, 1L, 2L)
  p_conj <- all(mapply(function(la, lb) {
    att <- k$conj[[pref(la)]]
    identical(pref(la), pref(lb)) && if (is.null(att)) identical(la, lb) else
      meme_valeur(la$p_mc, att[1L]) && meme_valeur(lb$p_mc, att[2L])
  }, ca, cb)) && all(names(k$conj) %in% vapply(ca, pref, ""))
  rg_conj <- which(vapply(a$tests, function(l) identical(l$fonction, "engine_p_famille") &&
                            pref(l) %in% names(k$conj), NA))
  chemin <- function(rangs, champs) if (length(rangs)) as.vector(outer(rangs, champs, function(i, ch) sprintf("tests[[%d]]$%s", i, ch)))
  admis <- c(unlist(Map(function(att, rg) chemin(rg, c(names(att), k$libres)), k$lignes, ra)), chemin(rg_conj, CHAMPS_CONJ))
  ch <- chemins_changes(a, b)
  ch <- ch[!ch %in% admis]
  if (length(k$hors_tests)) ch <- ch[!grepl(paste(k$hors_tests, collapse = "|"), ch)]
  motifs(
    "valeur d'avant inattendue" = !valeurs(a, ra, 1L),
    "valeur d'apres inattendue" = !valeurs(b, rb, 2L),
    "p de famille ou p globale inattendue" = !p_conj,
    "simulations differentes" = !identical(a$bootstrap$stats_boot, b$bootstrap$stats_boot),
    "parametre final different" = !identical(a$parametre_final, b$parametre_final),
    "changement hors de la liste fermee" = length(ch) > 0L)
}
mil3 <- function(x) if (length(x) != 1L || is.na(x)) "\u2014" else sub(".", ",", sprintf("%.3f", x), fixed = TRUE)
p_md <- function(x) if (length(x) == 1L && !is.na(x) && x < 0.001) cel(x, 3) else mil3(x)
fig <- function(a, b, f = p_md) fleche(f(a), f(b))
table_sigma <- function(noms, A, P, nom_cas) c(
  entete("Cas", "\u03c3_USP avant", "\u03c3_USP apr\u00e8s", "Param\u00e8tre final identique", "Lignes de test chang\u00e9es",
         "Verdicts chang\u00e9s", "P de famille et p globale"),
  vapply(noms, function(n) {
    a <- A(n); b <- P(n); v <- function(r) vapply(r$tests, `[[`, "", "verdict")
    ligne_md(nom_cas(n), cel(a$parametre_final$sigma_usp, 10), cel(b$parametre_final$sigma_usp, 10),
             oui(identical(a$parametre_final, b$parametre_final)),
             sprintf("%d sur %d", sum(!mapply(identical, a$tests, b$tests)), length(b$tests)), sum(v(a) != v(b)),
             if (identical(conjointes_de(a), conjointes_de(b))) "inchang\u00e9es" else "chang\u00e9es")
  }, ""))
table_conj <- function(noms, A, P, nom_cas) c(
  entete("Cas", "Famille", "p avant", "p apr\u00e8s", "Tests avant", "Tests apr\u00e8s"),
  unlist(lapply(noms, function(n) mapply(function(la, lb)
    ligne_md(nom_cas(n), lb$famille, mil3(la$p_mc), mil3(lb$p_mc), la$estim, lb$estim),
    conjointes_de(A(n)), conjointes_de(P(n)))), use.names = FALSE))
nom_reference <- function(n) if (n %in% names(OT$CAS)) sprintf("r\u00e9f\u00e9rence `%s`", n) else n

# --- Section #713 : suites, ex aequo a la mediane ----------------------------------
# B = 999 : jeu du rapport d'audit (delta interieur, deux ratios medians
# egaux), T = 12 a volumes variables (ECHEC perdu), T = 8 a deux annees
# identiques (residus z aussi a egalite), T = 12 a volumes constants (meme egalite, p exacte 4/252), triangle
# de controle ou l'annee 2 recoit les deux premiers cumuls de l'annee 1 (deux
# residus egaux a la mediane) ; temoins : egalite loin de la mediane (primes et
# triangle), sept references. Controles : juger_lignes() ; condition n1 + n2 <
# 2 floor(n / 2) recalculee sans fonction du moteur ; temoins et references
# identical().
section_713 <- function(AVANT, APRES) {
  B713 <- 999L
  x8 <- c(50, 80, 120, 200, 300, 150, 90, 60)
  r8 <- c(0.52, 0.80, 0.70, 0.66, 0.83, 0.62, 0.70, 0.93)
  r8_loin <- c(0.52, 0.80, 0.70, 0.66, 0.83, 0.62, 0.74, 0.83)
  r12 <- c(0.55, 0.80, 0.60, 0.83, 0.62, 0.70, 0.86, 0.64, 0.90, 0.70, 0.66, 0.95)
  X12 <- c(50, 80, 120, 200, 300, 150, 90, 60, 240, 110, 70, 180)       # jeu d'actuary (reserve R1)
  X8_EGAUX <- c(50, 80, 120, 200, 300, 150, 120, 60)                    # jeu d'audit : annees 3 et 7 identiques
  ln <- function(x, r) function(m) appel_ln(m, x, x * r, B = B713)
  # Annee cible : deux premiers cumuls de l'annee source, ses facteurs suivants gardes.
  mw <- function(source, cible) function(m) {
    t <- OT$.tri; t[cible, 1:2] <- OT$.tri[source, 1:2]
    t[cible, 3:8] <- OT$.tri[cible, 3:8] / OT$.tri[cible, 2] * OT$.tri[source, 2]
    OT$nettoyer(suppressWarnings(m$run_engine(methode = "reserve2", triangle = t, segment = 1, annexe = "II",
                                              B = B713, seed = GRAINE, date_reference = OT$DATE_REFERENCE_TESTS)))
  }
  LIBRES <- c("err_mc", "detail", "nature_p", "sens", "p_min_mc")
  hors <- function(cles) c(sprintf("^bootstrap\\$stats_obs\\$%s$", cles),
                           sprintf("^bootstrap\\$(p_mc|err_mc|motif_mc|p_min_mc)\\[\"%s\"\\]$", cles))
  N <- NA_real_
  CHANGES <- list(
    "jeu du rapport (\u03b4\u0302 int\u00e9rieur)" = list(calc = ln(x8, r8), ties = c(6, 8), delta = 0.167, libres = LIBRES, hors_tests = hors("Runsr"),
      lignes = list(Runsr = list(stat = rep(2 / sqrt(6 / 5), 2), p_exacte = c(N, N), p_min = c(0.2, 0.2), p_mc = c(0.066, N),
                                 p_retenue = c(0.066, N), type = c("test", "diagnostic"), verdict = c("ALERTE", "INFO"),
                                 inoperant = c(FALSE, TRUE))),
      conj = list(E. = c(0.156, 0.643), LC = c(0.508, 0.759))),
    "T = 12, volumes variables (\u03b4\u0302 = 0,845)" = list(calc = ln(X12, r12), ties = c(10, 12), delta = 0.845, libres = LIBRES,
      hors_tests = hors("Runsr"),
      lignes = list(Runsr = list(stat = rep(4 / sqrt(20 / 9), 2), p_exacte = c(N, N), p_min = rep(4 / 252, 2), p_mc = c(0.006, N),
                                 p_retenue = c(0.006, N), type = c("test", "test"), verdict = c("ECHEC", "INFO"),
                                 inoperant = c(FALSE, FALSE))),
      conj = list(E. = c(0.016, 0.201), LC = c(0.072, 0.511))),
    "T = 8, deux ann\u00e9es de m\u00eames volume et ratio (\u03b4\u0302 = 0,125)" = list(calc = ln(X8_EGAUX, r8), ties = c(6, 8), delta = 0.125,
      libres = LIBRES, hors_tests = hors("Runsr?"),
      lignes = list(
        Runs = list(stat = rep(2 / sqrt(6 / 5), 2), p_exacte = c(N, N), p_min = c(0.2, 0.2), p_mc = c(0.062, N),
                    p_retenue = c(0.062, N), type = c("test", "diagnostic"), verdict = c("ALERTE", "INFO"), inoperant = c(FALSE, FALSE)),
        Runsr = list(stat = rep(2 / sqrt(6 / 5), 2), p_exacte = c(N, N), p_min = c(0.2, 0.2), p_mc = c(0.060, N),
                     p_retenue = c(0.060, N), type = c("test", "diagnostic"), verdict = c("ALERTE", "INFO"), inoperant = c(FALSE, TRUE))),
      conj = list(E. = c(0.141, 0.560), LC = c(0.476, 0.756))),
    "T = 12, volumes constants" = list(calc = ln(rep(100, 12), r12), ties = c(10, 12), delta = 0, libres = LIBRES,
      hors_tests = hors("Runsr?"),
      lignes = list(
        Runs = list(stat = rep(4 / sqrt(20 / 9), 2), p_exacte = rep(4 / 252, 2), p_min = rep(4 / 252, 2), p_mc = c(0.004, N),
                    p_retenue = rep(4 / 252, 2), type = c("test", "test"), verdict = c("ECHEC", "ECHEC"), inoperant = c(FALSE, FALSE)),
        Runsr = list(stat = rep(4 / sqrt(20 / 9), 2), p_exacte = rep(4 / 252, 2), p_min = rep(4 / 252, 2), p_mc = c(0.004, N),
                     p_retenue = c(N, N), type = rep("diagnostic", 2), verdict = c("INFO", "INFO"), inoperant = c(FALSE, FALSE))),
      conj = list(E. = c(0.009, 0.147), LC = c(0.025, 0.320))),
    "triangle, deux r\u00e9sidus \u00e9gaux \u00e0 la m\u00e9diane" = list(calc = mw(1L, 2L), ties = c(25, 27), libres = LIBRES,
      hors_tests = hors("Runs"),
      lignes = list(Runs = list(p_exacte = c(N, N), p_mc = c(0.346, N), p_retenue = c(N, N), type = rep("diagnostic", 2),
                                verdict = c("INFO", "INFO"), inoperant = c(FALSE, FALSE))),
      conj = list()))
  INCHANGES <- list("\u00e9galit\u00e9 loin de la m\u00e9diane (\u03b4\u0302 int\u00e9rieur)" = list(calc = ln(x8, r8_loin), ties = c(8, 8)),
                    "triangle, deux r\u00e9sidus \u00e9gaux loin de la m\u00e9diane" = list(calc = mw(1L, 3L), ties = c(26, 27)))
  REFS <- names(OT$CAS)
  MOTIF <- "statistique observee non definie : ex aequo a la mediane"
  # Valeurs hors de la mediane et nombre de valeurs, sans fonction du moteur.
  serie <- function(r) if (is.null(r$donnees$xt)) r$residus_mack else r$donnees$yt / r$donnees$xt
  signes <- function(r) {
    v <- serie(r); m <- stats::median(v)
    c(sum(abs(v - m) > 1e-9), length(v), max(tabulate(match(round(v, 9), round(v, 9)))))
  }
  juger_change <- function(a, b, k) {
    e <- juger_lignes(a, b, k)
    c(e, if (rendu(a) && rendu(b)) motifs(
      "effectifs de part et d'autre de la mediane inattendus" = any(signes(b)[1:2] != k$ties),
      "delta estime inattendu" = !is.null(k$delta) && !isTRUE(abs(b$ajustement$delta - k$delta) < 5e-4),
      "aucun ex aequo a la mediane" = !(signes(b)[1L] < 2 * floor(signes(b)[2L] / 2)),
      "motif d'absence de la p Monte-Carlo inattendu" =
        !all(vapply(names(k$lignes), function(cle) identical(unname(b$bootstrap$motif_mc[[cle]]), MOTIF), NA))))
  }
  juger_loin <- function(a, b, ties) {
    e <- juger_inchange(a, b)
    if (!rendu(a) || !rendu(b)) return(e)
    c(e, motifs("egalite absente" = signes(b)[3L] != 2L,
                "effectifs de part et d'autre de la mediane inattendus" = any(signes(b)[1:2] != ties),
                "egalite a la mediane" = signes(b)[1L] < 2 * floor(signes(b)[2L] / 2)))
  }

  taches <- c(lapply(CHANGES, `[[`, "calc"), lapply(INCHANGES, `[[`, "calc"),
              lapply(stats::setNames(REFS, REFS), function(n) function(m) appel_cas(m, n)))
  plan <- c(stats::setNames(taches, paste("avant", names(taches))), stats::setNames(taches, paste("apres", names(taches))))
  noms <- stats::setNames(names(plan), names(plan))
  r <- executer_tout(noms, function(n) {
    m <- if (startsWith(n, "avant ")) AVANT else APRES
    o <- plan[[n]](m)
    if (is.null(o$donnees$xt)) o$residus_mack <- m$mw_residus(o$ajustement)$residu
    o
  })
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  releve <- function(noms, juge) unlist(lapply(noms, function(n) relever(n, juge(n))))
  blocs <- list(
    "cas \u00e0 ex \u00e6quo \u00e0 la m\u00e9diane" = list(n = length(CHANGES), attendu = 5L,
      echecs = releve(names(CHANGES), function(n) juger_change(A(n), P(n), CHANGES[[n]]))),
    "\u00e9galit\u00e9 loin de la m\u00e9diane, objets identiques au bit" = list(n = length(INCHANGES), attendu = 2L,
      echecs = releve(names(INCHANGES), function(n) juger_loin(A(n), P(n), INCHANGES[[n]]$ties))),
    "r\u00e9f\u00e9rences, objets identiques au bit" = list(n = length(REFS), attendu = 7L,
      echecs = releve(REFS, function(n) juger_inchange(A(n), P(n)))))

  # Cas negatifs : resultats reels alteres d'une seule chose.
  n0 <- names(CHANGES)[1L]; k0 <- CHANGES[[n0]]; a0 <- A(n0); b0 <- P(n0); i0 <- rang_cle(b0, "Runsr")
  n12 <- names(CHANGES)[2L]; i12 <- rang_cle(P(n12), "Runsr"); n8 <- names(CHANGES)[3L]; i8 <- rang_cle(P(n8), "Runs")
  n1 <- names(INCHANGES)[1L]; a1 <- A(n1); b1 <- P(n1); t1 <- INCHANGES[[n1]]$ties
  ch <- function(a = a0, b = b0, k = k0) juger_change(a, b, k)
  LISTE <- "changement hors de la liste fermee"; CONJ <- "p de famille ou p globale inattendue"
  AV <- "valeur d'avant inattendue"; AP <- "valeur d'apres inattendue"; MOT <- "motif d'absence de la p Monte-Carlo inattendu"
  EFF <- "effectifs de part et d'autre de la mediane inattendus"
  sans_conj <- function(o) modifier(o, "tests", Filter(function(l) !identical(l$fonction, "engine_p_famille"), o$tests))
  autre <- which(vapply(b0$tests, function(l) identical(l$verdict, "OK"), NA))[1L]
  court <- function(o) o[c("ok", "parametre_final")]
  egale <- modifier(b1, list("donnees", "yt"), x8 * r8)
  sans_egalite <- modifier(b1, list("donnees", "yt"), x8 * c(r8_loin[1:7], 0.93))
  negatifs <- list(
    "r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" = neg(c(AP, CONJ, MOT), ch(b = a0)),
    "r\u00e9sultat d'apr\u00e8s pris pour celui d'avant" = neg(c(AV, CONJ), ch(a = b0)),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" =
      neg(c("parametre final different", LISTE),
          ch(b = modifier(b0, list("parametre_final", "sigma_usp"),
                          b0$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)))),
    "\u03b4\u0302 au bord au lieu d'int\u00e9rieur" =
      neg(c(LISTE, "delta estime inattendu"), ch(b = modifier(b0, list("ajustement", "delta"), 1))),
    "T = 12, volumes variables : ECHEC gard\u00e9" =
      neg(AP, ch(A(n12), modifier(P(n12), list("tests", i12, "verdict"), "ECHEC"), CHANGES[[n12]])),
    "T = 12, volumes variables : r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" =
      neg(c(AP, CONJ, MOT), ch(A(n12), A(n12), CHANGES[[n12]])),
    "deux ann\u00e9es identiques : ALERTE gard\u00e9e sur les r\u00e9sidus" =
      neg(AP, ch(A(n8), modifier(P(n8), list("tests", i8, "verdict"), "ALERTE"), CHANGES[[n8]])),
    "p exacte attribu\u00e9e \u00e0 la ligne" = neg(AP, ch(b = modifier(b0, list("tests", i0, "p_exacte"), 0.2))),
    "motif g\u00e9n\u00e9rique au lieu du motif de l'ex \u00e6quo" =
      neg(MOT, ch(b = modifier(b0, list("bootstrap", "motif_mc", "Runsr"), "statistique observee non finie"))),
    "verdict d'une autre ligne chang\u00e9" = neg(LISTE, ch(b = modifier(b0, list("tests", autre, "verdict"), "ALERTE"))),
    "une simulation chang\u00e9e" =
      neg(c("simulations differentes", LISTE),
          ch(b = modifier(b0, list("bootstrap", "stats_boot", 1L), b0$bootstrap$stats_boot[[1L]] + 1e-6))),
    "ligne attendue absente du calcul" = neg(c("ligne attendue absente", MOT), {
      k <- k0; names(k$lignes) <- "CorrDev"; k$lignes <- k$lignes[1L]
      b <- b0; b$bootstrap$motif_mc <- c(b$bootstrap$motif_mc, CorrDev = NA_character_); ch(b = b, k = k) }),
    "lignes de lecture conjointe retir\u00e9es" =
      neg("p de famille ou p globale absente", ch(a = sans_conj(a0), b = sans_conj(b0))),
    "donn\u00e9es sans ex \u00e6quo \u00e0 la m\u00e9diane" =
      neg(c(LISTE, EFF, "aucun ex aequo a la mediane"),
          ch(b = modifier(b0, list("donnees", "yt"), x8 * r8_loin))),
    "t\u00e9moin dont l'\u00e9galit\u00e9 est \u00e0 la m\u00e9diane" =
      neg(c("objets differents", EFF, "egalite a la mediane"), juger_loin(a1, egale, t1)),
    "t\u00e9moin sans \u00e9galit\u00e9" = neg(c("objets differents", "egalite absente"), juger_loin(a1, sans_egalite, t1)),
    "deux r\u00e9sultats NULL" = neg(c("avant sans sigma_USP", "apres sans sigma_USP"), ch(NULL, NULL)),
    "objets r\u00e9duits \u00e0 leur param\u00e8tre final" =
      neg("resultat presque vide", juger_inchange(court(A("reserve2")), court(P("reserve2")))))
  temoins <- list(ch(), ch(A(n12), P(n12), CHANGES[[n12]]), ch(A(n8), P(n8), CHANGES[[n8]]), juger_loin(a1, b1, t1), juger_inchange(A("reserve2"), P("reserve2")))

  # Mise en forme.
  lignes_p <- unlist(lapply(names(CHANGES), function(n) vapply(names(CHANGES[[n]]$lignes), function(cle) {
    la <- A(n)$tests[[rang_cle(A(n), cle)]]; lb <- P(n)$tests[[rang_cle(P(n), cle)]]
    ligne_md(n, lb$test, sprintf("%d sur %d", CHANGES[[n]]$ties[1L], CHANGES[[n]]$ties[2L]), cel(lb$stat, 6),
             fig(la$p_mc, lb$p_mc), fig(la$p_exacte, lb$p_exacte), fig(la$p_min, lb$p_min),
             fig(la$p_retenue, lb$p_retenue), fleche(paste(la$type, la$verdict, sep = ", "), paste(lb$type, lb$verdict, sep = ", ")))
  }, "")), use.names = FALSE)
  textes <- unlist(lapply(names(CHANGES), function(n) lapply(names(CHANGES[[n]]$lignes), function(cle) {
    da <- A(n)$tests[[rang_cle(A(n), cle)]]; db <- P(n)$tests[[rang_cle(P(n), cle)]]
    if (!identical(da$detail, db$detail))
      c(sprintf("**%s**, \u00ab %s \u00bb", n, db$test), "", paste("- avant :", da$detail), paste("- apr\u00e8s :", db$detail), "")
  })))
  lignes <- c(
    "## Ce qui change",
    "",
    "Le test des suites \u00e9carte les ann\u00e9es situ\u00e9es \u00e0 la m\u00e9diane. Quand deux ann\u00e9es y sont \u00e0 \u00e9galit\u00e9, la p Monte-Carlo compare la s\u00e9rie \u00e0 des simulations qui comptent plus de signes qu'elle : elle n'est pas fiable. Elle n'est plus calcul\u00e9e dans ce cas, et la ligne en donne le motif. Cox-Stuart suit d\u00e9j\u00e0 cette r\u00e8gle.",
    "",
    "**\u00c0 savoir avant le visa**",
    "",
    "- **Un verdict peut dispara\u00eetre, m\u00eame un ECHEC.** \u00c0 \u03c0\u0302 variable, la p Monte-Carlo est la seule p retenue ; sans elle, la ligne passe \u00e0 INFO. Ici : ALERTE \u2192 INFO \u00e0 T = 8, ECHEC \u2192 INFO \u00e0 T = 12.",
    "- **\u00c0 T = 8, le verdict perdu \u00e9tait infond\u00e9.** Avec deux ann\u00e9es \u00e0 la m\u00e9diane, la plus petite p possible vaut 0,20 : le test ne peut rien rejeter au seuil de 0,10.",
    "- **\u00c0 partir de T = 9, le verdict perdu pouvait \u00eatre fond\u00e9** : une ALERTE \u00e0 T = 9 et 10 (plus petite p possible 0,057), un ECHEC \u00e0 partir de T = 11 (0,016). Dans l'exemple \u00e0 T = 12, la p obtenue en reproduisant l'\u00e9galit\u00e9 dans les simulations vaut 0,016 : l'ECHEC serait rest\u00e9 (mesure d'`actuary`, avis du 28/12/2026, non refaite ici).",
    "- **\u00c0 \u03c0\u0302 constant, un ECHEC par p exacte reste, mais il ne compte plus dans les p de famille et globale**, qui ne lisent que des p Monte-Carlo. Dans l'exemple \u00e0 volumes constants, la p globale passe de 0,025 \u00e0 0,320 ; elle vaudrait environ 0,083 si la p exacte y entrait (m\u00eame source).",
    "- **\u03c3_USP** : identique avant et apr\u00e8s sur tous les cas. Les deux t\u00e9moins \u00e0 \u00e9galit\u00e9 loin de la m\u00e9diane et les sept r\u00e9f\u00e9rences sont identiques au bit.",
    "",
    "\u00ab La plus petite p possible \u00bb est celle de la loi exacte du test, pour deux ann\u00e9es \u00e0 la m\u00e9diane. La r\u00e8gle s'applique quand moins de 2 \u00d7 partie enti\u00e8re de n/2 valeurs sont hors de la m\u00e9diane, n \u00e9tant le nombre d'ann\u00e9es, ou de r\u00e9sidus de Mack pour le triangle.",
    "",
    sprintf("## 1. Lignes chang\u00e9es (B = %d)", B713),
    "",
    entete("Cas", "Ligne", "Valeurs hors de la m\u00e9diane", "Z", "p Monte-Carlo", "p exacte", "p minimale (loi exacte)", "p retenue", "Type, verdict"),
    lignes_p,
    "",
    sprintf("- **%s**, ratios bruts : sans p Monte-Carlo, aucune p n'est disponible. La plus petite p possible (0,20) d\u00e9passe 0,10, le test est inop\u00e9rant : ALERTE devient INFO.", names(CHANGES)[1L]),
    sprintf("- **%s**, ratios bruts : aucune p n'est disponible, l'ECHEC devient INFO. La plus petite p possible (0,016) est sous 0,05 : le test pouvait conclure. `audit` a mesur\u00e9 la m\u00eame perte sur un second jeu \u00e0 T = 12 (\u03b4\u0302 = 0,603 ; p de 0,002), non recalcul\u00e9 ici.", names(CHANGES)[2L]),
    sprintf("- **%s**, ratios bruts et r\u00e9sidus z : les deux ann\u00e9es ont aussi le m\u00eame volume, donc le m\u00eame r\u00e9sidu, et les deux lignes perdent leur ALERTE. La ligne sur les r\u00e9sidus a encore une p approch\u00e9e, affich\u00e9e mais non retenue : elle devient un diagnostic.", names(CHANGES)[3L]),
    sprintf("- **%s**, r\u00e9sidus z : la p exacte (4/252) reste retenue, l'ECHEC est inchang\u00e9 ; seule la p Monte-Carlo, non retenue, dispara\u00eet.", names(CHANGES)[4L]),
    sprintf("- **%s**, ratios bruts : diagnostic (r\u00e8gle R15) avant comme apr\u00e8s ; la p Monte-Carlo, non retenue, dispara\u00eet.", names(CHANGES)[4L]),
    sprintf("- **%s**, suites de Mack : diagnostic avant comme apr\u00e8s, hors des p de famille ; la p Monte-Carlo, non retenue, dispara\u00eet.", names(CHANGES)[5L]),
    "",
    "Aucune autre ligne ne change, hors les p de famille de H4 et les p globales du paragraphe 3 (liste ferm\u00e9e du script).",
    "",
    "## 2. \u03c3_USP et \u00e9tendue du changement",
    "",
    table_sigma(c(names(CHANGES), names(INCHANGES), REFS), A, P, nom_reference),
    "",
    "## 3. P de famille et p globale",
    "",
    table_conj(c(names(CHANGES), names(INCHANGES)), A, P, nom_reference),
    "",
    "Seules changent celles de H4 et les p globales des quatre premiers cas : une ligne en est sortie, ou deux pour le troisi\u00e8me.",
    "",
    "## 4. Commentaires chang\u00e9s",
    "",
    textes)
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("primes, segment II-1, donn\u00e9es brutes ; triangles : r\u00e9serve n\u00b0 2, segment II-1 ; r\u00e9f\u00e9rences : appels de `CAS` ; B = %d ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B713, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(motifs_rendus, juger_inchange, juger_lignes, juger_change, juger_loin))
}

# --- Section #714 : Mann-Kendall, loi exacte jusqu'a T = 49 ------------------------
# Ratios : permutation de 1..T au S de Kendall voulu, ramenee a ]0,6 ; 1].
# p exacte attribuee (volumes constants, sans ex aequo, B = 999) : T = 13, 15,
# 17, 20 et 49. Textes seuls (B = 99) : ex aequo a T = 8 et 13, volumes
# constants ou variables, et T = 50. Temoins : T = 8 et 12 a volumes
# constants, T = 13 a volumes variables, sept references. Controles :
# juger_lignes() ; p exacte d'apres egale a celle de cor.test(method =
# "kendall", exact = TRUE), a 1e-12 pres ; temoins et references identical().
section_714 <- function(AVANT, APRES) {
  B714 <- 999L
  ratios <- function(n, S) {
    inv <- (n * (n - 1) / 2 - S) / 2; L <- integer(n); v <- integer(0)
    for (i in n:1) { L[i] <- min(inv, i - 1); inv <- inv - L[i] }
    for (i in seq_len(n)) v <- append(v, i, after = length(v) - L[i])
    0.6 + 0.4 * v / n
  }
  ex_aequo <- function(r) { r[2L] <- r[1L]; r }
  cst <- function(r) rep(100, length(r))
  XV <- 100 * c(1, 1.3, 0.9, 1.6, 1.2, 2.1, 1.5, 2.4, 1.9, 2.8, 2.2, 3.1, 2.6)
  jeu <- function(r, x = cst(r), B = B_MESURE) function(m) appel_ln(m, x, x * r, B = B)
  LIGNE <- "Tendance monotone du ratio S/P"
  EXACTE <- "loi exacte de S (distribution mahonienne)"; LOI <- "loi de S (distribution mahonienne)"
  MC <- "Monte-Carlo (bootstrap parametrique)"; N <- NA_real_
  LECTURE <- paste("Un ECHEC ou une ALERTE signale une derive monotone du ratio S/P dans le temps, contraire a la",
                   "constance de beta. A lire avec \"Tendance par signes du ratio S/P\" et \"Correlation ratio S/P vs",
                   "temps\", qui visent la meme alternative.")
  SENSIBLE <- "Verdict sensible a l'alea de simulation (p a moins de 2 erreurs de Monte-Carlo du seuil)."
  exacte <- function(n, S, p_ex, p_mc, verdict) list(calc = jeu(ratios(n, S), B = B714), libres = "p_min_mc", conj = list(),
    lignes = list(MK = list(estim = c(S, S), p_exacte = c(N, p_ex), p_mc = c(p_mc, p_mc), p_retenue = c(p_mc, p_ex),
                            nature_p = c(MC, "exacte"), loi = c(EXACTE, EXACTE), type = c("test", "test"), verdict = verdict,
                            inoperant = c(FALSE, FALSE), detail = c(paste(LECTURE, SENSIBLE), paste(
                              "volumes constants : pi_t est constant quel que soit delta, ce qui rend les residus echangeables",
                              "et la loi exacte applicable.", LECTURE)))))
  # p exactes : arithmetique entiere exacte (tests/unitaires/test_lois_exactes.R).
  CHANGES <- list(
    "T = 13" = exacte(13, -34, 0.04218179261582039, 0.052, c("ALERTE", "ECHEC")),
    "T = 15" = exacte(15, -37, 0.07433498084899375, 0.104, c("OK", "ALERTE")),
    "T = 17" = exacte(17, 40, 0.10886459480774507, 0.098, c("ALERTE", "OK")),
    "T = 20" = exacte(20, 54, 0.08550171523715203, 0.116, c("OK", "ALERTE")),
    "T = 49" = exacte(49, 230, 0.04800512194141143, 0.048, c("ECHEC", "ECHEC")))
  texte <- function(calc, loi, p_mc, detail = NULL) list(calc = calc, conj = list(), lignes = list(MK = c(
    list(loi = loi, p_exacte = c(N, N), p_mc = c(p_mc, p_mc), p_retenue = c(p_mc, p_mc), verdict = c("OK", "OK")),
    if (!is.null(detail)) list(detail = detail))))
  TEXTES <- list(
    "T = 8, volumes constants, ex \u00e6quo" = texte(jeu(ex_aequo(ratios(8, 10))),
      c(EXACTE, paste0(LOI, ", exacte sans ex aequo seulement")), 1),
    "T = 13, volumes constants, ex \u00e6quo" = texte(jeu(ex_aequo(ratios(13, 20))),
      c(EXACTE, paste0(LOI, ", exacte sans ex aequo seulement")), 0.18),
    "T = 13, volumes variables, ex \u00e6quo" = texte(jeu(ex_aequo(ratios(13, 20)), XV),
      paste0(LOI, c(", exacte a pi_t constant seulement (regle R7)",
                    ", exacte a pi_t constant et sans ex aequo seulement (regle R7)")), 0.24),
    "T = 50, volumes constants" = texte(jeu(ratios(50, 229)),
      c(EXACTE, paste0(LOI, ", calculee jusqu'a T = 49 seulement")), 0.14,
      c(paste(LECTURE, SENSIBLE),
        paste("T > 49 : la loi exacte de S n'est calculee par l'outil que jusqu'a T = 49, aucune p exacte n'est donc",
              "attribuee.", LECTURE, SENSIBLE))))
  TEMOINS <- list(
    "T = 8, volumes constants" = list(calc = jeu(ratios(8, 18))),
    "T = 12, volumes constants" = list(calc = jeu(ratios(12, 30))),
    "T = 13, volumes variables" = list(calc = jeu(ratios(13, 20), XV)))
  REFS <- names(OT$CAS)
  mk <- function(r) { i <- rang_cle(r, "MK"); if (length(i) == 1L) r$tests[[i]] }
  p_temoin <- function(r) {
    v <- r$donnees$yt / r$donnees$xt
    stats::cor.test(seq_along(v), v, method = "kendall", exact = TRUE)$p.value
  }
  juger_exacte <- function(a, b, k) {
    e <- juger_lignes(a, b, k)
    c(e, if (rendu(a) && rendu(b)) motifs(
      "p exacte differente de cor.test()" = !isTRUE(abs(mk(b)$p_exacte - p_temoin(b)) < 1e-12)))
  }

  taches <- c(lapply(c(CHANGES, TEXTES, TEMOINS), `[[`, "calc"),
              lapply(stats::setNames(REFS, REFS), function(n) function(m) appel_cas(m, n)))
  plan <- c(stats::setNames(taches, paste("avant", names(taches))), stats::setNames(taches, paste("apres", names(taches))))
  noms <- stats::setNames(names(plan), names(plan))
  r <- executer_tout(noms, function(n) plan[[n]](if (startsWith(n, "avant ")) AVANT else APRES))
  A <- function(n) r[[paste("avant", n)]]; P <- function(n) r[[paste("apres", n)]]
  releve <- function(noms, juge) unlist(lapply(noms, function(n) relever(n, juge(n))))
  juger_ident <- function(n) juger_inchange(A(n), P(n))
  blocs <- list(
    "p exacte attribu\u00e9e" = list(n = length(CHANGES), attendu = 5L,
      echecs = releve(names(CHANGES), function(n) juger_exacte(A(n), P(n), CHANGES[[n]]))),
    "textes seuls" = list(n = length(TEXTES), attendu = 4L,
      echecs = releve(names(TEXTES), function(n) juger_lignes(A(n), P(n), TEXTES[[n]]))),
    "t\u00e9moins, objets identiques au bit" = list(n = length(TEMOINS), attendu = 3L, echecs = releve(names(TEMOINS), juger_ident)),
    "r\u00e9f\u00e9rences, objets identiques au bit" = list(n = length(REFS), attendu = 7L, echecs = releve(REFS, juger_ident)))

  # Cas negatifs : resultats reels alteres d'une seule chose.
  n0 <- names(CHANGES)[1L]; k0 <- CHANGES[[n0]]; a0 <- A(n0); b0 <- P(n0); i0 <- rang_cle(b0, "MK")
  n1 <- names(TEXTES)[1L]
  ch <- function(a = a0, b = b0, k = k0) juger_exacte(a, b, k)
  LISTE <- "changement hors de la liste fermee"
  AV <- "valeur d'avant inattendue"; AP <- "valeur d'apres inattendue"; TEM <- "p exacte differente de cor.test()"
  ligne <- function(champ) list("tests", i0, champ)
  ig <- rev(which(vapply(b0$tests, function(l) identical(l$fonction, "engine_p_famille"), NA)))[1L]
  sans_conj <- function(o) modifier(o, "tests", Filter(function(l) !identical(l$fonction, "engine_p_famille"), o$tests))
  autre <- which(vapply(b0$tests, function(l) identical(l$verdict, "INFO"), NA))[1L]
  court <- function(o) o[c("ok", "parametre_final")]
  negatifs <- list(
    "r\u00e9sultat d'avant pris pour celui d'apr\u00e8s" = neg(c(AP, TEM), ch(b = a0)),
    "r\u00e9sultat d'apr\u00e8s pris pour celui d'avant" = neg(AV, ch(a = b0)),
    "p exacte d\u00e9cal\u00e9e de 1e-6" = neg(c(AP, TEM), ch(b = modifier(b0, ligne("p_exacte"), b0$tests[[i0]]$p_exacte + 1e-6))),
    "s\u00e9rie d'un autre S" = neg(c(LISTE, TEM), ch(b = modifier(b0, list("donnees", "yt"), 100 * ratios(13, -36)))),
    "verdict d'avant gard\u00e9" = neg(AP, ch(b = modifier(b0, ligne("verdict"), "ALERTE"))),
    "loi dite exacte avec ex \u00e6quo" = neg(AP, juger_lignes(A(n1), A(n1), TEXTES[[n1]])),
    "\u03c3_USP d\u00e9cal\u00e9 de deux \u00e9carts machine" =
      neg(c("parametre final different", LISTE),
          ch(b = modifier(b0, list("parametre_final", "sigma_usp"),
                          b0$parametre_final$sigma_usp * (1 + 2 * .Machine$double.eps)))),
    "p globale d\u00e9cal\u00e9e d'un pas" =
      neg(c("p de famille ou p globale inattendue", LISTE),
          ch(b = modifier(b0, list("tests", ig, "p_mc"), b0$tests[[ig]]$p_mc + 0.001))),
    "verdict d'une autre ligne chang\u00e9" = neg(LISTE, ch(b = modifier(b0, list("tests", autre, "verdict"), "ALERTE"))),
    "une simulation chang\u00e9e" =
      neg(c("simulations differentes", LISTE),
          ch(b = modifier(b0, list("bootstrap", "stats_boot", 1L), b0$bootstrap$stats_boot[[1L]] + 1e-6))),
    "ligne attendue absente du calcul" = neg("ligne attendue absente", {
      k <- k0; names(k$lignes) <- "CorrDev"; ch(k = k) }),
    "lignes de lecture conjointe retir\u00e9es" =
      neg("p de famille ou p globale absente", ch(a = sans_conj(a0), b = sans_conj(b0))),
    "deux r\u00e9sultats NULL" = neg(c("avant sans sigma_USP", "apres sans sigma_USP"), ch(NULL, NULL)),
    "objets r\u00e9duits \u00e0 leur param\u00e8tre final" =
      neg("resultat presque vide", juger_inchange(court(A("reserve2")), court(P("reserve2")))),
    "t\u00e9moin remplac\u00e9 par un cas \u00e0 p exacte" = neg("objets differents", juger_inchange(a0, b0)))
  temoins <- list(ch(), juger_lignes(A(n1), P(n1), TEXTES[[n1]]), juger_ident("reserve2"))

  # Mise en forme.
  lignes_p <- vapply(names(CHANGES), function(n) {
    la <- mk(A(n)); lb <- mk(P(n))
    ligne_md(n, cel(lb$estim), fig(la$p_exacte, lb$p_exacte, function(x) cel(x, 4)), cel(p_temoin(P(n)), 4), fig(la$p_mc, lb$p_mc),
             fig(la$p_retenue, lb$p_retenue, function(x) cel(x, 4)), fleche(la$nature_p, lb$nature_p), fleche(la$verdict, lb$verdict))
  }, "")
  lignes_loi <- vapply(names(TEXTES), function(n) {
    la <- mk(A(n)); lb <- mk(P(n))
    ligne_md(n, la$loi, lb$loi, fig(la$p_retenue, lb$p_retenue), fleche(la$verdict, lb$verdict))
  }, "")
  commentaire <- function(n) c(sprintf("**%s**", n), "", paste("- avant :", mk(A(n))$detail), paste("- apr\u00e8s :", mk(P(n))$detail), "")
  lignes <- c(
    "## Ce qui change",
    "",
    "La loi exacte du S de Mann-Kendall \u00e9tait calcul\u00e9e jusqu'\u00e0 12 ann\u00e9es ; elle l'est jusqu'\u00e0 49. \u00c0 \u03c0\u0302 constant et sans ex \u00e6quo, la p exacte est donc retenue de 13 \u00e0 49 ann\u00e9es, \u00e0 la place de la p Monte-Carlo, qui l'estimait avec l'erreur de B simulations. Un verdict peut changer dans les deux sens.",
    "",
    "Le champ `loi` ne dit plus \u00ab loi exacte \u00bb quand la p exacte manque : ex \u00e6quo, ou plus de 49 ann\u00e9es.",
    "",
    "\u03c3_USP, p de famille et p globale sont inchang\u00e9s sur tous les cas ; les trois t\u00e9moins et les sept r\u00e9f\u00e9rences sont identiques au bit.",
    "",
    sprintf("## 1. P exacte attribu\u00e9e : ligne \u00ab %s \u00bb, volumes constants (B = %d)", LIGNE, B714),
    "",
    entete("Cas", "S", "p exacte", "p de `cor.test()`, exacte", "p Monte-Carlo", "p retenue", "Nature de la p retenue", "Verdict"),
    lignes_p,
    "",
    "- **T = 13, 15 et 20** : la p exacte est sous le seuil (0,05 ou 0,10), la p Monte-Carlo juste au-dessus ; le verdict devient plus s\u00e9v\u00e8re.",
    "- **T = 17** : la p exacte est au-dessus de 0,10, la p Monte-Carlo juste au-dessous ; ALERTE devient OK.",
    "- **T = 49** : les deux p donnent le m\u00eame verdict.",
    "",
    "Ces s\u00e9ries sont choisies pr\u00e8s d'un seuil.",
    "",
    sprintf("## 2. Textes seuls (B = %d)", B_MESURE),
    "",
    entete("Cas", "`loi` avant", "`loi` apr\u00e8s", "p Monte-Carlo retenue", "Verdict"),
    lignes_loi,
    "",
    "Avec ex \u00e6quo, le commentaire, inchang\u00e9, donne d\u00e9j\u00e0 la raison (\u00ab ex aequo dans r : loi conditionnelle non tabulee, p_min et p exacte non attribuees \u00bb). Au-del\u00e0 de 49 ann\u00e9es, il la donne maintenant en t\u00eate (paragraphe 5).",
    "",
    "## 3. \u03c3_USP et \u00e9tendue du changement",
    "",
    table_sigma(c(names(CHANGES), names(TEXTES), names(TEMOINS), REFS), A, P, nom_reference),
    "",
    "## 4. P de famille et p globale",
    "",
    "Elles n'utilisent que des p Monte-Carlo, inchang\u00e9es.",
    "",
    table_conj(names(CHANGES), A, P, nom_reference),
    "",
    "## 5. Commentaires chang\u00e9s",
    "",
    "Le premier vaut pour les cinq cas du paragraphe 1 : la p retenue n'est plus simul\u00e9e, la phrase sur l'al\u00e9a de simulation dispara\u00eet.",
    "",
    commentaire(n0), commentaire("T = 50, volumes constants"))
  list(lignes = lignes, blocs = blocs, temoins = temoins, negatifs = negatifs,
       parametres = sprintf("primes, segment II-1, donn\u00e9es brutes ; B = %d (paragraphe 1) ou %d (paragraphe 2 et t\u00e9moins) ; r\u00e9f\u00e9rences : appels de `CAS`, B = 999 ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
                            B714, B_MESURE, GRAINE, OT$DATE_REFERENCE_TESTS),
       jugements = list(motifs_rendus, juger_inchange, juger_lignes, juger_exacte))
}

# --- Sections ----------------------------------------------------------------------
SECTIONS <- list(
  "715" = list(titre = "rapport de vraisemblance nul \u00e0 volumes constants (issue #715 ; mineur 3 m-4 de #736)",
               avant = "2218ceeeae0fa5eb993011023396d4781ccfeaa2", md5 = "e276d6edad3021fb1e2069d0255aadbb",
               executer = section_715),
  "712" = list(titre = "\u00e9galit\u00e9s compt\u00e9es \u00e0 1e-12 pr\u00e8s dans la p Monte-Carlo (issue #712)",
               avant = "a7acd52541a750dd1db9a51f0ab23c0601d7f9c8", md5 = "ab20fe85d9982fb5796e28f347091631",
               executer = section_712),
  "713" = list(titre = "test des suites, pas de p Monte-Carlo avec des ex \u00e6quo \u00e0 la m\u00e9diane (issue #713)",
               avant = "745438658d2e132548def76e2249e33359a28d46", md5 = "02e2ce09e28691a7ab8b0787c1ce5695", executer = section_713),
  "714" = list(titre = "Mann-Kendall, loi exacte jusqu'\u00e0 49 ann\u00e9es (issue #714)",
               avant = "68a0e9efc006256904687a5af045ede9b639fa0b", md5 = "15794301c584db13f8d3a7d2b81ef8df", executer = section_714))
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
  # parametres : element facultatif du rendu d'executer(), a defaut ceux de #715.
  ligne_md("Param\u00e8tres", if (!is.null(RES$parametres)) RES$parametres else
    sprintf("primes, segment II-1, donn\u00e9es brutes, B = %d (r\u00e9f\u00e9rences : appels de `CAS`, B = 999) ; graine %d ; alpha = 0,10 ; date de r\u00e9f\u00e9rence %s",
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

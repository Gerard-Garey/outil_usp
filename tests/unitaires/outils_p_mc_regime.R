###############################################################################
#  tests/unitaires/outils_p_mc_regime.R  --  AIDES COMMUNES DE
#  test_p_mc_regime.R ET test_p_mc_regime_partie_2.R (issue #561)
#
#  Fichier d'aides, pas un test : le lanceur ne retient que les fichiers
#  test_*.R. Charge par source(..., local = TRUE) au debut de chacun des deux
#  fichiers, apres debut_fichier() et la definition de .racine : jeux (J1, J2,
#  J3), oracle de #229, fonctions de comparaison et de controle des invariants,
#  enveloppes de comptage de usp_bootstrap(). Texte repris de
#  test_p_mc_regime.R d'avant la coupe (commit parent), hors .racine, defini par
#  chaque fichier ; depuis #48, l'oracle est restreint au catalogue moins
#  STATS_APRES_229, avec la garde de chargement et le controle des noms
#  d'egal_oracle() ci-dessous.
###############################################################################

M <- .Machine$integer.max
D <- DECALAGE_GRAINE_FLUX_REGIME
# Statistiques du catalogue comparees a l'oracle de #229 : celles que le TSV
# verse porte, c'est-a-dire le catalogue moins les entrees ajoutees apres
# #229 (STATS_APRES_229, liste fermee : Bartels, #48), le TSV n'etant pas
# modifie. Controle a la lecture du TSV plus bas (garde de chargement) :
# NOMS non vide, chaque statistique de NOMS y a ses colonnes, aucune de
# STATS_APRES_229 ne les a.
STATS_APRES_229 <- "Bartels"
NOMS <- setdiff(names(USP_CATALOGUE_MC), STATS_APRES_229)
NATURE_V1 <- "Monte-Carlo (bootstrap parametrique)"
NATURE_V3B <- "Monte-Carlo (bootstrap parametrique, conditionnel au regime interieur de delta estime)"

# --- Jeux --------------------------------------------------------------------
ln <- utils::read.csv(file.path(.racine, "tests", "donnees", "donnees_ln.csv"))
ln_int <- utils::read.csv(file.path(.racine, "tests", "donnees", "donnees_ln_interieur.csv"))
x1 <- ln$xt; y1 <- ln$yt                     # J1 (delta estime au bord 1)
x2 <- ln_int$xt; y2 <- ln_int$yt             # J2 (delta estime interieur)
X3 <- c(10, 10.5, 95, 92, 11, 11.5, 98, 90)  # J3 (volumes de #229)
f1 <- usp_ajuster(x1, y1)
f2 <- usp_ajuster(x2, y2)

# Replications de #229 (voir l'en-tete).
YB <- list(
  J1_1455 = list(x = x1, b = 1455, y = c(80.061271676886193, 62.506419725192131, 75.947508440386684,
    73.078214305038301, 81.70127631154007, 88.287475207907406, 89.71478845147162, 107.19756511252216)),
  J2_4 = list(x = x2, b = 4, y = c(44.9952816617376, 68.671824247331728, 88.434948551293857,
    129.02904874526519, 217.52838760815064, 111.50971443959662, 63.765564834860868, 36.45958959698352)),
  J2_6 = list(x = x2, b = 6, y = c(37.007405538728321, 46.640215036944987, 87.817339087519045,
    123.64394930630607, 215.61735430446251, 101.69214043039975, 62.388574576083919, 39.106043696171419)),
  J3_1 = list(x = X3, b = 1, y = c(6.6898385700639604, 6.1195114028360624, 59.04195616451873,
    77.549344341516218, 6.8878468875173695, 8.0294716707321783, 56.679976751298213, 55.161793338530977)),
  J3_3 = list(x = X3, b = 3, y = c(8.2013717927157597, 9.4758151928087724, 63.375443265627297,
    56.511679325477516, 5.8558446197601635, 6.7317908127359969, 77.283439894193251, 64.90282965077138)))

# --- Oracle : valeurs brutes de #229 -----------------------------------------
TSV <- utils::read.delim(file.path(.racine, "docs", "tableaux",
                                   "20261010-issue229-p-conditionnelle-regime-brut.tsv"),
                         colClasses = "character", check.names = FALSE)
# Statistiques que porte le TSV (colonnes p_V1:<s>), lues de ses en-tetes et
# non deduites du catalogue : reference independante de NOMS pour la garde
# ci-dessous et pour egal_oracle(). Le TSV porte aussi des statistiques
# retirees du catalogue depuis #229 (LB1, BP2, LB1r).
STATS_TSV <- sub("^p_V1:", "", grep("^p_V1:", names(TSV), value = TRUE))
# Garde de chargement (cas negatifs executes par test_p_mc_regime.R, qui
# recharge ce fichier sous un catalogue ou un TSV alteres) : NOMS et le TSV
# non vides (comparaison vide), STATS_APRES_229 dans le catalogue, colonnes
# p_, B_ et m_ (V1, V3b) de chaque statistique de NOMS presentes, aucune de
# STATS_APRES_229. cols() rend character(0) pour un argument vide
# (recycle0 = TRUE) : sans cela, paste0() recyclerait character(0) en "" et
# un NOMS vide ferait aussi echouer le test des colonnes ("p_V1:" absente),
# de sorte que !length(NOMS) ne serait isole par aucun cas negatif.
local({
  cols <- function(s) paste0(rep(c("p_", "B_", "m_"), each = 2L), c("V1", "V3b"), ":", s,
                             recycle0 = TRUE)
  if (!length(NOMS) || !nrow(TSV) || !all(STATS_APRES_229 %in% names(USP_CATALOGUE_MC)) ||
      !all(cols(NOMS) %in% names(TSV)) || any(cols(STATS_APRES_229) %in% names(TSV)))
    stop("TSV de #229 : colonnes incoherentes avec NOMS et STATS_APRES_229")
})
ligne_tsv <- function(jeu, b) {
  r <- TSV[TSV$jeu == jeu & TSV$b == as.character(b), , drop = FALSE]
  if (nrow(r) != 1L) stop("TSV de #229 : ligne ", jeu, " b = ", b, " introuvable ou multiple")
  r
}
oracle <- function(jeu, b, v) {
  r <- ligne_tsv(jeu, b)
  m <- unname(unlist(r[paste0("m_", v, ":", NOMS)]))
  list(p = stats::setNames(as.numeric(unlist(r[paste0("p_", v, ":", NOMS)])), NOMS),
       B = stats::setNames(as.numeric(unlist(r[paste0("B_", v, ":", NOMS)])), NOMS),
       m = stats::setNames(ifelse(m == "-", NA_character_, paste0("code #229 : ", m)), NOMS),
       num = function(col) as.numeric(r[[col]]))
}
cle <- function(k) strsplit(k, "_")[[1]][1]

# Comparaison exacte d'un bootstrap a l'oracle ; rend TRUE ou un message qui
# nomme le controle ou la statistique en cause (premier ecart). Noms
# controles avant les valeurs : p_mc, B_effectif et motif_mc portent le
# catalogue complet, dans son ordre ; les statistiques du catalogue sans
# colonne dans le TSV (STATS_TSV, lu du TSV) sont exactement
# STATS_APRES_229 (une entree ajoutee au catalogue sans etre declaree fait
# echouer) ; NOMS, non vide, est exactement le reste (aucune statistique
# portee par le TSV omise de la comparaison ; !length(NOMS) garde le cas
# d'un catalogue reduit a STATS_APRES_229, ou NOMS et le reste sont vides).
egal_oracle <- function(bt, o) {
  cat_ <- names(USP_CATALOGUE_MC)
  for (ch in c("p_mc", "B_effectif", "motif_mc"))
    if (!identical(names(bt[[ch]]), cat_))
      return(sprintf("names(%s) different de names(USP_CATALOGUE_MC)", ch))
  sans_oracle <- setdiff(cat_, STATS_TSV)
  if (!identical(sans_oracle, STATS_APRES_229))
    return(sprintf("statistiques du catalogue sans colonne dans le TSV de #229 : %s ; STATS_APRES_229 : %s",
                   paste(sans_oracle, collapse = ", "), paste(STATS_APRES_229, collapse = ", ")))
  if (!length(NOMS) || !identical(NOMS, intersect(cat_, STATS_TSV)))
    return("NOMS vide ou different des statistiques du catalogue portees par le TSV de #229")
  for (s in NOMS) {
    if (!identical(unname(bt$p_mc[[s]]), unname(o$p[[s]])))
      return(sprintf("p_mc[%s] : obtenu %.17g, oracle %.17g", s, bt$p_mc[[s]], o$p[[s]]))
    if (!identical(unname(bt$B_effectif[[s]]), unname(o$B[[s]])))
      return(sprintf("B_effectif[%s] : obtenu %.17g, oracle %.17g", s, bt$B_effectif[[s]], o$B[[s]]))
    if (!identical(unname(bt$motif_mc[[s]]), unname(o$m[[s]])))
      return(sprintf("motif_mc[%s] : obtenu %s, oracle %s", s, bt$motif_mc[[s]], o$m[[s]]))
  }
  TRUE
}

# err_mc et granularite_stat recalcules par leur formule (engine_p_mc()).
k_queue <- ifelse(vapply(USP_CATALOGUE_MC, `[[`, "", "queue") == "deux", 2, 1)
formules_ok <- function(bt) {
  p <- bt$p_mc; Be <- bt$B_effectif
  e <- sqrt(p * (k_queue - p) / pmax(Be, 1))
  g <- ifelse(Be > 0, k_queue / (Be + 1), NA_real_)
  identical(unname(bt$err_mc), unname(e)) && identical(unname(bt$granularite_stat), unname(g))
}

# Invariants I1 a I7 sous V3b (specification, par. 3.2), et I8 (#386,
# forme d'architect, par. 1.1) : z_boot_regime NULL (nom present) si et
# seulement si la variante est V1 ; sous V3b, matrice de retenus lignes,
# autant que stats_boot, et de length(x) colonnes. isTRUE() : un champ
# manquant ou NA (retenus NA) rend FALSE, jamais NA ni erreur.
interieur <- function(d, x) is.finite(d) && !usp_regime(d, x)$delta_au_bord
i8_ok <- function(bt, x) {
  z <- bt$z_boot_regime; r <- bt$p_mc_regime
  if (!("z_boot_regime" %in% names(bt))) return(FALSE)
  if (identical(r$variante, "V1")) return(is.null(z))
  isTRUE(identical(r$variante, "V3b") && is.matrix(z) && is.double(z) &&
           nrow(z) == r$retenus && nrow(z) == nrow(bt$stats_boot) && ncol(z) == length(x))
}
invariants_ok <- function(bt, x) {
  r <- bt$p_mc_regime; B <- bt$B
  i6 <- sum(vapply(bt$delta_boot, interieur, logical(1), x = x))
  c(I1 = r$tirages - B == sum(r$rejets_flux) + r$retenus - r$retenus_v1,
    I2 = r$retenus <= r$B_cible && r$tirages <= r$B_max,
    I3 = (r$arret == "cible") == (r$retenus == r$B_cible),
    I4 = r$arret != "B_max" || r$tirages == r$B_max,
    I5 = all(bt$B_effectif <= r$retenus),
    I6 = r$retenus_v1 == i6,
    I7 = r$retenus_v1 != r$B_cible || r$tirages == B,
    I8 = i8_ok(bt, x))
}
verifier_invariants <- function(nom, bt, x) {
  inv <- invariants_ok(bt, x)
  verifier(paste(nom, ": invariants I1 a I8"),
           if (all(inv)) TRUE else paste("invariants faux :", paste(names(inv)[!inv], collapse = ", ")))
}

# Contrat de p_mc_regime (onze elements, ordre, types) ; sous V1,
# z_boot_regime NULL, nom present (#386, invariant I8).
NOMS_REGIME <- c("regime_obs", "variante", "motif_v1", "graine_flux", "B_cible", "B_max",
                 "tirages", "retenus_v1", "retenus", "rejets_flux", "arret")
contrat_v1 <- function(bt, regime_obs, motif_v1, seed, B) {
  "z_boot_regime" %in% names(bt) && is.null(bt$z_boot_regime) &&
  identical(bt$p_mc_regime, list(
    regime_obs = regime_obs, variante = "V1", motif_v1 = motif_v1,
    graine_flux = usp_graine_flux_regime(seed), B_cible = NA_real_, B_max = NA_real_,
    tirages = as.numeric(B), retenus_v1 = NA_real_, retenus = NA_real_,
    rejets_flux = c(reajustement = NA_real_, hors_regime = NA_real_, statistiques = NA_real_),
    arret = NA_character_))
}

# Copie locale de usp_bootstrap() dont l'environnement masque des fonctions
# du moteur (enveloppes de comptage) ; le moteur n'est pas modifie.
env_moteur <- environment(usp_bootstrap)
orig <- function(nom) get(nom, envir = env_moteur)
boot_enveloppe <- function(fns) {
  env <- new.env(parent = env_moteur)
  for (nm in names(fns)) assign(nm, fns[[nm]], envir = env)
  f <- usp_bootstrap; environment(f) <- env
  f
}
# Compteur d'appels de usp_ajuster_rapide().
compteur_rapide <- function() {
  e <- new.env(); e$n <- 0L
  e$fn <- function(...) { e$n <- e$n + 1L; orig("usp_ajuster_rapide")(...) }
  e
}

###############################################################################
#  tests/outils_mesure_enveloppes.R  --  FONCTIONS PURES PARTAGEES DES
#  SCRIPTS DE MESURE DES ENVELOPPES GRAPHIQUES (issue #667 ; regle CV-20)
#
#  Fichier d'aides, pas un test ni un script de mesure : il n'est lance ni
#  par la CI, ni par tests/test_unitaires.R (nom sans prefixe test_, hors de
#  tests/unitaires/), ni par test_reproductibilite.R. Charge par source() par
#  tests/niveau_bandes_regime_t8.R et tests/mesure_enveloppe_qq_t8.R, et par
#  tests/unitaires/test_niveau_bandes_regime.R. R base + stats ; aucun
#  tirage, aucune lecture ni ecriture de fichier.
#
#  env_courbes_spread() emploie par defaut les constantes SPREAD_LOWESS_F et
#  SPREAD_LOWESS_ITER du moteur, evaluees a l'appel : le moteur doit alors
#  etre charge dans l'environnement ou ce fichier est evalue (ou un parent).
#  Les autres fonctions ne lisent pas le moteur.
###############################################################################

OUTILS_MESURE_ENVELOPPES <- "tests/outils_mesure_enveloppes.R"

# Lignes entierement finies d'une matrice de residus z*.
env_lignes_finies <- function(Z) Z[apply(is.finite(Z), 1L, all), , drop = FALSE]

# Courbes comparees aux bandes, une ligne par replication aux residus finis :
# statistiques d'ordre (QQ-plot) ; courbe lissee de racine(|z*|) aux
# parametres du moteur, points dans l'ordre croissant de x
# (dispersion-niveau). x n'est pas lu pour le QQ-plot (meme signature).
env_courbes_qq <- function(Z, x = NULL) t(apply(env_lignes_finies(Z), 1L, sort))
env_courbes_spread <- function(Z, x, f = SPREAD_LOWESS_F, iter = SPREAD_LOWESS_ITER)
  t(apply(env_lignes_finies(Z), 1L, function(z) stats::lowess(x, sqrt(abs(z)), f = f, iter = iter)$y))

# Sortie d'une courbe nouvelle (ligne de L) : au moins une valeur STRICTEMENT
# hors de la bande [bas, haut].
env_sorties <- function(L, bas, haut) {
  n <- nrow(L)
  rowSums(L < rep(bas, each = n) | L > rep(haut, each = n)) > 0
}

# Compte de l'eq. (4.17) : nombre de lignes de L, courbes qui ont construit la
# bande, ayant au moins une valeur <= bas ou >= haut (inegalites larges, regle
# de engine_rang_simultane_dh()).
env_compte_417 <- function(L, bas, haut) {
  n <- nrow(L)
  sum(rowSums(L <= rep(bas, each = n) | L >= rep(haut, each = n)) > 0)
}

# Taux hors echantillon de la bande simultanee d'une regle de rang r = list(k,
# sim_bas, sim_haut) sur les courbes S_ind ; NA si la bande n'est pas formee.
env_taux_hors_echantillon <- function(S_ind, r) {
  if (is.na(r$k)) return(NA_real_)
  mean(env_sorties(S_ind, r$sim_bas, r$sim_haut))
}

# Taux moyen d'une matrice courbes x graines (booleens, ou difference de deux
# indicatrices), erreur Monte-Carlo composee et intervalle a 95 % (Student a
# G - 1 degres de liberte, par cellule). Erreur : racine(s_g^2 / G + s_c^2 /
# N), s_g^2 variance des taux entre graines, s_c^2 variance entre courbes de
# la frequence de sortie ; elle compose les deux aleas et majore legerement
# l'erreur (terme residuel compte deux fois). Elle depend de G, de N et de B,
# non de T.
env_estimer <- function(H) {
  stopifnot(is.matrix(H), nrow(H) > 1L, ncol(H) > 1L, !anyNA(H))
  pg <- colMeans(H)
  G <- ncol(H)
  m <- mean(H)
  se <- sqrt(stats::var(pg) / G + stats::var(rowMeans(H)) / nrow(H))
  q <- stats::qt(0.975, G - 1L)
  c(taux = m, err = se, bas = m - q * se, haut = m + q * se, min = min(pg), max = max(pg))
}

# Critere de lecture de #667 (en-tete de tests/niveau_bandes_regime_t8.R) :
# marge de K1 et classes de K1 et de K2, sur une sortie e de env_estimer().
ENV_MARGE_NIVEAU <- c(0.08, 0.12)
env_classer_niveau <- function(e, marge = ENV_MARGE_NIVEAU) {
  if (e[["bas"]] >= marge[1L] && e[["haut"]] <= marge[2L]) return("au niveau")
  if (e[["haut"]] < marge[1L] || e[["bas"]] > marge[2L]) return("hors niveau")
  "non tranche"
}
env_classer_ecart <- function(e) {
  if (e[["haut"]] < 0) return("sort moins souvent")
  if (e[["bas"]] > 0) return("sort plus souvent")
  "ecart non etabli"
}

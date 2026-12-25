###############################################################################
#  tests/outils_mesure_regime.R  --  AIDES COMMUNES DES DEUX SCRIPTS DE
#  MESURE PAR REGIME DE DELTA CHAPEAU DE #229 (issue #662 ; regle CV-20)
#
#  Fichier d'aides, pas un test ni un script de mesure : il n'est lance ni
#  par la CI, ni par tests/test_unitaires.R (nom sans prefixe test_, hors de
#  tests/unitaires/), ni par test_reproductibilite.R. Charge par source() par
#  tests/grille_regime_t8.R et tests/p_conditionnelle_regime_t8.R, APRES
#  tests/outils_tests.R, avant toute lecture du catalogue ; son md5 est cite
#  par les releves des deux scripts (empreintes_code()). R base seul ; aucun
#  tirage, aucune ecriture de fichier.
#
#  Ces deux scripts relisent les valeurs brutes de #221, anterieures a des
#  entrees ajoutees depuis a USP_CATALOGUE_MC. Les statistiques de ces
#  entrees sont nommees ici, en liste fermee : elles sont hors de la mesure.
#  Toute autre statistique du catalogue sans valeurs brutes arrete les deux
#  scripts, de meme qu'une liste devenue perimee.
###############################################################################

STATS_APRES_221 <- "Bartels"   # liste fermee ; non couverte par ces mesures
LIB_STATS_APRES_221 <- "Statistiques du catalogue non couvertes par cette mesure (liste ferm\u00e9e)"

# catalogue : noms du catalogue courant ; brut : statistiques des colonnes
# p_mc: des valeurs brutes de #221 ; apres : liste fermee ; quoi : prefixe du
# message.
controler_liste_fermee <- function(catalogue, brut, apres, quoi = "") {
  if (!length(catalogue) || !length(brut) || !length(setdiff(catalogue, apres)))
    stop(quoi, "liste fermee : comparaison vide")
  if (length(x <- setdiff(apres, catalogue)))
    stop(quoi, "liste fermee STATS_APRES_221 perimee, absente du catalogue : ", paste(x, collapse = ", "))
  if (length(x <- intersect(apres, brut)))
    stop(quoi, "liste fermee STATS_APRES_221 perimee, presente dans les valeurs brutes de #221 : ", paste(x, collapse = ", "))
  if (length(x <- setdiff(catalogue, c(brut, apres))))
    stop(quoi, "statistique(s) du catalogue sans colonne p_mc: dans les valeurs brutes de #221 et hors de la liste fermee STATS_APRES_221 (",
         paste(apres, collapse = ", "), ") : ", paste(x, collapse = ", "))
  invisible(TRUE)
}

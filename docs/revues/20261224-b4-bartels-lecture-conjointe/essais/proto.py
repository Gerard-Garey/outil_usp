p='tests/p_conditionnelle_regime_t8.R'; s=open(p,encoding='utf-8').read()
def rep(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:90]); s=s.replace(a,b)
rep('''  lignes == LIGNE_STUDENT_423
#''','''  lignes == LIGNE_STUDENT_423 | lignes %in% unname(STAT_LIGNE[STATS_APRES_221])
#''')
rep('''STATS <- names(USP_CATALOGUE_MC)
''','''STATS_APRES_221 <- "Bartels"
STATS <- setdiff(names(USP_CATALOGUE_MC), STATS_APRES_221)
completer_nc <- function(mc) { for (s in STATS_APRES_221) { mc$p_mc[s] <- NA_real_; mc$err_mc[s] <- NA_real_; mc$B_effectif[s] <- 0; mc$granularite[s] <- NA_real_; mc$motif_mc[s] <- MOTIF_MC_AUCUNE_REPLIC }; mc }
''')
i=s.index('arret_brut221 <- function(M, fb, quoi) {'); j=s.index('# Tableau de la grille : empreinte (g5)')
s=s[:i]+'''arret_brut221 <- function(M, fb, quoi) {
  brut <- sub("^p_mc:", "", grep("^p_mc:", colnames(M), value = TRUE))
  inconnues <- setdiff(names(USP_CATALOGUE_MC), c(brut, STATS_APRES_221))
  if (length(inconnues)) stop(quoi, "statistique(s) du catalogue sans colonne p_mc: dans les valeurs brutes de #221 et hors de la liste fermee STATS_APRES_221 (",
                              paste(STATS_APRES_221, collapse = ", "), ") : ", paste(inconnues, collapse = ", "), " (", fb, ")")
  if (length(x <- setdiff(STATS_APRES_221, names(USP_CATALOGUE_MC))) || length(x <- intersect(STATS_APRES_221, brut)))
    stop(quoi, "liste fermee STATS_APRES_221 perimee : ", paste(x, collapse = ", "))
  invisible(TRUE)
}
'''+s[j:]
rep('''    boot_variante(stats_obs, mc)
''','''    boot_variante(stats_obs, completer_nc(mc))
''')
rep('''    boot_variante(stats_obs, list(p_mc = stats::setNames(pv, STATS), err_mc''','''    boot_variante(stats_obs, completer_nc(list(p_mc = stats::setNames(pv, STATS), err_mc''')
rep('''                                  motif_mc = stats::setNames(mo, STATS)))
  }''','''                                  motif_mc = stats::setNames(mo, STATS))))
  }''')
rep('NS == 32L','NS == 31L'); rep('length(F_R) == 21L','length(F_R) == 20L'); rep('length(LIGNES_T2) == 45L','length(LIGNES_T2) == 44L')
open(p,'w',encoding='utf-8').write(s)
p='tests/grille_regime_t8.R'; s=open(p,encoding='utf-8').read()
rep('''STATS <- names(USP_CATALOGUE_MC)
''','''STATS_APRES_221 <- "Bartels"
STATS <- setdiff(names(USP_CATALOGUE_MC), STATS_APRES_221)
''')
open(p,'w',encoding='utf-8').write(s)

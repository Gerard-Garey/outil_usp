# Script de mesure archive (avis d'actuary sur #670, 25/12/2026, tete 74674d9), verse tel
# quel sous cet en-tete. Hors CI. Le repertoire S contenait engine_v400.R (R/engine.R de
# l'etiquette v4.0.0) et les prototypes ecrits par prototypes_670.py : l'adapter pour rejouer.
import sys
src=open('/home/user/outil_usp/R/engine.R',encoding='utf8').read()
def rep(s,a,b,n=1):
    c=s.count(a); assert c==n,(c,a[:80]); return s.replace(a,b)
def common(s):
    s=rep(s,'''  applicable_du = "2015-12-02",
  stringsAsFactors = FALSE''','''  applicable_du = "2015-12-02",
  sigma_primes = .027,
  sigma_reserve = .05,
  stringsAsFactors = FALSE''')
    # valeur du parametre
    s=rep(s,'''    sigma_regl <- if (is.null(infos)) NA_real_ else
      if (nettes) decl$facteur_np * sigma_annexe else sigma_annexe''','''    base <- if (is.na(decl$sigma_acte)) sigma_annexe else decl$sigma_acte
    sigma_regl <- if (is.null(infos)) NA_real_ else
      if (nettes) decl$facteur_np * base else base''')
    s=rep(s,'''    sigma_regl <- sigma_annexe
    point''','''    sigma_regl <- if (is.na(decl$sigma_acte)) sigma_annexe else decl$sigma_acte
    point''')
    s=rep(s,'''       activite_perequation = decl$activite_perequation,
       perequation_requise = decl$perequation_requise)
}''','''       activite_perequation = decl$activite_perequation,
       perequation_requise = decl$perequation_requise,
       sigma_acte = decl$sigma_acte)
}''')
    return s
# ---- option A : valeurs supplementaires
a=common(src)
a=rep(a,'''  peq <- lire_declaration(activite_perequation, "activite_perequation",
                          LIBELLE_ACTIVITE_PEREQUATION)''','''  peq <- if (is.character(activite_perequation) && length(activite_perequation) == 1L &&
             is.null(attributes(activite_perequation)) &&
             activite_perequation %in% c("entierement", "en_partie"))
    list(valeur = activite_perequation, erreur = character(0)) else
    lire_declaration(activite_perequation, "activite_perequation", LIBELLE_ACTIVITE_PEREQUATION)
  sigma_acte <- NA_real_''')
a=rep(a,'''    else if (isTRUE(peq$valeur))
      erreurs <- c(erreurs, sprintf(paste(
        "Activite''','''    else if (identical(peq$valeur, "entierement"))
      sigma_acte <- if (identical(methode, "premium")) SYSTEMES_PEREQUATION$sigma_primes[k_peq] else
        SYSTEMES_PEREQUATION$sigma_reserve[k_peq]
    else if (identical(peq$valeur, "en_partie"))
      erreurs <- c(erreurs, paste("Activite soumise en partie seulement :", lieu))
    else if (isTRUE(peq$valeur))
      erreurs <- c(erreurs, sprintf(paste(
        "Activite''')
fin='''       activite_perequation = peq$valeur,
       perequation_requise = perequation_requise)'''
a=rep(a,fin,fin[:-1]+''',
       sigma_acte = sigma_acte)''')
a_naif=a
a=rep(a,'''  peq <- declaree("activite_perequation")
  ps''','''  peq <- if (identical(m$activite_perequation, "entierement") ||
             identical(m$activite_perequation, "en_partie")) m$activite_perequation else
    declaree("activite_perequation")
  ps''')
a=rep(a,'''  lib_peq <- if (is.na(ps$activite_perequation)) "non declaree" else
    if (ps$activite_perequation) ''','''  lib_peq <- if (is.na(ps$activite_perequation)) "non declaree" else
    if (is.character(ps$activite_perequation)) paste("declaree soumise", ps$activite_perequation) else
    if (ps$activite_perequation) ''')
a=rep(a,'''  effet_peq <- if (isTRUE(ps$perequation_requise))''','''  effet_peq <- if (!is.na(ps$sigma_acte)) "ecart type de l'acte" else if (isTRUE(ps$perequation_requise))''')
open('engine_A.R','w',encoding='utf8').write(a)
open('engine_A_naif.R','w',encoding='utf8').write(a_naif)
# ---- option B : second argument etendue_perequation, champ de metadata pose toujours (NA)
b=common(src)
import re
b=b.replace('cdd_qualifiante = NULL, activite_perequation = NULL','cdd_qualifiante = NULL, activite_perequation = NULL,\n etendue_perequation = NULL')
b=b.replace('''                                        activite_perequation = NULL) {
  .engine_point_decimal()''','''                                        activite_perequation = NULL, etendue_perequation = NULL) {
  .engine_point_decimal()''')
b=b.replace('''                       activite_perequation = NULL) {
  .engine_point_decimal()''','''                       activite_perequation = NULL, etendue_perequation = NULL) {
  .engine_point_decimal()''')
b=b.replace('cdd_qualifiante, activite_perequation)$sigma_standard','cdd_qualifiante, activite_perequation, etendue_perequation)$sigma_standard')
b=b.replace('''                                      activite_perequation)
''','''                                      activite_perequation, etendue_perequation)
''')
b=rep(b,'activite_perequation = activite_perequation, declarations = decl','activite_perequation = activite_perequation, etendue_perequation = etendue_perequation, declarations = decl')
b=rep(b,'''                          LIBELLE_ACTIVITE_PEREQUATION)
  erreurs''','''                          LIBELLE_ACTIVITE_PEREQUATION)
  sigma_acte <- NA_real_
  ete <- if (is.null(etendue_perequation)) NA_character_ else etendue_perequation
  erreurs''')
b=rep(b,'''    else if (isTRUE(peq$valeur))
      erreurs''','''    else if (isTRUE(peq$valeur) && identical(ete, "entiere"))
      sigma_acte <- if (identical(methode, "premium")) SYSTEMES_PEREQUATION$sigma_primes[k_peq] else
        SYSTEMES_PEREQUATION$sigma_reserve[k_peq]
    else if (isTRUE(peq$valeur))
      erreurs''')
b=rep(b,fin,fin[:-1]+''',
       sigma_acte = sigma_acte, etendue_perequation = ete)''')
b=rep(b,'''        list(activite_perequation = decl$activite_perequation),''','''        list(activite_perequation = decl$activite_perequation, etendue_perequation = decl$etendue_perequation),''')
b=rep(b,'''                      activite_perequation = declarations$activite_perequation,''','''                      activite_perequation = declarations$activite_perequation,
                      etendue_perequation = declarations$etendue_perequation,''')
b=rep(b,'''date_ref, np, cdd, peq)''','''date_ref, np, cdd, peq,
                               if (is.null(m$etendue_perequation) || is.na(m$etendue_perequation)) NULL else m$etendue_perequation)''')
open('engine_B.R','w',encoding='utf8').write(b)

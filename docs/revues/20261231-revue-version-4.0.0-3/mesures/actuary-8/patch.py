p="/tmp/claude-0/s/250433500012/scratchpad/act3/proto/R/engine.R"; s=open(p,encoding="utf-8").read()
a='''  cite <- function(k) ifelse(grepl("^[ \\t\\r\\n]*\\\\z", v[k], perl = TRUE), "valeur vide", .xlsx_citer(v[k]))
  k <- which(nombre & av & !grepl(XML_MOTIF_NOMBRE, v, perl = TRUE))
'''
assert s.count(a)==1
n='''  resultat <- is | (av & !(nombre & grepl("^[ \\t\\r\\n]*\\\\z", v, perl = TRUE))) | (t == "str" & grepl("<v[ \\t\\r\\n/>]", cc$cellules))
  k <- which(grepl("<f[ \\t\\r\\n/>]", cc$cellules) & !resultat)
  if (length(k))
    .refus_lecture(sprintf("Classeur refuse : cellule(s) a formule sans valeur calculee dans la feuille lue (%s). L'outil ne calcule pas les formules : il lirait ces cellules comme vides, et une annee pourrait manquer sans message. Ouvrir le classeur dans un tableur, verifier les valeurs calculees, l'enregistrer, puis le fournir de nouveau. Si le refus persiste, remplacer ces formules par leurs valeurs.",
                           .xlsx_cinq(k, function(i) ref(k[i]))))
'''
s=s.replace(a,n+a)
b='''  list(ok = length(err) == 0, erreurs = err, xt = xt, yt = yt, n = length(xt),
       avertissements_lecture = if'''
assert s.count(b)==1
m='''  if (!"t" %in% noms) {
    # colonnes restantes, non lues, qui portent une valeur
    k <- which(!names(df) %in% c("xt", "yt") & !vapply(df, function(z) all(.cellules_vides(.cellules_nettoyees(z))), NA))
    if (length(k)) {
      lab <- noms_recus[lv$gardees[k]]; abs <- .entete_absent(noms_recus)[lv$gardees[k]]
      lab <- ifelse(abs, "sans en-tete", .echapper_texte(lab))
      avert_lecture <- sprintf(paste("Aucune colonne t : les annees n'ont pas ete controlees. Colonne(s) non lue(s) : %s. Les %d lignes ont ete",
        "prises pour %d annees consecutives, de la plus ancienne a la plus recente. Verifier qu'il n'y a ni ligne de total, ni annee",
        "manquante ou repetee, ni ordre inverse. Si une de ces colonnes porte les annees, lui donner l'en-tete t : l'outil les controlera."),
        .liste_positions(sprintf("%d (%s)", lv$gardees[k], lab)), length(xt), length(xt))
    }
  }
'''
s=s.replace(b,m+b); open(p,"w",encoding="utf-8").write(s)

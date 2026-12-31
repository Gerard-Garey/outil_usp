import json
J='tests/juger_batterie_windows.R'; C='Rscript tests/unitaires/test_juger_batterie_windows.R'
L=[
('partiel ignore','  if (length(partiel))\n','  if (FALSE)\n'),
('doubles ignores','  if (length(doubles))\n','  if (FALSE)\n'),
('batterie vide admise','if (total[["n"]] == 0)','if (FALSE)'),
('echecs au bilan ignores','if (total[["echec"]] > 0 || total[["inattendu"]] > 0)','if (total[["echec"]] > 0)'),
('derniere ligne OK non exigee','if (!identical(utils::tail(lignes[nzchar(lignes)], 1L), "OK"))','if (FALSE)'),
('TOTAL incoherent admis','if (total[["n"]] != sum(total[c("ok", "echec", "attendu", "inattendu")]))','if (FALSE)'),
('saut hors liste admis','for (l in sauts[is.na(raison)])','for (l in character(0))'),
('fichiers absents ignores','    if (length(absents))\n','    if (FALSE)\n'),
('fichiers inconnus ignores','    if (length(inconnus) && length(fichiers))','    if (FALSE)'),
('code unitaire non nul admis','else if (code[3L] != "0")','else if (FALSE)'),
('unitaire relevee deux fois admise','} else if (length(unitaire) > 1L) {','} else if (FALSE) {'),
('SHA inconnu sans --references admis','    list(motifs = paste0(m, " : accord de tests/reference/ avec le SHA du releve non verifiable ; ", remede),','    list(motifs = character(0),'),
('references designees differentes admises','list(motifs = if (any(differe))','list(motifs = if (FALSE)'),
('references modifiees dans l arbre admises','if (length(etat)) "tests/reference/ modifie','if (FALSE) "tests/reference/ modifie'),
('aucun fichier au SHA admis','if (!length(fichiers)) motifs <-','if (FALSE) motifs <-'),
('liste des sauts : shiny admis','"nom de feuille a guillemet relu par le temoin openxlsx (#580)")','"nom de feuille a guillemet relu par le temoin openxlsx (#580)", "export xlsx (#488), voie du paquet zip")'),
('marge stricte nulle','MARGE_STRICTE <- 1e-9','MARGE_STRICTE <- 0'),
('ls-tree en echec : NULL au lieu de vide','  as.character(l[grepl("^test_.*[.]R$", l)])','  if (is.null(l)) NULL else as.character(l[grepl("^test_.*[.]R$", l)])'),
]
json.dump([dict(nom=n,fichier=J,ancien=a,nouveau=b,cmd=C) for n,a,b in L],open('_audit/m_juge.json','w'))

import sys,shutil,os
M={
'b1':('app.R','s <- isolate(sel_courante())','s <- sel_courante()','test_application.R'),
'b2':('R/display_helpers.R','if (!nrow(tb) || !identical(as.character(s$cle), cle_ligne_test(tb)))','if (!nrow(tb) || nrow(s) != nrow(tb))','test_application.R'),
'b3':('R/display_helpers.R','garde = tb$variante == "principale" & tb$base %in% c("commun", "z")','garde = tb$variante == "principale"','test_rapport_html.R'),
'a1':('app.R','if (is.na(i) || SEGMENTS$annexe[i] != as.character(a)) return(NULL)','if (is.na(i)) return(NULL)','test_application_partie_2.R'),
'a2':('app.R','return(div(style = "color:#7F8C8D", texte_etat_sans_resultat(dernier_refus())))','return(div(style = "color:#7F8C8D", "Aucun calcul lance."))','test_application_partie_2.R'),
'a3':('app.R','.ou_tiret(m$annexe)','.ou_tiret(input$annexe)','test_application_partie_2.R'),
'a4':('app.R','if (is.null(sg)) {','if (is.null(sg) && !est_mw()) {','test_application_partie_2.R'),
}
for k,(f,a,b,t) in M.items():
    d=f'mu_{k}'; shutil.copytree('B',d,ignore=shutil.ignore_patterns('.git','docs'))
    p=f'{d}/{f}'; s=open(p).read(); assert s.count(a)==1,(k,s.count(a)); open(p,'w').write(s.replace(a,b))
    print(k,t)

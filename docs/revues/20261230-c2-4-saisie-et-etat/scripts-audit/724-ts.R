suppressMessages(library(shiny)); options(warn=1)
ea<-new.env(); app<-source("app.R",local=ea)$value
f0<-ea$filtrer_selection; n<-c(appel=0,err=0)
fe<-environment(f0); cat("env:",environmentName(fe),"\n")
w<-local({f0<-f0;function(tb,s){n["appel"]<<-n["appel"]+1; if(!identical(as.character(s$cle),cle_ligne_test(tb))) n["err"]<<-n["err"]+1; if(!identical(as.character(s$cle),cle_ligne_test(tb))) stop("NON ALIGNE"); s$garde}})
for(e in list(ea,globalenv(),fe)) if(exists("filtrer_selection",e,inherits=FALSE)) assign("filtrer_selection",w,envir=e)
testServer(app,{
 base<-list(annexe="II",segment="II-1",sigma_manuel=FALSE,B=99,alpha=.1,seed=20260831,delta_apriori=FALSE,theta_equiv=.1,methode="premium",nature_donnees="brutes",profondeur=8,date_reference="2026-12-31",vue_tests="synthese",reinit=1)
 do.call(session$setInputs,base)
 lier<-function(){ if(est_mw()){t<-triangle();k<-which(mw_cellules_observees(t),arr.ind=TRUE);do.call(session$setInputs,setNames(as.list(t[k]),sprintf("c_%d_%d",k[,1]-1L,k[,2]-1L)))} else {d<-donnees();do.call(session$setInputs,c(setNames(as.list(d$xt),paste0("x_",seq_along(d$xt))),setNames(as.list(d$yt),paste0("y_",seq_along(d$yt)))))}
  do.call(session$setInputs,setNames(list(version_grille()),ea$CHAMP_VERSION_GRILLE))}
 g<-0; voir<-function(l){ e<-tryCatch({h<-output$tests_par_hypothese$html;"ok"},error=function(e)paste(class(e)[1],conditionMessage(e))); p<-tryCatch({output$panneau_personnalisation$html;"ok"},error=function(e)conditionMessage(e)); cat(l,"| ok",isTRUE(resultat()$ok),"| tests:",e,"| panneau:",p,"| lignes sel",tryCatch(sum(sel_courante()$garde),error=function(e)NA),"| n",n,"\n")}
 go<-function(...) {g<<-g+1; session$setInputs(...,go=g)}
 lier(); go(); voir("premium")
 session$setInputs(sel_tout=1); voir("tout")
 id<-id_entree_test("g_test",cle_ligne_test(TB()),version_tests())
 # case + go + bouton dans un meme lot
 do.call(session$setInputs,c(setNames(list(FALSE),id[3]),list(go=(g<-g+1)))); voir("case+go meme lot")
 id<-id_entree_test("g_test",cle_ligne_test(TB()),version_tests())
 do.call(session$setInputs,c(setNames(list(FALSE),id[4]),list(sel_rien=1,go=(g<-g+1)))); voir("case+rien+go")
 session$setInputs(methode="reserve2"); voir("MW non lance"); lier()
 id<-id_entree_test("g_test",cle_ligne_test(TB()),version_tests())
 do.call(session$setInputs,c(setNames(list(TRUE),id[5]),list(go=(g<-g+1),sel_tout=2))); voir("case+go+tout premium>MW")
 session$setInputs(methode="reserve1",cdd_qualifiante="non"); lier(); session$setInputs(cdd_qualifiante="non"); go(sel_defaut=1); voir("MW>reserve1+defaut")
 go(date_reference=""); voir("refus"); print(gsub("<[^>]*>","",output$etat$html))
 session$setInputs(sel_tout=3); session$setInputs(methode="reserve2"); lier(); go(date_reference="2026-12-31"); voir("refus, tout, MW")
 go(alpha=2); voir("erreur usage"); print(dernier_refus()$titre); print(gsub("<[^>]*>","",output$etat$html))
 go(alpha=.1); r<-resultat()
 for(v in list(NA,NULL,character(0))){r2<-r; for(c0 in c("methode","annexe","segment","libelle_segment")) r2$metadata[c0]<-list(v); resultat(r2); session$flushReact(); print(substr(gsub("\\s+"," ",gsub("<[^>]*>","",tryCatch(as.character(output$etat$html),error=function(e)paste("ERR",conditionMessage(e))))),1,110))}
 r2<-r; r2$metadata$annexe<-NULL; r2$metadata$libelle_segment<-NULL; r2$metadata$annexe_x<-"PARTIEL"; resultat(r2);session$flushReact();print(substr(gsub("\\s+"," ",gsub("<[^>]*>","",output$etat$html)),1,140))
})

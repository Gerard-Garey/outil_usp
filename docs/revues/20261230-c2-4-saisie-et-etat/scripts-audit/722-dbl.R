suppressMessages({library(shiny); app <- shinyAppFile("app.R")})
suppressMessages(testServer(source("app.R",local=new.env(parent=globalenv()))$value, {
 d<-list(annexe="II",segment="II-1",sigma_manuel=FALSE,B=99,alpha=.1,seed=1,delta_apriori=FALSE,theta_equiv=.1,methode="premium",nature_donnees="brutes",profondeur=8,date_reference="2025-12-31")
 do.call(session$setInputs,d); 
 lier <- function(v) do.call(session$setInputs, setNames(list(v), "version_grille_liee"))
 ch <- c(setNames(as.list(rep(999,8)+1:8),paste0("x_",1:8)),setNames(as.list(rep(800,8)+1:8),paste0("y_",1:8)))
 do.call(session$setInputs,ch); lier(version_grille())
 session$setInputs(reinit=1)              # grille par defaut non liee, champs perimes 1000..1007
 session$setInputs(methode="reserve2"); vr2 <- version_grille()
 session$setInputs(methode="premium")     # avant liaison de la grille reserve2
 lier(vr2)                                # liaison tardive de la grille reserve2
 session$setInputs(go=1)
 cat("grille_a_jour =",grille_a_jour()," calcul abouti =",isTRUE(resultat()$ok)," x calcules =",head(resultat()$donnees$xt,3),"\n")
}))

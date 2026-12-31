setwd("/tmp/claude-0/s/133555905580/scratchpad/aud749/depot"); source("R/charger_moteur.R"); b<-new.env(); charger_moteur("R/engine.R", b)
f<-"../x/xw_col0.xlsx"  # yt (C) masquee, note en D
library(tools)
go<-function(d){r<-b$engine_lire_donnees_csv(d); if(r$ok) paste("ok n",r$n) else substr(r$erreurs[1],1,60)}
d<-b$engine_lire_xlsx(f); print(attributes(d)[c("names","colonnes_masquees")])
print(go(d)); x<-d; x$note<-NULL; print(go(x)); x<-d; x$t<-NULL; cat("yt masquee, t retiree par <-NULL :"); print(attr(x,"colonnes_masquees")); print(go(x))
if (go(x)!="") {r<-b$engine_lire_donnees_csv(x); str(r[c("ok","xt","yt")])}
d2<-b$engine_lire_xlsx("../x/op_note.xlsx"); x<-d2; x$t<-NULL; print(names(x)); print(go(x))
x<-d2[,c("note","t","xt","yt")]; print(attributes(x)$colonnes_masquees)
# note en A masquee, retiree : colonne t dite masquee
n<-structure(data.frame(note=1:8,t=1:8,xt=100+1:8,yt=60+1:8),colonnes_masquees=1L); print(go(n)); n$note<-NULL; print(go(n))
# interversion par names / [[<- 

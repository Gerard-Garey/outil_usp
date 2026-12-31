# ecran (DOM des vues Synthese et Detail, toutes lignes conservees) contre l'objet du moteur
suppressMessages(source("/home/user/outil_usp/R/charger_moteur.R")); setwd("/home/user/outil_usp"); charger_moteur(); source("R/display_helpers.R")
W<-"/tmp/claude-0/s/943210696692/scratchpad/app-review"; H<-readRDS(file.path(W,"head.rds"))
J<-function(f) jsonlite::fromJSON(f,simplifyVector=FALSE)
for(z in list(c("premium-1366","premium","p1366"),c("premium-390","premium","p390"),c("reserve1-1366","reserve1","r11366"),c("premium-donnees_ln_interieur-1366","interieur","pi1366"),c("reserve2-1366","reserve2","r21366"),c("reserve2-390","reserve2","r2390"),c("reserve2-triangle_mw_trapeze-1366","trapeze","r2t"))){
 o<-readRDS(file.path(W,"obj",z[3],"01.rds")); o2<-readRDS(file.path(W,"obj",z[3],"02.rds")); tb<-engine_table_tests(o$res); d<-J(file.path(W,"s",paste0(z[1],"-tests.json")))
 tb$g<-vapply(tb$famille,function(f) groupe_de(f)$cle,""); ord<-unlist(lapply(cles_groupes(),function(k) which(tb$g==k))); tb<-tb[ord,]
 L<-do.call(c,lapply(d$det,function(b) lapply(b$lignes,unlist))); S<-do.call(c,lapply(d$syn,function(b) lapply(b$lignes,unlist)))
 col<-function(L,k) vapply(L,function(x) x[k],""); cols<-unlist(d$det[[1]]$colonnes); cs<-unlist(d$syn[[1]]$colonnes)
 fp<-function(v) ifelse(is.na(v),"\u2013",ifelse(v<1e-4,gsub(".",",",sprintf("%.2e",v),fixed=TRUE),gsub(".",",",sprintf("%.4f",v),fixed=TRUE)))
 num<-function(s) suppressWarnings(as.numeric(gsub(",",".",sub("^<","",s))))
 pr<-num(col(L,match("p retenue",cols))); ecart<-max(abs(pr-tb$p_retenue),na.rm=TRUE)
 cat(z[1],"| lignes",length(L),length(S),nrow(tb),"| verdicts",identical(unname(col(L,match("Verdict",cols))),tb$verdict),"| NA p",identical(is.na(pr),is.na(tb$p_retenue)),"| ecart max p",signif(ecart,2),
  "| loi",all(trimws(gsub("\\s+"," ",col(L,match("Loi sous H0",cols))))==trimws(gsub("\\s+"," ",ifelse(is.na(tb$loi_sous_H0),"\u2013",tb$loi_sous_H0)))),
  "| groupes AUTRE",sum(tb$g=="AUTRE"),"| attributs entrees",length(attributes(o$args$xt)),paste(names(attributes(o$args$triangle)),collapse=","),
  "| empreintes",length(unique(c(engine_empreinte(o$res)$resultat,engine_empreinte(o2$res)$resultat,engine_empreinte(H[[z[2]]])$resultat))),"\n") }

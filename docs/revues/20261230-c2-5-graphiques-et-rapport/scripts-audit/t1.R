L<-readLines("t77.R",encoding="UTF-8"); a<-grep("^\\.lettres730",L); z<-grep("^for \\(q in c\\(\"spread\", \"qq\"\\)\\)",L)[1]
b<-L[a:(z+5)]; res<-readRDS("/home/user/outil_usp/tests/reference/premium_interieur.rds"); ln<-readRDS("/home/user/outil_usp/tests/reference/premium.rds")
v<-paste(gsub("^> ?","",grep("^> ",readLines("/home/user/outil_usp/docs/revues/20261230-c2-5-graphiques-et-rapport/actuary-3-texte-1-dispersion-niveau.md",encoding="UTF-8"),value=TRUE)),collapse=" "); v<-gsub("^« | »$","",v)
for(f in c("dh_9c.R","dh_77.R")){E<-new.env();sys.source(f,E)
 p<-parse(text=b[1:(grep("^pd_v3b",b)-1)],encoding="UTF-8"); for(x in p) eval(x,E)
 t<-lapply(c(spread="spread",qq="qq"),function(q) E$txt730(E$.TEXTES_BANDES[[q]]))
 cat(f,"test spread:",t$spread==E$T730$spread," qq:",t$qq==E$T730$qq,"| avis:",identical(enc2utf8(t$spread[1]),enc2utf8(v)),"| affiche sur premium_interieur:",E$note_bandes(res$plots_data,"spread")==E$.TEXTES_BANDES$spread[1],"\n")}

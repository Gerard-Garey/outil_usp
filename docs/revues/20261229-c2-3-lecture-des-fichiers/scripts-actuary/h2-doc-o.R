setwd("/tmp/claude-0/s/743482382977/scratchpad/actu-doc/repo"); source("R/charger_moteur.R"); charger_moteur(); e<-environment(run_engine)
fs<-list.files(c("tests","docs"),pattern="\\.xlsx$",recursive=TRUE,full.names=TRUE); o<-0;n<-0;ty<-0;ill<-character(0);multi<-0
for(f in fs){t<-tempfile();r<-try({unzip(f,exdir=t);wb<-e$.xlsx_texte(t,"xl/workbook.xml");rr<-e$.xlsx_texte(t,"xl/_rels/workbook.xml.rels")
s<-e$.xlsx_balises(wb,"sheet");l<-e$.xlsx_balises(rr,"Relationship")
a<-sapply(s,e$.xlsx_attribut,"id");b<-sapply(l,e$.xlsx_attribut,"Id");ty0<-sapply(l,e$.xlsx_attribut,"Type")
if(!length(s))stop("0 feuille");if(!all(a%in%b)){o<-o+1;cat("orphelin",f,"\n")};if(!all(grepl("/worksheet$",ty0[match(a,b)]))){ty<-ty+1;cat("type",f,"\n")};if(length(s)>1)multi<-multi+1;n<-n+1},silent=TRUE);if(inherits(r,"try-error"))ill<-c(ill,f)}
cat("fichiers",length(fs),"lus",n,"orphelins",o,"type autre",ty,"plusieurs feuilles",multi,"non lus",ill,"\n")

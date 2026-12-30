setwd("/tmp/claude-0/s/384839443229/scratchpad/audit720"); source("R/charger_moteur.R"); charger_moteur()
E <- "/tmp/claude-0/s/384839443229/scratchpad/audit720-essais"
saveRDS(attr(engine_lire_xlsx(file.path(E,"w/opx_visible2.xlsx")),"feuille_lue"),file.path(E,"nom.rds"))
# attribut porte dans run_engine
tri<-read.csv("tests/donnees/triangle_mw.csv"); r<-engine_lire_xlsx(file.path(E,"w/opx_visible2.xlsx")); s<-r; attr(s,"feuille_lue")<-NULL
go<-function(d) run_engine(d$xt,d$yt,methode="premium",segment=1,annexe="II",B=99,nature_donnees="brutes",date_reference="2026-12-31")
a<-try(go(r)); b<-try(go(s)); cat("series direct identiques", identical(a,b), a$ok, "\n"); a$metadata$date<-b$metadata$date
tt<-tri; attr(tt,"feuille_lue")<-"\"T\""; gm<-function(t) try(run_engine(triangle=t,methode="reserve2",segment=1,B=99,nature_donnees="brutes",date_reference="2026-12-31"),silent=TRUE)
u<-gm(tt);v<-gm(tri); cat("tri df direct", identical(u,v), "\n"); if(inherits(u,"try-error"))cat(u) else print(u$ok)
print(identical(gm(engine_lire_triangle(tt)$triangle), gm(engine_lire_triangle(tri)$triangle)))
f<-tempfile(fileext=".xlsx");g<-tempfile(fileext=".xlsx"); engine_ecrire_xlsx(r,f);engine_ecrire_xlsx(s,g); cat("export identique", identical(engine_lire_xlsx(f),engine_lire_xlsx(g)),"\n")
# neutralisations : commentaires R10 et #595
env<-environment(run_engine); d0<-tempfile(); unzip(file.path(E,"w/xwr_apres_hid.xlsx"),exdir=d0)
zipp<-function(p,de,vers){d<-tempfile();dir.create(d);file.copy(list.files(d0,full.names=TRUE,all.files=TRUE,no..=TRUE),d,recursive=TRUE);q<-file.path(d,p);x<-paste(readLines(q,warn=FALSE,encoding="UTF-8"),collapse="\n");stopifnot(grepl(de,x,perl=TRUE));writeLines(enc2utf8(sub(de,vers,x,perl=TRUE)),q,useBytes=TRUE);f<-tempfile(fileext=".xlsx");od<-setwd(d);zip(f,list.files(".",recursive=TRUE,all.files=TRUE),flags="-rXq");setwd(od);f}
f1<-zipp("xl/sharedStrings.xml","(?s)<si>.*</sst>","<si><t>t</t></si><si><t>xt</t></si></sst>")
l<-function(f) {r<-tryCatch(engine_lire_xlsx(f),error=identity); if(inherits(r,"error")) cat("REFUS",substr(conditionMessage(r),1,420),"\n") else print(head(r,2))}
l(f1); n<-get(".xlsx_controler_indices_partages",env); assign(".xlsx_controler_indices_partages",function(...)NULL,env); l(f1)
r<-try(tryCatch(engine_lire_xlsx(f1,entete=FALSE),error=conditionMessage)); print(head(r,2)); assign(".xlsx_controler_indices_partages",n,env)
f2<-zipp("xl/_rels/workbook.xml.rels","<Relationship ","<Relationship\t"); l(f2); assign(".xlsx_controler_balises_relation",function(...)NULL,env); l(f2)
f3<-zipp("xl/_rels/workbook.xml.rels","<Relationship ","<Relation\nship\t"); l(f3)

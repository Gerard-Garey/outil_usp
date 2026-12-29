setwd("/tmp/claude-0/s/384839443229/scratchpad/audit720"); source("R/charger_moteur.R"); charger_moteur()
E <- "/tmp/claude-0/s/384839443229/scratchpad/audit720-essais"
r<-engine_lire_xlsx(file.path(E,"w/opx_visible2.xlsx")); s<-r; attr(s,"feuille_lue")<-NULL
diffs<-function(a,b,p="") if(identical(a,b)) NULL else if(is.list(a)&&is.list(b)&&length(a)==length(b)) unlist(lapply(seq_along(a),function(i) diffs(a[[i]],b[[i]],paste0(p,"$",names(a)[i])))) else p
g<-function(...) run_engine(...,segment=1,B=99,nature_donnees="brutes",date_reference="2026-12-31")
print(diffs(g(r$xt,r$yt,methode="premium"),g(s$xt,s$yt,methode="premium")))
tri<-engine_lire_csv("tests/donnees/triangle_mw.csv"); tt<-tri; attr(tt,"feuille_lue")<-"\"T\""
print(diffs(g(triangle=engine_lire_triangle(tt)$triangle,methode="reserve2"),g(triangle=engine_lire_triangle(tri)$triangle,methode="reserve2")))
m<-as.data.frame(engine_lire_triangle(tri)$triangle); mm<-m; attr(mm,"feuille_lue")<-"x"
a<-g(triangle=m,methode="reserve2");b<-g(triangle=mm,methode="reserve2"); print(c(a$ok,b$ok)); print(diffs(a,b))

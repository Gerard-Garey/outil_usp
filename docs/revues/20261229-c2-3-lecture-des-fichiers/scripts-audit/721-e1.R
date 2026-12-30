R <- "/tmp/claude-0/s/384839443229/scratchpad/audit721"
source(file.path(R,"R/charger_moteur.R")); M <- new.env(); charger_moteur(file.path(R,"R/engine.R"), M)
src <- file.path(R,"tests/donnees/classeurs/poste-windows")
n<-0
forge <- function(base, ch){ n<<-n+1; d<-file.path(tempdir(),paste0("d",n)); unzip(file.path(src,base),exdir=d)
 for(k in ch){p<-file.path(d,k[1]);s<-readChar(p,file.size(p),useBytes=TRUE); stopifnot(grepl(k[2],s,fixed=TRUE)); s<-sub(k[2],k[3],s,fixed=TRUE); writeBin(charToRaw(s),p)}
 f<-file.path(tempdir(),paste0("f",n,".xlsx")); w<-setwd(d); zip(f,list.files(".",recursive=TRUE,all.files=TRUE),flags="-9rXq"); setwd(w); f}
lire <- function(f){ d<-tryCatch(M$engine_lire_xlsx(f),error=function(e) paste("REFUS",class(e)[1],conditionMessage(e))); if(is.data.frame(d)) list(d,M$engine_lire_donnees_csv(d)) else d}
P<-"xlsxwriter-defaut_series_temoin.xlsx"; L<-"openpyxl_series_temoin.xlsx"; SS<-"xl/sharedStrings.xml"; FE<-"xl/worksheets/sheet1.xml"
SI<-"<si><t>debut blanc</t></si>"
cel_ss<-c(FE,'<c r="B2"><v>104.2</v></c>','<c r="B2" t="s"><v>4</v></c>')
ctx <- list(
 ss=function(cible,tx) switch(cible, note=list(P,list(c(SS,SI,sprintf("<si><t>%s</t></si>",tx)))), xt=list(P,list(c(SS,"<si><t>xt</t></si>",sprintf("<si><t>%s</t></si>",tx)))), val=list(P,list(cel_ss,c(SS,SI,sprintf("<si><t>%s</t></si>",tx))))),
 ssp=function(cible,tx) switch(cible, note=list(P,list(c(SS,SI,sprintf('<si><t xml:space="preserve">%s</t></si>',tx)))), xt=list(P,list(c(SS,"<si><t>xt</t></si>",sprintf('<si><t xml:space="preserve">%s</t></si>',tx)))), val=list(P,list(cel_ss,c(SS,SI,sprintf('<si><t xml:space="preserve">%s</t></si>',tx))))),
 rich=function(cible,tx){ r<-sprintf('<si><r><rPr><b/></rPr><t>%s</t></r><r><t xml:space="preserve"></t></r></si>',tx); switch(cible, note=list(P,list(c(SS,SI,r))), xt=list(P,list(c(SS,"<si><t>xt</t></si>",r))), val=list(P,list(cel_ss,c(SS,SI,r))))},
 inl=function(cible,tx){ r<-sprintf('<is><t>%s</t></is>',tx); switch(cible, note=list(L,list(c(FE,"<is><t>debut blanc</t></is>",r))), xt=list(L,list(c(FE,"<is><t>xt</t></is>",r))), val=list(L,list(c(FE,VL,sprintf('<c r="B2" t="inlineStr">%s</c>',r)))))},
 str=function(cible,tx) switch(cible, note=list(L,list(c(FE,'<c r="D2" t="inlineStr"><is><t>debut blanc</t></is></c>',sprintf('<c r="D2" t="str"><v>%s</v></c>',tx)))), xt=list(L,list(c(FE,'<c r="B1" t="inlineStr"><is><t>xt</t></is></c>',sprintf('<c r="B1" t="str"><v>%s</v></c>',tx)))), val=list(L,list(c(FE,VL,sprintf('<c r="B2" t="str"><v>%s</v></c>',tx))))))
x<-readLines(unz(file.path(src,L),FE),warn=FALSE); VL<-regmatches(x<-paste(x,collapse=""),regexpr('<c r="B2".*?</c>',x,perl=TRUE)); print(VL)
gab<-list(note=c("@","@@","@a","a@","a@b"," @ ","a@ @b","a@&amp;#10;b","&lt;@"),xt=c("@","@xt","xt@","x@t"," @xt@ ","@@xt","xt@@yt"),val=c("@","@104.2","104.2@","10@4.2","1@e2","@@104.2 @","104@"))
forms<-list("\n"=c("&#10;","&#0010;","&#xA;","&#xa;","&#x000A;"),"\t"=c("&#9;","&#0009;","&#x9;"))
nb<-0;bad<-0; resume<-list()
for(cx in names(ctx)) for(ci in names(gab)) for(g in gab[[ci]]) for(ch in names(forms)){
  mk<-function(r){z<-ctx[[cx]](ci,gsub("@",r,g,fixed=TRUE)); lire(forge(z[[1]],z[[2]]))}
  c0<-mk(ch); if(ch=="\n") resume[[paste(cx,ci,g)]]<-if(is.character(c0)) substr(c0,1,70) else paste("lu ok=",c0[[2]]$ok)
  for(r in forms[[ch]]){nb<-nb+1; a<-mk(r); if(!identical(a,c0)){bad<-bad+1; cat("ECART",cx,ci,g,r,"\n"); if(is.character(a))print(a); if(is.character(c0))print(c0)}}
}
cat("comparaisons",nb,"ecarts",bad,"\n"); print(table(unlist(resume)))
cat("--- refus\n")
for(cx in names(ctx)) { z<-NULL; for(r in c("&#13;","&#xD;","&#x0d;","&#xFEFF;","&#65279;","&#8232;","&#x2003;","&#12288;","&#5760;","&#11;","&#12;","&#32;","&#x20;","&#48;","&#116;","&#X0A;","&#X9;","&#XA;")){
  k<-ctx[[cx]]("note",paste0("a&#10;",r,"b"));a<-lire(forge(k[[1]],k[[2]])); z<-c(z, is.character(a)&&grepl("REFUS usp_refus_lecture",a)&&grepl(paste0(r,")"),a,fixed=TRUE))}; cat(cx,all(z),length(z),"\n")}
cat("--- valeurs enormes, double decodage, coupee entre segments\n")
for(tx in c("a&#4294967306;b","a&#x10000000A;b","a&#x7FFFFFFFFFFFFFFA;b","a&#18446744073709551626;b","a&amp;#10;b","a&amp;amp;#10;b","a&#38;#10;b","a&#10 b","a&#010b;")) {k<-ctx$ss("note",tx);a<-lire(forge(k[[1]],k[[2]]));cat(tx," -> ",if(is.character(a))a else encodeString(a[[1]]$note[1]),"\n")}
k<-lire(forge(P,list(c(SS,SI,"<si><r><rPr><b/></rPr><t>a&#1</t></r><r><t>0;b</t></r></si>"))));cat("segments: ",if(is.character(k))k else encodeString(k[[1]]$note[1]),"\n")
cat("--- hors contenu\n")
for(v in c("104.2&#10;","&#10;104.2","104.2\n","104.2&#9;")){a<-lire(forge(P,list(c(FE,'<c r="B2"><v>104.2</v></c>',sprintf('<c r="B2"><v>%s</v></c>',v)))));cat(encodeString(v),if(is.character(a))a else paste("lu",a[[1]]$xt[1]),"\n")}
wb<-paste(readLines(unz(file.path(src,P),"xl/workbook.xml"),warn=FALSE),collapse=""); nm<-regmatches(wb,regexpr('<sheet name="[^"]*"',wb));print(nm)
for(v in c("A&#10;B","A\nB","A&#13;B")){a<-lire(forge(P,list(c("xl/workbook.xml",nm,sprintf('<sheet name="%s"',v)))));cat("nom",encodeString(v),if(is.character(a))a else paste("lu, attr",encodeString(deparse(attr(a[[1]],"feuille_lue")))),"\n")}
for(v in c('B2&#10;','B&#9;2')){a<-lire(forge(P,list(c(FE,'<c r="B2">',sprintf('<c r="%s">',v)))));cat("r",v,if(is.character(a))a else "lu","\n")}
a<-lire(forge(P,list(c(FE,'<c r="B2">','<c r="B2" t="n&#10;">'))));cat("t ",if(is.character(a))a else "lu","\n")

t<-readLines("mes/adv.R"); i<-grep("^cas <- list",t); eval(parse(text=t[1:(i-1)]))
tirer<-function(m,f) tryCatch({r<-m$engine_lire_donnees_csv(f); "x"},error=function(e)"?")
# formules matricielles X8:X9 a valeur en maitre, cellules de la ligne 9 absentes ou vides
s<-rem(c("A8","B8","C8"),sprintf('<c r="%s8"><f t="array" ref="%s8:%s9">1</f><v>%s</v></c>',c("A","B","C"),c("A","B","C"),c("A","B","C"),c("7","132.4","78.89")))
m<-regexpr('<row r="9">.*?</row>',s,perl=TRUE); s1<-s; regmatches(s1,m)<-""
s2<-s; regmatches(s2,m)<-'<row r="9"><c r="A9"/><c r="B9"/><c r="C9"/></row>'
for(z in list(s1,s2)){f<-fab(z);cat("matrice debordante : avant",lu(AV,f),"| apres",lu(AP,f),"\n")}

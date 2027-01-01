# classeurs adverses : lit chaque fichier avec les deux moteurs
source("depot/R/charger_moteur.R")
ch <- function(f){e<-new.env(parent=globalenv());charger_moteur(f,dans=e);e}
AV<-ch("mes/engine_avant.R"); AP<-ch("depot/R/engine.R")
d <- read.csv("depot/tests/donnees/donnees_ln.csv")
g <- tempfile(fileext=".xlsx"); AP$engine_ecrire_xlsx(d,g)
base <- tempfile("b"); utils::unzip(g,exdir=base)
p0 <- file.path(base,"xl/worksheets/sheet1.xml"); s0 <- paste(readLines(p0,warn=FALSE),collapse="\n")
if (Sys.getenv("VOIR")=="1") {cat(s0,"\n"); print(list.files(base,recursive=TRUE))}
n<-0
fab <- function(s){ n<<-n+1; x<-tempfile("x"); dir.create(x); file.copy(list.files(base,full.names=TRUE,all.files=TRUE,no..=TRUE),x,recursive=TRUE)
 writeLines(s,file.path(x,"xl/worksheets/sheet1.xml")); f<-tempfile(fileext=".xlsx"); o<-setwd(x);on.exit(setwd(o)); utils::zip(f,list.files(".",recursive=TRUE,all.files=TRUE),flags="-rXq"); f}
lu <- function(m,f){ r<-tryCatch(m$engine_lire_xlsx(f),error=function(e)e)
 if(inherits(r,"error")) return(substr(conditionMessage(r),1,150))
 sprintf("LU %dx%d %s",nrow(r),ncol(r),paste(tail(r[[1]],1),collapse=","))}
rem <- function(ref,x) {s<-s0; for(i in seq_along(ref)){m<-regexpr(sprintf('<c r="%s"[^>]*>.*?</c>',ref[i]),s,perl=TRUE);stopifnot(m>0);regmatches(s,m)<-x[i]};s}
aj <- function(k,x) sub("</sheetData>",paste0('<row r="',k,'">',x,"</row></sheetData>"),s0,fixed=TRUE)
R9 <- c("A9","B9","C9"); q<-function(t) rem(R9,sprintf(t,R9))
cas <- list(
 temoin=s0,
 sansv=q('<c r="%s"><f>1</f></c>'), fvide=q('<c r="%s"><f/></c>'), fattr=q('<c r="%s"><f t="array" ref="A9:C9">1</f></c>'),
 ca=q('<c r="%s"><f ca="1">NOW()</f><v></v></c>'), vespace=q('<c r="%s"><f>1</f><v xml:space="preserve"></v></c>'),
 vblanc=q('<c r="%s"><f>1</f><v> </v></c>'), str_sans=q('<c r="%s" t="str"><f>1</f></c>'), strvv=q('<c r="%s" t="str"><f>1</f><v></v></c>'),
 strv=q('<c r="%s" t="str"><f>1</f><v/></c>'), inl_v=q('<c r="%s" t="inlineStr"><f>1</f><v/></c>'), inl=q('<c r="%s" t="inlineStr"><f>1</f></c>'),
 inl_is=q('<c r="%s" t="inlineStr"><f>1</f><is><t></t></is></c>'), tvide=q('<c r="%s" t=""><f>1</f></c>'),
 xf=q('<c r="%s"><x:f>1</x:f></c>'), F=q('<c r="%s"><F>1</F></c>'), fesp=q('<c r="%s"><f >1</f ></c>'), fnl=q('<c r="%s"><f\n>1</f\n></c>'),
 cmt=q('<c r="%s"><!-- c --><f>1</f></c>'), ac=q('<c r="%s"><mc:AlternateContent><f>1</f></mc:AlternateContent></c>'),
 cdata=q('<c r="%s"><f><![CDATA[1]]></f></c>'), e_sans=q('<c r="%s" t="e"><f>1</f></c>'), d_sans=q('<c r="%s" t="d"><f>1</f></c>'),
 ext=q('<c r="%s"><extLst><ext uri="u"><f>1</f></ext></extLst></c>'),
 vavantf=q('<c r="%s"><v/><f>1</f></c>'), deuxf=q('<c r="%s"><f>1</f><f>2</f></c>'),
 tableau_maitre=rem(R9,c('<c r="A9"><f t="array" ref="A9:C9">1</f><v>8</v></c>','','')),
 tableau_maitre2=rem(R9,c('<c r="A9"><f t="array" ref="A9:C9">1</f><v>8</v></c>','<c r="B9"/>','<c r="C9"/>')),
 reserve=aj(10,'<c r="A10"><f>1</f></c>'), loin=aj(500,'<c r="ZZ500"><f>1</f></c>'), ss_ref=aj(10,'<c><f>1</f></c>'),
 horsSD=sub("</worksheet>",'<extLst><ext uri="u"><c r="A1"><f>1</f></c></ext></extLst></worksheet>',s0,fixed=TRUE),
 dv=sub("</sheetData>",'</sheetData><dataValidations count="1"><dataValidation type="list" sqref="D1"><formula1>1</formula1></dataValidation></dataValidations><conditionalFormatting sqref="A1"><cfRule type="expression" priority="1"><formula>1</formula></cfRule></conditionalFormatting>',s0,fixed=TRUE))
for(nm in names(cas)){f<-fab(cas[[nm]]);cat(sprintf("%-16s AV %s\n%16s AP %s\n",nm,lu(AV,f),"",lu(AP,f)))}

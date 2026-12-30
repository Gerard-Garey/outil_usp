source("/tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais/t/com.R")
TR<-readLines(don("triangle_mw_trapeze.csv"));print(TR[1:4])
r<-read.csv(don("triangle_mw_trapeze.csv")); r$Total<-rowSums(r[,-1],na.rm=TRUE); f<-tempfile(tmpdir=T0,fileext=".csv"); ap$engine_ecrire_csv(r,f)
v<-tri(ap,ap$engine_lire_csv(f)); cat("colonne Total:",sig(ap,v,TRUE),"|",v$avertissements_lecture,"\n")
X<-file.path(T0,"../x")
# octet a octet: toute alteration d'un bit au hasard d'un classeur LibreOffice a deux feuilles + note, 3000 essais
b0<-readBin(g<-file.path(X,"lo/combo_i_lf.xlsx"),"raw",1e6); ref<-ap$engine_lire_xlsx(g); set.seed(9); ct<-c(juste=0,refus=0,erreur=0,FAUX=0); msg<-character(0)
f<-tempfile(tmpdir=T0,fileext=".xlsx")
for(k in 1:3000){b<-b0;i<-sample(length(b),1);b[i]<-xor(b[i],as.raw(2^sample(0:7,1)));writeBin(b,f);r<-suppressWarnings(lx(ap,f));q<-if(inherits(r,"refus"))"refus" else if(inherits(r,"erreur")){msg<-c(msg,unclass(r));"erreur"} else if(identical(r,ref))"juste" else "FAUX";ct[q]<-ct[q]+1}
print(ct);print(table(msg))
# troncatures
ct<-table(sapply(seq(1,length(b0)-1,by=7),function(n){writeBin(b0[1:n],f);r<-suppressWarnings(lx(ap,f));if(inherits(r,"refus"))"refus" else if(inherits(r,"erreur"))"erreur" else if(identical(r,ref))"juste" else "FAUX"}));print(ct)

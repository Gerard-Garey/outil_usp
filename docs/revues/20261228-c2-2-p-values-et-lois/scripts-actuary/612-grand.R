a<-commandArgs(TRUE); d<-"/tmp/claude-0/s/784234532199/scratchpad/avis612"
source(file.path(d,"charger.R"),local=TRUE); m<-new.env(parent=globalenv()); charger_moteur(file.path(d,a[1]),dans=m)
df<-read.csv(file.path(d,"tri.csv")); t<-as.matrix(df[,setdiff(names(df),"i")]); storage.mode(t)<-"double"; t<-unname(t)[,1:as.integer(a[2])]
r<-m$run_engine(methode="reserve2",triangle=t,segment=1,annexe="II",date_reference="2026-12-31",B=as.integer(a[3]),seed=as.integer(a[4]))
stopifnot(r$ok); T<-m$engine_table_tests(r)
for(i in c(1,5,22:25)) cat(a[1],"8x",a[2],"B",a[3],"seed",a[4],"L",i,"|",T$test[i],"| p_mc",T$p_monte_carlo[i],"err",signif(T$erreur_MC[i],3),"ret",T$p_retenue[i],T$verdict[i],"\n")
cat(a[1],"8x",a[2],"usp",sprintf("%.17g",r$parametre_final$sigma_usp),"\n")

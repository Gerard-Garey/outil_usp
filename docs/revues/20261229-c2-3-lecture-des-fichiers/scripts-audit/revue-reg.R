source("/tmp/claude-0/s/743482382977/scratchpad/revue-audit-essais/t/com.R")
net<-function(r){r$metadata$horodatage<-NULL;r$metadata$duree_sec<-NULL;r}
lit<-function(E,f)if(identical(E,av))utils::read.csv(f,colClasses="character",blank.lines.skip=FALSE,check.names=FALSE,na.strings=character(0),row.names=NULL) else E$engine_lire_csv(f)
run<-function(E,d,m,...)suppressWarnings(tryCatch({v<-if(m=="reserve2")E$engine_lire_triangle(d) else E$engine_lire_donnees_csv(d)
 if(!v$ok)return(v); a<-list(methode=m,segment=1,annexe="II",B=99,seed=20260831,date_reference="2026-12-31")
 do.call(E$run_engine,c(a,if(m=="reserve2")list(triangle=v$triangle) else c(list(xt=v$xt,yt=v$yt),if(m=="premium")list(nature_donnees="brutes"))))},error=function(e)conditionMessage(e)))
L<-read.csv(don("donnees_ln.csv"));I<-read.csv(don("donnees_ln_interieur.csv"));set.seed(1)
J<-list(ln=L,interieur=I,vol_const=transform(L,xt=100),perte_const=transform(L,yt=70),T5=L[1:5,],zero=transform(L,yt=replace(yt,3,0)),neg=transform(L,xt=replace(xt,2,-1)))
for(k in 1:6)J[[paste0("pert",k)]]<-transform(L,yt=yt*exp(rnorm(8,0,.02*k)),xt=xt*exp(rnorm(8,0,.05)))
for(n in names(J)){f<-ec(c("t,xt,yt",do.call(paste,c(lapply(J[[n]],function(x)formatC(x,digits=17,format="g")),sep=","))))
 fx<-tempfile(tmpdir=T0,fileext=".xlsx");ap$engine_ecrire_xlsx(J[[n]],fx)
 for(m in c("premium","reserve1")){a<-net(run(av,lit(av,f),m));b<-net(run(ap,lit(ap,f),m));cx<-net(run(ap,ap$engine_lire_xlsx(fx),m)); d<-net(run(av,av$engine_lire_xlsx(fx),m))
 g<-function(r)if(is.list(r)&&isTRUE(r$ok))sprintf("sigma %.6g delta %.3g",r$parametre_final$sigma_usp,r$ajustement$delta) else "refus"
 cat(sprintf("%-12s %-9s csv identical %s ; xlsx identical %s ; csv=xlsx %s ; %s\n",n,m,identical(a,b),identical(cx,d),identical(b,cx),paste(g(b),collapse="")))}}
for(n in c("triangle_mw","triangle_mw_trapeze","triangle_mw_volatil")){f<-don(paste0(n,".csv"));a<-net(run(av,lit(av,f),"reserve2"));b<-net(run(ap,lit(ap,f),"reserve2"));cat(n,identical(a,b),b$ok,length(unlist(b)),"\n")}

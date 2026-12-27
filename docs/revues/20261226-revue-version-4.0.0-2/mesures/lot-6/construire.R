source("commun.R")
td <- function(T=8){ f <- c(3.20,1.65,1.32,1.14,1.08,1.05,1.02,1.01,1.005,1.003); base <- seq(300,380,length.out=T)
 tri <- matrix(NA_real_,T,T); tri[,1] <- base
 for (j in seq_len(T)[-1]) tri[,j] <- round(tri[,j-1]*f[min(j-1,length(f))]*(1+0.02*sin(seq_len(T)+j)),2)
 for (i in 1:T) if (T-i+1<T) tri[i,(T-i+2):T] <- NA; tri }
B <- 199
ln <- function(x,y,m="premium",...) run_engine(xt=x,yt=y,methode=m,segment=2,annexe="II",T=length(x),B=B,date_reference="2026-12-31",nature_donnees=if(m=="premium")"brutes",...)
mw <- function(t,...) run_engine(methode="reserve2",triangle=t,segment=2,annexe="II",B=B,date_reference="2026-12-31",...)
x8 <- c(104.20,102.25,109.34,114.64,118.41,121.28,132.40,131.22); y8 <- c(68.97,76.76,83.49,95.38,88.96,70.22,78.89,117.37)
dint <- read.csv(file.path(R0,"tests/donnees/donnees_ln_interieur.csv"))
print(names(dint))
set.seed(1)
cas <- list(
 defaut=function() ln(x8,y8),
 reserve1=function() ln(x8,y8,"reserve1"),
 interieur=function() ln(dint$xt,dint$yt),
 T5=function() ln(x8[1:5],y8[1:5]),
 volconst=function() ln(rep(100,8),y8),
 exaequo=function() ln(c(100,100,110,110,120,120,130,130),c(70,70,80,80,90,90,75,75)),
 prop=function() ln(x8,round(0.7*x8,2)),
 propexact=function() ln(x8,0.7*x8),
 euros=function() ln(x8*1e6,y8*1e6),
 grand=function() ln(c(100000,200000,300000,400000,500000,600000,700000,1000000),c(100000,150000,200000,350000,300000,500000,400000,900000)),
 T40=function(){ set.seed(3); x<-seq(100,300,length.out=40); ln(x, x*0.7*exp(rnorm(40,0,.1))) },
 mw_defaut=function() mw(td(8)),
 mw_T5=function() mw(td(5)),
 mw_15=function() mw(td(15)),
 mw_trapeze=function(){ t <- as.matrix(read.csv(file.path(R0,"tests/donnees/triangle_mw_trapeze.csv"))[,-1]); dimnames(t)<-NULL; mw(t)},
 mw_volatil=function(){ t <- as.matrix(read.csv(file.path(R0,"tests/donnees/triangle_mw_volatil.csv"))[,-1]); dimnames(t)<-NULL; mw(t)},
 mw_euros=function() mw(td(8)*1e6)
)
out <- list()
for (n in names(cas)) { t0<-Sys.time(); w<-character(0)
 r <- withCallingHandlers(tryCatch(cas[[n]](),error=function(e) e),warning=function(c){w<<-c(w,conditionMessage(c));invokeRestart("muffleWarning")})
 cat(sprintf("%-12s %5.1fs %s\n",n,as.numeric(Sys.time()-t0,units="secs"), if(inherits(r,"error")) paste("ERREUR",conditionMessage(r)) else if(!isTRUE(r$ok)) paste("REFUS",paste(substr(r$validation$erreurs,1,200),collapse=" | ")) else sprintf("ok sigma=%.5f delta=%s av=%d",r$parametre_final$sigma_usp, format(r$plots_data$delta_estime),length(r$validation$avertissements))))
 if(length(w)) cat("   warnings:",unique(w),"\n")
 out[[n]] <- r }
saveRDS(out,"cas.rds")

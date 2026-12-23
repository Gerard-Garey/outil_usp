source("R/charger_moteur.R"); m <- charger_moteur("R/engine.R"); env <- environment(m$run_engine); dwp <- get("dw_puissance_ar1", env)
cat("DW T=8 a=0,10, rho=-0.5,0,0.3,0.5,0.7,0.9 :", round(sapply(c(-.5,0,.3,.5,.7,.9), function(r) dwp(8, r, .10)), 4), "\n")
cat("DW T=8 rho=-0.9 (0,10 ; 0,05) :", round(c(dwp(8,-.9,.10), dwp(8,-.9,.05), dwp(8,-.99,.05), dwp(8,-.999,.05), dwp(8,-1+1e-6,.05)), 4), "\n")
for (a in c(.10,.05)) { q <- qt(1-a/2, 6); cat("t decentre, alpha", a, ":", round(pt(q,6,ncp=q,lower.tail=FALSE)+pt(-q,6,ncp=q), 3), "\n") }
cat("p nominale variance unitaire T=8 :", 2*min(pchisq(8,7), 1-pchisq(8,7)), " ; 1/t(0.90,6) =", 1/qt(.90,6), " ; p_plancher(1/6.32) =", 1-pt(1/6.32,6), "\n")
den <- function(T, b2 = 1) { E <- 3*(T-1)/(T+1); V <- 24*T*(T-2)*(T-3)/((T+1)^2*(T+3)*(T+5)); x <- (b2-E)/sqrt(V)
  sb <- 6*(T^2-5*T+2)/((T+7)*(T+9))*sqrt(6*(T+3)*(T+5)/(T*(T-2)*(T-3))); A <- 6+8/sb*(2/sb+sqrt(1+4/sb^2)); 1+x*sqrt(2/(A-4)) }
cat("Anscombe, denominateur en b2=1 : T=20", den(20), " T=34", den(34), " T=35", den(35), " ; premier T negatif :", min(which(sapply(20:60, den) <= 0)) + 19, "\n")

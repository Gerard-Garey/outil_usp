source("R/charger_moteur.R"); charger_moteur("R/engine.R")
f <- function(m,s,a,nat,d,np=NULL,cdd=NULL){ r <- engine_valider_declarations(m,s,a,nat,d,np,cdd,if(a=="XIV"&&s==1) FALSE else NULL)
 cat(sprintf("%-8s %s-%-2d %-6s %s np=%-5s cdd=%-5s | texte %s ok %-5s facteur %s np_requise %s cdd_requise %s\n",m,a,s,nat,d,deparse(np),deparse(cdd),r$texte_applicable,r$ok,format(r$facteur_np),r$np_requise,r$cdd_requise))}
for (d in c("2027-01-29","2027-01-30")) for (s in c(1,2,4,5)) for (np in list(NULL,TRUE,FALSE)) f("premium",s,"II","nettes",d,np)
f("premium",1,"II","brutes","2027-01-30"); for (np in list(NULL,TRUE,FALSE)) f("premium",3,"XIV","nettes","2027-01-30",np)
for (m in c("reserve1","reserve2")) for (d in c("2027-01-29","2027-01-30")) for (cd in list(NULL,TRUE,FALSE)) f(m,5,"II","nettes",d,NULL,cd)
print(ANNEXE_II$np_standard)

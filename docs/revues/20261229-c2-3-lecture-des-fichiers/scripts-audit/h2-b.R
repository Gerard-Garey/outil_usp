source("R/charger_moteur.R"); charger_moteur()
t <- "i,j0,j1,j2,j3,j4,ultime
1,300,962,1564,2025,2296,2512
2,311,981,1588,2084,2408,2652
3,322,1013,1662,2223,2584,2814
4,334,1063,1778,2393,2751,3000
5,345,1120,1885,2509,2900,
6,357,1165,1938,2600,,
7,368,1189,2000,,,
8,380,1250,,,,"
f<-tempfile(); writeLines(t,f); r<-engine_lire_triangle(engine_lire_csv(f)); cat(r$ok, substr(paste(r$erreurs),1,40),"\n")

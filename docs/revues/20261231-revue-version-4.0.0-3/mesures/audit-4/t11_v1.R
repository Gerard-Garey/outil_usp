source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R")
T0 <- readLines(paste0(D,"triangle_mw_trapeze.csv")); m <- do.call(rbind, strsplit(paste0(T0[-1], ",$"), ",", fixed=TRUE)); m <- m[, -ncol(m)]; x <- array(suppressWarnings(as.numeric(m)), dim(m))
tot <- rowSums(x[,-1], na.rm=TRUE)
e <- function(nom, h, corps) { f <- file.path(tempdir(), paste0(nom,".csv")); writeLines(c(paste(h,collapse=","), apply(corps,1,paste,collapse=",")), f); tri(f, nom) }
e("V1..V6", paste0("V",1:6), m[,-1]); e("V1..V6 + Total", c(paste0("V",1:6),"Total"), cbind(m[,-1],tot)); e("X1..X6 + Total", c(paste0("X",1:6),"Total"), cbind(m[,-1],tot)); e("j0..j5 + Total", c(paste0("j",0:5),"Total"), cbind(m[,-1],tot))
e("i, V2..V7 + Total", c("i",paste0("V",2:7),"Total"), cbind(m,tot)); e("i, V1..V6 + Total", c("i",paste0("V",1:6),"Total"), cbind(m,tot))
e("annee, V2..V7 (2015,2017..)", c("annee",paste0("V",2:7)), cbind(c(2015,2017:2023), m[,-1]))
# classeur a deux feuilles, relation manquante (D-64)

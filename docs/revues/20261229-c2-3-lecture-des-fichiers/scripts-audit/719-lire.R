R <- "/tmp/claude-0/s/743482382977/scratchpad/audit719"; setwd(R); source("R/charger_moteur.R")
X <- "/tmp/claude-0/s/743482382977/scratchpad/a719x"
av <- new.env(); ap <- new.env(); charger_moteur(file.path(X,"avant_engine.R"), av); A <- av$engine_lire_xlsx; environment(A)
charger_moteur("R/engine.R", ap); P <- ap$engine_lire_xlsx
cat("lecteurs distincts :", !identical(environment(A), environment(P)), exists(".crc32", environment(A)), exists(".crc32", environment(P)), "\n")
ref <- A(file.path(R,"tests/donnees/classeurs/poste-windows/xlsxwriter-defaut_series_temoin.xlsx"))
f1 <- function(L,f){ w <- character(); t <- system.time(r <- withCallingHandlers(tryCatch(L(f), error=identity), warning=function(c){w<<-c(w,conditionMessage(c));invokeRestart("muffleWarning")}))[[3]]
 s <- if (inherits(r,"error")) paste0(if(inherits(r,"usp_refus_lecture")) "REFUS " else "ERREUR ", substr(conditionMessage(r),22,150)) else if (identical(r,ref)) "JUSTE" else paste("AUTRE xt1=",r[[2]][1])
 sprintf("%s [%.2fs%s]", s, t, if(length(w)) paste(" avert:",w[1]) else "") }
for (f in sort(list.files(file.path(X,"f"),full.names=TRUE))) cat(basename(f),"\n   avant:",f1(A,f),"\n   apres:",f1(P,f),"\n")

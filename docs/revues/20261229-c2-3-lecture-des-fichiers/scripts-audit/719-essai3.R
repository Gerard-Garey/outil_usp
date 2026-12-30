src <- readLines("/tmp/claude-0/s/743482382977/scratchpad/a719x/lire.R"); eval(parse(text=src[1:(length(src)-1)]))
for (f in file.path(X,"f",c("inline_SharedStrings2.xlsx","accent_feuille.xlsx"))) cat(basename(f),"\n  ",f1(A,f),"\n  ",f1(P,f),"\n")
tm <- function(L,f) median(replicate(15, system.time(L(f))[[3]]))
g <- file.path(R,"tests/donnees/classeurs/poste-windows/pandas-xlsxwriter_triangle_temoin.xlsx"); cat("duree", tm(A,g), tm(P,g), "\n")

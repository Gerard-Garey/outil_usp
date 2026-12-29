source("/tmp/claude-0/s/384839443229/scratchpad/actuary721/lire.R")
src <- file.path(S,"audit721/tests/donnees/classeurs/poste-windows/openpyxl_series_temoin.xlsx")
for (v in c("104.2","104.2\n","\t104.2","104.2&#10;","104.2&#9;","104.2&#13;","10\n4.2","10&#10;4.2","104.2&#48;")) {
 d <- tempfile(); unzip(src, exdir=d); p <- file.path(d,"xl/worksheets/sheet1.xml"); s <- readChar(p,file.size(p),useBytes=TRUE)
 stopifnot(grepl("<v>104.2</v>",s,fixed=TRUE)); writeBin(charToRaw(sub("<v>104.2</v>",sprintf("<v>%s</v>",v),s,fixed=TRUE)),p)
 f <- tempfile(fileext=".xlsx"); w <- setwd(d); zip(f, list.files(".",recursive=TRUE,all.files=TRUE), flags="-qr9X"); setwd(w)
 r <- tryCatch(engine_lire_xlsx(f), error=conditionMessage)
 cat(encodeString(v), "->", if (is.data.frame(r)) {vv <- engine_lire_donnees_csv(r); paste("lu", vv$ok, vv$xt[1], format(sg(vv),digits=10))} else r, "\n") }

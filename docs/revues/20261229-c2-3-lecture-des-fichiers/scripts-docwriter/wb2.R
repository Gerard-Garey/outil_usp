source("../mes_f.R")
L <- function(fs) for (f in fs) juger(f, tryCatch(engine_lire_xlsx(file.path(W,f)), error=identity), FALSE)
fs <- c("altsty.xlsx","rid.xlsx",list.files(W, "^r_"))
L(fs)
cat("=== &#13; admis en memoire\n"); e <- environment(engine_lire_xlsx); n <- ".xlsx_controler_references"
g <- get(n, e); b <- gsub("code %in% c(9, 10)", "code %in% c(9, 10, 13)", deparse(g), fixed=TRUE); stopifnot(!identical(b, deparse(g))); h <- eval(parse(text=b)); environment(h) <- e; unlockBinding(n, e); assign(n, h, e)
L(grep("_13", fs, value=TRUE)); L(c("op_cr.xlsx","op_crlf.xlsx","lo/op_cr.xlsx"))

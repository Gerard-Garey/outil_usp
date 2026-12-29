suppressWarnings(source("../mes_f.R"))
for (f in c("a","st","alt","altsty","trunc","txt","dup","dupc","dup3","vis","hid","vhid","two","hid2","capH","rep","pre","rel_X","rel_tab","rel_coup","rel_coup2","rel_lf","op_lf","op_tab","op_cr","op_crlf","lo/a","lo/hid","lo/two","lo/op_lf","lo/op_tab","lo/op_cr","lo/op_crlf")) {
  x <- tryCatch(engine_lire_xlsx(file.path(W, paste0(f,".xlsx"))), error=identity); juger(f, x, FALSE); if (!inherits(x,"error")) cat("     xt1", x$xt[1], " feuille:", attr(x,"feuille_lue"), "\n") }
e <- environment(engine_lire_xlsx)
cat("--- sans controle des balises de relation\n"); unlockBinding(".xlsx_controler_balises_relation", e); assign(".xlsx_controler_balises_relation", function(...) invisible(NULL), envir=e)
for (f in c("rel_X","rel_tab","rel_coup","rel_coup2","rel_lf")) { x <- tryCatch(engine_lire_xlsx(file.path(W, paste0(f,".xlsx"))), error=identity); cat(f, if (inherits(x,"error")) conditionMessage(x) else paste(x$xt[1], attr(x,"feuille_lue")), "\n") }

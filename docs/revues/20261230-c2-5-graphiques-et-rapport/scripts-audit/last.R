pf <- parse("t9c.R", keep.source=FALSE); fn <- NULL
chercher <- function(e){ if (is.call(e)) { if (identical(e[[1]],as.name("<-")) && identical(e[[2]],as.name("titres_en_place"))) fn <<- e[[3]]; for (x in as.list(e)) if (!missing(x)) chercher(x) } }
for (e in pf) chercher(e)
regs <- lapply(0:12, function(j) {n<-14-j; x<-1000+40*seq_len(n)+j*7; list(j=j,i=seq_len(n)-1,C0=x,C1=x*1.2+sin(x),f=1.2,a=NA_real_,b=NA_real_,n=n)})
for (f in c("dh_f6.R","dh_9c.R")) { E<-new.env(); sys.source(f,E); E$pd729<-list(regressions=regs); T<-eval(fn,E)
  cat(f, sapply(1:9,T), "\n")
  E$pd729<-list(regressions=regs)
  for (n in c(1,2,4,5,7,8)) { L<-suppressWarnings(plotly::plotly_build(E$plot_mw_regressions(E$pd729,max_panneaux=n)))$x$layout
    g<-function(l) paste(sapply(grep(paste0("^",l,"axis"),names(L),value=TRUE), function(k){t<-L[[k]]$title; if(is.list(t)) t<-t$text; sprintf("%s[%.2f]%s",k,L[[k]]$domain[1],if(is.null(t)) "" else t)}),collapse=" ")
    if (n %in% c(4,5)) cat("  n=",n,g("x"),"|",g("y"),"\n") } }
print(grep("ncols|nrows", deparse(plotly::subplot), value=TRUE)[1:6])

L <- readRDS("loi8.rds"); tot <- sum(L$cnt)
for (f in c("premium","premium_net","premium_ii6","reserve1","premium_interieur")) {
  r <- readRDS(file.path("/home/user/outil_usp/tests/reference", paste0(f, ".rds")))
  z <- r$ajustement$z; rk <- rank(z); N <- sum(diff(rk)^2)
  p <- min(1, 2*min(sum(L$cnt[L$N<=N]), sum(L$cnt[L$N>=N]))/tot)
  tb <- r$tests; nm <- vapply(tb, function(l) as.character(l$test), "")
  ru <- tb[[which(nm=="Test des suites (aleatoire des signes)")]]
  lc <- tb[grepl("^E\\.", vapply(tb, function(l) as.character(l$famille), "")) & grepl("p de famille", nm)]
  gl <- tb[grepl("p globale", nm)]
  cat(sprintf("%-18s delta=%.3f T=%d RVN=%.4f p_ex_Bartels=%.4f | suites p_ret=%s verdict=%s | p fam E.=%s | p LC=%s | ntests=%d\n", f, r$ajustement$delta, length(z), N/42, p,
    format(ru$p_retenue, digits=4), ru$verdict, format(if (length(lc)) lc[[1]]$p_mc else NA, digits=4), format(if (length(gl)) gl[[1]]$p_mc else NA, digits=4), length(tb)))
}

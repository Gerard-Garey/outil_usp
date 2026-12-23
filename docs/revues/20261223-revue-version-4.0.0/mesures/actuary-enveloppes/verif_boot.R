lib <- "/tmp/claude-0/s/684373063455/scratchpad/ae/rlib"
library(boot, lib.loc = lib); cat("boot", as.character(packageVersion("boot", lib.loc = lib)), "\n")
OT <- new.env(); sys.source("tests/outils_tests.R", envir = OT)
ordres <- function(zb) t(apply(zb[apply(is.finite(zb), 1L, all), , drop = FALSE], 1L, sort))
for (cas in c("premium", "premium_interieur")) {
  ref <- readRDS(OT$chemin_reference(cas)); x <- ref$donnees$xt
  mats <- list(incond = ref$bootstrap$z_boot, cond = ref$bootstrap$z_boot_regime)
  for (nm in names(mats)) { Z <- mats[[nm]]; if (is.null(Z)) next
    S <- ordres(Z); e <- OT$engine_enveloppe_qq(Z, ncol(Z))
    b <- suppressWarnings(boot::envelope(mat = S, level = c(0.90, 0.90)))
    cat(cas, nm, "QQ : moteur k", e$info$k, "taux", e$info$taux_global_simultane, "| boot k.ov", b$k.ov, "err.ov", b$err.ov,
        "err.nom", b$err.nom, "| bornes identiques :", identical(unname(b$overall[2, ]), unname(e$bandes[, "sim_bas"])) &&
          identical(unname(b$overall[1, ]), unname(e$bandes[, "sim_haut"])), "\n")
    L <- t(apply(Z[apply(is.finite(Z), 1L, all), , drop = FALSE], 1L, function(z) stats::lowess(x, sqrt(abs(z)), f = 2/3, iter = 3L)$y))
    s <- OT$engine_enveloppe_spread(Z, x); b2 <- suppressWarnings(boot::envelope(mat = L, level = c(0.90, 0.90)))
    cat(cas, nm, "spread : moteur k", s$k, "| boot k.ov", b2$k.ov, "| bornes identiques :",
        identical(unname(b2$overall[2, ]), s$bandes$sim_bas) && identical(unname(b2$overall[1, ]), s$bandes$sim_haut), "\n")
  }
}
cat("\n--- source de boot::envelope ---\n"); print(boot::envelope)
rd <- utils:::.getHelpFile(help("envelope", package = "boot", lib.loc = lib))
txt <- capture.output(tools::Rd2txt(rd, options = list(underline_titles = FALSE)))
i <- grep("^Details", txt); j <- grep("^Author|^See Also", txt)[1]
cat(txt[i:(j - 1)], sep = "\n")

source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R")
set.seed(1)
camp <- function(f, lecteur, pas = 1L) {
  o <- readBin(f, "raw", file.size(f)); t0 <- lecteur(engine_lire_xlsx(f)); g <- tempfile(fileext = ".xlsx")
  vus <- c(sain = 0L, refus_motive = 0L, erreur = 0L, refus_interp = 0L, FAUX = 0L); faux <- list()
  for (p in seq(1L, length(o), by = pas)) {
    q <- o; q[p] <- xor(q[p], as.raw(bitwShiftL(1L, sample(0:7, 1)))); writeBin(q, g)
    r <- tryCatch({ l <- lecteur(engine_lire_xlsx(g)); if (!l$ok) "refus_interp" else if (identical(l[c("xt","yt","triangle")], t0[c("xt","yt","triangle")])) "sain" else "FAUX" },
      usp_refus_lecture = function(e) "refus_motive", error = function(e) "erreur")
    vus[r] <- vus[r] + 1L; if (r == "FAUX") faux[[length(faux)+1L]] <- p }
  cat(basename(f), ": ", length(o), "octets ;", paste(names(vus), vus, sep = "=", collapse = " "), if (length(faux)) paste("positions FAUX:", paste(unlist(faux), collapse=",")), "\n")
  vt <- c(refus_motive=0L, erreur=0L, LU=0L)
  for (n in seq(1L, length(o) - 1L, by = 7L)) { writeBin(o[seq_len(n)], g)
    r <- tryCatch({ l <- lecteur(engine_lire_xlsx(g)); if (l$ok) "LU" else "erreur" }, usp_refus_lecture = function(e) "refus_motive", error = function(e) "erreur"); vt[r] <- vt[r] + 1L }
  cat("   troncatures :", paste(names(vt), vt, sep="=", collapse=" "), "\n") }
S <- "/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/"
camp(paste0(S,"f/temoin_ln.xlsx"), engine_lire_donnees_csv); camp(paste0(S,"lo2/formule_derniere_annee.xlsx"), engine_lire_donnees_csv); camp(paste0(S,"f/temoin_tz.xlsx"), engine_lire_triangle, 2L)

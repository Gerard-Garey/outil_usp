# Contrats entre moteur, affichage, application (audit de version, lot MD)
source("R/charger_moteur.R"); mo <- charger_moteur()
aff <- new.env(parent = globalenv()); sys.source("R/display_helpers.R", envir = aff)
# 1. Champs lus par pd$/res$/m$ dans l'affichage et l'app, contre des objets reels
ln <- function(f, ...) { d <- engine_lire_donnees_csv(engine_lire_csv(f)); run_engine(xt = d$xt, yt = d$yt, ...) }
don <- "tests/donnees"
print(list.files(don, pattern = "csv$"))
R1 <- ln(file.path(don, "donnees_ln.csv"), methode = "premium", segment = 1, annexe = "II", nature_donnees = "brutes", date_reference = "2026-12-31", B = 99)
R2 <- ln(file.path(don, "donnees_ln_interieur.csv"), methode = "premium", segment = 1, annexe = "II", nature_donnees = "brutes", date_reference = "2026-12-31", B = 99)
R3 <- ln(file.path(don, "donnees_ln.csv"), methode = "reserve1", segment = 1, annexe = "II", date_reference = "2026-12-31", B = 99)
tm <- engine_lire_triangle(engine_lire_csv(file.path(don, "triangle_mw.csv")))
R4 <- run_engine(methode = "reserve2", triangle = tm$triangle, segment = 1, annexe = "II", date_reference = "2026-12-31", B = 99)
R5 <- run_engine(methode = "reserve2", triangle = tm$triangle[, 1:(ncol(tm$triangle) - 2)], segment = 1, annexe = "II", date_reference = "2026-12-31", B = 99)
Rs <- list(R1, R2, R3, R4, R5)
print(sapply(Rs, function(r) c(r$ok, r$validation$erreurs)))
collecte <- function(e, acc = new.env()) {
  rec <- function(e) {
    if (is.call(e)) {
      if (identical(e[[1]], as.name("$"))) {
        g <- paste(deparse(e[[2]]), collapse = ""); n <- as.character(e[[3]])
        acc[[paste(g, n, sep = "$")]] <- TRUE
      } else if (identical(e[[1]], as.name("[[")) && length(e) == 3 && is.character(e[[3]])) {
        acc[[paste(paste(deparse(e[[2]]), collapse = ""), e[[3]], sep = "$")]] <- TRUE
      }
      for (x in as.list(e)) if (!missing(x)) rec(x)
    } else if (is.pairlist(e) || is.expression(e)) for (x in as.list(e)) if (!missing(x) && !identical(x, quote(expr = ))) rec(x)
  }
  rec(e); ls(acc)
}
la <- collecte(parse("R/display_helpers.R", keep.source = FALSE)); lb <- collecte(parse("app.R", keep.source = FALSE))
pd_noms <- unique(unlist(lapply(Rs, function(r) names(r$plots_data))))
res_noms <- unique(unlist(lapply(Rs, names)))
meta <- unique(unlist(lapply(Rs, function(r) names(r$metadata))))
tb <- unique(unlist(lapply(Rs, function(r) names(engine_table_tests(r)))))
test <- function(l, prefixe, noms, quoi) { x <- unique(sub("^[^$]*\\$", "", grep(prefixe, l, value = TRUE))); cat(quoi, ":", length(x), "champs lus ; absents :", paste(setdiff(x, noms), collapse = ", "), "\n") }
test(la, "^pd\\$[^$]*$", pd_noms, "affichage pd$"); test(lb, "^(pd|R\\(\\)\\$plots_data)\\$[^$]*$", pd_noms, "app pd$")
test(la, "^res\\$[^$]*$", res_noms, "affichage res$"); test(lb, "^(res|r|R\\(\\)|resultat\\(\\))\\$[^$]*$", c(res_noms, "xt","yt","n","erreurs","avertissements","avertissements_lecture","triangle"), "app res$")
test(la, "^m\\$[^$]*$", meta, "affichage m$ (metadata)"); test(lb, "^m\\$[^$]*$", meta, "app m$")
test(la, "^(tb|ex|te)\\$[^$]*$", tb, "affichage tb$")
cat("plots_data jamais lus : ", paste(setdiff(pd_noms, sub("^[^$]*\\$", "", grep("^(pd|R\\(\\)\\$plots_data|res\\$plots_data)\\$[^$]*$", c(la, lb), value = TRUE))), collapse = ", "), "\n")
# Correspondance partielle de $ : un champ lu absent d'un objet mais prefixe d'un autre
for (k in seq_along(Rs)) { n <- names(Rs[[k]]$plots_data); lus <- unique(sub("^pd\\$", "", grep("^pd\\$[^$]*$", c(la, lb), value = TRUE)))
  ab <- setdiff(lus, n); pm <- ab[vapply(ab, function(x) sum(startsWith(n, x)) == 1L, NA)]
  cat("objet", k, ": champs absents lus par correspondance partielle :", paste(pm, collapse = ", "), "\n") }
for (k in seq_along(Rs)) { n <- names(Rs[[k]]$metadata); lus <- unique(sub("^m\\$", "", grep("^m\\$[^$]*$", c(la, lb), value = TRUE)))
  ab <- setdiff(lus, n); pm <- ab[vapply(ab, function(x) sum(startsWith(n, x)) == 1L, NA)]
  cat("objet", k, "metadata, partielle :", paste(pm, collapse = ", "), "\n") }
# 2. Familles et GROUPES
fam <- unique(unlist(lapply(Rs, function(r) substr(engine_table_tests(r)$famille, 1, 2))))
cat("familles sans groupe :", paste(setdiff(fam, names(aff$GROUPES)), collapse = ", "), "\n")
# 3. entrees_panneau() : noms, contre formals(run_engine) et LIBELLES_ENTREES
app <- parse("app.R", keep.source = FALSE)
trouver <- function(e, nom) { if (is.call(e)) { if (identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name(nom))) return(e[[3]]); for (x in as.list(e)) if (!missing(x)) { z <- trouver(x, nom); if (!is.null(z)) return(z) } }; NULL }
f <- NULL; for (x in as.list(app)) { f <- trouver(x, "entrees_panneau"); if (!is.null(f)) break }
ep <- eval(f); env <- new.env(parent = globalenv()); environment(ep) <- env
env$segment_saisi <- function() list(segment = 1L, annexe = "II"); env$lire_triangle <- function() tm$triangle
env$lire_saisie <- function() list(xt = R1$donnees$xt, yt = R1$donnees$yt); env$date_saisie <- function() "2026-12-31"
env$declaration_saisie <- function(n) NULL; env$marge_theta <- function() 0.1; env$marge_delta <- function() NULL
env$nature_saisie <- function() "brutes"
for (mw in c(FALSE, TRUE)) { env$est_mw <- function() mw
  env$input <- list(methode = if (mw) "reserve2" else "premium", B = 99L, alpha = 0.1, seed = 20260831L, profondeur = 8L)
  e <- ep(); cat("entrees", if (mw) "MW" else "LN", ":", paste(names(e), collapse = " "), "\n  hors formals :", setdiff(names(e), names(formals(run_engine))), "; sans libelle :", setdiff(names(e), names(aff$LIBELLES_ENTREES)), "\n")
  r <- do.call("run_engine", e); ref <- if (mw) R4 else R1
  cat("  empreinte egale a l'appel direct :", identical(engine_empreinte(r)$resultat, engine_empreinte(ref)$resultat), "; sigma :", format(r$parametre_final$sigma_usp, digits = 15), "\n")
  cat("  arguments de run_engine non transmis :", setdiff(names(formals(run_engine)), names(e)), "\n") }
cat("libelles sans argument :", setdiff(names(aff$LIBELLES_ENTREES), names(formals(run_engine))), "\n")
# 4. cle de segment
sr <- eval(trouver(app[[which(vapply(app, function(x) is.call(x) && identical(x[[1]], as.name("<-")) && identical(x[[2]], as.name("segment_recevable")), NA))]], "segment_recevable"))
cat("cles uniques :", !anyDuplicated(SEGMENTS$cle), nrow(SEGMENTS), "\n")
ok <- mapply(function(c, s, a) { v <- sr(c, a); identical(v, list(segment = as.integer(s), annexe = a)) && is.null(sr(c, setdiff(c("II", "XIV"), a))) }, SEGMENTS$cle, SEGMENTS$segment, SEGMENTS$annexe)
cat("cle -> couple, refus sous l'autre annexe :", all(ok), length(ok), "\n")
cat("cles irrecevables :", all(vapply(list(NULL, NA, "", "3", 3, "II-3 ", "ii-3", c("II-3","II-4"), "XIV-99", list("II-3")), function(x) is.null(sr(x, "II")), NA)), "\n")
cat("cles dont l'infos moteur differe :", sum(!mapply(function(s, a, l) identical(usp_segment_infos(s, a)$libelle, l), SEGMENTS$segment, SEGMENTS$annexe, SEGMENTS$libelle)), "\n")
saveRDS(Rs, "../aud7d-scripts/Rs.rds")

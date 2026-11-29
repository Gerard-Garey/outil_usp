###############################################################################
#  mesure_p1.R  --  P1 de S11 : mesure sous Chromium (Edge headless) de
#  g_spread (330 px) et de g_qq (420 px), cas premium_interieur (V3b).
#  Usage, depuis la racine du depot :
#    Rscript docs/revues/20261129-s11-cloture/mesures/p1-chromium/mesure_p1.R [dossier_sortie]
#  Ecrit un widget plotly autonome par cas et par largeur, le rend par
#  msedge --headless --dump-dom, et relit les mesures posees dans le DOM par
#  un script onRender (aucun calcul du moteur hors run_engine()).
###############################################################################
args <- commandArgs(TRUE)
sortie <- normalizePath(if (length(args)) args[1] else file.path(tempdir(), "p1"), mustWork = FALSE)
dir.create(sortie, showWarnings = FALSE, recursive = TRUE)
EDGE <- "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
stopifnot(file.exists(EDGE), requireNamespace("plotly"), requireNamespace("htmlwidgets"))

source("R/charger_moteur.R"); charger_moteur()
source("R/display_helpers.R")
d <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv")
run <- function(B) run_engine(xt = d$xt, yt = d$yt, methode = "premium", segment = 1,
                              annexe = "II", nature_donnees = "brutes", B = B,
                              date_reference = "2026-12-31")
r999 <- run(999); r199 <- run(199)
cat("Tirages retenus au regime (B = 999) :", r999$bootstrap$p_mc_regime$retenus,
    "; variante", r999$bootstrap$p_mc_regime$variante, "\n")
cat("Tirages retenus au regime (B = 199) :", r199$bootstrap$p_mc_regime$retenus, "\n")

# Cas du majeur 1 d'app-review (S10) : B = 999, n tirages retenus au regime
# interieur ; objet V3b fictif forme comme dans test_enveloppe_spread.R
# (n premieres lignes finies de z_boot).
fit <- usp_ajuster(d$xt, d$yt)
theo <- sort(stats::qqnorm(fit$z, plot.it = FALSE)$x)
zf <- r999$bootstrap$z_boot[apply(is.finite(r999$bootstrap$z_boot), 1L, all), , drop = FALSE]
avec_n <- function(n) {
  pd <- r999$plots_data
  pd$enveloppes_regime <- engine_enveloppes_regime(
    list(p_mc_regime = list(variante = "V3b"), z_boot_regime = zf[seq_len(n), , drop = FALSE]),
    d$xt, theo)
  pd
}

JS <- "function(el) { setTimeout(function() {
  var gd = el, r0 = gd.getBoundingClientRect(), s = gd._fullLayout._size;
  function bb(e) { var r = e.getBoundingClientRect();
    return {haut: +(r.top - r0.top).toFixed(1), bas: +(r.bottom - r0.top).toFixed(1),
            gauche: +(r.left - r0.left).toFixed(1), droite: +(r.right - r0.left).toFixed(1),
            largeur: +r.width.toFixed(1), hauteur: +r.height.toFixed(1)}; }
  function inter(a, b) { var h = Math.min(a.bas, b.bas) - Math.max(a.haut, b.haut),
    w = Math.min(a.droite, b.droite) - Math.max(a.gauche, b.gauche);
    return (h > 0 && w > 0) ? +h.toFixed(1) : 0; }
  var zone = {haut: s.t, bas: s.t + s.h, gauche: s.l, droite: s.l + s.w};
  var leg = gd.querySelector('.legend .bg') || gd.querySelector('.legend');
  var tit = gd.querySelector('.gtitle');
  var ann = Array.prototype.map.call(gd.querySelectorAll('.annotation'), bb);
  var chev = [];
  for (var i = 0; i < ann.length; i++) for (var j = i + 1; j < ann.length; j++) {
    var h = inter(ann[i], ann[j]); if (h > 0) chev.push([i + 1, j + 1, h]); }
  var m = {figure: {largeur: r0.width, hauteur: r0.height},
    zone_donnees: {haut: s.t, hauteur: +s.h.toFixed(1), largeur: +s.w.toFixed(1)},
    titre: tit ? bb(tit) : null, lignes_titre: tit ? tit.querySelectorAll('tspan.line').length : 0,
    legende: leg ? bb(leg) : null, annotations: ann, chevauchements_annotations: chev};
  if (m.legende) { m.recouvrement_legende_donnees_px = inter(m.legende, zone);
    if (m.titre) m.ecart_titre_legende_px = +(m.legende.haut - m.titre.bas).toFixed(1); }
  if (m.titre) m.recouvrement_titre_donnees_px = inter(m.titre, zone);
  var pre = document.createElement('pre'); pre.id = 'mesures_p1';
  pre.textContent = JSON.stringify(m); document.body.appendChild(pre);
}, 1500); }"

cas <- list(
  spread_B999   = list(f = function() plot_spread(r999$plots_data), h = 330, l = c(330, 570)),
  spread_B199   = list(f = function() plot_spread(r199$plots_data), h = 330, l = c(330, 570)),
  spread_B999_n499 = list(f = function() plot_spread(avec_n(499L)), h = 330, l = c(330, 570)),
  spread_B999_n19  = list(f = function() plot_spread(avec_n(19L)), h = 330, l = c(330, 570)),
  qq_B999       = list(f = function() plot_qqnorm(r999$plots_data), h = 420, l = c(690, 1170)),
  qq_B199       = list(f = function() plot_qqnorm(r199$plots_data), h = 420, l = c(690, 1170)))

res <- list()
for (nom in names(cas)) for (L in cas[[nom]]$l) {
  p <- cas[[nom]]$f(); p$width <- L; p$height <- cas[[nom]]$h
  p$sizingPolicy$padding <- 0; p$sizingPolicy$browser$padding <- 0
  p$sizingPolicy$browser$fill <- FALSE; p$sizingPolicy$defaultWidth <- L
  p$sizingPolicy$defaultHeight <- cas[[nom]]$h
  p <- htmlwidgets::onRender(p, JS)
  f <- file.path(sortie, sprintf("%s_%dpx.html", nom, L))
  htmlwidgets::saveWidget(p, f, selfcontained = FALSE, libdir = "lib")
  dom <- suppressWarnings(system2(EDGE, c("--headless=new", "--disable-gpu", "--no-first-run",
                                          "--virtual-time-budget=8000", "--dump-dom",
                                          shQuote(paste0("file:///", gsub("\\\\", "/", f)))),
                                  stdout = TRUE, stderr = FALSE))
  dom <- paste(dom, collapse = "\n")
  j <- regmatches(dom, regexpr("(?<=<pre id=\"mesures_p1\">).*?(?=</pre>)", dom, perl = TRUE))
  j <- gsub("&quot;", "\"", gsub("&amp;", "&", j, fixed = TRUE), fixed = TRUE)
  res[[sprintf("%s_%dpx", nom, L)]] <- if (length(j)) j else "AUCUNE MESURE (rendu non obtenu)"
  cat(sprintf("%-24s %4d px : %s\n\n", nom, L, res[[length(res)]]))
}
writeLines(sprintf("%s\t%s", names(res), unlist(res)), file.path(sortie, "mesures_p1.tsv"), useBytes = TRUE)
cat("Mesures ecrites dans", file.path(sortie, "mesures_p1.tsv"), "\n")

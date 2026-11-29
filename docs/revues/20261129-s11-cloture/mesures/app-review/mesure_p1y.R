# Extension de mesure_p1.R (hors depot) : positions des points et des courbes
# en px, recouvrement par les annotations ; largeur de chaque ligne du titre.
args <- commandArgs(TRUE)
sortie <- normalizePath(args[1], mustWork = FALSE)
dir.create(sortie, showWarnings = FALSE, recursive = TRUE)
EDGE <- "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
source("R/charger_moteur.R"); charger_moteur()
source("R/display_helpers.R")
d <- utils::read.csv("tests/donnees/donnees_ln_interieur.csv")
run <- function(B) run_engine(xt = d$xt, yt = d$yt, methode = "premium", segment = 1,
                              annexe = "II", nature_donnees = "brutes", B = B,
                              date_reference = "2026-12-31")
r999 <- run(999); r199 <- run(199)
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
  var xa = gd._fullLayout.xaxis, ya = gd._fullLayout.yaxis;
  function bb(e) { var r = e.getBoundingClientRect();
    return {haut: +(r.top - r0.top).toFixed(1), bas: +(r.bottom - r0.top).toFixed(1),
            gauche: +(r.left - r0.left).toFixed(1), droite: +(r.right - r0.left).toFixed(1)}; }
  var ann = Array.prototype.map.call(gd.querySelectorAll('.annotation .annotation-text-g'), bb);
  var annt = Array.prototype.map.call(gd.querySelectorAll('.annotation'), function(e){return e.textContent;});
  var tit = gd.querySelector('.gtitle');
  var lignes = tit ? Array.prototype.map.call(tit.querySelectorAll('tspan.line'), function(t){
     var r = t.getBoundingClientRect(); return {txt: t.textContent, nc: t.textContent.length, l: +r.width.toFixed(1),
       g: +(r.left-r0.left).toFixed(1), d: +(r.right-r0.left).toFixed(1)}; }) : [];
  function px(x, y) { return [s.l + xa.l2p(x), s.t + ya.l2p(y)]; }
  function segRect(a, b, R) { /* echantillonnage fin du segment */
    for (var k = 0; k <= 200; k++) { var t = k/200, X = a[0]+t*(b[0]-a[0]), Y = a[1]+t*(b[1]-a[1]);
      if (X >= R.gauche && X <= R.droite && Y >= R.haut && Y <= R.bas) return [+X.toFixed(1), +Y.toFixed(1)]; }
    return null; }
  var traces = [], touches = [];
  gd._fullData.forEach(function(tr, i) {
    var pts = []; for (var k = 0; k < tr.x.length; k++) if (tr.y[k] !== null && isFinite(tr.y[k])) pts.push(px(tr.x[k], tr.y[k]));
    var ymin = Math.min.apply(null, pts.map(function(p){return p[1];}));
    var kind = (tr.mode.indexOf('markers') >= 0) ? 'points' : (tr.fill === 'tonexty' ? 'bande_bas' :
               ((tr.line && tr.line.width === 0) ? 'bande_haut' : ('courbe' + (tr.line && tr.line.dash !== 'solid' ? '_' + tr.line.dash : ''))));
    traces.push({i: i, type: kind, n: pts.length, haut_px: +ymin.toFixed(1)});
    ann.forEach(function(R, j) {
      if (kind === 'points') { var r = tr.marker.size / 2;
        pts.forEach(function(p, k) { if (p[0] + r >= R.gauche && p[0] - r <= R.droite && p[1] + r >= R.haut && p[1] - r <= R.bas)
          touches.push({annotation: j+1, trace: i, type: kind, point: k+1, px: [+p[0].toFixed(1), +p[1].toFixed(1)]}); });
      } else {
        for (var k = 0; k + 1 < pts.length; k++) { var h = segRect(pts[k], pts[k+1], R);
          if (h) { touches.push({annotation: j+1, trace: i, type: kind, segment: k+1, px: h}); break; } }
      }
    });
  });
  var m = {figure: [r0.width, r0.height], zone: {haut: s.t, bas: +(s.t+s.h).toFixed(1), gauche: s.l, droite: +(s.l+s.w).toFixed(1)},
    lignes_titre: lignes, annotations: ann, annotations_texte: annt, traces: traces, recouvrements: touches};
  var pre = document.createElement('pre'); pre.id = 'mesures_p1';
  pre.textContent = JSON.stringify(m); document.body.appendChild(pre);
}, 1500); }"
cas <- list(
  spread_B999 = function() plot_spread(r999$plots_data),
  spread_B199 = function() plot_spread(r199$plots_data),
  spread_B999_n499 = function() plot_spread(avec_n(499L)),
  spread_B999_n19 = function() plot_spread(avec_n(19L)),
  qq_B999 = function() plot_qqnorm(r999$plots_data),
  qq_B199 = function() plot_qqnorm(r199$plots_data), qq_B999_n499 = function() plot_qqnorm(avec_n(499L)), qq_B999_n19 = function() plot_qqnorm(avec_n(19L)))
cas <- cas[c("qq_B999_n499","qq_B999_n19","spread_B199","spread_B999")]
tailles <- list(spread = list(c(330, 330), c(570, 330), c(330, 420), c(570, 420)),
                qq = list(c(690, 420), c(1170, 420)))
res <- list()
for (nom in names(cas)) for (wh in tailles[[sub("_.*", "", nom)]]) {
  L <- wh[1]; H <- wh[2]
  p <- cas[[nom]](); p$width <- L; p$height <- H
  p$sizingPolicy$padding <- 0; p$sizingPolicy$browser$padding <- 0
  p$sizingPolicy$browser$fill <- FALSE; p$sizingPolicy$defaultWidth <- L; p$sizingPolicy$defaultHeight <- H
  p <- htmlwidgets::onRender(p, JS)
  cle <- sprintf("%s_%dx%d", nom, L, H)
  f <- file.path(sortie, paste0(cle, ".html"))
  htmlwidgets::saveWidget(p, f, selfcontained = FALSE, libdir = "lib")
  dom <- suppressWarnings(system2(EDGE, c("--headless=new", "--disable-gpu", "--no-first-run",
           "--virtual-time-budget=8000", "--dump-dom", shQuote(paste0("file:///", gsub("\\\\", "/", f)))),
           stdout = TRUE, stderr = FALSE))
  dom <- paste(dom, collapse = "\n")
  j <- regmatches(dom, regexpr("(?<=<pre id=\"mesures_p1\">).*?(?=</pre>)", dom, perl = TRUE))
  j <- gsub("&quot;", "\"", gsub("&amp;", "&", gsub("&lt;", "<", gsub("&gt;", ">", j, fixed = TRUE), fixed = TRUE), fixed = TRUE), fixed = TRUE)
  res[[cle]] <- if (length(j)) j else "AUCUNE MESURE"
}
writeLines(sprintf("%s\t%s", names(res), unlist(res)), file.path(sortie, "mesures_p1x.tsv"), useBytes = TRUE)
saveRDS(res, file.path(sortie, "res.rds"))
cat("ok\n")

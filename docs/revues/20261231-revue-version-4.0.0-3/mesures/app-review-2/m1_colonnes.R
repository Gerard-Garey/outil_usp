# D-175, D-176 : colonne constante et plus de neuf colonnes, note et trace
source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R"); e <- new.env(); suppressMessages(source("app.R", local = e))
f <- function(tri) run_engine(methode = "reserve2", triangle = tri, segment = 1L, annexe = "II", date_reference = "2026-12-31", B = 99)
t15 <- e$triangle_defaut(15); r <- f(t15); cat("15x15 ok", r$ok, "panneaux moteur", length(r$plots_data$regressions), "\n", .note_colonnes_non_tracees(r$plots_data), "\n")
write.csv(data.frame(i = 0:14, setNames(as.data.frame(t15), paste0("j", 0:14))), "_mes/cls/t15.csv", row.names = FALSE, na = "")
tc <- e$triangle_defaut(8); tc[1:7, 2] <- 1000; tc[1:6, 3] <- c(1500, 1510, 1490, 1520, 1505, 1498); r <- f(tc); cat("constante ok", r$ok, "\n")
for (x in r$plots_data$regressions) cat("j", x$j, "f", x$f, "a", x$a, "b", x$b, "\n"); p <- plot_mw_regressions(r$plots_data); cat("panneaux traces", sum(grepl("^xaxis", names(plotly::plotly_build(p)$x$layout))), "\n")

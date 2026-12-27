suppressMessages(library(plotly)); source("R/charger_moteur.R"); charger_moteur(); source("R/display_helpers.R")
f <- function(p) as.matrix(read.csv(p,check.names=FALSE)[,-1])
rc <- readRDS("tests/reference/reserve2.rds"); rt <- readRDS("tests/reference/reserve2_trapeze.rds")
ep <- function(tri) { a <- mw_ajuster(tri); a }
tz <- run_engine(methode="reserve2",triangle=unname(f("tests/donnees/triangle_mw_trapeze.csv")),segment=1L,annexe="II",B=99,date_reference="2026-12-31")
td <- run_engine(methode="reserve2",triangle=unname(f("../donnees/trapeze_degenere.csv")),segment=1L,annexe="II",B=99,date_reference="2026-12-31")
tc <- run_engine(methode="reserve2",triangle=unname(f("tests/donnees/triangle_mw.csv")),segment=1L,annexe="II",B=99,date_reference="2026-12-31")
for (n in c("tz","td","tc")) { p <- plot_mw_facteurs(get(n)$plots_data); writeLines(plotly_json(p,FALSE), paste0("../sortie/fig_",n,".json")) }
r <- readRDS("../sortie/r_prem.rds"); writeLines(plotly_json(plot_surface_objectif(r$plots_data),FALSE),"../sortie/fig_surf.json")
for (n in c("tz","td")) rapport_html(get(n),NULL,paste0("../sortie/rapport_",n,".html"),TRUE,identite_code("."))
i <- read.csv("tests/donnees/donnees_ln_interieur.csv"); names(i)
ri <- run_engine(xt=i[[2]],yt=i[[3]],methode="reserve1",segment=1L,annexe="II",T=8,B=999,seed=20260831,date_reference="2026-12-31"); saveRDS(ri,"../sortie/r_int.rds")
pd <- ri$plots_data; e <- pd$spread_enveloppe$bandes; k <- pd$enveloppes_regime$spread$bandes
print(cbind(x=e$x,courbe=approx(pd$spread_lisse$x,pd$spread_lisse$y,e$x)$y,bas=e$bas,haut=e$haut,sb=e$sim_bas,sh=e$sim_haut,cbas=k$bas,chaut=k$haut,csb=k$sim_bas,csh=k$sim_haut),digits=3)
q <- pd$qqnorm; kq <- pd$enveloppes_regime$qq$bandes; print(cbind(q[,c("theorique","empirique","env_bas","env_haut","env_sim_bas","env_sim_haut")],kq),digits=3)

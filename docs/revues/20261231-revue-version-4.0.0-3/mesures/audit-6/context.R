source("R/charger_moteur.R"); charger_moteur()
Rs <- readRDS("../aud7d-scripts/Rs.rds")
cat("p_min suites : T=8 (3,3)", runs_p_min(3,3), " T=9 (3,4) ou (4,3)", runs_p_min(3,4), " T=10 (4,4)", runs_p_min(4,4), " T=11 (4,5)", runs_p_min(4,5), " T=12 (5,5)", runs_p_min(5,5), "\n")
nd <- function(cat) names(Filter(function(e) !is.null(e$non_definie), cat))
cat("non_definie LN :", nd(USP_CATALOGUE_MC), "; MW :", nd(MW_CATALOGUE_MC), "\n")
cat("T_MAX_LOI_MK", T_MAX_LOI_MK, "TOL_EX_AEQUO", TOL_EX_AEQUO, "\n")
tb <- engine_table_tests(Rs[[1]]); cat("lignes base r (bord) :\n"); print(tb[tb$base == "r", c("test","type","verdict","p_retenue")], row.names = FALSE)
tb2 <- engine_table_tests(Rs[[2]]); cat("lignes base r (interieur) :\n"); print(tb2[tb2$base == "r", c("test","type","verdict","p_retenue")], row.names = FALSE)
# feuilles : attributs restants dans l'objet
at <- function(x, ch = "res") { a <- setdiff(names(attributes(x)), c("names","class","dim","dimnames","row.names","levels")); c(if (length(a)) paste(ch, paste(a, collapse = "/")), if (is.list(x)) unlist(lapply(seq_along(x), function(i) at(x[[i]], paste0(ch, "$", names(x)[i])))) ) }
for (k in c(1, 4)) print(at(Rs[[k]]))

source("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/commun.R"); setwd("/tmp/claude-0/s/250433500012/scratchpad/aud7b/_mes/f_sanslxml")
for (f in c("temoin_ln","formule_derniere_annee","formule_derniere_sans_t","formule_t_saisi","formule_xt_seul","formule_2_dernieres","formule_toutes","fusion","ln_total_sans_t","ln_total_t_vide")) serie(paste0(f,".xlsx"))
for (f in c("temoin_tz","tz_formule_derniere_sans_i","tz_formule_derniere_avec_i","tz_total_i_vide","tz_total_sans_i","mw_total_sans_i","mw_total_i")) tri(paste0(f,".xlsx"))

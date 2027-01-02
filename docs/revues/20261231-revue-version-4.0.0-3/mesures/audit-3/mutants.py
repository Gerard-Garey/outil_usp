# MA-8 : mutants du moteur ; chaque ligne : nom, ancien, nouveau, fichiers de test. Attendu : la batterie echoue.
import subprocess, shutil, re, sys, os
S="/tmp/claude-0/s/250433500012/scratchpad"; M=S+"/aud7a-mut"
if not os.path.isdir(M): subprocess.run(["git","clone","-q",S+"/aud7a",M],check=True)
src=open(S+"/aud7a/R/engine.R",encoding="utf-8").read(); F=M+"/R/engine.R"
L=[
("p_mc au bit","v <- engine_aplatir_ex_aequo(c(obs, s))","v <- c(obs, s)","test_plancher_mc"),
("minP au bit","v <- engine_aplatir_ex_aequo(A[, j])","v <- A[, j]","test_p_famille"),
("garde p_min_mc retiree","if (is.finite(p_min_mc)) min(p_min_mc, p) else NA_real_","p_min_mc","test_plancher_mc"),
("Runsr de la ligne lu au bootstrap","if (ru_u$ex_aequo_mediane && is.finite(ru_u$stat)) stats_obs$Runsr <- ru_u$stat","","test_ex_aequo"),
("suites : ex aequo non exclus","if (ru$ex_aequo_mediane) NA_real_ else ru$stat","ru$stat","test_ex_aequo"),
("suites MW : replications aussi exclues","if (isTRUE(e$replique)) test_runs(e$r)$stat else .runs_stat_mc(e$r)",".runs_stat_mc(e$r)","test_ex_aequo"),
("condition d'ex aequo a length(z)","ea <- n1 + n2 < 2 * floor(length(z) / 2)","ea <- n1 + n2 < length(z)","test_ex_aequo"),
("T_MAX_LOI_MK 48","T_MAX_LOI_MK <- 49L","T_MAX_LOI_MK <- 48L","test_lois_exactes"),
("loi_mk toujours exacte",'loi_mk <- if (is.finite(p_mk))','loi_mk <- if (TRUE)',"test_regimes_p_exactes"),
("LR* non annule dans la bande","lr_b[b] <- if (vol_cst || l < TOL_OPTIMUM) 0 else l","lr_b[b] <- if (l < TOL_OPTIMUM) 0 else l","test_lr_delta"),
("LR non annule dans la bande","if (vol_cst || lr < TOL_OPTIMUM) lr <- 0","if (lr < TOL_OPTIMUM) lr <- 0","test_lr_delta"),
("au_bord jamais NA","au_bord = if (isTRUE(usp_regime(fit$delta, fit$x)$volumes_constants)) NA\n                 else isTRUE(fit$delta_au_bord)","au_bord = isTRUE(fit$delta_au_bord)","test_volumes_constants"),
("ordre inverse non controle","ordre_inverse = !plus_recent_en_dernier)","ordre_inverse = FALSE)","test_series_ts"),
("integer64 d'un data.frame non signale",'if (illisible) class(triangle) <- "integer64"',"","test_series_ts"),
("regressions : coef longueur 2","!inherits(m, \"try-error\") && !anyNA(stats::coef(m))","!inherits(m, \"try-error\") && length(stats::coef(m)) == 2","test_origine_non_identifiable"),
("D'Agostino : motif T < 8 partout","detail = if (T < 8) sprintf(\"T = %d < 8 : transformation normalisante non definie\", T)","detail = if (TRUE) sprintf(\"T = %d < 8 : transformation normalisante non definie\", T)","test_statistiques"),
("loi_ind_r retiree","loi_ind_r <- if (isTRUE(pi_constant))","loi_ind_r <- if (FALSE)","test_regimes_p_exactes"),
("LR = 0 ecrit a LR > 0","else if (lr == 0) \"LR = 0 : borne","else if (TRUE) \"LR = 0 : borne","test_textes_inconditionnels"),
("seuil de la constante a l'unite","if (c_pct >= 10) \"%.0f\" else \"%.2g\"","\"%.0f\"","test_constante_ponderee"),
("empreinte : attributs omis","c(sprintf(\"%s;%d;%d\", nature, length(o), length(at)),\n      unlist(lapply(names(at), function(n) c(textes(n), noeud(at[[n]]))), use.names = FALSE),","c(sprintf(\"%s;%d;%d\", nature, length(o), length(at)),","test_rapport_html"),
("empreinte : ordre des attributs","at <- at[order(as.character(names(at)), method = \"radix\")]","","test_rapport_html"),
("empreinte : -0 distinct","sprintf(\"%.17g\", as.double(o) + 0)","sprintf(\"%.17g\", as.double(o))","test_rapport_html"),
("empreinte : 15 chiffres","sprintf(\"%.17g\", as.double(o) + 0)","sprintf(\"%.15g\", as.double(o) + 0)","test_rapport_html"),
("empreinte : longueur du texte omise","paste0(n, \":\", u)","u","test_rapport_html"),
("tolerance des periodes 1","TOL_PERIODE_TS <- 1e-5 ","TOL_PERIODE_TS <- 1 ","test_series_ts"),
("cellule nommee i et j echanges","as.integer(ca$i), as.integer(ca$j)) else \"\",","as.integer(ca$j), as.integer(ca$i)) else \"\",","test_merz_wuthrich_suite"),
]
sel=sys.argv[1:] 
for k,(nom,a,b,t) in enumerate(L):
    if sel and str(k) not in sel: continue
    n=src.count(a)
    if n<1: print(k,nom,": MOTIF ABSENT",n,flush=True); continue
    open(F,"w",encoding="utf-8").write(src.replace(a,b,1) if n==1 else src.replace(a,b))
    r=subprocess.run(["Rscript","tests/test_unitaires.R","--fichiers="+t],cwd=M,capture_output=True,text=True,env=dict(os.environ,LC_ALL="C.UTF-8"))
    o=r.stdout+r.stderr
    tot=[l for l in o.splitlines() if l.startswith("TOTAL")]
    ech=[l.strip()[:170] for l in o.splitlines() if re.match(r"\s*\[?ECHEC",l)]
    print(f"{k} {nom} [{t}] remplacements {n} code {r.returncode} {'TUE' if r.returncode else 'SURVIT'} : {tot[0] if tot else o[-300:]}",flush=True)
    for e in ech[:3]: print("     ",e,flush=True)
shutil.copy(S+"/aud7a/R/engine.R",F)

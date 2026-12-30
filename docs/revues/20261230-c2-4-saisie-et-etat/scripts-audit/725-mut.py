import subprocess,shutil,os
M={
'm1_sans_increment':('app.R','    version_grille(version_grille() + 1L)\n    if (!a_jour) return()\n','    if (!a_jour) return()\n'),
'm2_increment_si_a_jour':('app.R','    version_grille(version_grille() + 1L)\n    if (!a_jour) return()\n','    if (!a_jour) return()\n    version_grille(version_grille() + 1L)\n'),
'm3_a_jour_apres':('app.R','    a_jour <- grille_a_jour()\n    version_grille(version_grille() + 1L)\n','    version_grille(version_grille() + 1L)\n    a_jour <- grille_a_jour()\n'),
'm4_sans_garde_T':('app.R','    if (!est_mw() && !profondeur_coherente(input$profondeur, profondeur_import())) return()\n',''),
'm5_sans_garde_grille':('app.R','if (!grille_a_jour() || is.null(segment_saisi())) return()','if (is.null(segment_saisi())) return()'),
'm6_sans_garde_segment':('app.R','if (!grille_a_jour() || is.null(segment_saisi())) return()','if (!grille_a_jour()) return()'),
'm7_sans_graine':('app.R','alpha = input$alpha, seed = input$seed),\n      if (!mw)','alpha = input$alpha),\n      if (!mw)'),
'm8_tolerance':('R/display_helpers.R','    identical(normaliser(calcul[[n]]), normaliser(saisie[[n]]))','    isTRUE(all.equal(normaliser(calcul[[n]]), normaliser(saisie[[n]])))'),
}
ps=[]
for k,(f,a,b) in M.items():
  d='mut_'+k; shutil.copytree('r',d,ignore=shutil.ignore_patterns('.git'),dirs_exist_ok=True)
  s=open(d+'/'+f).read(); assert s.count(a)==1,(k,s.count(a)); open(d+'/'+f,'w').write(s.replace(a,b))
  t='tests/unitaires/test_rapport_html.R' if k=='m8_tolerance' else 'tests/unitaires/test_application_partie_2.R'
  ps.append((k,subprocess.Popen(f'cd {d}; LC_ALL=C.UTF-8 Rscript {t} > ../{k}.log 2>&1',shell=True)))
for k,p in ps: p.wait()
